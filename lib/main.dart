import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'core/bindings/initial_binding.dart';
import 'core/storage/token_storage.dart';
import 'core/theme/app_theme.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final tokenStorage = SecureTokenStorage();
  await tokenStorage.hydrate();

  runApp(BazaarlyApp(tokenStorage: tokenStorage));
}

/// Root GetX application widget configured with Bazaarly theme, bindings, and routes.
class BazaarlyApp extends StatelessWidget {
  const BazaarlyApp({
    super.key,
    this.tokenStorage,
  });

  final TokenStorage? tokenStorage;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Bazaarly',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialBinding: InitialBinding(tokenStorage: tokenStorage),
      initialRoute: AppRoutes.splash,
      getPages: AppPages.pages,
      defaultTransition: Transition.cupertino,
    );
  }
}
