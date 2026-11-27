import 'package:cheering/core/l10n/l10n.dart';
import 'package:cheering/core/theme/app_theme_colors.dart';
import 'package:flutter/material.dart';

abstract final class OrderStatus {
  static (String, Color) badge(BuildContext context, String status) {
    return switch (status.toUpperCase()) {
      'PENDING' => (context.l10n.statusPending, context.colors.primary),
      'PREPARING' => (
        context.l10n.statusPreparing,
        context.colors.bgWarningSecondary,
      ),
      'READY' => (context.l10n.statusReady, context.colors.bgInfoPrimary),
      'PICKED_UP' => (
        context.l10n.statusPickedUp,
        context.colors.bgWarningSecondary,
      ),
      'DELIVERED' => (
        context.l10n.delivered,
        context.colors.bgSuccessSecondary,
      ),
      'CANCELLED' => (
        context.l10n.statusCancelled,
        context.colors.bgErrorSecondary,
      ),
      _ => (status, context.colors.primary),
    };
  }
}
