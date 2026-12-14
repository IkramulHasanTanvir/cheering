import 'package:cheering/core/di/service_locator.dart';
import 'package:cheering/core/router/app_router.dart';
import 'package:cheering/core/router/route_args.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/storage/in_app_message_storage.dart';
import 'package:cheering/features/food/domain/entities/restaurant_query_params.dart';
import 'package:cheering/features/in_app_messages/domain/entities/in_app_message_entity.dart';
import 'package:cheering/features/in_app_messages/domain/usecases/get_in_app_messages_usecase.dart';
import 'package:cheering/features/in_app_messages/presentation/widgets/in_app_message_dialog.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Shows the live in-app messages in one auto-sliding card, once per launch.
abstract final class InAppMessagePresenter {
  static bool _hasShown = false;

  static Future<void> show(BuildContext context) async {
    if (_hasShown) return;
    _hasShown = true;

    final List<InAppMessageEntity> messages;
    try {
      messages = await getIt<GetInAppMessagesUseCase>()();
    } catch (_) {
      return;
    }

    final due = messages.where(_isDue).toList();
    if (due.isEmpty || !context.mounted) return;

    for (final message in due) {
      await InAppMessageStorage.markShown(message.id);
    }
    if (!context.mounted) return;

    final tapped = await InAppMessageDialog.show(context, due);
    if (tapped != null) _openAction(tapped);
  }

  static bool _isDue(InAppMessageEntity message) {
    final endsAt = message.endsAt;
    if (endsAt != null && endsAt.isBefore(DateTime.now())) return false;

    final lastShown = InAppMessageStorage.lastShown(message.id);
    if (lastShown == null) return true;

    return switch (message.frequency) {
      InAppMessageFrequency.once => false,
      InAppMessageFrequency.daily => !DateUtils.isSameDay(
        lastShown,
        DateTime.now(),
      ),
      InAppMessageFrequency.everyLaunch => true,
    };
  }

  static void _openAction(InAppMessageEntity message) {
    final value = message.actionValue;
    if (value == null || value.isEmpty) return;

    switch (message.actionType) {
      case 'RESTAURANT':
        AppRouter.router.push(RoutePaths.storeDetails(value));
      case 'CATEGORY':
        AppRouter.router.push(
          RoutePaths.restaurantList,
          extra: RestaurantListArgs(
            title: message.title,
            params: RestaurantQueryParams(category: value),
          ),
        );
      case 'URL':
        final uri = Uri.tryParse(value);
        if (uri != null) launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
