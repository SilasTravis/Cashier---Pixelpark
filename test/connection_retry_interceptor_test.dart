import 'dart:io';

import 'package:cashier_app/core/local_source/local_source.dart';
import 'package:cashier_app/core/network/api_client.dart';
import 'package:cashier_app/core/network/token_refresher.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

/// Replays one scripted outcome per call: a [DioException] factory to throw,
/// or an int status code to answer with.
class _ScriptedAdapter implements HttpClientAdapter {
  _ScriptedAdapter(this.script);

  final List<Object> script;
  int calls = 0;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final step = script[calls < script.length ? calls : script.length - 1];
    calls++;
    if (step is DioException Function(RequestOptions)) throw step(options);
    return ResponseBody.fromString(
      '{"ok":true}',
      step as int,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}

DioException timeout(RequestOptions o) => DioException.connectionTimeout(
  requestOptions: o,
  timeout: const Duration(seconds: 5),
);

DioException socketError(RequestOptions o) => DioException.connectionError(
  requestOptions: o,
  reason: 'Failed host lookup',
  error: const SocketException('Failed host lookup: api.pixelpark.uz'),
);

DioException closedAfterSend(RequestOptions o) => DioException.connectionError(
  requestOptions: o,
  reason: 'Connection closed before full header was received',
  error: const HttpException(
    'Connection closed before full header was received',
  ),
);

void main() {
  late Directory temp;
  late LocalSource local;
  late List<DioException> reported;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('cashier_retry');
    Hive.init(temp.path);
    local = LocalSource(await Hive.openBox<dynamic>('app_retry_test'));
    reported = [];
  });

  tearDown(() async {
    await Hive.close();
    await temp.delete(recursive: true);
  });

  Future<(Dio, _ScriptedAdapter)> client(List<Object> script) async {
    final dio = buildDio(
      local,
      TokenRefresher(local),
      onConnectionFailure: reported.add,
    );
    final adapter = _ScriptedAdapter(script);
    dio.httpClientAdapter = adapter;
    return (dio, adapter);
  }

  test('uses a 5 s connect timeout', () async {
    final (dio, _) = await client([200]);
    expect(dio.options.connectTimeout, const Duration(seconds: 5));
  });

  test(
    'a GET whose connection hung once succeeds on retry, unreported',
    () async {
      final (dio, adapter) = await client([timeout, 200]);
      final response = await dio.get<dynamic>('/v1/pos/customers');
      expect(response.statusCode, 200);
      expect(adapter.calls, 2);
      expect(reported, isEmpty);
    },
  );

  test('a POST that never connected is retried (nothing was sent)', () async {
    final (dio, adapter) = await client([timeout, socketError, 200]);
    final response = await dio.post<dynamic>('/v1/pos/sales', data: {});
    expect(response.statusCode, 200);
    expect(adapter.calls, 3);
    expect(reported, isEmpty);
  });

  test('gives up after 3 attempts and reports the failure once', () async {
    final (dio, adapter) = await client([timeout]);
    await expectLater(
      dio.get<dynamic>('/v1/pos/shifts/current'),
      throwsA(
        isA<DioException>().having(
          (e) => e.type,
          'type',
          DioExceptionType.connectionTimeout,
        ),
      ),
    );
    expect(adapter.calls, 3);
    expect(reported, isNotEmpty);
    expect(
      reported.every((e) => e.type == DioExceptionType.connectionTimeout),
      isTrue,
    );
  });

  test('a POST cut off after it was sent is NOT retried', () async {
    final (dio, adapter) = await client([closedAfterSend, 200]);
    await expectLater(
      dio.post<dynamic>('/v1/pos/sales', data: {}),
      throwsA(isA<DioException>()),
    );
    expect(adapter.calls, 1);
  });

  test('a GET cut off after it was sent is retried once', () async {
    final (dio, adapter) = await client([
      closedAfterSend,
      closedAfterSend,
      200,
    ]);
    await expectLater(
      dio.get<dynamic>('/v1/pos/inside'),
      throwsA(isA<DioException>()),
    );
    expect(adapter.calls, 2);
  });

  test('a 5xx is still retried only once', () async {
    final (dio, adapter) = await client([502, 502, 200]);
    await expectLater(
      dio.post<dynamic>('/v1/pos/sales', data: {}),
      throwsA(isA<DioException>()),
    );
    expect(adapter.calls, 2);
  });

  test('a 400 is not retried', () async {
    final (dio, adapter) = await client([400, 200]);
    await expectLater(
      dio.post<dynamic>('/v1/pos/sales', data: {}),
      throwsA(isA<DioException>()),
    );
    expect(adapter.calls, 1);
  });
}
