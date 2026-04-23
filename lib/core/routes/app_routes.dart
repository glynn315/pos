class AppRoutes {
  AppRoutes._();

  static const String home = '/';
  static const String dashboard = '/dashboard';
  static const String products = '/products';

  /// Navigate to a product detail page by ID.
  /// Usage: Navigator.pushNamed(context, AppRoutes.productDetail(product.id));
  static String productDetail(int id) => '/product/$id';
}
