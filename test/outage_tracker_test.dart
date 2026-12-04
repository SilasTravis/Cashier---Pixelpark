import 'dart:async';
import 'dart:typed_data';

import 'package:cashier_app/core/connectivity/connectivity_monitor.dart';
import 'package:cashier_app/core/connectivity/outage_tracker.dart';
import 'package:cashier_app/core/offline/app_mode_cubit.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

void main() {
  group('classifyOutage', () {
    const timeout = ConnectionFailure(
      source: 'POST /v1/pos/sales',
      errorType: 'connectionTimeout',
      errorMessage: 'timed out',
    );

    test('no adapter with an address = no network', () {
      expect(
        classifyOutage(timeout, const NetworkDiagnosis(networkAdapters: 0)),
        OutageCause.noNetwork,
      );
    });

    test('public hosts unreachable too = no internet', () {
      expect(
        classifyOutage(
          timeout,
          const NetworkDiagnosis(networkAdapters: 1, internetReachable: false),
        ),
        OutageCause.noInternet,
      );
    });

    test('internet fine but our host does not resolve = dns', () {
      expect(
        classifyOutage(
          timeout,
          const NetworkDiagnosis(
            networkAdapters: 1,
            internetReachable: true,
            serverDnsResolves: false,
          ),
        ),
        OutageCause.dns,
      );
    });

    test('internet fine, server silent = server unreachable', () {
      expect(
        classifyOutage(
          timeout,
          const NetworkDiagnosis(networkAdapters: 1, internetReachable: true),
        ),
        OutageCause.serverUnreachable,
      );
    });

    test('specific request errors win over the generic guess', () {
      const ok = NetworkDiagnosis(networkAdapters: 1, internetReachable: true);
      expect(
        classifyOutage(
          const ConnectionFailure(statusCode: 502, errorType: 'badResponse'),
          ok,
        ),
        OutageCause.httpError,
      );
      expect(
        classifyOutage(
          const ConnectionFailure(
            errorType: 'connectionError',
            errorMessage: 'SocketException: Connection refused · OS 10061: x',
          ),
          ok,
        ),
        OutageCause.refused,
      );
      expect(
        classifyOutage(
          const ConnectionFailure(
            errorType: 'connectionError',
            errorMessage: 'HandshakeException: bad certificate',
          ),
          ok,
        ),
        OutageCause.tls,
      );
    });

    test('nothing known = timeout or unknown', () {
      expect(
        classifyOutage(timeout, const NetworkDiagnosis()),
        OutageCause.timeout,
      );
      expect(
        classifyOutage(null, const NetworkDiagnosis()),
        OutageCause.unknown,
      );
    });
  });

  group('OutageTracker', () {
    late Box<dynamic> box;
    late StreamController<ConnectivityEvent> events;
    late StreamController<AppModeState> modes;
    late List<Map<String, dynamic>> posted;
    late bool serverUp;
    late bool session;
    late DateTime now;
    late int ids;
    late OutageTracker tracker;

    Dio fakeApi() => Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (!serverUp) {
              handler.reject(
                DioException(
                  requestOptions: options,
                  type: DioExceptionType.connectionError,
                ),
              );
              return;
            }
            posted.add(Map<String, dynamic>.from(options.data as Map));
            handler.resolve(
              Response(requestOptions: options, data: {'saved': 1}),
            );
          },
        ),
      );

    Future<void> settle() async {
      for (var i = 0; i < 10; i++) {
        await Future<void>.delayed(Duration.zero);
      }
    }

    setUp(() async {
      box = await Hive.openBox<dynamic>(
        'outage_test_${DateTime.now().microsecondsSinceEpoch}',
        bytes: Uint8List(0),
      );
      events = StreamController<ConnectivityEvent>.broadcast();
      modes = StreamController<AppModeState>.broadcast();
      posted = [];
      serverUp = false;
      session = true;
      now = DateTime.utc(2026, 12, 4, 9, 0, 0);
      ids = 0;
      tracker = OutageTracker(
        events: events.stream,
        modeStates: modes.stream,
        box: box,
        api: fakeApi(),
        hasSession: () => session,
        terminalId: () => 'terminal-1',
        appVersion: '1.0.47',
        hostname: () => 'KASSA-1',
        apiHost: () => 'api.example.uz',
        diagnose: (_) async => const NetworkDiagnosis(
          networkAdapters: 1,
          internetReachable: false,
        ),
        clock: () => now,
        newId: () => 'incident-${++ids}',
      )..start();
    });

    tearDown(() async {
      tracker.dispose();
      await events.close();
      await modes.close();
      await box.close();
    });

    test(
      'records an outage from first failure to recovery and sends it',
      () async {
        events.add(
          const ConnectivityEvent(
            reachable: false,
            fromUserRequest: true,
            failure: ConnectionFailure(
              source: 'POST /v1/pos/sales',
              errorType: 'connectionError',
              errorMessage: 'SocketException: Network is unreachable',
            ),
          ),
        );
        await settle();
        now = now.add(const Duration(seconds: 4));
        events.add(const ConnectivityEvent(reachable: false));
        await settle();
        expect(tracker.openIncident?.failedChecks, 2);

        now = now.add(const Duration(seconds: 3, milliseconds: 500));
        serverUp = true;
        events.add(const ConnectivityEvent(reachable: true));
        await settle();

        expect(posted, hasLength(1));
        final body = posted.single;
        expect(body['terminalId'], 'terminal-1');
        expect(body['appVersion'], '1.0.47');
        expect(body['hostname'], 'KASSA-1');
        final incident = (body['incidents'] as List).single as Map;
        expect(incident['id'], 'incident-1');
        expect(incident['startedAt'], '2026-12-04T09:00:00.000Z');
        expect(incident['endedAt'], '2026-12-04T09:00:07.500Z');
        expect(incident['trigger'], 'request');
        expect(incident['source'], 'POST /v1/pos/sales');
        expect(incident['cause'], OutageCause.noInternet);
        expect(incident['internetReachable'], isFalse);
        expect(incident['failedChecks'], 2);
        expect(incident['wentOffline'], isFalse);
        expect(tracker.queuedCount, 0);
      },
    );

    test('marks an outage during which the till went offline', () async {
      events.add(const ConnectivityEvent(reachable: false));
      await settle();
      modes.add(const AppModeState(mode: AppMode.offline));
      await settle();
      serverUp = true;
      events.add(const ConnectivityEvent(reachable: true));
      await settle();

      final incident = (posted.single['incidents'] as List).single as Map;
      expect(incident['trigger'], 'health');
      expect(incident['wentOffline'], isTrue);
    });

    test('keeps incidents until the server takes them', () async {
      // Back, but the report itself fails (e.g. the server is still waking).
      events.add(const ConnectivityEvent(reachable: false));
      await settle();
      events.add(const ConnectivityEvent(reachable: true));
      await settle();
      expect(posted, isEmpty);
      expect(tracker.queuedCount, 1);

      // A second outage queues behind the first.
      events.add(const ConnectivityEvent(reachable: false));
      await settle();
      serverUp = true;
      events.add(const ConnectivityEvent(reachable: true));
      await settle();

      expect(posted, hasLength(1));
      expect(
        (posted.single['incidents'] as List).map((i) => (i as Map)['id']),
        ['incident-1', 'incident-2'],
      );
      expect(tracker.queuedCount, 0);
    });

    test('sends nothing without a session, and later once signed in', () async {
      session = false;
      serverUp = true;
      events.add(const ConnectivityEvent(reachable: false));
      await settle();
      events.add(const ConnectivityEvent(reachable: true));
      await settle();
      expect(posted, isEmpty);
      expect(tracker.queuedCount, 1);

      session = true;
      events.add(const ConnectivityEvent(reachable: true));
      await settle();
      expect(posted, hasLength(1));
    });
  });
}
