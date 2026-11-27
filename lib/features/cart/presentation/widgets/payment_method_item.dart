import 'package:cheering/core/l10n/l10n.dart';
import 'package:cheering/core/utils/assets/assets.gen.dart';
import 'package:cheering/features/payments/payments.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PaymentMethodItem {
  const PaymentMethodItem({
    required this.title,
    required this.subtitle,
    required this.backendValue,
    required this.icon,
  });
  final String Function(AppLocalizations l10n) title;
  final String Function(AppLocalizations l10n) subtitle;
  final String backendValue;
  final Widget icon;

  static PaymentMethodItem? byValue(String value) {
    for (final item in options) {
      if (item.backendValue == value) return item;
    }
    return null;
  }

  static List<PaymentMethodItem> options = [
    PaymentMethodItem(
      title: (l) => l.cashOnDelivery,
      subtitle: (l) => l.payWhenYourOrderArrives,
      backendValue: PaymentMethods.cash,
      icon: Assets.images.cash.image(height: 24.w, width: 24.w),
    ),
    // bKash, Nagad, Rocket and cards: the customer picks one on EPS's page.
    PaymentMethodItem(
      title: (l) => l.payOnline,
      subtitle: (l) => l.payOnlineSubtitle,
      backendValue: PaymentMethods.online,
      icon: Assets.icons.profilePayment.svg(height: 24.w, width: 24.w),
    ),
  ];
}
