import 'dart:async';

import 'package:dio/dio.dart';

import '../../config/api_endpoints.dart';
import '../../config/app_config.dart';
import '../../storage/jwt_decoder.dart';
import '../../storage/token_storage.dart';

/// Attaches JWT Bearer tokens, pre-emptively refreshes within 30s of expiry,
/// and coordinates single-flight token refresh + retry on 401 responses.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required TokenStorage tokenStorage,
    required Dio refreshDio,
    required void Function() onSessionExpired,
  })  : _tokenStorage = tokenStorage,
        _refreshDio = refreshDio,
        _onSessionExpired = onSessionExpired;

  final TokenStorage _tokenStorage;
  final Dio _refreshDio;
  final void Function() _onSessionExpired;

  Completer<bool>? _refreshCompleter;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (_isPublicRequest(options)) {
      handler.next(options);
      return;
    }

    var accessToken = await _tokenStorage.getAccessToken();
    if (accessToken == null || accessToken.isEmpty) {
      handler.next(options);
      return;
    }

    if (JwtDecoder.isExpiringSoon(
      accessToken,
      threshold: AppConfig.tokenRefreshThreshold,
    )) {
      final refreshed = await _refreshTokensSingleFlight();
      if (refreshed) {
        accessToken = await _tokenStorage.getAccessToken();
      }
    }

    if (accessToken != null && accessToken.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final options = err.requestOptions;
    final alreadyRetried = options.extra['_retried'] == true;

    if (statusCode == 401 && !alreadyRetried && !_isPublicRequest(options)) {
      final refreshed = await _refreshTokensSingleFlight();
      if (refreshed) {
        final newAccessToken = await _tokenStorage.getAccessToken();
        if (newAccessToken != null && newAccessToken.isNotEmpty) {
          options.extra['_retried'] = true;
          options.headers['Authorization'] = 'Bearer $newAccessToken';
          try {
            final response = await _refreshDio.fetch<dynamic>(options);
            handler.resolve(response);
            return;
          } on DioException catch (retryError) {
            handler.next(retryError);
            return;
          }
        }
      }

      await _tokenStorage.clear();
      _onSessionExpired();
    }

    handler.next(err);
  }

  bool _isPublicRequest(RequestOptions options) {
    if (options.extra['requiresAuth'] == true) return false;
    final path = options.path;
    return ApiEndpoints.publicPaths.any((p) => path == p || path.endsWith(p));
  }

  Future<bool> _refreshTokensSingleFlight() async {
    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }

    final completer = Completer<bool>();
    _refreshCompleter = completer;

    try {
      final refreshToken = await _tokenStorage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        completer.complete(false);
        return false;
      }

      final response = await _refreshDio.post<Map<String, dynamic>>(
        ApiEndpoints.authRefreshToken,
        data: {'refreshToken': refreshToken},
      );

      final data = response.data?['data'];
      if (data is Map<String, dynamic>) {
        final newAccess = data['accessToken'] as String?;
        final newRefresh = data['refreshToken'] as String?;
        if (newAccess != null &&
            newAccess.isNotEmpty &&
            newRefresh != null &&
            newRefresh.isNotEmpty) {
          await _tokenStorage.saveTokens(
            accessToken: newAccess,
            refreshToken: newRefresh,
          );
          completer.complete(true);
          return true;
        }
      }

      completer.complete(false);
      return false;
    } catch (_) {
      completer.complete(false);
      return false;
    } finally {
      _refreshCompleter = null;
    }
  }
}
