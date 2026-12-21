import 'dart:async';

import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kroy_bikroy/core/config/api_endpoints.dart';
import 'package:kroy_bikroy/core/domain/entities/pagination_meta.dart';
import 'package:kroy_bikroy/core/domain/errors/failure.dart';
import 'package:kroy_bikroy/core/domain/result.dart';
import 'package:kroy_bikroy/core/network/dio_client.dart';
import 'package:kroy_bikroy/core/theme/app_theme.dart';
import 'package:kroy_bikroy/core/widgets/app_buttons.dart';
import 'package:kroy_bikroy/core/widgets/app_state_views.dart';
import 'package:kroy_bikroy/features/auth/domain/entities/user_entity.dart';
import 'package:kroy_bikroy/features/auth/domain/repositories/auth_repository.dart';
import 'package:kroy_bikroy/features/auth/domain/usecases/logout_usecase.dart';
import 'package:kroy_bikroy/features/buyer/home/data/datasources/buyer_home_remote_data_source.dart';
import 'package:kroy_bikroy/features/buyer/home/data/models/product_model.dart';
import 'package:kroy_bikroy/features/buyer/home/data/repositories/buyer_home_repository_impl.dart';
import 'package:kroy_bikroy/features/buyer/home/domain/entities/buyer_home_feed.dart';
import 'package:kroy_bikroy/features/buyer/home/domain/entities/product_entity.dart';
import 'package:kroy_bikroy/features/buyer/home/domain/entities/shop_sort_option.dart';
import 'package:kroy_bikroy/features/buyer/home/domain/repositories/buyer_home_repository.dart';
import 'package:kroy_bikroy/features/buyer/home/domain/usecases/get_buyer_home_feed_usecase.dart';
import 'package:kroy_bikroy/features/buyer/home/presentation/controllers/buyer_home_controller.dart';
import 'package:kroy_bikroy/features/buyer/home/presentation/screens/buyer_home_screen.dart';
import 'package:kroy_bikroy/routes/app_routes.dart';
import 'package:mocktail/mocktail.dart';

class _MockDioClient extends Mock implements DioClient {}

class _MockBuyerHomeRepo extends Mock implements BuyerHomeRepository {}

class _MockAuthRepo extends Mock implements AuthRepository {}

dio.Response<Map<String, dynamic>> _ok(String path, Map<String, dynamic> data) {
  return dio.Response<Map<String, dynamic>>(
    requestOptions: dio.RequestOptions(path: path),
    statusCode: 200,
    data: data,
  );
}

Map<String, dynamic> _sampleProductJson({
  String id = 'p1',
  String name = 'Coffee mug',
  num price = 12.5,
  int stock = 10,
  String createdAt = '2026-12-03T03:18:48.499Z',
}) {
  return {
    '_id': id,
    'name': name,
    'price': price,
    'stock': stock,
    'image': '/uploads/products/mug.png',
    'user': 'seller-1',
    'createdAt': createdAt,
    'updatedAt': createdAt,
  };
}

List<ProductEntity> _sampleProducts() => [
  ProductModel.fromJson(
    _sampleProductJson(
      id: '1',
      name: 'Coffee mug',
      price: 12.50,
      createdAt: '2026-12-01T10:00:00.000Z',
    ),
  ).toEntity(),
  ProductModel.fromJson(
    _sampleProductJson(
      id: '2',
      name: 'Headphones',
      price: 49.99,
      createdAt: '2026-12-03T10:00:00.000Z',
    ),
  ).toEntity(),
  ProductModel.fromJson(
    _sampleProductJson(
      id: '3',
      name: 'Ceramic vase',
      price: 24.00,
      createdAt: '2026-12-02T10:00:00.000Z',
    ),
  ).toEntity(),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  tearDown(() {
    Get.reset();
  });

  group('Buyer Home Data, Domain & Controller', () {
    test('ProductModel parses _id/id and populated user map', () {
      final model = ProductModel.fromJson({
        '_id': 'prod-1',
        'name': 'Desk lamp',
        'price': 32.5,
        'stock': 0,
        'image': '',
        'user': {'_id': 'owner-99'},
        'createdAt': '2026-12-03T03:18:48.499Z',
        'updatedAt': '2026-12-04T16:10:19.713Z',
      });

      final entity = model.toEntity();
      expect(entity.id, 'prod-1');
      expect(entity.ownerId, 'owner-99');
      expect(entity.isInStock, isFalse);
      expect(model.toJson()['_id'], 'prod-1');
    });

    test('BuyerHomeRepositoryImpl fetches and maps Shop feed', () async {
      final dioClient = _MockDioClient();
      final repo = BuyerHomeRepositoryImpl(
        BuyerHomeRemoteDataSourceImpl(dioClient),
      );

      when(
        () => dioClient.get(
          ApiEndpoints.productsShop,
          queryParameters: {'page': 1, 'limit': 10, 'sort': 'newest'},
        ),
      ).thenAnswer(
        (_) async => _ok(ApiEndpoints.productsShop, {
          'success': true,
          'statusCode': 200,
          'message': 'OK',
          'meta': {'page': 1, 'limit': 10, 'total': 12, 'totalPage': 2},
          'data': [_sampleProductJson()],
        }),
      );

      final result = await repo.getBuyerShopFeed();
      final feed = result.dataOrNull!;
      expect(feed.products.length, 1);
      expect(feed.meta.hasNextPage, isTrue);
    });

    test('GetBuyerHomeFeedUseCase applies sort fallback & bounds', () async {
      final buyerRepo = _MockBuyerHomeRepo();
      when(
        () => buyerRepo.getBuyerShopFeed(
          page: 1,
          limit: 10,
          sort: ShopSortOption.priceAsc,
        ),
      ).thenAnswer(
        (_) async => Success(
          BuyerHomeFeed(
            products: _sampleProducts(),
            meta: const PaginationMeta(
              page: 1,
              limit: 10,
              total: 3,
              totalPage: 1,
            ),
          ),
        ),
      );

      final res = await GetBuyerHomeFeedUseCase(buyerRepo)(
        page: 0,
        limit: 0,
        sort: ShopSortOption.priceAsc,
      );
      expect(res.dataOrNull!.products.map((e) => e.price).toList(), [
        12.50,
        24.00,
        49.99,
      ]);
    });

    test(
      'BuyerHomeController loads, paginates, sorts, navigates & logs out',
      () async {
        final buyerRepo = _MockBuyerHomeRepo();
        final authRepo = _MockAuthRepo();
        String? toRoute;
        String? offAllRoute;

        when(() => authRepo.getCachedUser()).thenAnswer((_) async => null);
        when(() => authRepo.getCurrentUser()).thenAnswer(
          (_) async => Success(
            UserEntity(
              id: 'b1',
              name: 'Carol Both',
              email: 'carol@example.com',
              role: UserRole.buyer,
              createdAt: DateTime.utc(2026, 11, 5),
            ),
          ),
        );
        when(() => authRepo.logout())
            .thenAnswer((_) async => const Success<void>(null));

        when(
          () => buyerRepo.getBuyerShopFeed(
            page: 1,
            limit: 10,
            sort: ShopSortOption.newest,
          ),
        ).thenAnswer(
          (_) async => Success(
            BuyerHomeFeed(
              products: _sampleProducts().sublist(0, 2),
              meta: const PaginationMeta(
                page: 1,
                limit: 10,
                total: 3,
                totalPage: 2,
              ),
            ),
          ),
        );
        when(
          () => buyerRepo.getBuyerShopFeed(
            page: 2,
            limit: 10,
            sort: ShopSortOption.newest,
          ),
        ).thenAnswer(
          (_) async => Success(
            BuyerHomeFeed(
              products: [_sampleProducts()[2]],
              meta: const PaginationMeta(
                page: 2,
                limit: 10,
                total: 3,
                totalPage: 2,
              ),
            ),
          ),
        );

        final controller = BuyerHomeController(
          getBuyerHomeFeedUseCase: GetBuyerHomeFeedUseCase(buyerRepo),
          authRepository: authRepo,
          logoutUseCase: LogoutUseCase(authRepo),
          onToNamed: (route, {arguments}) => toRoute = route,
          onOffAllNamed: (route, {arguments}) => offAllRoute = route,
        );

        await controller.loadCurrentUser();
        await controller.loadInitial();
        expect(controller.avatarInitial, 'C');
        expect(controller.products.length, 2);

        await controller.loadMore();
        expect(controller.products.length, 3);
        expect(controller.hasMorePages, isFalse);

        controller.openSearch();
        expect(toRoute, AppRoutes.buyerShopSearch);
        controller.openProductDetail(controller.products.first);
        expect(toRoute, AppRoutes.buyerProductDetail);

        await controller.logout();
        expect(offAllRoute, AppRoutes.login);
      },
    );
  });

  group('BuyerHomeScreen Widget & States', () {
    late _MockBuyerHomeRepo buyerRepo;
    late _MockAuthRepo authRepo;

    setUp(() {
      buyerRepo = _MockBuyerHomeRepo();
      authRepo = _MockAuthRepo();
      final user = UserEntity(
        id: 'b1',
        name: 'Jahid Hasan',
        email: 'jahid@example.com',
        role: UserRole.buyer,
        createdAt: DateTime.utc(2026, 11, 5),
      );
      when(() => authRepo.getCachedUser()).thenAnswer((_) async => user);
      when(() => authRepo.logout())
          .thenAnswer((_) async => const Success<void>(null));
    });

    Widget buildBuyerApp() {
      return GetMaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        initialRoute: AppRoutes.buyerHome,
        getPages: [
          GetPage<void>(
            name: AppRoutes.buyerHome,
            page: () => const BuyerHomeScreen(),
            binding: BindingsBuilder(() {
              Get.put<BuyerHomeController>(
                BuyerHomeController(
                  getBuyerHomeFeedUseCase: GetBuyerHomeFeedUseCase(buyerRepo),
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

    testWidgets('renders loading, error retry, sort sheet, and logout', (
      WidgetTester tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(402, 874));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final completer = Completer<Result<BuyerHomeFeed>>();
      when(
        () => buyerRepo.getBuyerShopFeed(
          page: 1,
          limit: 10,
          sort: ShopSortOption.newest,
        ),
      ).thenAnswer((_) => completer.future);

      await tester.pumpWidget(buildBuyerApp());
      await tester.pump();
      expect(find.byType(AppLoadingBox), findsWidgets);

      completer.complete(const Err(NetworkFailure()));
      await tester.pumpAndSettle();
      expect(find.text('Something went wrong'), findsOneWidget);

      when(
        () => buyerRepo.getBuyerShopFeed(
          page: 1,
          limit: 10,
          sort: ShopSortOption.newest,
        ),
      ).thenAnswer(
        (_) async => Success(
          BuyerHomeFeed(
            products: _sampleProducts(),
            meta: const PaginationMeta(
              page: 1,
              limit: 10,
              total: 3,
              totalPage: 1,
            ),
          ),
        ),
      );

      await tester.tap(find.widgetWithText(AppPrimaryButton, 'Try again'));
      await tester.pumpAndSettle();

      expect(find.text('Good finds.'), findsOneWidget);
      expect(find.text('Coffee mug'), findsOneWidget);

      when(
        () => buyerRepo.getBuyerShopFeed(
          page: 1,
          limit: 10,
          sort: ShopSortOption.priceAsc,
        ),
      ).thenAnswer(
        (_) async => Success(
          BuyerHomeFeed(
            products: _sampleProducts(),
            meta: const PaginationMeta(
              page: 1,
              limit: 10,
              total: 3,
              totalPage: 1,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Newest'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Price: low to high'));
      await tester.pumpAndSettle();
      expect(find.text('Price low–high'), findsOneWidget);

      expect(find.text('Shop'), findsOneWidget);
      expect(find.text('Orders'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('Sell'), findsNothing);

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Log out'));
      await tester.pumpAndSettle();
      expect(find.text('LOGIN_ROUTE'), findsOneWidget);
    });

    testWidgets('empty state renders cleanly on compact 375x667 viewport', (
      WidgetTester tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(375, 667));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      when(
        () => buyerRepo.getBuyerShopFeed(
          page: 1,
          limit: 10,
          sort: ShopSortOption.newest,
        ),
      ).thenAnswer(
        (_) async => const Success(
          BuyerHomeFeed(
            products: [],
            meta: PaginationMeta(page: 1, limit: 10, total: 0, totalPage: 1),
          ),
        ),
      );

      await tester.pumpWidget(buildBuyerApp());
      await tester.pumpAndSettle();
      expect(find.text('No products available'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
