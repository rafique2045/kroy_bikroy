import 'package:flutter/material.dart';

/// Bazaarly corner radius tokens from `03 — Bazaarly App` (`33:34`).
class AppRadii {
  AppRadii._();

  static const double r12 = 12;
  static const double r14 = 14;
  static const double r16 = 16;
  static const double r20 = 20;
  static const double r32 = 32;
  static const double pill = 99;

  static final BorderRadius radius12 = BorderRadius.circular(r12);
  static final BorderRadius radius14 = BorderRadius.circular(r14);
  static final BorderRadius radius16 = BorderRadius.circular(r16);
  static final BorderRadius radius20 = BorderRadius.circular(r20);
  static final BorderRadius radius32 = BorderRadius.circular(r32);
  static final BorderRadius radiusPill = BorderRadius.circular(pill);
}

/// Bazaarly spacing scale tokens based on an 8pt grid (`Space/*`).
class AppSpacing {
  AppSpacing._();

  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s14 = 14;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;

  static const double screenHorizontal = 24;
  static const double gridGutter = 14;
  static const double gridRowGap = 12;
  static const double buttonHeight = 52;
  static const double inputHeight = 52;
  static const double bottomNavHeight = 56;
}
