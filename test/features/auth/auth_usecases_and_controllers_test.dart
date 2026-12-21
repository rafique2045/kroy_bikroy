import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:kroy_bikroy/core/domain/errors/failure.dart';
import 'package:kroy_bikroy/core/domain/result.dart';
import 'package:kroy_bikroy/features/auth/domain/entities/auth_tokens.dart';
import 'package:kroy_bikroy/features/auth/domain/entities/user_entity.dart';
import 'package:kroy_bikroy/features/auth/domain/repositories/auth_repository.dart';
import 'package:kroy_bikroy/features/auth/domain/usecases/bootstrap_session_usecase.dart';
import 'package:kroy_bikroy/features/auth/domain/usecases/forgot_password_usecase.dart';
import 'package:kroy_bikroy/features/auth/domain/usecases/login_usecase.dart';
import 'package:kroy_bikroy/features/auth/domain/usecases/logout_usecase.dart';
import 'package:kroy_bikroy/features/auth/domain/usecases/refresh_token_usecase.dart';
import 'package:kroy_bikroy/features/auth/domain/usecases/register_usecase.dart';
import 'package:kroy_bikroy/features/auth/domain/usecases/reset_password_usecase.dart';
import 'package:kroy_bikroy/features/auth/presentation/controllers/forgot_password_controller.dart';
import 'package:kroy_bikroy/features/auth/presentation/controllers/login_controller.dart';
import 'package:kroy_bikroy/features/auth/presentation/controllers/register_controller.dart';
import 'package:kroy_bikroy/features/auth/presentation/controllers/splash_controller.dart';
import 'package:kroy_bikroy/routes/app_routes.dart';
import 'package:mocktail/mocktail.dart';

import 'auth_test_helpers.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(UserRole.buyer);
  });

  late _MockAuthRepository repository;

  setUp(() {
    repository = _MockAuthRepository();
  });

  tearDown(() {
    Get.reset();
  });

  group('Auth Use Cases', () {
    test('LoginUseCase trims email and delegates to AuthRepository', () async {
      final session = sampleSession();
      when(
        () => repository.login(
          email: 'carol@marketplace.demo',
          password: 'Demo@12345',
        ),
      ).thenAnswer((_) async => Success(session));

      final useCase = LoginUseCase(repository);
      final result = await useCase(
        email: '  carol@marketplace.demo  ',
        password: 'Demo@12345',
      );

      expect(result.dataOrNull, session);
      verify(
        () => repository.login(
          email: 'carol@marketplace.demo',
          password: 'Demo@12345',
        ),
      ).called(1);
    });

    test(
      'RegisterUseCase validates name and password length before API call',
      () async {
        final useCase = RegisterUseCase(repository);

        final emptyName = await useCase(
          name: '   ',
          email: 'a@b.com',
          password: 'Password1',
        );
        expect(emptyName.failureOrNull, isA<ValidationFailure>());

        final shortPwd = await useCase(
          name: 'Carol',
          email: 'a@b.com',
          password: '123',
        );
        expect(shortPwd.failureOrNull, isA<ValidationFailure>());

        final missingAdminKey = await useCase(
          name: 'Seller',
          email: 'seller@b.com',
          password: 'Password1',
          role: UserRole.seller,
          adminKey: '   ',
        );
        expect(missingAdminKey.failureOrNull, isA<ValidationFailure>());

        verifyNever(
          () => repository.register(
            name: any(named: 'name'),
            email: any(named: 'email'),
            password: any(named: 'password'),
            role: any(named: 'role'),
            adminKey: any(named: 'adminKey'),
          ),
        );

        final session = sampleSession();
        when(
          () => repository.register(
            name: 'Carol Both',
            email: 'carol@marketplace.demo',
            password: 'Demo@12345',
            role: UserRole.buyer,
            adminKey: null,
          ),
        ).thenAnswer((_) async => Success(session));

        final valid = await useCase(
          name: ' Carol Both ',
          email: ' carol@marketplace.demo ',
          password: 'Demo@12345',
        );
        expect(valid.dataOrNull, session);

        final sellerSession = sampleSession(role: UserRole.seller);
        when(
          () => repository.register(
            name: 'Store Owner',
            email: 'owner@marketplace.demo',
            password: 'Demo@12345',
            role: UserRole.seller,
            adminKey: 'test-key-123',
          ),
        ).thenAnswer((_) async => Success(sellerSession));

        final validSeller = await useCase(
          name: ' Store Owner ',
          email: ' owner@marketplace.demo ',
          password: 'Demo@12345',
          role: UserRole.seller,
          adminKey: ' test-key-123 ',
        );
        expect(validSeller.dataOrNull?.user.role, UserRole.seller);
      },
    );

    test(
      'ForgotPasswordUseCase & ResetPasswordUseCase validate and delegate',
      () async {
        when(() => repository.forgotPassword(email: 'user@example.com'))
            .thenAnswer((_) async => const Success<void>(null));

        final forgot = await ForgotPasswordUseCase(repository)(
          email: ' user@example.com ',
        );
        expect(forgot.isSuccess, isTrue);

        final resetUseCase = ResetPasswordUseCase(repository);
        final missingToken = await resetUseCase(
          token: '  ',
          newPassword: '123456',
        );
        expect(missingToken.failureOrNull, isA<ValidationFailure>());

        final shortNewPwd = await resetUseCase(
          token: 'tok',
          newPassword: '123',
        );
        expect(shortNewPwd.failureOrNull, isA<ValidationFailure>());

        when(
          () => repository.resetPassword(
            token: 'tok',
            newPassword: 'NewSecret123',
          ),
        ).thenAnswer((_) async => const Success<void>(null));
        final okReset = await resetUseCase(
          token: ' tok ',
          newPassword: 'NewSecret123',
        );
        expect(okReset.isSuccess, isTrue);
      },
    );

    test(
      'RefreshTokenUseCase handles missing token vs valid rotation',
      () async {
        when(() => repository.getStoredRefreshToken())
            .thenAnswer((_) async => null);

        final missing = await RefreshTokenUseCase(repository)();
        expect(missing.failureOrNull, isA<UnauthorizedFailure>());

        when(() => repository.getStoredRefreshToken())
            .thenAnswer((_) async => 'stored-refresh');
        when(
          () => repository.refreshToken(refreshToken: 'stored-refresh'),
        ).thenAnswer(
          (_) async =>
              const Success(AuthTokens(accessToken: 'a2', refreshToken: 'r2')),
        );

        final rotated = await RefreshTokenUseCase(repository)();
        expect(rotated.dataOrNull?.accessToken, 'a2');
      },
    );

    test(
      'BootstrapSessionUseCase routes empty, valid, 401, and network errors',
      () async {
        final useCase = BootstrapSessionUseCase(repository);

        when(() => repository.hasStoredSession())
            .thenAnswer((_) async => false);
        final noSession = await useCase();
        expect(noSession.isSuccess, isTrue);
        expect(noSession.dataOrNull, isNull);

        when(() => repository.hasStoredSession()).thenAnswer((_) async => true);
        final user = sampleSession(role: UserRole.seller).user;
        when(() => repository.getCurrentUser())
            .thenAnswer((_) async => Success(user));
        final active = await useCase();
        expect(active.dataOrNull, user);

        when(() => repository.getCurrentUser())
            .thenAnswer((_) async => const Err(UnauthorizedFailure()));
        final invalid = await useCase();
        expect(invalid.isSuccess, isTrue);
        expect(invalid.dataOrNull, isNull);

        when(() => repository.getCurrentUser())
            .thenAnswer((_) async => const Err(NetworkFailure()));
        final offline = await useCase();
        expect(offline.failureOrNull, isA<NetworkFailure>());
      },
    );

    test('LogoutUseCase delegates to AuthRepository.logout', () async {
      when(() => repository.logout())
          .thenAnswer((_) async => const Success<void>(null));
      final res = await LogoutUseCase(repository)();
      expect(res.isSuccess, isTrue);
      verify(() => repository.logout()).called(1);
    });
  });

  group('Auth GetX Controllers', () {
    test(
      'SplashController routes unauthenticated, user, admin, and error retry',
      () async {
        String? navigatedRoute;
        final controller = SplashController(
          bootstrapSessionUseCase: BootstrapSessionUseCase(repository),
          onOffAllNamed: (route, {arguments}) => navigatedRoute = route,
        );

        when(() => repository.hasStoredSession())
            .thenAnswer((_) async => false);
        await controller.bootstrap();
        expect(navigatedRoute, AppRoutes.login);

        when(() => repository.hasStoredSession()).thenAnswer((_) async => true);
        when(() => repository.getCurrentUser()).thenAnswer(
          (_) async => Success(sampleSession(role: UserRole.buyer).user),
        );
        await controller.bootstrap();
        expect(navigatedRoute, AppRoutes.buyerHome);

        when(() => repository.getCurrentUser()).thenAnswer(
          (_) async => Success(sampleSession(role: UserRole.seller).user),
        );
        await controller.bootstrap();
        expect(navigatedRoute, AppRoutes.sellerDashboard);

        navigatedRoute = null;
        when(() => repository.getCurrentUser()).thenAnswer(
          (_) async => Success(sampleSession(role: UserRole.unknown).user),
        );
        await controller.bootstrap();
        expect(navigatedRoute, isNull);
        expect(controller.errorMessage.value, contains('Access denied'));

        when(() => repository.getCurrentUser())
            .thenAnswer((_) async => const Err(NetworkFailure()));
        await controller.bootstrap();
        expect(controller.errorMessage.value, isNotNull);
        expect(controller.isLoading.value, isFalse);

        controller.continueToLogin();
        expect(navigatedRoute, AppRoutes.login);
      },
    );

    test('LoginController handles success navigation, failure errors, and field reset', () async {
      String? offAllRoute;
      String? pushedRoute;
      final controller = LoginController(
        loginUseCase: LoginUseCase(repository),
        onOffAllNamed: (route, {arguments}) => offAllRoute = route,
        onToNamed: (route, {arguments}) => pushedRoute = route,
      );

      controller.emailController.text = 'carol@marketplace.demo';
      controller.passwordController.text = 'wrong';
      when(
        () => repository.login(
          email: 'carol@marketplace.demo',
          password: 'wrong',
        ),
      ).thenAnswer(
        (_) async => const Err(
          ValidationFailure(
            message: 'Invalid credentials',
            fieldErrors: {'password': 'Incorrect password'},
          ),
        ),
      );

      final failOk = await controller.submit();
      expect(failOk, isFalse);
      expect(controller.formError.value, 'Invalid credentials');
      expect(controller.fieldErrors['password'], 'Incorrect password');

      controller.onFieldChanged('password');
      expect(controller.formError.value, isNull);
      expect(controller.fieldErrors['password'], isNull);

      controller.passwordController.text = 'Demo@12345';
      when(
        () => repository.login(
          email: 'carol@marketplace.demo',
          password: 'Demo@12345',
        ),
      ).thenAnswer((_) async => Success(sampleSession(role: UserRole.seller)));

      final ok = await controller.submit();
      expect(ok, isTrue);
      expect(offAllRoute, AppRoutes.sellerDashboard);

      offAllRoute = null;
      when(
        () => repository.login(
          email: 'carol@marketplace.demo',
          password: 'Demo@12345',
        ),
      ).thenAnswer((_) async => Success(sampleSession(role: UserRole.unknown)));

      final blocked = await controller.submit();
      expect(blocked, isFalse);
      expect(offAllRoute, isNull);
      expect(controller.formError.value, contains('Access denied'));

      controller.goToForgotPassword();
      expect(pushedRoute, AppRoutes.forgotPassword);
      controller.goToRegister();
      expect(pushedRoute, AppRoutes.register);
    });

    test('RegisterController routes buyer & seller to distinct homes and blocks unknown roles', () async {
      String? offAllRoute;
      final controller = RegisterController(
        registerUseCase: RegisterUseCase(repository),
        onOffAllNamed: (route, {arguments}) => offAllRoute = route,
      );

      controller.nameController.text = 'Carol Both';
      controller.emailController.text = 'carol@marketplace.demo';
      controller.passwordController.text = 'Demo@12345';

      when(
        () => repository.register(
          name: 'Carol Both',
          email: 'carol@marketplace.demo',
          password: 'Demo@12345',
          role: UserRole.buyer,
          adminKey: null,
        ),
      ).thenAnswer((_) async => Success(sampleSession(role: UserRole.buyer)));

      final ok = await controller.submit();
      expect(ok, isTrue);
      expect(offAllRoute, AppRoutes.buyerHome);

      // Switching to seller validates admin key and routes to sellerDashboard
      controller.selectRole(UserRole.seller);
      expect(controller.validateAdminKey(''), isNotNull);
      controller.adminKeyController.text = 'admin-key-123';
      expect(controller.validateAdminKey('admin-key-123'), isNull);

      offAllRoute = null;
      when(
        () => repository.register(
          name: 'Carol Both',
          email: 'carol@marketplace.demo',
          password: 'Demo@12345',
          role: UserRole.seller,
          adminKey: 'admin-key-123',
        ),
      ).thenAnswer((_) async => Success(sampleSession(role: UserRole.seller)));

      final sellerOk = await controller.submit();
      expect(sellerOk, isTrue);
      expect(offAllRoute, AppRoutes.sellerDashboard);

      // Unknown role returned by server is denied
      offAllRoute = null;
      when(
        () => repository.register(
          name: 'Carol Both',
          email: 'carol@marketplace.demo',
          password: 'Demo@12345',
          role: UserRole.seller,
          adminKey: 'admin-key-123',
        ),
      ).thenAnswer((_) async => Success(sampleSession(role: UserRole.unknown)));

      final blocked = await controller.submit();
      expect(blocked, isFalse);
      expect(offAllRoute, isNull);
    });

    test(
      'ForgotPasswordController pushes CheckYourInbox with email arg',
      () async {
        String? pushedRoute;
        Object? pushedArgs;
        final controller = ForgotPasswordController(
          forgotPasswordUseCase: ForgotPasswordUseCase(repository),
          onToNamed: (route, {arguments}) {
            pushedRoute = route;
            pushedArgs = arguments;
          },
        );

        controller.emailController.text = 'carol@marketplace.demo';
        when(() => repository.forgotPassword(email: 'carol@marketplace.demo'))
            .thenAnswer((_) async => const Success<void>(null));

        final ok = await controller.submit();
        expect(ok, isTrue);
        expect(pushedRoute, AppRoutes.checkInbox);
        expect(pushedArgs, 'carol@marketplace.demo');
      },
    );
  });
}
