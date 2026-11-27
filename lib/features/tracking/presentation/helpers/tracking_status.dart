import 'package:cheering/core/l10n/l10n.dart';
import 'package:cheering/core/utils/assets/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:cheering/features/tracking/domain/entities/order_tracking.dart';

class TrackingStep {
  const TrackingStep({
    required this.status,
    required this.title,
    required this.icon,
  });
  final String status;
  final String Function(AppLocalizations l10n) title;
  final Widget icon;
}

abstract final class TrackingStatus {
  static const pending = 'PENDING';
  static const preparing = 'PREPARING';
  static const ready = 'READY';
  static const outForDelivery = 'OUT_FOR_DELIVERY';
  static const delivered = 'DELIVERED';

  static final steps = [
    TrackingStep(
      status: pending,
      title: (l) => l.orderPlacedTitle,
      icon: Assets.icons.statusOrder.svg(),
    ),
    TrackingStep(
      status: preparing,
      title: (l) => l.preparingYourOrder,
      icon: Assets.icons.statusPerpating.svg(),
    ),
    TrackingStep(
      status: outForDelivery,
      title: (l) => l.riderPickedUpOrder,
      icon: Assets.icons.statusRider.svg(),
    ),
    TrackingStep(
      status: delivered,
      title: (l) => l.delivered,
      icon: Icon(Icons.check, color: Colors.white, size: 20.w),
    ),
  ];

  static String normalize(String status) {
    switch (status.toUpperCase()) {
      case 'PICKED_UP':
      case 'ON_THE_WAY':
      case 'OUT_FOR_DELIVERY':
        return outForDelivery;
      default:
        return status.toUpperCase();
    }
  }

  static int progressIndex(String status) {
    switch (normalize(status)) {
      case pending:
        return 0;
      case preparing:
      case ready:
        return 1;
      case outForDelivery:
        return 2;
      case delivered:
        return 3;
      default:
        return 0;
    }
  }

  static String title(OrderTracking tracking, AppLocalizations l10n) {
    if (normalize(tracking.status) == delivered) return l10n.delivered;
    if (tracking.rider != null) {
      final minutes = tracking.etaMinutes;
      if (minutes != null && minutes > 0) {
        return l10n.arrivingSoon;
      }
      return l10n.onTheWay;
    }
    return switch (normalize(tracking.status)) {
      pending => l10n.orderPlacedTitle,
      preparing => l10n.preparingYourOrder,
      ready => l10n.yourOrderIsReady,
      outForDelivery => l10n.onTheWay,
      _ => l10n.orderUpdate,
    };
  }

  static String subtitle(OrderTracking tracking, AppLocalizations l10n) {
    return switch (normalize(tracking.status)) {
      pending => l10n.restaurantReceivedOrder(tracking.restaurantName),
      preparing => l10n.restaurantPreparingOrder(tracking.restaurantName),
      ready => l10n.trackingReadyMessage,
      outForDelivery => l10n.trackingOnTheWayMessage,
      delivered => l10n.trackingDeliveredMessage,
      _ => l10n.trackingUpdatingMessage,
    };
  }

  static DateTime? timeForStep(
    String stepStatus,
    List<TrackingTimelineEntry> timeline,
  ) {
    final aliases = switch (stepStatus) {
      outForDelivery => const ['OUT_FOR_DELIVERY', 'PICKED_UP', 'ON_THE_WAY'],
      _ => [stepStatus],
    };

    for (final item in timeline) {
      if (aliases.contains(item.status.toUpperCase())) return item.at;
    }
    return null;
  }
}
