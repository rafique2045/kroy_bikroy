import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:multivendor_ecom/core/config/api_endpoints.dart';
import 'package:multivendor_ecom/core/config/app_config.dart';
import 'package:multivendor_ecom/core/network/dio_client.dart';
import 'package:multivendor_ecom/core/storage/token_storage.dart';
import 'package:multivendor_ecom/core/widgets/app_buttons.dart';
import 'package:multivendor_ecom/main.dart';
import 'package:multivendor_ecom/routes/app_routes.dart';

import 'auth_test_helpers.dart';

class _JourneyHttpAdapter implements HttpClientAdapter {
  _JourneyHttpAdapter(this._onRequest);

  final Future<ResponseBody> Function(RequestOptions options) _onRequest;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return _onRequest(options);
  }
}

ResponseBody _json(Map<String, dynamic> data, {int statusCode = 200}) {
  return ResponseBody.fromString(
    jsonEncode(data),
    statusCode,
    headers: const {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

String _validJwt() {
  final exp =
      (DateTime.now().add(const Duration(minutes: 10)).millisecondsSinceEpoch ~/
          1000);
  final h = base64Url.encode(utf8.encode('{"alg":"HS256"}'));
  final p = base64Url.encode(utf8.encode('{"exp":$exp}'));
  return '$h.$p.sig';
}

void _registerTestCoreDependencies({
  required TestInMemoryTokenStorage storage,
  required Future<ResponseBody> Function(RequestOptions options) onHttp,
}) {
  final baseOptions = BaseOptions(baseUrl: AppConfig.baseUrl);
  final dio = Dio(baseOptions)..httpClientAdapter = _JourneyHttpAdapter(onHttp);
  final refreshDio = Dio(baseOptions)
    ..httpClientAdapter = _JourneyHttpAdapter(onHttp);

  Get.put<TokenStorage>(storage, permanent: true);
  Get.put<DioClient>(
    DioClient(
      tokenStorage: storage,
      onSessionExpired: () => Get.offAllNamed<void>(AppRoutes.login),
      dio: dio,
      refreshDio: refreshDio,
    ),
    permanent: true,
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  tearDown(() {
    Get.reset();
  });

  group('End-to-End Authentication User Journeys', () {
    testWidgets(
      'Journey 1: Splash -> Login (401 error -> 200 user) -> UserShell + middleware guard',
      (WidgetTester tester) async {
        final storage = TestInMemoryTokenStorage();
        var loginCalls = 0;

        _registerTestCoreDependencies(
          storage: storage,
          onHttp: (options) async {
            if (options.path == ApiEndpoints.authLogin) {
              loginCalls++;
              final body = options.data as Map<String, dynamic>;
              if (body['password'] == 'wrongpass') {
                return _json(
                  {
                    'success': false,
                    'message': 'Invalid email or password',
                    'errorCode': 'UNAUTHORIZED',
                  },
                  statusCode: 401,
                );
              }
              return _json(
                sampleLoginEnvelope(
                  role: 'user',
                  accessToken: _validJwt(),
                  refreshToken: 'refresh-user',
                ),
              );
            }
            if (options.path == ApiEndpoints.productsShop) {
              return _json({
                'success': true,
                'statusCode': 200,
                'message': 'Shop products retrieved successfully',
                'meta': {'page': 1, 'limit': 10, 'total': 0, 'totalPage': 1},
                'data': const [],
              });
            }
            return _json({'success': false}, statusCode: 404);
          },
        );

        await tester.pumpWidget(BazaarlyApp(tokenStorage: storage));
        await tester.pumpAndSettle();
        expect(Get.currentRoute, AppRoutes.login);

        // Attempt invalid credentials
        await tester.enterText(
          find.byType(TextFormField).at(0),
          'carol@marketplace.demo',
        );
        await tester.enterText(find.byType(TextFormField).at(1), 'wrongpass');
        await tester.tap(find.widgetWithText(AppPrimaryButton, 'Log in'));
        await tester.pumpAndSettle();

        expect(find.text('Invalid email or password'), findsOneWidget);
        expect(storage.cachedAccessToken, isNull);

        // Correct password -> enters UserShell
        await tester.enterText(find.byType(TextFormField).at(1), 'Demo@12345');
        await tester.tap(find.widgetWithText(AppPrimaryButton, 'Log in'));
        await tester.pumpAndSettle();

        expect(loginCalls, 2);
        expect(Get.currentRoute, AppRoutes.buyerHome);
        expect(storage.cachedUserRole, 'user');
        expect(storage.cachedRefreshToken, 'refresh-user');

        // RoleMiddleware blocks Buyer from entering Seller routes
        Get.toNamed<void>(AppRoutes.sellerDashboard);
        await tester.pumpAndSettle();
        expect(Get.currentRoute, AppRoutes.buyerHome);
      },
    );

    testWidgets(
      'Journey 2: Login -> Register -> Back -> Register 201 -> UserShell',
      (WidgetTester tester) async {
        final storage = TestInMemoryTokenStorage();
        Map<String, dynamic>? registerPayload;

        _registerTestCoreDependencies(
          storage: storage,
          onHttp: (options) async {
            if (options.path == ApiEndpoints.authRegister) {
              registerPayload = options.data as Map<String, dynamic>;
              return _json(
                sampleLoginEnvelope(
                  role: 'user',
                  accessToken: _validJwt(),
                  refreshToken: 'refresh-new-user',
                ),
                statusCode: 201,
              );
            }
            if (options.path == ApiEndpoints.productsShop) {
              return _json({
                'success': true,
                'statusCode': 200,
                'message': 'Shop products retrieved successfully',
                'meta': {'page': 1, 'limit': 10, 'total': 0, 'totalPage': 1},
                'data': const [],
              });
            }
            return _json({'success': false}, statusCode: 404);
          },
        );

        await tester.pumpWidget(BazaarlyApp(tokenStorage: storage));
        await tester.pumpAndSettle();

        await tester.tap(find.text('New to Bazaarly? Create an account'));
        await tester.pumpAndSettle();
        expect(Get.currentRoute, AppRoutes.register);

        await tester.ensureVisible(
          find.text('Already have an account? Log in'),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Already have an account? Log in'));
        await tester.pumpAndSettle();
        expect(Get.currentRoute, AppRoutes.login);

        await tester.tap(find.text('New to Bazaarly? Create an account'));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextFormField).at(0), 'Student One');
        await tester.enterText(
          find.byType(TextFormField).at(1),
          'student@example.com',
        );
        await tester.enterText(find.byType(TextFormField).at(2), 'Example123');
        await tester.ensureVisible(
          find.widgetWithText(AppPrimaryButton, 'Create account'),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.widgetWithText(AppPrimaryButton, 'Create account'),
        );
        await tester.pumpAndSettle();

        expect(registerPayload, {
          'name': 'Student One',
          'email': 'student@example.com',
          'password': 'Example123',
          'role': 'user',
        });
        expect(Get.currentRoute, AppRoutes.buyerHome);
        expect(storage.cachedRefreshToken, 'refresh-new-user');
      },
    );

    testWidgets(
      'Journey 3: Stored admin session bootstraps GET /auth/me -> AdminShell',
      (WidgetTester tester) async {
        final storage = TestInMemoryTokenStorage(
          accessToken: _validJwt(),
          refreshToken: 'refresh-admin',
          userRole: 'user',
        );

        _registerTestCoreDependencies(
          storage: storage,
          onHttp: (options) async {
            if (options.path == ApiEndpoints.authMe) {
              return _json({
                'success': true,
                'statusCode': 200,
                'message': 'Current user',
                'data': sampleUserJson(role: 'admin'),
              });
            }
            if (options.path == ApiEndpoints.authMe) {
              return _json({
                'success': true,
                'statusCode': 200,
                'message': 'Current user',
                'data': sampleUserJson(role: 'admin'),
              });
            }
            if (options.path == ApiEndpoints.users) {
              return _json({
                'success': true,
                'statusCode': 200,
                'message': 'Users retrieved successfully',
                'meta': {'page': 1, 'limit': 10, 'total': 128, 'totalPage': 13},
                'data': [sampleUserJson(role: 'admin')],
              });
            }
            return _json({'success': false}, statusCode: 404);
          },
        );

        await tester.pumpWidget(BazaarlyApp(tokenStorage: storage));
        await tester.pumpAndSettle();

        expect(Get.currentRoute, AppRoutes.sellerDashboard);
        expect(storage.cachedUserRole, 'admin');

        // RoleMiddleware blocks Seller from entering Buyer routes
        Get.toNamed<void>(AppRoutes.buyerHome);
        await tester.pumpAndSettle();
        expect(Get.currentRoute, AppRoutes.sellerDashboard);
      },
    );

    testWidgets(
      'Journey 4: Network error on Splash shows retry and recovers cleanly',
      (WidgetTester tester) async {
        final storage = TestInMemoryTokenStorage(
          accessToken: _validJwt(),
          refreshToken: 'refresh-user',
        );
        var attempt = 0;

        _registerTestCoreDependencies(
          storage: storage,
          onHttp: (options) async {
            attempt++;
            if (attempt == 1) {
              throw DioException(
                requestOptions: options,
                type: DioExceptionType.connectionError,
              );
            }
            if (options.path == ApiEndpoints.productsShop) {
              return _json({
                'success': true,
                'statusCode': 200,
                'message': 'Shop products retrieved successfully',
                'meta': {'page': 1, 'limit': 10, 'total': 0, 'totalPage': 1},
                'data': const [],
              });
            }
            return _json({
              'success': true,
              'statusCode': 200,
              'message': 'Current user',
              'data': sampleUserJson(role: 'user'),
            });
          },
        );

        await tester.pumpWidget(BazaarlyApp(tokenStorage: storage));
        await tester.pumpAndSettle();

        expect(Get.currentRoute, AppRoutes.splash);
        expect(find.text('Something went wrong'), findsOneWidget);
        expect(find.text('Log in with another account'), findsOneWidget);

        await tester.tap(find.widgetWithText(AppPrimaryButton, 'Try again'));
        await tester.pumpAndSettle();
        expect(Get.currentRoute, AppRoutes.buyerHome);
      },
    );

    testWidgets(
      'Journey 5: Compact 375x667 viewport renders all 4 Auth screens without overflow',
      (WidgetTester tester) async {
        await tester.binding.setSurfaceSize(const Size(375, 667));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final storage = TestInMemoryTokenStorage();
        _registerTestCoreDependencies(
          storage: storage,
          onHttp: (options) async {
            if (options.path == ApiEndpoints.authForgotPassword) {
              return _json({
                'success': true,
                'statusCode': 200,
                'message': 'Email sent',
              });
            }
            return _json({'success': false}, statusCode: 404);
          },
        );

        await tester.pumpWidget(BazaarlyApp(tokenStorage: storage));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('New to Bazaarly? Create an account'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Already have an account? Log in'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Forgot password?'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.enterText(
          find.byType(TextFormField).at(0),
          'carol@marketplace.demo',
        );
        await tester.tap(
          find.widgetWithText(AppPrimaryButton, 'Send reset link'),
        );
        await tester.pumpAndSettle();
        expect(Get.currentRoute, AppRoutes.checkInbox);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Journey 6: Authenticated Shop Home loads, refreshes, and Log out returns to Login',
      (WidgetTester tester) async {
        final storage = TestInMemoryTokenStorage(
          accessToken: _validJwt(),
          refreshToken: 'refresh-user',
          userRole: 'user',
        );
        var shopFetches = 0;

        _registerTestCoreDependencies(
          storage: storage,
          onHttp: (options) async {
            if (options.path == ApiEndpoints.authMe) {
              return _json({
                'success': true,
                'statusCode': 200,
                'message': 'Current user',
                'data': sampleUserJson(role: 'user'),
              });
            }
            if (options.path == ApiEndpoints.productsShop) {
              shopFetches++;
              return _json({
                'success': true,
                'statusCode': 200,
                'message': 'Shop products retrieved successfully',
                'meta': {'page': 1, 'limit': 10, 'total': 1, 'totalPage': 1},
                'data': [
                  {
                    '_id': 'p-1',
                    'name': shopFetches == 1 ? 'Coffee mug' : 'Ceramic bowl',
                    'price': 18.5,
                    'stock': 12,
                    'image': '',
                    'user': 'seller-1',
                    'createdAt': '2026-12-03T03:18:48.499Z',
                    'updatedAt': '2026-12-03T03:18:48.499Z',
                  }
                ],
              });
            }
            if (options.path == ApiEndpoints.authLogout) {
              return _json({
                'success': true,
                'statusCode': 200,
                'message': 'Logged out',
              });
            }
            return _json({'success': false}, statusCode: 404);
          },
        );

        await tester.pumpWidget(BazaarlyApp(tokenStorage: storage));
        await tester.pumpAndSettle();

        expect(Get.currentRoute, AppRoutes.buyerHome);
        expect(find.text('Coffee mug'), findsOneWidget);

        // Pull to refresh
        await tester.fling(find.text('Coffee mug'), const Offset(0, 300), 1000);
        await tester.pumpAndSettle();
        expect(find.text('Ceramic bowl'), findsOneWidget);

        // Navigate to Profile tab and log out
        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Log out'));
        await tester.pumpAndSettle();

        expect(Get.currentRoute, AppRoutes.login);
        expect(storage.cachedAccessToken, isNull);
        expect(storage.cachedRefreshToken, isNull);
      },
    );

    testWidgets(
      'Journey 7: Seller login routes to SellerDashboard, unknown role denied',
      (WidgetTester tester) async {
        final storage = TestInMemoryTokenStorage();

        _registerTestCoreDependencies(
          storage: storage,
          onHttp: (options) async {
            if (options.path == ApiEndpoints.authLogin) {
              final body = options.data as Map<String, dynamic>;
              if (body['email'] == 'unknown@marketplace.demo') {
                return _json(
                  sampleLoginEnvelope(
                    role: 'moderator',
                    accessToken: _validJwt(),
                    refreshToken: 'ref-mod',
                  ),
                );
              }
              return _json(
                sampleLoginEnvelope(
                  role: 'admin',
                  accessToken: _validJwt(),
                  refreshToken: 'ref-seller',
                ),
              );
            }
            if (options.path == ApiEndpoints.authMe) {
              return _json({
                'success': true,
                'statusCode': 200,
                'message': 'Current user',
                'data': sampleUserJson(role: 'admin'),
              });
            }
            if (options.path == ApiEndpoints.users) {
              return _json({
                'success': true,
                'statusCode': 200,
                'message': 'Users retrieved successfully',
                'meta': {'page': 1, 'limit': 10, 'total': 42, 'totalPage': 5},
                'data': [sampleUserJson(role: 'admin')],
              });
            }
            if (options.path == ApiEndpoints.authLogout) {
              return _json({
                'success': true,
                'statusCode': 200,
                'message': 'Logged out',
              });
            }
            return _json({'success': false}, statusCode: 404);
          },
        );

        await tester.pumpWidget(BazaarlyApp(tokenStorage: storage));
        await tester.pumpAndSettle();

        // Unknown role rejected on login
        await tester.enterText(
          find.byType(TextFormField).at(0),
          'unknown@marketplace.demo',
        );
        await tester.enterText(find.byType(TextFormField).at(1), 'Demo@12345');
        await tester.tap(find.widgetWithText(AppPrimaryButton, 'Log in'));
        await tester.pumpAndSettle();

        expect(Get.currentRoute, AppRoutes.login);
        expect(find.textContaining('Access denied'), findsOneWidget);
        expect(storage.cachedAccessToken, isNull);

        // Seller (`admin`) login -> SellerDashboard -> Logout -> Login
        await tester.enterText(
          find.byType(TextFormField).at(0),
          'admin@marketplace.demo',
        );
        await tester.tap(find.widgetWithText(AppPrimaryButton, 'Log in'));
        await tester.pumpAndSettle();

        expect(Get.currentRoute, AppRoutes.sellerDashboard);
        expect(find.text('Admin dashboard'), findsOneWidget);
        expect(find.text('42'), findsWidgets);

        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Log out'));
        await tester.pumpAndSettle();

        expect(Get.currentRoute, AppRoutes.login);
        expect(storage.cachedAccessToken, isNull);
      },
    );

    testWidgets(
      'Journey 8: Role-based registration routes Buyer to 3-tab BuyerHome and Seller to SellerDashboard',
      (WidgetTester tester) async {
        final storage = TestInMemoryTokenStorage();
        String? capturedRole;
        String? capturedAdminKey;

        _registerTestCoreDependencies(
          storage: storage,
          onHttp: (options) async {
            if (options.path == ApiEndpoints.authRegister) {
              final body = options.data as Map<String, dynamic>;
              capturedRole = body['role'] as String?;
              capturedAdminKey = body['adminKey'] as String?;
              if (capturedRole == 'admin') {
                if (capturedAdminKey != 'valid-test-admin-key') {
                  return _json(
                    {
                      'success': false,
                      'statusCode': 403,
                      'message': 'Invalid admin registration key',
                    },
                    statusCode: 403,
                  );
                }
                return _json(
                  sampleLoginEnvelope(
                    role: 'admin',
                    accessToken: _validJwt(),
                    refreshToken: 'ref-seller-reg',
                  ),
                  statusCode: 201,
                );
              }
              return _json(
                sampleLoginEnvelope(
                  role: 'user',
                  accessToken: _validJwt(),
                  refreshToken: 'ref-buyer-reg',
                ),
                statusCode: 201,
              );
            }
            if (options.path == ApiEndpoints.authMe) {
              return _json({
                'success': true,
                'statusCode': 200,
                'message': 'Current user',
                'data': sampleUserJson(role: capturedRole ?? 'user'),
              });
            }
            if (options.path == ApiEndpoints.users) {
              return _json({
                'success': true,
                'statusCode': 200,
                'message': 'Users retrieved successfully',
                'meta': {'page': 1, 'limit': 10, 'total': 18, 'totalPage': 2},
                'data': [sampleUserJson(role: 'admin')],
              });
            }
            if (options.path == ApiEndpoints.productsShop ||
                options.path == ApiEndpoints.products) {
              return _json({
                'success': true,
                'statusCode': 200,
                'message': 'Products retrieved successfully',
                'meta': {'page': 1, 'limit': 10, 'total': 0, 'totalPage': 0},
                'data': <Map<String, dynamic>>[],
              });
            }
            if (options.path == ApiEndpoints.authLogout) {
              return _json({
                'success': true,
                'statusCode': 200,
                'message': 'Logged out',
              });
            }
            return _json({'success': false}, statusCode: 404);
          },
        );

        await tester.pumpWidget(BazaarlyApp(tokenStorage: storage));
        await tester.pumpAndSettle();

        // Register as Seller first -> wrong key shows 403 banner -> valid key routes to SellerDashboard
        await tester.tap(find.text('New to Bazaarly? Create an account'));
        await tester.pumpAndSettle();
        expect(Get.currentRoute, AppRoutes.register);

        await tester.tap(find.byKey(const Key('role_option_seller')));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextFormField).at(0), 'Store Owner');
        await tester.enterText(
          find.byType(TextFormField).at(1),
          'seller.reg@marketplace.demo',
        );
        await tester.enterText(find.byType(TextFormField).at(2), 'Demo@12345');
        await tester.enterText(find.byType(TextFormField).at(3), 'bad-key');
        await tester.ensureVisible(
          find.widgetWithText(AppPrimaryButton, 'Create account'),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(AppPrimaryButton, 'Create account'));
        await tester.pumpAndSettle();

        expect(Get.currentRoute, AppRoutes.register);
        expect(find.text('Invalid admin registration key'), findsOneWidget);

        await tester.enterText(
          find.byType(TextFormField).at(3),
          'valid-test-admin-key',
        );
        await tester.ensureVisible(
          find.widgetWithText(AppPrimaryButton, 'Create account'),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(AppPrimaryButton, 'Create account'));
        await tester.pumpAndSettle();

        expect(capturedRole, 'admin');
        expect(capturedAdminKey, 'valid-test-admin-key');
        expect(Get.currentRoute, AppRoutes.sellerDashboard);
        expect(storage.cachedUserRole, 'admin');
        expect(find.text('Admin dashboard'), findsOneWidget);

        // Logout Seller and register as Buyer -> routes to 3-tab BuyerHome (no Sell tab)
        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Log out'));
        await tester.pumpAndSettle();
        expect(Get.currentRoute, AppRoutes.login);

        await tester.tap(find.text('New to Bazaarly? Create an account'));
        await tester.pumpAndSettle();
        expect(Get.currentRoute, AppRoutes.register);

        await tester.enterText(find.byType(TextFormField).at(0), 'Buyer One');
        await tester.enterText(
          find.byType(TextFormField).at(1),
          'buyer.reg@marketplace.demo',
        );
        await tester.enterText(find.byType(TextFormField).at(2), 'Demo@12345');
        await tester.ensureVisible(
          find.widgetWithText(AppPrimaryButton, 'Create account'),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(AppPrimaryButton, 'Create account'));
        await tester.pumpAndSettle();

        expect(capturedRole, 'user');
        expect(Get.currentRoute, AppRoutes.buyerHome);
        expect(storage.cachedUserRole, 'user');
        expect(find.text('Shop'), findsOneWidget);
        expect(find.text('Orders'), findsOneWidget);
        expect(find.text('Profile'), findsOneWidget);
        expect(find.text('Sell'), findsNothing);
      },
    );
  });
}
