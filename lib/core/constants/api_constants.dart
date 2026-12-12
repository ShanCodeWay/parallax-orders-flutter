/// Endpoints of the Postman mock server (see README for setup).
class ApiConstants {
  ApiConstants._();

  /// Replace with your own mock server URL, with no trailing slash.
  static const String baseUrl = 'https://95251ec3-bf79-43c2-aaa0-75478441a73a.mock.pstmn.io';
static bool get isConfigured => baseUrl.isNotEmpty;
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);

  static const String stats = '/stats';
  static const String statusStats = '/status-stats';
  static const String orderCounts = '/orders/counts';

  /// [status] null means all orders, e.g. 'Partially Delivered' -> partially-delivered
  static String ordersByStatus(String? status) =>
      '/orders/by-status/${_slug(status ?? 'all')}';

  static String orderDetails(String id) => '/orders/$id';
  static String orderHistory(String id) => '/orders/$id/history';
  static String orderInvoices(String id) => '/orders/$id/invoices';
  static String orderRemarks(String id) => '/orders/$id/remarks';
  static String orderTracking(String id) => '/orders/$id/tracking';
  static String orderStatus(String id) => '/orders/$id/status';

  static String _slug(String s) => s.trim().toLowerCase().replaceAll(' ', '-');
}