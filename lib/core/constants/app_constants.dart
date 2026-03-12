class AppConstants {
  AppConstants._();

  // API
  static const String baseUrl = 'https://dummyjson.com';
  static const String productsEndpoint = '/products?limit=50&skip=0';
  static const String searchEndpoint = '/products/search?q=';
  static const String categoryEndpoint = '/products/category/';

  // Hive Boxes
  static const String settingsBox = 'settings_box';
  static const String favoritesBox = 'favorites_box';
  static const String cartBox = 'cart_box';
  static const String compareBox = 'compare_box';

  // Hive Keys
  static const String themeKey = 'is_dark_theme';

  // UI
  static const double borderRadius = 20.0;
  static const double cardRadius = 16.0;
  static const double smallRadius = 10.0;
  static const double pagePadding = 20.0;

  // Compare
  static const int maxCompareItems = 3;
}
