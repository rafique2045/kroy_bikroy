import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';

/// Scrollable, keyboard-safe page layout matching the Figma Auth screen frame geometry.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.topBar,
    required this.body,
    required this.bottomActions,
  });

  final Widget topBar;
  final Widget body;
  final Widget bottomActions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenHorizontal,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: AppSpacing.s12),
                    topBar,
                    const SizedBox(height: 44),
                    body,
                    const Spacer(),
                    const SizedBox(height: AppSpacing.s32),
                    bottomActions,
                    const SizedBox(height: AppSpacing.s24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
