import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multivendor_ecom/core/domain/errors/failure.dart';
import 'package:multivendor_ecom/core/domain/result.dart';
import 'package:multivendor_ecom/core/theme/app_theme.dart';
import 'package:multivendor_ecom/core/widgets/app_buttons.dart';
import 'package:multivendor_ecom/core/widgets/app_text_field.dart';
import 'package:multivendor_ecom/features/auth/domain/entities/user_entity.dart';
import 'package:multivendor_ecom/features/auth/domain/usecases/forgot_password_usecase.dart';
import 'package:multivendor_ecom/features/auth/domain/usecases/login_usecase.dart';
import 'package:multivendor_ecom/features/auth/domain/usecases/register_usecase.dart';
import 'package:multivendor_ecom/features/auth/presentation/controllers/forgot_password_controller.dart';
import 'package:multivendor_ecom/features/auth/presentation/controllers/login_controller.dart';
import 'package:multivendor_ecom/features/auth/presentation/controllers/register_controller.dart';
import 'package:multivendor_ecom/features/auth/presentation/screens/check_your_inbox_screen.dart';
import 'package:multivendor_ecom/features/auth/presentation/screens/create_account_screen.dart';
import 'package:multivendor_ecom/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:multivendor_ecom/features/auth/presentation/screens/login_screen.dart';
import 'package:multivendor_ecom/features/auth/presentation/widgets/auth_components.dart';
import 'package:multivendor_ecom/routes/app_routes.dart';

import 'package:multivendor_ecom/features/auth/domain/repositories/auth_repository.dart';

import 'auth_test_helpers.dart';

class _MockAuthRepo extends Mock implements AuthRepository {}

const bool _captureScreenshots =
    bool.fromEnvironment('CAPTURE_SCREENSHOTS', defaultValue: false);

const String _scratchScreenshotDir =
    '/Users/bdcalling/.gemini/antigravity/brain/bf4a388c-9ccd-4c97-a112-317292520262/scratch';

Future<void> _maybeSaveScreenshot(
  WidgetTester tester,
  GlobalKey boundaryKey,
  String fileName,
) async {
  if (!_captureScreenshots) return;
  await tester.runAsync(() async {
    final boundary =
        boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    final bytes = byteData!.buffer.asUint8List();
    final dir = Directory(_scratchScreenshotDir);
    if (!dir.existsSync()) dir.createSync(recursive: true);
    File('${dir.path}/$fileName').writeAsBytesSync(bytes);
  });
}

Widget _wrapAuthApp({
  required String initialRoute,
  required List<GetPage<dynamic>> pages,
  GlobalKey? boundaryKey,
}) {
  final app = GetMaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    initialRoute: initialRoute,
    getPages: pages,
  );
  if (boundaryKey == null) return app;
  return RepaintBoundary(key: boundaryKey, child: app);
}

void main() {
  late _MockAuthRepo authRepo;

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUpAll(() {
    registerFallbackValue(UserRole.buyer);
  });

  setUp(() {
    authRepo = _MockAuthRepo();
  });

  tearDown(() {
    Get.reset();
  });

  List<GetPage<dynamic>> buildTestPages() => [
        GetPage<void>(
          name: AppRoutes.login,
          page: () => const LoginScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => LoginUseCase(authRepo), fenix: true);
            Get.lazyPut(
              () => LoginController(loginUseCase: Get.find()),
              fenix: true,
            );
          }),
        ),
        GetPage<void>(
          name: AppRoutes.register,
          page: () => const CreateAccountScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => RegisterUseCase(authRepo), fenix: true);
            Get.lazyPut(
              () => RegisterController(registerUseCase: Get.find()),
              fenix: true,
            );
          }),
        ),
        GetPage<void>(
          name: AppRoutes.forgotPassword,
          page: () => const ForgotPasswordScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => ForgotPasswordUseCase(authRepo), fenix: true);
            Get.lazyPut(
              () => ForgotPasswordController(forgotPasswordUseCase: Get.find()),
              fenix: true,
            );
          }),
        ),
        GetPage<void>(
          name: AppRoutes.checkInbox,
          page: () => const CheckYourInboxScreen(),
        ),
        GetPage<void>(
          name: AppRoutes.buyerHome,
          page: () => const Scaffold(body: Center(child: Text('BUYER_HOME'))),
        ),
        GetPage<void>(
          name: AppRoutes.sellerDashboard,
          page: () =>
              const Scaffold(body: Center(child: Text('SELLER_DASHBOARD'))),
        ),
      ];

  testWidgets('LoginScreen validates inputs, toggles obscure, and displays API errors',
      (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final boundaryKey = GlobalKey();
    await tester.pumpWidget(
      _wrapAuthApp(
        initialRoute: AppRoutes.login,
        pages: buildTestPages(),
        boundaryKey: boundaryKey,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    await _maybeSaveScreenshot(tester, boundaryKey, 'auth_login.png');

    // Submit empty form
    await tester.tap(find.widgetWithText(AppPrimaryButton, 'Log in'));
    await tester.pumpAndSettle();
    expect(find.text('Email address is required.'), findsOneWidget);
    expect(find.text('Password is required.'), findsOneWidget);

    // Invalid email format
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'not-an-email',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
    await tester.tap(find.widgetWithText(AppPrimaryButton, 'Log in'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address.'), findsOneWidget);

    // Password visibility toggle
    final pwdEditable = tester.widget<EditableText>(
      find.descendant(
        of: find.byType(AppTextField).at(1),
        matching: find.byType(EditableText),
      ),
    );
    expect(pwdEditable.obscureText, isTrue);
    await tester.tap(find.byType(IconButton));
    await tester.pumpAndSettle();
    final pwdEditableShown = tester.widget<EditableText>(
      find.descendant(
        of: find.byType(AppTextField).at(1),
        matching: find.byType(EditableText),
      ),
    );
    expect(pwdEditableShown.obscureText, isFalse);

    // Server error banner
    when(
      () => authRepo.login(
        email: 'carol@marketplace.demo',
        password: 'secret123',
      ),
    ).thenAnswer(
      (_) async => const Err(UnauthorizedFailure(message: 'Invalid credentials')),
    );

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'carol@marketplace.demo',
    );
    await tester.tap(find.widgetWithText(AppPrimaryButton, 'Log in'));
    await tester.pumpAndSettle();
    expect(find.byType(AuthErrorBanner), findsOneWidget);
    expect(find.text('Invalid credentials'), findsOneWidget);

    // Successful login routes to User Shell
    when(
      () => authRepo.login(
        email: 'carol@marketplace.demo',
        password: 'secret123',
      ),
    ).thenAnswer((_) async => Success(sampleSession(role: UserRole.buyer)));

    await tester.tap(find.widgetWithText(AppPrimaryButton, 'Log in'));
    await tester.pumpAndSettle();
    expect(find.text('BUYER_HOME'), findsOneWidget);
  });

  testWidgets('CreateAccountScreen validates fields and submits registration',
      (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final boundaryKey = GlobalKey();
    await tester.pumpWidget(
      _wrapAuthApp(
        initialRoute: AppRoutes.register,
        pages: buildTestPages(),
        boundaryKey: boundaryKey,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Create an account'), findsOneWidget);
    await _maybeSaveScreenshot(tester, boundaryKey, 'auth_register.png');

    await tester.tap(find.widgetWithText(AppPrimaryButton, 'Create account'));
    await tester.pumpAndSettle();
    expect(find.text('Full name is required.'), findsOneWidget);
    expect(find.text('Email address is required.'), findsOneWidget);
    expect(find.text('Password is required.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Carol Both');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'carol@marketplace.demo',
    );
    await tester.enterText(find.byType(TextFormField).at(2), '123');
    await tester.tap(find.widgetWithText(AppPrimaryButton, 'Create account'));
    await tester.pumpAndSettle();
    expect(find.text('Use at least 6 characters.'), findsOneWidget);

    when(
      () => authRepo.register(
        name: 'Carol Both',
        email: 'carol@marketplace.demo',
        password: 'Password123',
        role: UserRole.buyer,
        adminKey: null,
      ),
    ).thenAnswer((_) async => Success(sampleSession(role: UserRole.buyer)));

    await tester.enterText(find.byType(TextFormField).at(2), 'Password123');
    await tester.tap(find.widgetWithText(AppPrimaryButton, 'Create account'));
    await tester.pumpAndSettle();
    expect(find.text('BUYER_HOME'), findsOneWidget);
  });

  testWidgets(
      'CreateAccountScreen supports Seller role toggle, admin key validation, and seller route on compact viewport',
      (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(375, 667));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _wrapAuthApp(
        initialRoute: AppRoutes.register,
        pages: buildTestPages(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('role_option_buyer')), findsOneWidget);
    expect(find.byKey(const Key('role_option_seller')), findsOneWidget);
    expect(find.byKey(const Key('admin_key_field')), findsNothing);

    await tester.tap(find.byKey(const Key('role_option_seller')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('admin_key_field')), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Store Owner');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'owner@marketplace.demo',
    );
    await tester.enterText(find.byType(TextFormField).at(2), 'Password123');

    await tester.ensureVisible(
      find.widgetWithText(AppPrimaryButton, 'Create account'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppPrimaryButton, 'Create account'));
    await tester.pumpAndSettle();
    expect(find.text('Admin registration key is required.'), findsOneWidget);

    when(
      () => authRepo.register(
        name: 'Store Owner',
        email: 'owner@marketplace.demo',
        password: 'Password123',
        role: UserRole.seller,
        adminKey: 'test-admin-key',
      ),
    ).thenAnswer((_) async => Success(sampleSession(role: UserRole.seller)));

    await tester.enterText(
      find.byType(TextFormField).at(3),
      'test-admin-key',
    );
    await tester.ensureVisible(
      find.widgetWithText(AppPrimaryButton, 'Create account'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppPrimaryButton, 'Create account'));
    await tester.pumpAndSettle();
    expect(find.text('SELLER_DASHBOARD'), findsOneWidget);
  });

  testWidgets('ForgotPasswordScreen navigates to CheckYourInboxScreen on 200',
      (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final boundaryKey = GlobalKey();
    await tester.pumpWidget(
      _wrapAuthApp(
        initialRoute: AppRoutes.forgotPassword,
        pages: buildTestPages(),
        boundaryKey: boundaryKey,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Reset your password'), findsOneWidget);
    await _maybeSaveScreenshot(
      tester,
      boundaryKey,
      'auth_forgot_password.png',
    );

    when(
      () => authRepo.forgotPassword(email: 'carol@marketplace.demo'),
    ).thenAnswer((_) async => const Success<void>(null));

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'carol@marketplace.demo',
    );
    await tester.tap(find.widgetWithText(AppPrimaryButton, 'Send reset link'));
    await tester.pumpAndSettle();

    expect(find.text('Check your inbox'), findsOneWidget);
    await _maybeSaveScreenshot(tester, boundaryKey, 'auth_check_inbox.png');

    await tester.tap(find.text('Try another email'));
    await tester.pumpAndSettle();
    expect(find.text('Reset your password'), findsOneWidget);
  });

  testWidgets('CheckYourInboxScreen Back to log in resets stack to LoginScreen',
      (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _wrapAuthApp(
        initialRoute: AppRoutes.checkInbox,
        pages: buildTestPages(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Check your inbox'), findsOneWidget);
    await tester.tap(find.widgetWithText(AppPrimaryButton, 'Back to log in'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
    expect(Get.currentRoute, AppRoutes.login);
  });
}
