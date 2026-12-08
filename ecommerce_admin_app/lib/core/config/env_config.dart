/// Environment configuration for local and production environments
class EnvConfig {
  static const String environment = String.fromEnvironment(
    'ENV',
    defaultValue: 'local',
  );

  static bool get isProduction => environment == 'production';

  // API Base URL — selected by the ENV dart-define, never a manual code edit.
  // Build production with:  flutter build web --dart-define=ENV=production
  // Override the host with:  --dart-define=API_BASE_URL=https://api.yourdomain.com/api
  static String get apiBaseUrl {
    const override = String.fromEnvironment('API_BASE_URL', defaultValue: '');
    if (override.isNotEmpty) return override;
    if (isProduction) {
      return 'https://smscashews.in/api';
    }
    // return 'http://localhost:5000/api'; // Local backend API (use adb reverse tcp:5000 tcp:5000)
    return 'https://smscashews.in/api'; // Live production API
  }

  // Category Endpoints
  static String get createCategoryEndpoint => '$apiBaseUrl/category/create';
  static String get listCategoriesEndpoint => '$apiBaseUrl/category/list';

  // Product Endpoints (for future use)
  static String get createProductEndpoint => '$apiBaseUrl/product/create';
  static String get listProductsEndpoint => '$apiBaseUrl/product/list';

  // Order Endpoints (Admin)
  static String get allOrdersEndpoint => '$apiBaseUrl/order/admin/all';
  static String get searchOrdersEndpoint => '$apiBaseUrl/order/admin/search';
  static String get filterOrdersEndpoint => '$apiBaseUrl/order/admin/filter';
  static String get orderStatsEndpoint => '$apiBaseUrl/order/admin/stats';
  static String get updateOrderStatusEndpoint => '$apiBaseUrl/order/admin';
  static String get getOrderDetailsEndpoint => '$apiBaseUrl/order';

  // Customer Endpoints (for future use)
  static String get listCustomersEndpoint => '$apiBaseUrl/customer/list';

  // Notification Endpoints (for future use)
  static String get listNotificationsEndpoint =>
      '$apiBaseUrl/notification/list';

  // API Timeout (in seconds)
  static const int apiTimeout = 30;

  // Debugging — OFF in production so request/response bodies (customer PII)
  // are never logged to the browser console.
  static bool get enableLogging => !isProduction;

  static void printConfig() {
    print('=== Environment Configuration ===');
    print('Environment: $environment');
    print('API Base URL: $apiBaseUrl');
    print('API Timeout: ${apiTimeout}s');
    print('Logging Enabled: $enableLogging');
    print('===================================');
  }
}
