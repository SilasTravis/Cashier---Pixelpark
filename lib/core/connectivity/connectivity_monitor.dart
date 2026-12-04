import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';

/// What exactly failed: which call, and the error it got. Diagnostics only
/// (the outage report the till sends once the connection is back).
class ConnectionFailure extends Equatable {
  const ConnectionFailure({
    this.source,
    this.errorType,
    this.errorMessage,
    this.statusCode,
  });

  /// A failed app request, e.g. `POST /v1/pos/sales`.
  factory ConnectionFailure.fromDio(DioException error) {
    final options = error.requestOptions;
    final cause = error.error;
    return ConnectionFailure(
      source: '${options.method} ${options.uri.path}',
      errorType: error.type.name,
      errorMessage: _describe(cause ?? error.message ?? error.type.name),
      statusCode: error.response?.statusCode,
    );
  }

  /// A failed health poll.
  factory ConnectionFailure.fromError(Object error, {String? source}) {
    if (error is DioException) {
      final failure = ConnectionFailure.fromDio(error);
      return ConnectionFailure(
        source: source ?? failure.source,
        errorType: failure.errorType,
        errorMessage: failure.errorMessage,
        statusCode: failure.statusCode,
      );
    }
    return ConnectionFailure(
      source: source,
      errorType: error is HealthCheckException
          ? 'badResponse'
          : error.runtimeType.toString(),
      errorMessage: _describe(error),
      statusCode: error is HealthCheckException ? error.statusCode : null,
    );
  }

  final String? source;
  final String? errorType;
  final String? errorMessage;
  final int? statusCode;

  static String _describe(Object error) {
    if (error is SocketException) {
      final os = error.osError;
      final parts = [
        'SocketException: ${error.message}',
        if (os != null) 'OS ${os.errorCode}: ${os.message}',
        if (error.address != null) 'address ${error.address!.address}',
      ];
      return parts.join(' · ');
    }
    return error.toString();
  }

  @override
  List<Object?> get props => [source, errorType, errorMessage, statusCode];
}

/// `GET /health` answered, but not with 200.
class HealthCheckException implements Exception {
  const HealthCheckException(this.statusCode);
  final int? statusCode;

  @override
  String toString() => 'Health check returned HTTP $statusCode';
}

/// One reachability observation. [fromUserRequest] marks a real request the
/// cashier just made that failed to connect (vs. the background poll): after
/// a declined offline prompt, only those re-offer offline mode.
///
/// [failure] (what failed, for the outage report) is deliberately not part
/// of equality: two "unreachable" events mean the same to the app.
class ConnectivityEvent extends Equatable {
  const ConnectivityEvent({
    required this.reachable,
    this.fromUserRequest = false,
    this.failure,
  });

  final bool reachable;
  final bool fromUserRequest;
  final ConnectionFailure? failure;

  @override
  List<Object?> get props => [reachable, fromUserRequest];
}

typedef HealthProbe = Future<bool> Function();

/// Polls the backend's health endpoint and relays request failures. Two
/// consecutive failed polls count as an outage, so a single dropped packet
/// never interrupts the cashier.
///
/// While the till waits for the connection to come back (the reconnecting
/// dialog, or offline mode), [setFastPolling] switches to [fastInterval] so
/// the return is noticed within a couple of seconds.
class ConnectivityMonitor {
  ConnectivityMonitor({
    required HealthProbe probe,
    this.interval = const Duration(seconds: 15),
    this.fastInterval = const Duration(seconds: 2),
    this.failuresBeforeUnreachable = 2,
    // ignore: prefer_initializing_formals
  }) : _probe = probe;

  static const String healthSource = 'GET /health';

  final HealthProbe _probe;
  final Duration interval;
  final Duration fastInterval;
  final int failuresBeforeUnreachable;

  final _events = StreamController<ConnectivityEvent>.broadcast();
  Timer? _timer;
  int _failures = 0;
  bool _probing = false;
  bool _fast = false;
  bool _started = false;
  ConnectionFailure? _lastProbeFailure;

  Stream<ConnectivityEvent> get events => _events.stream;

  bool get isFastPolling => _fast;

  void start() {
    _started = true;
    _timer ??= Timer.periodic(_fast ? fastInterval : interval, (_) => _tick());
  }

  void stop() {
    _started = false;
    _timer?.cancel();
    _timer = null;
  }

  /// Poll every [fastInterval] (true) or every [interval] (false). Probes at
  /// once when speeding up, so a blip that is already over closes the
  /// reconnecting dialog without waiting a full tick.
  void setFastPolling(bool fast) {
    if (_fast == fast) return;
    _fast = fast;
    if (!_started) return;
    _timer?.cancel();
    _timer = null;
    start();
    if (fast) unawaited(_tick());
  }

  /// The "Onlaynni tekshirish" button: one probe, answered directly. The
  /// caller decides what to do, so nothing is emitted.
  Future<bool> checkNow() async {
    final reachable = await _safeProbe();
    if (reachable) _failures = 0;
    return reachable;
  }

  /// Called by `ConnectivityInterceptor` when a real request can't connect.
  void reportRequestFailure([DioException? error]) {
    if (_events.isClosed) return;
    _events.add(
      ConnectivityEvent(
        reachable: false,
        fromUserRequest: true,
        failure: error == null ? null : ConnectionFailure.fromDio(error),
      ),
    );
  }

  Future<void> _tick() async {
    if (_probing) return;
    _probing = true;
    try {
      final reachable = await _safeProbe();
      // dispose() may have closed the stream while the probe was in flight.
      if (_events.isClosed) return;
      if (reachable) {
        _failures = 0;
        _events.add(const ConnectivityEvent(reachable: true));
      } else if (++_failures >= failuresBeforeUnreachable) {
        _events.add(
          ConnectivityEvent(reachable: false, failure: _lastProbeFailure),
        );
      }
    } finally {
      _probing = false;
    }
  }

  Future<bool> _safeProbe() async {
    try {
      final reachable = await _probe();
      _lastProbeFailure = reachable
          ? null
          : const ConnectionFailure(
              source: healthSource,
              errorType: 'badResponse',
              errorMessage: 'Health check failed',
            );
      return reachable;
    } catch (error) {
      _lastProbeFailure = ConnectionFailure.fromError(
        error,
        source: healthSource,
      );
      return false;
    }
  }

  Future<void> dispose() async {
    stop();
    await _events.close();
  }
}

/// `GET {baseUrl}/health` on a bare client — no auth, no retry interceptor,
/// 5 s timeouts — so an outage is noticed in seconds. A non-200 answer
/// throws [HealthCheckException] so the outage report can name the status;
/// the monitor treats any throw as "unreachable".
HealthProbe httpHealthProbe(String Function() baseUrl, {Dio? dio}) {
  final client =
      dio ??
      Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 5),
          sendTimeout: const Duration(seconds: 5),
        ),
      );
  return () async {
    final response = await client.get<dynamic>(
      '${baseUrl()}/health',
      options: Options(validateStatus: (_) => true),
    );
    if (response.statusCode != 200) {
      throw HealthCheckException(response.statusCode);
    }
    return true;
  };
}
