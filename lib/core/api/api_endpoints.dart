class ApiEndpoints {
  static const String baseUrl = 'http://192.168.1.8:8000/api/v1';

  // Auth
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String pinLogin = '/auth/pin-login';
  static const String refresh = '/auth/refresh';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';

  // Tenant
  static const String tenant = '/tenant';

  // Employees
  static const String employees = '/employees';
  static String employee(int id) => '/employees/$id';

  // Categories
  static const String categories = '/categories';
  static String category(int id) => '/categories/$id';

  // Products
  static const String products = '/products';
  static const String pricelist = '/products/pricelist';
  static const String lowStock = '/products/low-stock';
  static String product(int id) => '/products/$id';

  // Sales
  static const String sales = '/sales';
  static String sale(int id) => '/sales/$id';
  static String voidSale(int id) => '/sales/$id/void';

  // Expenses
  static const String expenses = '/expenses';
  static String expense(int id) => '/expenses/$id';

  // Inventory
  static const String inventory = '/inventory';
  static const String inventoryAdjust = '/inventory/adjust';

  // Dashboard
  static const String dashboardSummary = '/dashboard/summary';
  static const String salesReport = '/dashboard/sales-report';
  static const String expenseReport = '/dashboard/expense-report';
  static const String topProducts = '/dashboard/top-products';
}
