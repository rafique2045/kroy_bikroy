import 'package:intl/intl.dart';

import '../config/app_config.dart';
import '../constants/app_constants.dart';

/// Formats USD currency and dates consistently with Bazaarly Figma guidelines.
class Formatters {
  Formatters._();

  static final NumberFormat _usdFormat = NumberFormat.currency(
    locale: 'en_US',
    symbol: '\$',
    decimalDigits: 2,
  );

  static final DateFormat _dateFormat = DateFormat('d MMM yyyy');

  static String usd(num amount, {bool includeCode = false}) {
    final formatted = _usdFormat.format(amount);
    return includeCode ? '$formatted USD' : formatted;
  }

  static String date(DateTime dateTime) {
    return _dateFormat.format(dateTime.toLocal());
  }

  /// Resolves relative `/uploads/products/...` paths against [AppConfig.serverUrl].
  static String resolveImageUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    final normalized = path.startsWith('/') ? path : '/$path';
    return '${AppConfig.serverUrl}$normalized';
  }
}

/// Pure Dart form field validators matching Figma and API constraints.
class AppValidators {
  AppValidators._();

  static final RegExp _emailRegex = RegExp(
    r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
  );

  static String? requiredField(String? value, {String label = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required.';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email address is required.';
    }
    if (!_emailRegex.hasMatch(value.trim())) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required.';
    }
    if (value.length < BusinessConstants.minPasswordLength) {
      return 'Use at least ${BusinessConstants.minPasswordLength} characters.';
    }
    return null;
  }

  static String? price(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Price is required.';
    }
    final parsed = double.tryParse(value.trim());
    if (parsed == null || parsed < 0) {
      return 'Price must be 0 or more.';
    }
    return null;
  }

  static String? stock(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Stock quantity is required.';
    }
    final parsed = int.tryParse(value.trim());
    if (parsed == null || parsed < 0) {
      return 'Stock must be a whole number of 0 or more.';
    }
    return null;
  }
}
