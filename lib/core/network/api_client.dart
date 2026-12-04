import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio_retry_plus/dio_retry_plus.dart';
import 'package:flutter/foundation.dart';

import '../../constants/app_constants.dart';
import '../local_source/local_source.dart';
import 'auth_interceptor.dart';
import 'connectivity_interceptor.dart';
import 'token_refresher.dart';

/// Builds the shared [Dio] client: base URL (test/prod switch lives in
/// [LocalSource], defaulting to [AppConstants.defaultApiBaseUrl]), auth
/// header injection, and 401-triggered token refresh + retry. When
/// [onConnectionFailure] is given, it's called every time a request fails to
/// reach the server at all (see [ConnectivityInterceptor]).
Dio buildDio(
  LocalSource localSource,
  TokenRefresher tokenRefresher, {
  void Function(DioException error)? onConnectionFailure,
}) {
  final dio =
      Dio(
          BaseOptions(
            baseUrl:
                localSource.getApiBaseUrl() ?? AppConstants.defaultApiBaseUrl,
            contentType: 'application/json',
            sendTimeout: const Duration(seconds: 30),
            receiveTimeout: const Duration(seconds: 30),
            // 5 s per attempt: a healthy link to Cloudflare connects in well
            // under a second, and a hung attempt is retried (see
            // [ConnectionRetryInterceptor]) instead of waiting it out.
            connectTimeout: const Duration(seconds: 5),
          ),
        )
        ..interceptors.addAll([
          AuthInterceptor(localSource),
          LogInterceptor(
            request: kDebugMode,
            responseBody: kDebugMode,
            error: kDebugMode,
            requestBody: kDebugMode,
          ),
        ]);

  dio.interceptors.add(
    ConnectionRetryInterceptor(
      dio: dio,
      retries: ConnectionRetryInterceptor.connectionRetries,
      retryDelays: const [Duration(seconds: 1)],
      toNoInternetPageNavigator: () async {},
      refreshTokenFunction: () => tokenRefresher.refresh(),
      accessTokenGetter: () {
        final accessToken = localSource.getAccessToken();
        return accessToken == null ? '' : 'Bearer $accessToken';
      },
      forbiddenFunction: () async {},
      logPrint: (message) {
        if (kDebugMode &&
            message.contains(
              RegExp('retry|error|fail', caseSensitive: false),
            )) {
          debugPrint(message);
        }
      },
    ),
  );

  // Last, so it sees each attempt's final error after the retry logic.
  if (onConnectionFailure != null) {
    dio.interceptors.add(ConnectivityInterceptor(onConnectionFailure));
  }

  return dio;
}

/// [RetryInterceptor] that also rides out short connection blips.
///
/// Park networks drop single connection attempts: the outage reports showed
/// most "outages" were one request whose connection hung for the whole
/// connect timeout while the next health poll answered in under a second.
/// Such a request was never retried (`dio_retry_plus` only retries
/// `connectionError`, once), so the cashier saw an error.
///
/// Now a request that never reached the server is retried up to
/// [connectionRetries] times, whatever its method:
/// - `connectionTimeout`: the connection was never opened, nothing was sent;
/// - `connectionError` from a [SocketException]: same, it failed while
///   connecting.
///
/// A `connectionError` that is not a [SocketException] (e.g. "Connection
/// closed before full header was received") happens after the request was
/// sent, so the server may have acted on it: only GET/HEAD are retried then,
/// never a sale or a top-up. Everything else (401 refresh, 5xx) keeps the
/// library's behaviour of a single retry.
class ConnectionRetryInterceptor extends RetryInterceptor {
  ConnectionRetryInterceptor({
    required super.dio,
    required super.logPrint,
    required super.toNoInternetPageNavigator,
    super.retries,
    super.refreshTokenFunction,
    super.accessTokenGetter,
    super.forbiddenFunction,
    super.retryDelays,
  });

  /// Retries after a connection-level failure (3 attempts in total).
  static const int connectionRetries = 2;

  @override
  Future<bool> defaultRetryEvaluator(DioException error, int attempt) async {
    if (isUnsentConnectionFailure(error)) return true;
    if (error.type == DioExceptionType.connectionError &&
        !isIdempotent(error.requestOptions.method)) {
      return false;
    }
    if (attempt > 1) return false;
    return super.defaultRetryEvaluator(error, attempt);
  }

  /// The request failed before any of it reached the server.
  static bool isUnsentConnectionFailure(DioException error) =>
      error.type == DioExceptionType.connectionTimeout ||
      (error.type == DioExceptionType.connectionError &&
          error.error is SocketException);

  static bool isIdempotent(String method) {
    final m = method.toUpperCase();
    return m == 'GET' || m == 'HEAD';
  }
}
