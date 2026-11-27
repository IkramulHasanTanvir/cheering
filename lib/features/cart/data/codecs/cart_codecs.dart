import 'package:cheering/core/cache/json_codec.dart';
import 'package:cheering/core/utils/json_read.dart';
import 'package:cheering/features/cart/domain/entities/cart.dart';
import 'package:cheering/features/cart/domain/entities/checkout_summary.dart';
import 'package:cheering/features/food/food_data.dart';

/// JSON mapping for the cart API. Used for responses and for the cache.
abstract final class CartCodecs {
  static const cart = JsonCodec<Cart>(decode: _cart, encode: _cartJson);

  static const checkoutSummary = JsonCodec<CheckoutSummary>(
    decode: _summary,
    encode: _summaryJson,
  );

  // ── Cart ───────────────────────────────────────────────────────────────────

  static Cart _cart(Map<String, dynamic> json) => Cart(
    id: json.stringOrNull('id'),
    restaurantId: json.stringOrNull('restaurant_id'),
    restaurantName: json.stringOrNull('restaurant_name'),
    restaurantIsOpen: json.flag('restaurant_is_open'),
    items: json.list('items', _item),
    itemTotal: json.number('item_total'),
    itemCount: json.integer('item_count'),
    minOrderAmount: json.number('min_order_amount'),
    meetsMinimum: json.flag('meets_minimum'),
    promotions: json.list('promotions', FoodCodecs.promotion.decode),
  );

  static Map<String, dynamic> _cartJson(Cart cart) => {
    'id': cart.id,
    'restaurant_id': cart.restaurantId,
    'restaurant_name': cart.restaurantName,
    'restaurant_is_open': cart.restaurantIsOpen,
    'items': [for (final item in cart.items) _itemJson(item)],
    'item_total': cart.itemTotal,
    'item_count': cart.itemCount,
    'min_order_amount': cart.minOrderAmount,
    'meets_minimum': cart.meetsMinimum,
    'promotions': [
      for (final promotion in cart.promotions)
        FoodCodecs.promotion.encode(promotion),
    ],
  };

  static CartItem _item(Map<String, dynamic> json) {
    final addOns = json.list('add_ons', _addOn);
    final addOnIds = json.strings('add_on_ids');
    final addOnNames = json.strings('add_on_names');
    return CartItem(
      lineId: json.stringOrNull('id') ?? json.string('line_id'),
      menuItemId: json.string('menu_item_id'),
      name: json.string('name'),
      imageUrl: json.stringOrNull('image_url'),
      quantity: json.integer('quantity', 1),
      variantId: json.stringOrNull('variant_id'),
      variantName: json.stringOrNull('variant_name'),
      addOnIds: addOnIds.isNotEmpty ? addOnIds : [for (final a in addOns) a.id],
      addOnNames: addOnNames.isNotEmpty
          ? addOnNames
          : [for (final a in addOns) a.name],
      addOns: addOns,
      unitPrice: json.number('unit_price'),
      addOnsTotal: json.number('add_ons_total'),
      lineTotal: json.number('line_total'),
      notes: json.stringOrNull('notes'),
      isAvailable: json.flag('is_available'),
    );
  }

  static Map<String, dynamic> _itemJson(CartItem item) => {
    'id': item.lineId,
    'menu_item_id': item.menuItemId,
    'name': item.name,
    'image_url': item.imageUrl,
    'quantity': item.quantity,
    'variant_id': item.variantId,
    'variant_name': item.variantName,
    'add_on_ids': item.addOnIds,
    'add_on_names': item.addOnNames,
    'add_ons': [for (final addOn in item.addOns) _addOnJson(addOn)],
    'unit_price': item.unitPrice,
    'add_ons_total': item.addOnsTotal,
    'line_total': item.lineTotal,
    'notes': item.notes,
    'is_available': item.isAvailable,
  };

  static CartAddOn _addOn(Map<String, dynamic> json) => CartAddOn(
    id: json.string('id'),
    name: json.string('name'),
    unitPrice: json.number('unit_price'),
    quantity: json.integer('quantity', 1),
  );

  static Map<String, dynamic> _addOnJson(CartAddOn addOn) => {
    'id': addOn.id,
    'name': addOn.name,
    'unit_price': addOn.unitPrice,
    'quantity': addOn.quantity,
  };

  // ── Checkout summary ───────────────────────────────────────────────────────

  static CheckoutSummary _summary(Map<String, dynamic> json) {
    final freeDelivery = json.object('free_delivery');
    return CheckoutSummary(
      itemTotal: json.number('item_total'),
      deliveryFee: json.number('delivery_fee'),
      deliveryDiscount: json.number('delivery_discount'),
      deliveryType: json.string('delivery_type', DeliveryOption.standard),
      priorityFee: json.number('priority_fee'),
      platformFee: json.number('platform_fee'),
      discount: json.number('discount'),
      tip: json.number('tip'),
      grandTotal: json.number('grand_total'),
      distanceKm: json.number('distance_km'),
      estimatedDeliveryMinutes: json.integer('estimated_delivery_minutes'),
      deliveryOptions: json.list('delivery_options', _deliveryOption),
      freeDelivery: freeDelivery == null
          ? null
          : FreeDelivery(
              title: freeDelivery.string('title'),
              minOrderAmount: freeDelivery.number('min_order_amount'),
              endsAt: freeDelivery.date('ends_at'),
            ),
      promoCode: json.stringOrNull('promo_code'),
      promoError: json.stringOrNull('promo_error'),
    );
  }

  static Map<String, dynamic> _summaryJson(CheckoutSummary s) => {
    'item_total': s.itemTotal,
    'delivery_fee': s.deliveryFee,
    'delivery_discount': s.deliveryDiscount,
    'delivery_type': s.deliveryType,
    'priority_fee': s.priorityFee,
    'platform_fee': s.platformFee,
    'discount': s.discount,
    'tip': s.tip,
    'grand_total': s.grandTotal,
    'distance_km': s.distanceKm,
    'estimated_delivery_minutes': s.estimatedDeliveryMinutes,
    'delivery_options': [
      for (final o in s.deliveryOptions)
        {
          'type': o.type,
          'label': o.label,
          'extra_fee': o.extraFee,
          'eta_min_minutes': o.etaMinMinutes,
          'eta_max_minutes': o.etaMaxMinutes,
          'is_selected': o.isSelected,
        },
    ],
    if (s.freeDelivery case final free?)
      'free_delivery': {
        'title': free.title,
        'min_order_amount': free.minOrderAmount,
        'ends_at': free.endsAt?.toIso8601String(),
      },
    'promo_code': s.promoCode,
    'promo_error': s.promoError,
  };

  static DeliveryOption _deliveryOption(Map<String, dynamic> json) =>
      DeliveryOption(
        type: json.string('type', DeliveryOption.standard),
        label: json.string('label', 'Standard'),
        extraFee: json.number('extra_fee'),
        etaMinMinutes: json.integer('eta_min_minutes'),
        etaMaxMinutes: json.integer('eta_max_minutes'),
        isSelected: json.flag('is_selected'),
      );
}
