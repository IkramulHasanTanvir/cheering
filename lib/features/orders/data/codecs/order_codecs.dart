import 'package:cheering/core/cache/json_codec.dart';
import 'package:cheering/core/utils/json_read.dart';
import 'package:cheering/features/orders/domain/entities/order.dart';
import 'package:cheering/shared/delivery/rider.dart';

/// JSON mapping for the orders API and its cache.
abstract final class OrderCodecs {
  static const order = JsonCodec<Order>(decode: _order, encode: _orderJson);

  static const detail = JsonCodec<OrderDetail>(
    decode: _detail,
    encode: _detailJson,
  );

  static final list = order.list;

  static Order _order(Map<String, dynamic> json) => Order(
    id: json.string('id'),
    orderNumber: json.integer('order_number'),
    status: json.string('status', 'PENDING'),
    restaurantId: json.string('restaurant_id'),
    restaurantName: json.string('restaurant_name'),
    restaurantLogoUrl: json.stringOrNull('restaurant_logo_url'),
    itemCount: json.integer('item_count'),
    grandTotal: json.number('grand_total'),
    paymentMethod: json.string('payment_method'),
    paymentStatus: json.string('payment_status'),
    placedAt: json.date('placed_at')?.toLocal(),
    deliveredAt: json.date('delivered_at')?.toLocal(),
    scheduledFor: json.date('scheduled_for')?.toLocal(),
    estimatedDeliveryAt: json.date('estimated_delivery_at')?.toLocal(),
    canReview: json.flag('can_review'),
    canCancel: json.flag('can_cancel'),
    rider: _rider(json),
  );

  static OrderDetail _detail(Map<String, dynamic> json) {
    final summary = _order(json);
    return OrderDetail(
      id: summary.id,
      orderNumber: summary.orderNumber,
      status: summary.status,
      restaurantId: summary.restaurantId,
      restaurantName: summary.restaurantName,
      restaurantLogoUrl: summary.restaurantLogoUrl,
      itemCount: summary.itemCount,
      grandTotal: summary.grandTotal,
      paymentMethod: summary.paymentMethod,
      paymentStatus: summary.paymentStatus,
      placedAt: summary.placedAt,
      deliveredAt: summary.deliveredAt,
      scheduledFor: summary.scheduledFor,
      estimatedDeliveryAt: summary.estimatedDeliveryAt,
      canReview: summary.canReview,
      canCancel: summary.canCancel,
      rider: summary.rider,
      items: json.list('items', _item),
      itemTotal: json.number('item_total'),
      deliveryFee: json.number('delivery_fee'),
      packagingFee: json.number('packaging_fee'),
      taxAmount: json.number('tax_amount'),
      platformFee: json.number('platform_fee'),
      discount: json.number('discount'),
      tip: json.number('tip'),
      deliveryAddressText: json.string('delivery_address_text'),
      deliveryLatitude: json.numberOrNull('delivery_latitude'),
      deliveryLongitude: json.numberOrNull('delivery_longitude'),
      deliveryContactPhone: json.stringOrNull('delivery_contact_phone'),
      specialInstructions: json.stringOrNull('special_instructions'),
      cancellationReason: json.stringOrNull('cancellation_reason'),
      // An entry without a valid time cannot be placed on the timeline.
      timeline: [
        for (final entry in json.list('timeline', (e) => e))
          if (entry.date('at') case final at?)
            OrderTimelineEntry(
              status: entry.string('status'),
              at: at.toLocal(),
              note: entry.string('note'),
            ),
      ],
    );
  }

  static Rider? _rider(Map<String, dynamic> json) =>
      switch (json.object('rider')) {
        final rider? => Rider.codec.decode(rider),
        null => null,
      };

  static OrderItem _item(Map<String, dynamic> json) => OrderItem(
    id: json.string('id'),
    menuItemId: json.string('menu_item_id'),
    name: json.string('name'),
    quantity: json.integer('quantity', 1),
    unitPrice: json.number('unit_price'),
    addOnsTotal: json.number('add_ons_total'),
    lineTotal: json.number('line_total'),
    variantName: json.stringOrNull('variant_name'),
    addOnNames: json.strings('add_on_names'),
    imageUrl: json.stringOrNull('image_url'),
    notes: json.stringOrNull('notes'),
  );

  static String? _time(DateTime? value) => value?.toUtc().toIso8601String();

  static Map<String, dynamic> _orderJson(Order o) => {
    'id': o.id,
    'order_number': o.orderNumber,
    'status': o.status,
    'restaurant_id': o.restaurantId,
    'restaurant_name': o.restaurantName,
    'restaurant_logo_url': o.restaurantLogoUrl,
    'item_count': o.itemCount,
    'grand_total': o.grandTotal,
    'payment_method': o.paymentMethod,
    'payment_status': o.paymentStatus,
    'placed_at': _time(o.placedAt),
    'delivered_at': _time(o.deliveredAt),
    'scheduled_for': _time(o.scheduledFor),
    'estimated_delivery_at': _time(o.estimatedDeliveryAt),
    'can_review': o.canReview,
    'can_cancel': o.canCancel,
    // Previously the Rider object itself was written here, which JSON
    // encoding cannot handle.
    if (o.rider case final rider?) 'rider': Rider.codec.encode(rider),
  };

  static Map<String, dynamic> _detailJson(OrderDetail d) => {
    ..._orderJson(d),
    'items': [
      for (final i in d.items)
        {
          'id': i.id,
          'menu_item_id': i.menuItemId,
          'name': i.name,
          'quantity': i.quantity,
          'unit_price': i.unitPrice,
          'add_ons_total': i.addOnsTotal,
          'line_total': i.lineTotal,
          'variant_name': i.variantName,
          'add_on_names': i.addOnNames,
          'image_url': i.imageUrl,
          'notes': i.notes,
        },
    ],
    'item_total': d.itemTotal,
    'delivery_fee': d.deliveryFee,
    'packaging_fee': d.packagingFee,
    'tax_amount': d.taxAmount,
    'platform_fee': d.platformFee,
    'discount': d.discount,
    'tip': d.tip,
    'delivery_address_text': d.deliveryAddressText,
    'delivery_latitude': d.deliveryLatitude,
    'delivery_longitude': d.deliveryLongitude,
    'delivery_contact_phone': d.deliveryContactPhone,
    'special_instructions': d.specialInstructions,
    'cancellation_reason': d.cancellationReason,
    'timeline': [
      for (final t in d.timeline)
        {'status': t.status, 'at': _time(t.at), 'note': t.note},
    ],
  };
}
