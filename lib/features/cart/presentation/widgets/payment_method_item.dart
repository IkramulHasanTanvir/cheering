import 'package:cheering/core/l10n/l10n.dart';
import 'package:cheering/core/utils/assets/assets.gen.dart';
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
      backendValue: 'COD',
      icon: Assets.images.cash.image(height: 24.w, width: 24.w),
    ),
    // PaymentMethodItem(
    //   title: 'bKash',
    //   subtitle: '01XXX-XXXXXX',
    //   backendValue: 'BKASH',
    //   icon: Assets.icons.bikash.svg(),
    // ),
    // PaymentMethodItem(
    //   title: 'Visa/Mastercard',
    //   subtitle: 'Visa •••• 4242',
    //   backendValue: 'CARD',
    //   icon: Assets.icons.visa.svg(),
    // ),
  ];
}
