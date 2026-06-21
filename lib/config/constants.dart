class ApiConstants {
  // Change this to your machine's IP for real device testing
  static const String baseUrl = 'http://192.168.100.144:5000/api';

  // Auth
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String forgotPassword = '/auth/forgot-password';

  // Products
  static const String products = '/products';
  static const String searchProducts = '/products/search';
  static String productsByCategory(String catId) => '/products/category/$catId';
  static String productDetail(String id) => '/products/$id';

  // Categories
  static const String categories = '/categories';

  // Cart
  static const String cart = '/cart';
  static String cartItem(String itemId) => '/cart/$itemId';
  static const String clearCart = '/cart/clear';

  // Orders
  static const String orders = '/orders';
  static String orderDetail(String id) => '/orders/$id';
  static String cancelOrder(String id) => '/orders/$id/cancel';

  // User
  static const String profile = '/users/profile';
  static const String addresses = '/users/address';
  static String deleteAddress(String id) => '/users/address/$id';
  static const String wishlist = '/users/wishlist';

  // Reviews
  static const String reviews = '/reviews';
  static String productReviews(String productId) => '/reviews/$productId';

  // Payment
  static const String paymentConfig = '/payment/config';
  static const String createPaymentIntent = '/payment/create-intent';

  // Admin
  static const String adminDashboard = '/admin/dashboard';
  static const String adminProducts = '/admin/products';
  static String adminProductUpdate(String id) => '/admin/products/$id';
  static const String adminCategories = '/admin/categories';
  static String adminCategoryUpdate(String id) => '/admin/categories/$id';
  static const String adminOrders = '/admin/orders';
  static String adminOrderStatus(String id) => '/admin/orders/$id/status';
  static const String adminUsers = '/admin/users';
}
