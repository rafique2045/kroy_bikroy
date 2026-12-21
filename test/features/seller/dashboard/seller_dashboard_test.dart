import 'dart:async';

import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kroy_bikroy/core/config/api_endpoints.dart';
import 'package:kroy_bikroy/core/domain/errors/failure.dart';
import 'package:kroy_bikroy/core/domain/result.dart';
import 'package:kroy_bikroy/core/network/dio_client.dart';
import 'package:kroy_bikroy/core/theme/app_theme.dart';
import 'package:kroy_bikroy/core/widgets/app_buttons.dart';
import 'package:kroy_bikroy/core/widgets/app_state_views.dart';
import 'package:kroy_bikroy/features/auth/domain/entities/user_entity.dart';
import 'package:kroy_bikroy/features/auth/domain/repositories/auth_repository.dart';
import 'package:kroy_bikroy/features/auth/domain/usecases/logout_usecase.dart';
import 'package:kroy_bikroy/features/seller/dashboard/data/datasources/seller_dashboard_remote_data_source.dart';
import 'package:kroy_bikroy/features/seller/dashboard/data/repositories/seller_dashboard_repository_impl.dart';
import 'package:kroy_bikroy/features/seller/dashboard/domain/entities/seller_dashboard_summary.dart';
import 'package:kroy_bikroy/features/seller/dashboard/domain/repositories/seller_dashboard_repository.dart';
import 'package:kroy_bikroy/features/seller/dashboard/domain/usecases/get_seller_dashboard_usecase.dart';
import 'package:kroy_bikroy/features/seller/dashboard/presentation/controllers/seller_dashboard_controller.dart';
import 'package:kroy_bikroy/features/seller/dashboard/presentation/screens/seller_dashboard_screen.dart';
import 'package:kroy_bikroy/routes/app_routes.dart';
import 'package:mocktail/mocktail.dart';

import '../../auth/auth_test_helpers.dart';

class _MockDioClient extends Mock implements DioClient {}

class _MockSellerDashboardRepo extends Mock
    implements SellerDashboardRepository {}

class _MockAuthRepo extends Mock implements AuthRepository {}

dio.Response<Map<String, dynamic>> _ok(String path, Map<String, dynamic> data) {
  return dio.Response<Map<String, dynamic>>(
    requestOptions: dio.RequestOptions(path: path),
    statusCode: 200,
    data: data,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  tearDown(() {
    Get.reset();
  });

  group('Seller Dashboard Data, Domain & Controller', () {
    test('SellerDashboardRepositoryImpl fetches /users and ?role=admin metrics concurrently', () async {
      final dioClient = _MockDioClient();
      final repo = SellerDashboardRepositoryImpl(
        SellerDashboardRemoteDataSourceImpl(dioClient),
      );

      when(
        () => dioClient.get(
          ApiEndpoints.users,
          queryParameters: {'page': 1, 'limit': 10},
        ),
      ).thenAnswer(
        (_) async => _ok(ApiEndpoints.users, {
          'success': true,
          'statusCode': 200,
          'message': 'Users retrieved successfully',
          'meta': {'page': 1, 'limit': 10, 'total': 128, 'totalPage': 13},
          'data': [
            sampleUserJson(id: 'u1', name: 'Jahid Hasan', role: 'user'),
            sampleUserJson(id: 'u2', name: 'Avery Lee', role: 'user'),
            sampleUserJson(id: 'u3', name: 'Sam Baker', role: 'admin'),
            sampleUserJson(id: 'u4', name: 'Extra User', role: 'user'),
          ],
        }),
      );

      when(
        () => dioClient.get(
          ApiEndpoints.users,
          queryParameters: {'page': 1, 'limit': 1, 'role': 'admin'},
        ),
      ).thenAnswer(
        (_) async => _ok(ApiEndpoints.users, {
          'success': true,
          'statusCode': 200,
          'message': 'Admins retrieved',
          'meta': {'page': 1, 'limit': 1, 'total': 7, 'totalPage': 7},
          'data': [sampleUserJson(id: 'u3', name: 'Sam Baker', role: 'admin')],
        }),
      );

      final result = await repo.getSellerDashboardSummary();
      final summary = result.dataOrNull!;
      expect(summary.totalUsers, 128);
      expect(summary.totalAdmins, 7);
      expect(summary.recentUsers.length, 3);
      expect(summary.recentUsers.last.isSeller, isTrue);
    });

    test(
      'SellerDashboardRepositoryImpl maps 403 to ForbiddenFailure',
      () async {
        final dioClient = _MockDioClient();
        final repo = SellerDashboardRepositoryImpl(
          SellerDashboardRemoteDataSourceImpl(dioClient),
        );

        when(
          () => dioClient.get(
            ApiEndpoints.users,
            queryParameters: any(named: 'queryParameters'),
          ),
        ).thenThrow(
          dio.DioException(
            requestOptions: dio.RequestOptions(path: ApiEndpoints.users),
            type: dio.DioExceptionType.badResponse,
            response: dio.Response<Map<String, dynamic>>(
              requestOptions: dio.RequestOptions(path: ApiEndpoints.users),
              statusCode: 403,
              data: {
                'success': false,
                'message': 'Forbidden!',
                'errorCode': 'FORBIDDEN',
              },
            ),
          ),
        );

        final result = await repo.getSellerDashboardSummary();
        expect(result.failureOrNull, isA<ForbiddenFailure>());
      },
    );

    test(
      'SellerDashboardController loads, refreshes, routes & logs out',
      () async {
        final sellerRepo = _MockSellerDashboardRepo();
        final authRepo = _MockAuthRepo();
        String? toRoute;
        String? offAllRoute;

        final admin = sampleSession(role: UserRole.seller).user;
        final summary = SellerDashboardSummary(
          totalUsers: 128,
          totalAdmins: 7,
          recentUsers: [admin],
        );

        when(() => authRepo.getCachedUser()).thenAnswer((_) async => admin);
        when(() => authRepo.logout())
            .thenAnswer((_) async => const Success<void>(null));
        when(() => sellerRepo.getSellerDashboardSummary(recentLimit: 3))
            .thenAnswer((_) async => Success(summary));

        final controller = SellerDashboardController(
          getSellerDashboardUseCase: GetSellerDashboardUseCase(sellerRepo),
          authRepository: authRepo,
          logoutUseCase: LogoutUseCase(authRepo),
          onToNamed: (route, {arguments}) => toRoute = route,
          onOffAllNamed: (route, {arguments}) => offAllRoute = route,
        );

        await controller.loadCurrentUser();
        await controller.loadDashboard();
        expect(controller.summary.value?.totalUsers, 128);
        expect(controller.summary.value?.totalAdmins, 7);

        controller.openUserDetail(admin);
        expect(toRoute, AppRoutes.sellerUserDetail);

        await controller.logout();
        expect(offAllRoute, AppRoutes.login);
      },
    );
  });

  group('SellerDashboardScreen Widget & States', () {
    late _MockSellerDashboardRepo sellerRepo;
    late _MockAuthRepo authRepo;

    setUp(() {
      sellerRepo = _MockSellerDashboardRepo();
      authRepo = _MockAuthRepo();
      final admin = UserEntity(
        id: 's1',
        name: 'Admin User',
        email: 'admin@example.com',
        role: UserRole.seller,
        createdAt: DateTime.utc(2026, 11, 5),
      );
      when(() => authRepo.getCachedUser()).thenAnswer((_) async => admin);
      when(() => authRepo.logout())
          .thenAnswer((_) async => const Success<void>(null));
    });

    Widget buildSellerApp() {
      return GetMaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        initialRoute: AppRoutes.sellerDashboard,
        getPages: [
          GetPage<void>(
            name: AppRoutes.sellerDashboard,
            page: () => const SellerDashboardScreen(),
            binding: BindingsBuilder(() {
              Get.put<SellerDashboardController>(
                SellerDashboardController(
                  getSellerDashboardUseCase: GetSellerDashboardUseCase(
                    sellerRepo,
                  ),
                  authRepository: authRepo,
                  logoutUseCase: LogoutUseCase(authRepo),
                ),
              );
            }),
          ),
          GetPage<void>(
            name: AppRoutes.login,
            page: () =>
                const Scaffold(body: Center(child: Text('LOGIN_ROUTE'))),
          ),
        ],
      );
    }

    testWidgets(
      'renders loading, error retry, KPI cards, recent users, and logout',
      (WidgetTester tester) async {
        final completer = Completer<Result<SellerDashboardSummary>>();
        when(() => sellerRepo.getSellerDashboardSummary(recentLimit: 3))
            .thenAnswer((_) => completer.future);

        await tester.pumpWidget(buildSellerApp());
        await tester.pump();
        expect(find.byType(AppLoadingBox), findsWidgets);

        completer.complete(const Err(ForbiddenFailure(message: 'Forbidden!')));
        await tester.pumpAndSettle();
        expect(find.text('Forbidden!'), findsOneWidget);

        when(() => sellerRepo.getSellerDashboardSummary(recentLimit: 3))
            .thenAnswer(
              (_) async => Success(
                SellerDashboardSummary(
                  totalUsers: 128,
                  totalAdmins: 7,
                  recentUsers: [
                    UserEntity(
                      id: '1',
                      name: 'Jahid Hasan',
                      email: 'jahid@example.com',
                      role: UserRole.buyer,
                      createdAt: DateTime.utc(2026, 11, 5),
                    ),
                    UserEntity(
                      id: '2',
                      name: 'Sam Baker',
                      email: 'sam@example.com',
                      role: UserRole.seller,
                      createdAt: DateTime.utc(2026, 11, 3),
                    ),
                  ],
                ),
              ),
            );

        await tester.tap(find.widgetWithText(AppPrimaryButton, 'Try again'));
        await tester.pumpAndSettle();

        expect(find.text('Admin dashboard'), findsOneWidget);
        expect(find.text('128'), findsOneWidget);
        expect(find.text('7'), findsOneWidget);
        expect(find.text('Jahid Hasan'), findsOneWidget);
        expect(find.text('Sam Baker'), findsOneWidget);

        await tester.tap(find.text('View all'));
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Full user directory management will be added in a future phase.',
          ),
          findsOneWidget,
        );

        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Log out'));
        await tester.pumpAndSettle();
        expect(find.text('LOGIN_ROUTE'), findsOneWidget);
      },
    );

    testWidgets(
      'empty recent users renders cleanly on compact 375x667 viewport',
      (WidgetTester tester) async {
        await tester.binding.setSurfaceSize(const Size(375, 667));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        when(() => sellerRepo.getSellerDashboardSummary(recentLimit: 3))
            .thenAnswer(
              (_) async => const Success(
                SellerDashboardSummary(
                  totalUsers: 0,
                  totalAdmins: 0,
                  recentUsers: [],
                ),
              ),
            );

        await tester.pumpWidget(buildSellerApp());
        await tester.pumpAndSettle();
        expect(find.text('No users found'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
