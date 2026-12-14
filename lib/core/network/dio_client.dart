import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../storage/token_storage.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/logging_interceptor.dart';

/// Centralized Dio HTTP client configured with base options and interceptors.
class DioClient {
  DioClient({
    required TokenStorage tokenStorage,
    required void Function() onSessionExpired,
    Dio? dio,
    Dio? refreshDio,
  }) {
    final baseOptions = BaseOptions(
      baseUrl: AppConfig.baseUrl,
      connectTimeout: AppConfig.connectTimeout,
      receiveTimeout: AppConfig.receiveTimeout,
      sendTimeout: AppConfig.sendTimeout,
      headers: const {
        'Accept': 'application/json',
      },
    );

    _refreshDio = refreshDio ?? Dio(baseOptions);
    _dio = dio ?? Dio(baseOptions);

    _dio.interceptors.addAll([
      AuthInterceptor(
        tokenStorage: tokenStorage,
        refreshDio: _refreshDio,
        onSessionExpired: onSessionExpired,
      ),
      LoggingInterceptor(),
    ]);
  }

  late final Dio _dio;
  late final Dio _refreshDio;

  Dio get raw => _dio;

  Future<Response<Map<String, dynamic>>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _dio.get<Map<String, dynamic>>(
      path,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  Future<Response<Map<String, dynamic>>> post(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _dio.post<Map<String, dynamic>>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  Future<Response<Map<String, dynamic>>> patch(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _dio.patch<Map<String, dynamic>>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  Future<Response<Map<String, dynamic>>> delete(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _dio.delete<Map<String, dynamic>>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  Future<Response<Map<String, dynamic>>> postMultipart(
    String path, {
    required FormData formData,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _dio.post<Map<String, dynamic>>(
      path,
      data: formData,
      options: options,
      cancelToken: cancelToken,
    );
  }

  Future<Response<Map<String, dynamic>>> patchMultipart(
    String path, {
    required FormData formData,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _dio.patch<Map<String, dynamic>>(
      path,
      data: formData,
      options: options,
      cancelToken: cancelToken,
    );
  }
}
