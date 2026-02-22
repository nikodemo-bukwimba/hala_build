// lib/core/network/dio_client.dart

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../features/auth/data/datasources/auth_local_datasource.dart';

/// Builds and returns the single shared Dio instance.
/// ALL remote datasources must use this — never create a new Dio elsewhere.
///
/// Wired in injection_container.dart as a lazy singleton.
Dio buildDioClient(AuthLocalDataSource localDataSource) {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://dev.halasoftware.com/api',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      followRedirects: false,
      validateStatus: (status) => status != null && status < 500,
    ),
  );

  dio.interceptors.addAll([
    _AuthInterceptor(localDataSource),
    if (kDebugMode) _DebugLoggingInterceptor(),
  ]);

  return dio;
}

// ─── Auth Interceptor ─────────────────────────────────────────────────────────

/// Attaches the Bearer token to every request automatically.
/// Does not handle refresh — that is a future step (R4).
class _AuthInterceptor extends Interceptor {
  final AuthLocalDataSource _localDataSource;

  _AuthInterceptor(this._localDataSource);

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Skip auth header for login/register endpoints
    final isAuthEndpoint =
        options.path.contains('/login') || options.path.contains('/register');

    if (!isAuthEndpoint) {
      final token = await _localDataSource.readToken();
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }

    handler.next(options);
  }
}

// ─── Debug Logging (debug builds only) ───────────────────────────────────────

/// Logs request method + URL and response status only.
/// Never logs response body or headers (may contain PII).
class _DebugLoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    debugPrint('[HTTP] ${options.method} ${options.uri}');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    debugPrint('[HTTP] ${response.statusCode} ${response.realUri}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    debugPrint('[HTTP] ERROR ${err.type} ${err.requestOptions.uri}');
    handler.next(err);
  }
}