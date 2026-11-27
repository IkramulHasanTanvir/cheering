import 'package:uuid/uuid.dart';

import 'package:cheering/core/config/api_endpoints.dart';
import 'package:cheering/core/network/api_result.dart';
import 'package:cheering/core/network/i_api_client.dart';
import 'package:cheering/core/utils/json_read.dart';
import 'package:cheering/features/orders/data/codecs/order_codecs.dart';
import 'package:cheering/features/orders/domain/entities/order.dart';
import 'package:cheering/features/orders/domain/entities/order_requests.dart';
import 'package:cheering/features/orders/data/codecs/orders_query_params.dart';

final class OrdersRemoteSource {
  const OrdersRemoteSource(this._client);

  final IApiClient _client;

  Future<ApiResult<OrderDetail>> place(NewOrder order) => _client.post(
    ApiEndpoints.orders,
    body: {
      'payment_method': order.paymentMethod,
      'address_id': order.addressId,
      if (order.promoCode case final code? when code.isNotEmpty)
        'promo_code': code,
      'tip': ?order.tip,
      if (order.deliveryType case final type? when type.isNotEmpty)
        'delivery_type': type,
      'special_instructions': ?order.specialInstructions,
      'scheduled_for': ?order.scheduledFor?.toUtc().toIso8601String(),
    },
    // Lets the server recognise a retry of the same request.
    headers: {'Idempotency-Key': const Uuid().v4()},
    fromJson: (json) => OrderCodecs.detail.decode(_data(json)),
  );

  Future<ApiResult<List<Order>>> list(OrdersQuery query) => _client.get(
    ApiEndpoints.orders,
    queryParameters: query.toMap(),
    fromJson: (json) =>
        (json as Map<String, dynamic>).list('data', OrderCodecs.order.decode),
  );

  Future<ApiResult<OrderDetail>> details(String orderId) => _client.get(
    ApiEndpoints.orderDetails(orderId),
    fromJson: (json) => OrderCodecs.detail.decode(_data(json)),
  );

  Future<ApiResult<void>> cancel(String orderId, String reason) => _client.post(
    ApiEndpoints.cancelOrder(orderId),
    body: {'reason': reason},
    fromJson: (_) {},
  );

  Future<ApiResult<void>> review(OrderReview review) => _client.post(
    ApiEndpoints.orderReviews(review.orderId),
    body: {
      'restaurant_rating': review.restaurantRating,
      'rider_rating': ?review.riderRating,
      if (review.comment?.trim() case final comment? when comment.isNotEmpty)
        'comment': comment,
    },
    fromJson: (_) {},
  );

  static Map<String, dynamic> _data(dynamic json) =>
      (json as Map<String, dynamic>).object('data') ?? const {};
}
