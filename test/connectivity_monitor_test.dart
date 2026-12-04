import 'dart:async';
import 'dart:io';

import 'package:cashier_app/core/connectivity/connectivity_monitor.dart';
import 'package:cashier_app/core/network/connectivity_interceptor.dart';
import 'package:cashier_app/features/inside/data/inside_repository.dart';
import 'package:dio/dio.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ConnectivityMonitor', () {
    test('needs two failed polls in a row before reporting an outage', () {
      fakeAsync((async) {
        final monitor = ConnectivityMonitor(probe: () async => false);
        final events = <ConnectivityEvent>[];
        monitor.events.listen(events.add);
        monitor.start();

        async.elapse(const Duration(seconds: 15));
        expect(events, isEmpty);

        async.elapse(const Duration(seconds: 15));
        expect(events, [const ConnectivityEvent(reachable: false)]);
        monitor.stop();
      });
    });

    test(
      'a successful poll resets the failure count and reports reachable',
      () {
        fakeAsync((async) {
          final answers = [false, true, false];
          final monitor = ConnectivityMonitor(
            probe: () async => answers.removeAt(0),
          );
          final events = <ConnectivityEvent>[];
          monitor.events.listen(events.add);
          monitor.start();

          async.elapse(const Duration(seconds: 45));
          expect(events, [const ConnectivityEvent(reachable: true)]);
          monitor.stop();
        });
      },
    );

    test('a throwing probe counts as a failure', () {
      fakeAsync((async) {
        final monitor = ConnectivityMonitor(
          probe: () async => throw const SocketException('down'),
          failuresBeforeUnreachable: 1,
        );
        final events = <ConnectivityEvent>[];
        monitor.events.listen(events.add);
        monitor.start();

        async.elapse(const Duration(seconds: 15));
        expect(events.single.reachable, isFalse);
        monitor.stop();
      });
    });

    test(
      'a failed real request is reported at once, flagged as user-initiated',
      () async {
        final monitor = ConnectivityMonitor(probe: () async => true);
        final next = monitor.events.first;
        monitor.reportRequestFailure();
        expect(
          await next,
          const ConnectivityEvent(reachable: false, fromUserRequest: true),
        );
      },
    );

    test('fast polling notices the return within the fast interval', () {
      fakeAsync((async) {
        var up = false;
        final monitor = ConnectivityMonitor(probe: () async => up);
        final events = <ConnectivityEvent>[];
        monitor.events.listen(events.add);
        monitor.start();

        monitor.setFastPolling(true);
        async.flushMicrotasks();
        up = true;
        async.elapse(const Duration(seconds: 2));
        expect(events.last, const ConnectivityEvent(reachable: true));

        // Back to the slow interval: nothing more for 14 s.
        monitor.setFastPolling(false);
        final count = events.length;
        async.elapse(const Duration(seconds: 14));
        expect(events.length, count);
        async.elapse(const Duration(seconds: 1));
        expect(events.length, count + 1);
        monitor.stop();
      });
    });

    test('an outage event names the failing call and its error', () async {
      final monitor = ConnectivityMonitor(probe: () async => true);
      final next = monitor.events.first;
      monitor.reportRequestFailure(
        DioException(
          requestOptions: RequestOptions(
            path: '/v1/pos/sales',
            method: 'POST',
            baseUrl: 'https://api.example.uz',
          ),
          type: DioExceptionType.connectionError,
          error: const SocketException(
            'Connection failed',
            osError: OSError('Network is unreachable', 101),
          ),
        ),
      );
      final failure = (await next).failure!;
      expect(failure.source, 'POST /v1/pos/sales');
      expect(failure.errorType, 'connectionError');
      expect(failure.errorMessage, contains('OS 101: Network is unreachable'));
    });

    test('a failed health poll carries its error', () {
      fakeAsync((async) {
        final monitor = ConnectivityMonitor(
          probe: () async => throw const HealthCheckException(502),
          failuresBeforeUnreachable: 1,
        );
        final events = <ConnectivityEvent>[];
        monitor.events.listen(events.add);
        monitor.start();
        async.elapse(const Duration(seconds: 15));
        final failure = events.single.failure!;
        expect(failure.source, 'GET /health');
        expect(failure.statusCode, 502);
        monitor.stop();
      });
    });

    test('checkNow returns the probe answer without emitting', () async {
      final monitor = ConnectivityMonitor(probe: () async => true);
      final events = <ConnectivityEvent>[];
      monitor.events.listen(events.add);

      expect(await monitor.checkNow(), isTrue);
      await Future<void>.delayed(Duration.zero);
      expect(events, isEmpty);
    });

    test(
      'disposing while a probe is in flight does not throw (probe resolves reachable)',
      () {
        fakeAsync((async) {
          final completer = Completer<bool>();
          final monitor = ConnectivityMonitor(probe: () => completer.future);
          Object? uncaughtError;

          runZonedGuarded(() {
            monitor.start();
            async.elapse(const Duration(seconds: 15));
          }, (error, stack) => uncaughtError = error);

          monitor.dispose();
          completer.complete(true);
          async.flushMicrotasks();

          expect(uncaughtError, isNull);
        });
      },
    );

    test(
      'disposing while a probe is in flight does not throw (probe resolves unreachable)',
      () {
        fakeAsync((async) {
          final completer = Completer<bool>();
          final monitor = ConnectivityMonitor(
            probe: () => completer.future,
            failuresBeforeUnreachable: 1,
          );
          Object? uncaughtError;

          runZonedGuarded(() {
            monitor.start();
            async.elapse(const Duration(seconds: 15));
          }, (error, stack) => uncaughtError = error);

          monitor.dispose();
          completer.complete(false);
          async.flushMicrotasks();

          expect(uncaughtError, isNull);
        });
      },
    );
  });

  group('ConnectivityInterceptor', () {
    DioException error(DioExceptionType type, {Object? cause}) => DioException(
      requestOptions: RequestOptions(path: '/v1/pos/sales'),
      type: type,
      error: cause,
    );

    test('classifies only network failures as connection errors', () {
      expect(
        ConnectivityInterceptor.isConnectionError(
          error(DioExceptionType.connectionError),
        ),
        isTrue,
      );
      expect(
        ConnectivityInterceptor.isConnectionError(
          error(DioExceptionType.connectionTimeout),
        ),
        isTrue,
      );
      expect(
        ConnectivityInterceptor.isConnectionError(
          error(DioExceptionType.receiveTimeout),
        ),
        isTrue,
      );
      expect(
        ConnectivityInterceptor.isConnectionError(
          error(DioExceptionType.unknown, cause: const SocketException('x')),
        ),
        isTrue,
      );
      expect(
        ConnectivityInterceptor.isConnectionError(
          error(DioExceptionType.badResponse),
        ),
        isFalse,
      );
      expect(
        ConnectivityInterceptor.isConnectionError(
          error(DioExceptionType.cancel),
        ),
        isFalse,
      );
    });

    test('reports a connection error and passes every error on', () {
      var reports = 0;
      var passedOn = 0;
      final interceptor = ConnectivityInterceptor((_) => reports++);
      final handler = _Handler(() => passedOn++);

      interceptor.onError(error(DioExceptionType.connectionError), handler);
      interceptor.onError(error(DioExceptionType.badResponse), handler);

      expect(reports, 1);
      expect(passedOn, 2);
    });

    test('a background-tagged connection error does not report', () {
      var reports = 0;
      var passedOn = 0;
      final interceptor = ConnectivityInterceptor((_) => reports++);
      final handler = _Handler(() => passedOn++);

      interceptor.onError(
        DioException(
          requestOptions: RequestOptions(
            path: '/v1/pos/inside',
            extra: {'background': true},
          ),
          type: DioExceptionType.connectionError,
        ),
        handler,
      );

      expect(reports, 0);
      expect(passedOn, 1);
    });

    test(
      "the Inside tab's periodic refresh tags its request as background",
      () async {
        final seen = <Map<String, dynamic>>[];
        final dio = Dio()
          ..interceptors.add(
            InterceptorsWrapper(
              onRequest: (options, handler) {
                seen.add(Map.of(options.extra));
                handler.resolve(
                  Response(requestOptions: options, data: const []),
                );
              },
            ),
          );
        final repository = InsideRepository(dio);

        await repository.list(background: true);
        await repository.list();

        expect(seen[0]['background'], isTrue);
        expect(seen[1]['background'], isNot(true));
      },
    );
  });
}

/// A real handler completes a completer nobody listens to, which the test
/// runner reports as an unhandled error — so only count the hand-offs.
class _Handler extends ErrorInterceptorHandler {
  _Handler(this._onNext);

  final void Function() _onNext;

  @override
  void next(DioException err) => _onNext();
}
