import 'package:cheering/core/config/api_endpoints.dart';
import 'package:cheering/core/network/api_result.dart';
import 'package:cheering/core/network/i_api_client.dart';
import 'package:cheering/core/utils/json_read.dart';
import 'package:cheering/features/cart/data/codecs/cart_codecs.dart';
import 'package:cheering/features/cart/domain/entities/cart.dart';
import 'package:cheering/features/cart/domain/entities/cart_requests.dart';
import 'package:cheering/features/cart/domain/entities/checkout_summary.dart';

final class CartRemoteSource {
  const CartRemoteSource(this._client);

  final IApiClient _client;

  Future<ApiResult<Cart>> getCart() =>
      _client.get(ApiEndpoints.cart, fromJson: _cart);

  Future<ApiResult<Cart>> addItem(AddCartItem item) => _client.post(
    ApiEndpoints.cartItems,
    body: _addItemBody(item),
    fromJson: _cart,
  );

  Future<ApiResult<Cart>> setItemQuantity(
    String lineId,
    int quantity, {
    String? notes,
  }) => _client.patch(
    ApiEndpoints.cartItem(lineId),
    body: {'quantity': quantity, 'notes': ?notes},
    fromJson: _cart,
  );

  /// The server may answer a delete with the updated cart or without one;
  /// `null` means "fetch the cart again".
  Future<ApiResult<Cart?>> removeItem(String lineId) => _client.delete<Cart?>(
    ApiEndpoints.cartItem(lineId),
    fromJson: (json) => switch ((json as Map<String, dynamic>).object('data')) {
      final data? => CartCodecs.cart.decode(data),
      null => null,
    },
  );

  Future<ApiResult<CheckoutSummary>> checkoutSummary(CheckoutQuery query) =>
      _client.get(
        ApiEndpoints.checkoutSummary,
        queryParameters: {
          'address_id': query.addressId,
          'delivery_type': query.deliveryType,
          // Whole amounts are sent as integers, as the API expects.
          'tip': query.tip == query.tip.roundToDouble()
              ? query.tip.toInt()
              : query.tip,
          if (query.promoCode case final code? when code.isNotEmpty)
            'promo_code': code,
        },
        fromJson: (json) => CartCodecs.checkoutSummary.decode(_data(json)),
      );

  static Cart _cart(dynamic json) => CartCodecs.cart.decode(_data(json));

  static Map<String, dynamic> _data(dynamic json) =>
      (json as Map<String, dynamic>).object('data') ?? const {};

  static Map<String, dynamic> _addItemBody(AddCartItem item) => {
    'menu_item_id': item.menuItemId,
    'variant_id': ?item.variantId,
    if (item.addOns case final addOns? when addOns.isNotEmpty)
      'add_ons': [
        for (final a in addOns)
          {'add_on_id': a.addOnId, 'quantity': a.quantity},
      ]
    else
      'add_on_ids': item.addOnIds,
    'quantity': item.quantity,
    'mode': ?item.mode?.name,
    'notes': ?item.notes,
  };
}
