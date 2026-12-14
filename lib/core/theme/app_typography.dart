import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Bazaarly typography styles matching `03 — Bazaarly App` (`Bazaarly/*`).
class AppTypography {
  AppTypography._();

  static TextStyle hero({Color color = AppColors.paper}) {
    return GoogleFonts.instrumentSerif(
      fontSize: 40,
      fontWeight: FontWeight.w400,
      fontStyle: FontStyle.italic,
      height: 40 / 40,
      letterSpacing: 0,
      color: color,
    );
  }

  static TextStyle title({Color color = AppColors.ink}) {
    return GoogleFonts.bricolageGrotesque(
      fontSize: 34,
      fontWeight: FontWeight.w700,
      height: 39 / 34,
      letterSpacing: 0,
      color: color,
    );
  }

  static TextStyle h2({Color color = AppColors.ink}) {
    return GoogleFonts.bricolageGrotesque(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      height: 26 / 22,
      letterSpacing: 0,
      color: color,
    );
  }

  static TextStyle h3({Color color = AppColors.ink}) {
    return GoogleFonts.bricolageGrotesque(
      fontSize: 17,
      fontWeight: FontWeight.w600,
      height: 21 / 17,
      letterSpacing: 0,
      color: color,
    );
  }

  static TextStyle bodyStrong({Color color = AppColors.ink}) {
    return GoogleFonts.bricolageGrotesque(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      height: 20 / 15,
      letterSpacing: 0,
      color: color,
    );
  }

  static TextStyle button({Color color = AppColors.paper}) {
    return GoogleFonts.bricolageGrotesque(
      fontSize: 15,
      fontWeight: FontWeight.w700,
      height: 18 / 15,
      letterSpacing: 0,
      color: color,
    );
  }

  static TextStyle body({Color color = AppColors.cocoa}) {
    return GoogleFonts.bricolageGrotesque(
      fontSize: 15,
      fontWeight: FontWeight.w400,
      height: 21 / 15,
      letterSpacing: 0,
      color: color,
    );
  }

  static TextStyle small({Color color = AppColors.cocoa}) {
    return GoogleFonts.bricolageGrotesque(
      fontSize: 13,
      fontWeight: FontWeight.w400,
      height: 17 / 13,
      letterSpacing: 0,
      color: color,
    );
  }

  static TextStyle label({Color color = AppColors.ink}) {
    return GoogleFonts.bricolageGrotesque(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      height: 15 / 12,
      letterSpacing: 0,
      color: color,
    );
  }

  static TextTheme get textTheme => TextTheme(
        displayLarge: title(),
        headlineMedium: h2(),
        titleMedium: h3(),
        bodyLarge: body(color: AppColors.ink),
        bodyMedium: body(),
        bodySmall: small(),
        labelLarge: button(),
        labelMedium: label(),
      );
}
