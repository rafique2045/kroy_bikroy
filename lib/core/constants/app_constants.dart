/// Asset path constants matching exported Figma SVG icons and images.
class AppAssets {
  AppAssets._();

  static const String iconArrow = 'assets/icons/arrow.svg';
  static const String iconCheck = 'assets/icons/check.svg';
  static const String iconClock = 'assets/icons/clock.svg';
  static const String iconClose = 'assets/icons/close.svg';
  static const String iconDown = 'assets/icons/down.svg';
  static const String iconEye = 'assets/icons/eye.svg';
  static const String iconGrid = 'assets/icons/grid.svg';
  static const String iconLock = 'assets/icons/lock.svg';
  static const String iconMail = 'assets/icons/mail.svg';
  static const String iconMinus = 'assets/icons/minus.svg';
  static const String iconOrders = 'assets/icons/orders.svg';
  static const String iconPlus = 'assets/icons/plus.svg';
  static const String iconProfile = 'assets/icons/profile.svg';
  static const String iconRight = 'assets/icons/right.svg';
  static const String iconSearch = 'assets/icons/search.svg';
  static const String iconSell = 'assets/icons/sell.svg';
  static const String iconShop = 'assets/icons/shop.svg';
  static const String iconUpload = 'assets/icons/upload.svg';
  static const String iconUsers = 'assets/icons/users.svg';

  static const String shopHero = 'assets/images/shop_hero.png';
}

/// Domain-level business rule constants derived from Figma and Postman docs.
class BusinessConstants {
  BusinessConstants._();

  static const int minPasswordLength = 6;
  static const int minOrderQuantity = 1;
  static const int maxOrderQuantity = 100;
  static const int lowStockMin = 1;
  static const int lowStockMax = 10;
  static const int maxSearchLength = 100;
  static const int maxProductImageBytes = 2 * 1024 * 1024; // 2 MB
  static const Duration stripeCheckoutWindow = Duration(minutes: 30);
  static const List<String> allowedImageExtensions = [
    'jpg',
    'jpeg',
    'png',
    'webp',
    'gif',
  ];
}
