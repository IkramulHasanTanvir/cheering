import 'package:cheering/core/l10n/l10n.dart';
import 'package:cheering/features/food/domain/entities/restaurants_query.dart';

/// A quick filter chip on restaurant lists.
class FilterData {
  const FilterData({required this.label, required this.params});

  final String Function(AppLocalizations l10n) label;
  final RestaurantsQuery params;

  static final filters = [
    FilterData(
      label: (l) => l.under,
      params: const RestaurantsQuery(maxDeliveryFee: 300),
    ),
    FilterData(
      label: (l) => l.rating,
      params: const RestaurantsQuery(minRating: 4),
    ),
    FilterData(
      label: (l) => l.fastest,
      params: const RestaurantsQuery(sort: 'prep_time'),
    ),
  ];
}
