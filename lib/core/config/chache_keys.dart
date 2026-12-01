class CacheKeys {
  CacheKeys._();

  static const String profile = 'profile_data';
  static const String addresses = 'addresses_data';
  static String homeFeed({double? lat, double? lng}) =>
      'home_feed_${_q({'lat': lat, 'lng': lng})}';
  static const String categories = 'categories_data';
  static String restaurants(Map<String, dynamic> query) =>
      'restaurants_${_q(query)}';
  static String reels(Map<String, dynamic> query) => 'reels_${_q(query)}';
  static const String cart = 'cart_data';
  static String checkoutSummary(Map<String, dynamic> query) =>
      'checkout_summary_${_q(query)}';
  static const String ordersPrefix = 'orders_';
  static String orders(Map<String, dynamic> query) =>
      '$ordersPrefix${_q(query)}';
  static String orderMessages(String orderId) => 'order_messages_$orderId';
  static const String favorites = 'favorites_data';

  /// Builds a stable key from a query map. `Map.hashCode` is identity-based,
  /// so it can't be used. Doubles are rounded (~100 m) so GPS jitter doesn't
  /// produce a new key on every call.
  static String _q(Map<String, dynamic> query) {
    final entries = query.entries.where((e) => e.value != null).toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    return entries.map((e) {
      final v = e.value;
      return '${e.key}=${v is double ? v.toStringAsFixed(3) : v}';
    }).join('&');
  }
}
