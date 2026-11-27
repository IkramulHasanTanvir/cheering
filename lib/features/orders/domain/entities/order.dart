import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import 'package:cheering/shared/delivery/rider.dart';

/// An order as shown in the order list.
/// `base`: extended by [OrderDetail] only, never implemented.
@immutable
base class Order extends Equatable {
  const Order({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.restaurantId,
    required this.restaurantName,
    this.restaurantLogoUrl,
    this.itemCount = 0,
    this.grandTotal = 0,
    this.paymentMethod = '',
    this.paymentStatus = '',
    this.placedAt,
    this.deliveredAt,
    this.scheduledFor,
    this.estimatedDeliveryAt,
    this.canReview = false,
    this.canCancel = false,
    this.rider,
  });

  final String id;
  final int orderNumber;
  final String status;
  final String restaurantId;
  final String restaurantName;
  final String? restaurantLogoUrl;
  final int itemCount;
  final double grandTotal;
  final String paymentMethod;
  final String paymentStatus;
  final DateTime? placedAt;
  final DateTime? deliveredAt;
  final DateTime? scheduledFor;
  final DateTime? estimatedDeliveryAt;
  final bool canReview;
  final bool canCancel;
  final Rider? rider;

  @override
  List<Object?> get props => [
    id,
    orderNumber,
    status,
    restaurantId,
    restaurantName,
    restaurantLogoUrl,
    itemCount,
    grandTotal,
    paymentMethod,
    paymentStatus,
    placedAt,
    deliveredAt,
    scheduledFor,
    estimatedDeliveryAt,
    canReview,
    canCancel,
    rider,
  ];
}

/// An order with its items, bill, delivery details and status history.
@immutable
final class OrderDetail extends Order {
  const OrderDetail({
    required super.id,
    required super.orderNumber,
    required super.status,
    required super.restaurantId,
    required super.restaurantName,
    super.restaurantLogoUrl,
    super.itemCount,
    super.grandTotal,
    super.paymentMethod,
    super.paymentStatus,
    super.placedAt,
    super.deliveredAt,
    super.scheduledFor,
    super.estimatedDeliveryAt,
    super.canReview,
    super.canCancel,
    super.rider,
    this.items = const [],
    this.itemTotal = 0,
    this.deliveryFee = 0,
    this.packagingFee = 0,
    this.taxAmount = 0,
    this.platformFee = 0,
    this.discount = 0,
    this.tip = 0,
    this.deliveryAddressText = '',
    this.deliveryLatitude,
    this.deliveryLongitude,
    this.deliveryContactPhone,
    this.specialInstructions,
    this.cancellationReason,
    this.timeline = const [],
  });

  final List<OrderItem> items;
  final double itemTotal;
  final double deliveryFee;
  final double packagingFee;
  final double taxAmount;
  final double platformFee;
  final double discount;
  final double tip;
  final String deliveryAddressText;
  final double? deliveryLatitude;
  final double? deliveryLongitude;
  final String? deliveryContactPhone;
  final String? specialInstructions;
  final String? cancellationReason;
  final List<OrderTimelineEntry> timeline;

  @override
  List<Object?> get props => [
    ...super.props,
    items,
    itemTotal,
    deliveryFee,
    packagingFee,
    taxAmount,
    platformFee,
    discount,
    tip,
    deliveryAddressText,
    deliveryLatitude,
    deliveryLongitude,
    deliveryContactPhone,
    specialInstructions,
    cancellationReason,
    timeline,
  ];
}

@immutable
final class OrderItem extends Equatable {
  const OrderItem({
    required this.id,
    required this.menuItemId,
    required this.name,
    this.quantity = 1,
    this.unitPrice = 0,
    this.addOnsTotal = 0,
    this.lineTotal = 0,
    this.variantName,
    this.addOnNames = const [],
    this.imageUrl,
    this.notes,
  });

  final String id;
  final String menuItemId;
  final String name;
  final int quantity;
  final double unitPrice;
  final double addOnsTotal;
  final double lineTotal;
  final String? variantName;
  final List<String> addOnNames;
  final String? imageUrl;
  final String? notes;

  @override
  List<Object?> get props => [
    id,
    menuItemId,
    name,
    quantity,
    unitPrice,
    addOnsTotal,
    lineTotal,
    variantName,
    addOnNames,
    imageUrl,
    notes,
  ];
}

/// One step of the order's status history.
@immutable
final class OrderTimelineEntry extends Equatable {
  const OrderTimelineEntry({
    required this.status,
    required this.at,
    this.note = '',
  });

  final String status;
  final DateTime at;
  final String note;

  @override
  List<Object?> get props => [status, at, note];
}
