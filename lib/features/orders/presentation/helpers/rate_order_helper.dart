import 'package:cheering/core/l10n/l10n.dart';

abstract final class RateOrderHelper {
  /// Quick tags a customer can pick when rating, in the current language.
  static List<String> tags(AppLocalizations l10n) => [
    l10n.tagGreatTaste,
    l10n.tagFastDelivery,
    l10n.tagGoodPackaging,
    l10n.tagAccurateOrder,
    l10n.tagFriendlyRider,
  ];
  static int calculateDeliveryMinutes(
    DateTime? placedAt,
    DateTime? deliveredAt,
  ) {
    if (placedAt == null || deliveredAt == null) return 0;
    final diff = deliveredAt.difference(placedAt);
    return diff.inMinutes > 0 ? diff.inMinutes : 0;
  }
}
