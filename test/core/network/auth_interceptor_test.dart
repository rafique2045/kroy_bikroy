import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kroy_bikroy/core/config/api_endpoints.dart';
import 'package:kroy_bikroy/core/config/app_config.dart';
import 'package:kroy_bikroy/core/network/dio_client.dart';

import '../../features/auth/auth_test_helpers.dart';

typedef _AdapterHandler = Future<ResponseBody> Function(RequestOptions options);

class _StubHttpClientAdapter implements HttpClientAdapter {
  _StubHttpClientAdapter(this._handler);

  final _AdapterHandler _handler;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return _handler(options);
  }
}

ResponseBody _jsonBody(Map<String, dynamic> body, {int statusCode = 200}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: const {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

String _jwtWithExpiryOffset(Duration offset) {
  final exp = (DateTime.now().add(offset).millisecondsSinceEpoch ~/ 1000);
  final header = base64Url.encode(utf8.encode('{"alg":"HS256"}'));
  final payload = base64Url.encode(utf8.encode('{"exp":$exp}'));
  return '$header.$payload.sig';
}

void main() {
  group('AuthInterceptor & DioClient token handling QA', () {
    test('does not attach Authorization header on public endpoints', () async {
      final storage = TestInMemoryTokenStorage(
        accessToken: _jwtWithExpiryOffset(const Duration(minutes: 10)),
        refreshToken: 'refresh-1',
      );
      String? capturedAuthHeader;

      final baseOptions = BaseOptions(baseUrl: AppConfig.baseUrl);
      final dio = Dio(baseOptions)
        ..httpClientAdapter = _StubHttpClientAdapter((options) async {
          capturedAuthHeader = options.headers['Authorization'] as String?;
          return _jsonBody({'success': true, 'data': const []});
        });

      final client = DioClient(
        tokenStorage: storage,
        onSessionExpired: () {},
        dio: dio,
        refreshDio: Dio(baseOptions),
      );

      await client.get(ApiEndpoints.productsShop);
      expect(capturedAuthHeader, isNull);
    });

    test('performs single-flight pre-emptive refresh for concurrent protected requests', () async {
      final expiringToken = _jwtWithExpiryOffset(const Duration(seconds: 10));
      final freshToken = _jwtWithExpiryOffset(const Duration(minutes: 15));
      final storage = TestInMemoryTokenStorage(
        accessToken: expiringToken,
        refreshToken: 'refresh-1',
        userRole: 'user',
      );

      var refreshCallCount = 0;
      final meAuthHeaders = <String?>[];
      final baseOptions = BaseOptions(baseUrl: AppConfig.baseUrl);

      final refreshDio = Dio(baseOptions)
        ..httpClientAdapter = _StubHttpClientAdapter((options) async {
          if (options.path == ApiEndpoints.authRefreshToken) {
            refreshCallCount++;
            await Future<void>.delayed(const Duration(milliseconds: 20));
            return _jsonBody({
              'success': true,
              'data': {'accessToken': freshToken, 'refreshToken': 'refresh-2'},
            });
          }
          return _jsonBody({'success': true});
        });

      final dio = Dio(baseOptions)
        ..httpClientAdapter = _StubHttpClientAdapter((options) async {
          meAuthHeaders.add(options.headers['Authorization'] as String?);
          return _jsonBody({
            'success': true,
            'statusCode': 200,
            'message': 'Current user',
            'data': sampleUserJson(),
          });
        });

      final client = DioClient(
        tokenStorage: storage,
        onSessionExpired: () {},
        dio: dio,
        refreshDio: refreshDio,
      );

      await Future.wait([
        client.get(ApiEndpoints.authMe),
        client.get(ApiEndpoints.authMe),
      ]);

      expect(refreshCallCount, 1);
      expect(meAuthHeaders, ['Bearer $freshToken', 'Bearer $freshToken']);
      expect(storage.cachedAccessToken, freshToken);
      expect(storage.cachedRefreshToken, 'refresh-2');
    });

    test('retries once on 401 after refreshing token', () async {
      final validJwt = _jwtWithExpiryOffset(const Duration(minutes: 10));
      final rotatedJwt = _jwtWithExpiryOffset(const Duration(minutes: 15));
      final storage = TestInMemoryTokenStorage(
        accessToken: validJwt,
        refreshToken: 'refresh-1',
        userRole: 'user',
      );

      final baseOptions = BaseOptions(baseUrl: AppConfig.baseUrl);
      var meAttempts = 0;
      Future<ResponseBody> handler(RequestOptions options) async {
        if (options.path == ApiEndpoints.authRefreshToken) {
          return _jsonBody({
            'success': true,
            'data': {'accessToken': rotatedJwt, 'refreshToken': 'refresh-2'},
          });
        }
        if (options.path == ApiEndpoints.authMe) {
          meAttempts++;
          if (options.headers['Authorization'] == 'Bearer $validJwt') {
            return _jsonBody({
              'success': false,
              'message': 'Invalid or expired token',
            }, statusCode: 401);
          }
          return _jsonBody({
            'success': true,
            'statusCode': 200,
            'message': 'Current user',
            'data': sampleUserJson(),
          });
        }
        return _jsonBody({'success': false}, statusCode: 404);
      }

      final client = DioClient(
        tokenStorage: storage,
        onSessionExpired: () {},
        dio: Dio(baseOptions)
          ..httpClientAdapter = _StubHttpClientAdapter(handler),
        refreshDio: Dio(baseOptions)
          ..httpClientAdapter = _StubHttpClientAdapter(handler),
      );

      final response = await client.get(ApiEndpoints.authMe);
      expect(response.statusCode, 200);
      expect(meAttempts, 2);
      expect(storage.cachedAccessToken, rotatedJwt);
    });

    test(
      'clears storage and invokes onSessionExpired when refresh fails on 401',
      () async {
        final validJwt = _jwtWithExpiryOffset(const Duration(minutes: 10));
        final storage = TestInMemoryTokenStorage(
          accessToken: validJwt,
          refreshToken: 'expired-refresh',
          userRole: 'user',
        );

        var expiredCalled = false;
        final baseOptions = BaseOptions(baseUrl: AppConfig.baseUrl);
        Future<ResponseBody> handler(RequestOptions options) async {
          return _jsonBody({
            'success': false,
            'message': 'Unauthorized',
          }, statusCode: 401);
        }

        final client = DioClient(
          tokenStorage: storage,
          onSessionExpired: () => expiredCalled = true,
          dio: Dio(baseOptions)
            ..httpClientAdapter = _StubHttpClientAdapter(handler),
          refreshDio: Dio(baseOptions)
            ..httpClientAdapter = _StubHttpClientAdapter(handler),
        );

        await expectLater(
          () => client.get(ApiEndpoints.authMe),
          throwsA(isA<DioException>()),
        );

        expect(expiredCalled, isTrue);
        expect(storage.cachedAccessToken, isNull);
        expect(storage.cachedRefreshToken, isNull);
        expect(storage.clearCalls, 1);
      },
    );
  });
}
