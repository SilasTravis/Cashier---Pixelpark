import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:hive_ce/hive.dart';
import 'package:uuid/uuid.dart';

import '../network/connectivity_interceptor.dart';
import '../offline/app_mode_cubit.dart';
import 'connectivity_monitor.dart';

/// What the PC itself could tell about its network when an outage began.
class NetworkDiagnosis {
  const NetworkDiagnosis({
    this.networkAdapters,
    this.internetReachable,
    this.serverDnsResolves,
  });

  /// Non-loopback interfaces with an address; 0 = cable out / Wi-Fi off.
  final int? networkAdapters;

  /// Whether a public host (Cloudflare / Google DNS, by IP) answered.
  final bool? internetReachable;

  /// Whether the API host name resolved. Null when it is an IP or unknown.
  final bool? serverDnsResolves;
}

typedef NetworkDiagnoser = Future<NetworkDiagnosis> Function(String? apiHost);

/// The causes the backend accepts (`INCIDENT_CAUSES`).
abstract final class OutageCause {
  static const noNetwork = 'no_network';
  static const noInternet = 'no_internet';
  static const dns = 'dns';
  static const serverUnreachable = 'server_unreachable';
  static const timeout = 'timeout';
  static const refused = 'refused';
  static const tls = 'tls';
  static const httpError = 'http_error';
  static const unknown = 'unknown';
}

/// Best guess at why the connection failed, from the failing call's error
/// and what the PC could reach at that moment.
String classifyOutage(ConnectionFailure? failure, NetworkDiagnosis diagnosis) {
  if (diagnosis.networkAdapters == 0) return OutageCause.noNetwork;
  if (diagnosis.internetReachable == false) return OutageCause.noInternet;
  if (diagnosis.serverDnsResolves == false) return OutageCause.dns;

  final type = failure?.errorType ?? '';
  final message = (failure?.errorMessage ?? '').toLowerCase();
  if (failure?.statusCode != null || type == 'badResponse') {
    return OutageCause.httpError;
  }
  if (type == 'badCertificate' ||
      message.contains('handshake') ||
      message.contains('certificate')) {
    return OutageCause.tls;
  }
  if (message.contains('refused') ||
      message.contains('os 10061') ||
      message.contains('os 111')) {
    return OutageCause.refused;
  }
  if (message.contains('failed host lookup')) {
    return diagnosis.internetReachable == true
        ? OutageCause.dns
        : OutageCause.noInternet;
  }
  if (diagnosis.internetReachable == true) return OutageCause.serverUnreachable;
  if (type.toLowerCase().contains('timeout') || message.contains('timed out')) {
    return OutageCause.timeout;
  }
  return OutageCause.unknown;
}

/// Checks adapters, a public host by IP and the API host's DNS — about 3 s
/// at most, never throws.
Future<NetworkDiagnosis> diagnoseNetwork(String? apiHost) async {
  const limit = Duration(seconds: 3);

  Future<int?> adapters() async {
    try {
      final interfaces = await NetworkInterface.list(
        includeLoopback: false,
      ).timeout(limit);
      return interfaces.where((i) => i.addresses.isNotEmpty).length;
    } catch (_) {
      return null;
    }
  }

  Future<bool> connects(String ip, int port) async {
    try {
      final socket = await Socket.connect(ip, port, timeout: limit);
      socket.destroy();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool?> internet() async {
    final results = await Future.wait([
      connects('1.1.1.1', 443),
      connects('8.8.8.8', 53),
    ]);
    return results.any((ok) => ok);
  }

  Future<bool?> dns() async {
    if (apiHost == null || InternetAddress.tryParse(apiHost) != null) {
      return null;
    }
    try {
      final found = await InternetAddress.lookup(apiHost).timeout(limit);
      return found.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  final results = await Future.wait<Object?>([adapters(), internet(), dns()]);
  return NetworkDiagnosis(
    networkAdapters: results[0] as int?,
    internetReachable: results[1] as bool?,
    serverDnsResolves: results[2] as bool?,
  );
}

/// One outage, from the first failed call to the first answer after it.
class ConnectivityIncident {
  ConnectivityIncident({
    required this.id,
    required this.startedAt,
    required this.trigger,
    this.endedAt,
    this.source,
    this.errorType,
    this.errorMessage,
    this.cause = OutageCause.unknown,
    this.internetReachable,
    this.networkAdapters,
    this.failedChecks = 1,
    this.wentOffline = false,
  });

  final String id;
  final DateTime startedAt;
  DateTime? endedAt;

  /// `request` (a cashier's call failed) or `health` (the background poll).
  final String trigger;
  String? source;
  String? errorType;
  String? errorMessage;
  String cause;
  bool? internetReachable;
  int? networkAdapters;
  int failedChecks;
  bool wentOffline;

  /// The backend's body, cut to its column limits.
  Map<String, dynamic> toJson() => {
    'id': id,
    'startedAt': startedAt.toUtc().toIso8601String(),
    'endedAt': (endedAt ?? startedAt).toUtc().toIso8601String(),
    'trigger': trigger,
    'source': _cut(source, 200),
    'cause': cause,
    'errorType': _cut(errorType, 50),
    'errorMessage': _cut(errorMessage, 500),
    'internetReachable': internetReachable,
    'networkAdapters': networkAdapters,
    'failedChecks': failedChecks,
    'wentOffline': wentOffline,
  };

  /// Null for a corrupt row: it is dropped instead of blocking the queue.
  static Map<String, dynamic>? tryValid(Object? raw) {
    if (raw is! Map) return null;
    final json = Map<String, dynamic>.from(raw);
    for (final key in ['id', 'startedAt', 'endedAt', 'cause', 'trigger']) {
      if (json[key] is! String) return null;
    }
    return json;
  }

  static String? _cut(String? value, int max) => value == null
      ? null
      : (value.length <= max ? value : value.substring(0, max));
}

/// Records every outage the till lives through — when it started, when it
/// ended, which call failed, the error and a best-guess cause — and sends
/// them to `POST /v1/pos/terminal/connectivity-incidents` as soon as the
/// connection is back (and at every later chance until the server has
/// them).
///
/// Purely diagnostic: every failure is swallowed, requests are marked
/// background so they never raise the offline prompt, and nothing is sent
/// without a session (a 401 would end it — see `TerminalHeartbeatService`).
/// Closed incidents survive a restart in Hive.
class OutageTracker {
  OutageTracker({
    required this._events,
    required this._modeStates,
    required this._box,
    required this._api,
    required this._hasSession,
    required this._terminalId,
    required this._appVersion,
    required this._hostname,
    required this._apiHost,
    NetworkDiagnoser? diagnose,
    DateTime Function()? clock,
    String Function()? newId,
  }) : _diagnose = diagnose ?? diagnoseNetwork,
       _clock = clock ?? DateTime.now,
       _newId = newId ?? (() => const Uuid().v4());

  static const String path = '/v1/pos/terminal/connectivity-incidents';
  static const String boxKey = 'pendingConnectivityIncidents';

  /// The backend's per-request limit.
  static const int batchSize = 50;

  /// Oldest are dropped beyond this, so a till offline for weeks can't grow
  /// the box without bound.
  static const int maxQueued = 500;

  final Stream<ConnectivityEvent> _events;
  final Stream<AppModeState> _modeStates;
  final Box<dynamic> _box;
  final Dio _api;
  final bool Function() _hasSession;
  final String Function() _terminalId;
  final String _appVersion;
  final String Function() _hostname;
  final String? Function() _apiHost;
  final NetworkDiagnoser _diagnose;
  final DateTime Function() _clock;
  final String Function() _newId;

  StreamSubscription<ConnectivityEvent>? _eventSubscription;
  StreamSubscription<AppModeState>? _modeSubscription;
  ConnectivityIncident? _open;
  Future<void>? _diagnosis;
  bool _offline = false;
  bool _flushing = false;
  bool _disposed = false;

  /// The outage in progress, if any.
  ConnectivityIncident? get openIncident => _open;

  /// Incidents waiting for the server.
  int get queuedCount => _queued().length;

  void start({bool offlineNow = false}) {
    if (_disposed || _eventSubscription != null) return;
    _offline = offlineNow;
    _eventSubscription = _events.listen(_onEvent);
    _modeSubscription = _modeStates.listen((state) {
      _offline = state.isOffline;
      if (_offline) _open?.wentOffline = true;
    });
    // Anything left from before a restart.
    unawaited(flush());
  }

  void _onEvent(ConnectivityEvent event) {
    if (_disposed) return;
    if (!event.reachable) {
      final open = _open;
      if (open != null) {
        open.failedChecks++;
        // A health poll may open the outage before a real request names it.
        if (open.source == null) _applyFailure(open, event.failure);
        return;
      }
      final incident = ConnectivityIncident(
        id: _newId(),
        startedAt: _clock(),
        trigger: event.fromUserRequest ? 'request' : 'health',
        wentOffline: _offline,
      );
      _applyFailure(incident, event.failure);
      _open = incident;
      _diagnosis = _runDiagnosis(incident, event.failure);
      return;
    }
    final open = _open;
    if (open == null) {
      // Online with nothing open: a good moment for leftovers.
      if (_queued().isNotEmpty) unawaited(flush());
      return;
    }
    _open = null;
    open.endedAt = _clock();
    unawaited(_closeAndSend(open));
  }

  void _applyFailure(ConnectivityIncident incident, ConnectionFailure? f) {
    if (f == null) return;
    incident
      ..source = f.source
      ..errorType = f.errorType
      ..errorMessage = f.statusCode == null
          ? f.errorMessage
          : 'HTTP ${f.statusCode} · ${f.errorMessage ?? ''}';
  }

  Future<void> _runDiagnosis(
    ConnectivityIncident incident,
    ConnectionFailure? failure,
  ) async {
    try {
      final diagnosis = await _diagnose(_apiHost());
      incident
        ..networkAdapters = diagnosis.networkAdapters
        ..internetReachable = diagnosis.internetReachable
        ..cause = classifyOutage(failure, diagnosis);
    } catch (_) {
      incident.cause = classifyOutage(failure, const NetworkDiagnosis());
    }
  }

  Future<void> _closeAndSend(ConnectivityIncident incident) async {
    // A blip shorter than the diagnosis still gets its cause.
    try {
      await _diagnosis;
    } catch (_) {}
    try {
      final queue = [..._queued(), incident.toJson()];
      await _box.put(
        boxKey,
        queue.length > maxQueued
            ? queue.sublist(queue.length - maxQueued)
            : queue,
      );
    } catch (_) {}
    await flush();
  }

  List<Map<String, dynamic>> _queued() {
    final raw = _box.get(boxKey);
    if (raw is! List) return const [];
    return raw
        .map(ConnectivityIncident.tryValid)
        .whereType<Map<String, dynamic>>()
        .toList();
  }

  /// Sends queued incidents in batches. Never throws.
  Future<void> flush() async {
    if (_disposed || _flushing) return;
    _flushing = true;
    try {
      while (!_disposed && _hasSession()) {
        final queue = _queued();
        if (queue.isEmpty) return;
        final batch = queue.take(batchSize).toList();
        await _api.post<Object?>(
          path,
          data: {
            'terminalId': _terminalId(),
            'appVersion': _appVersion,
            'hostname': ConnectivityIncident._cut(_hostname(), 100),
            'incidents': batch,
          },
          options: Options(
            extra: {ConnectivityInterceptor.backgroundKey: true},
          ),
        );
        final sent = batch.map((json) => json['id']).toSet();
        await _box.put(
          boxKey,
          _queued().where((json) => !sent.contains(json['id'])).toList(),
        );
      }
    } on DioException catch (error) {
      // The server refused this batch's shape: resending it would block the
      // queue forever. Anything else (unreachable, an older backend's 404)
      // is retried next time.
      if (error.response?.statusCode == 400) {
        try {
          final dropped = _queued().take(batchSize).map((j) => j['id']).toSet();
          await _box.put(
            boxKey,
            _queued().where((json) => !dropped.contains(json['id'])).toList(),
          );
        } catch (_) {}
      }
    } catch (_) {
      // Diagnostics only.
    } finally {
      _flushing = false;
    }
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    unawaited(_eventSubscription?.cancel());
    unawaited(_modeSubscription?.cancel());
  }
}
