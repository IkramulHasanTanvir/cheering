import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/search/domain/entities/search_result.dart';
import 'package:cheering/features/search/domain/entities/search_filters.dart';
import 'package:cheering/features/search/presentation/helpers/search_result_filter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SearchFilterSheet extends StatefulWidget {
  const SearchFilterSheet({super.key, required this.initial, this.result});

  final SearchFilterSelection initial;
  final SearchResult? result;

  static Future<SearchFilterSelection?> show(
    BuildContext context, {
    required SearchFilterSelection initial,
    SearchResult? result,
  }) {
    return showModalBottomSheet<SearchFilterSelection>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.colors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (context) => SearchFilterSheet(initial: initial, result: result),
    );
  }

  @override
  State<SearchFilterSheet> createState() => _SearchFilterSheetState();
}

class _SearchFilterSheetState extends State<SearchFilterSheet> {
  late SearchFilterSelection _filters;

  static final _sortOptions = <(SearchSort, String Function(AppLocalizations))>[
    (SearchSort.relevance, (l) => l.sortRelevance),
    (SearchSort.priceLowToHigh, (l) => l.sortPriceLowToHigh),
    (SearchSort.rating, (l) => l.sortRating),
    (SearchSort.deliveryTime, (l) => l.sortDeliveryTime),
  ];

  static final _priceOptions =
      <(SearchPriceRange, String Function(AppLocalizations))>[
        (SearchPriceRange.under200, (l) => l.priceUnder200),
        (SearchPriceRange.from200to500, (_) => '৳200 - ৳500'),
        (SearchPriceRange.over500, (_) => '৳500+'),
      ];

  static final _dietaryOptions =
      <(SearchDietary, String Function(AppLocalizations))>[
        (SearchDietary.healthy, (l) => l.dietHealthy),
        (SearchDietary.vegetarian, (l) => l.dietVegetarian),
        (SearchDietary.spicy, (l) => l.dietSpicy),
      ];

  @override
  void initState() {
    super.initState();
    _filters = widget.initial;
  }

  int get _resultCount {
    final result = widget.result;
    if (result == null) return 0;
    final filtered = SearchResultFilter.apply(
      result: result,
      filters: _filters,
    );
    return filtered.categories.length +
        filtered.restaurants.length +
        filtered.items.length;
  }

  @override
  Widget build(BuildContext context) {
    final buttonLabel = widget.result == null
        ? context.l10n.showResults
        : context.l10n.showResultCount(_resultCount);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 12.w, 20.w, 16.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: CustomContainer(
                width: 36.w,
                height: 4.w,
                radiusAll: 99.r,
                color: context.colors.borderSecondary,
              ),
            ),
            SizedBox(height: 20.w),
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.filterSort,
                    style: context.textTheme.titleMedium,
                  ),
                ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() {
                    _filters = const SearchFilterSelection();
                  }),
                  child: Text(
                    context.l10n.reset,
                    style: context.textTheme.labelLarge.withColor(
                      context.colors.primary,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 24.w),
            _SectionTitle(context.l10n.sortBy),
            SizedBox(height: 12.w),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.w,
              children: [
                for (final option in _sortOptions)
                  _Chip(
                    label: option.$2(context.l10n),
                    isSelected: _filters.sort == option.$1,
                    onTap: () => setState(() {
                      _filters = _filters.copyWith(sort: option.$1);
                    }),
                  ),
              ],
            ),
            SizedBox(height: 24.w),
            _SectionTitle(context.l10n.priceRange),
            SizedBox(height: 12.w),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.w,
              children: [
                for (final option in _priceOptions)
                  _Chip(
                    label: option.$2(context.l10n),
                    isSelected: _filters.priceRange == option.$1,
                    onTap: () => setState(() {
                      _filters = _filters.copyWith(
                        priceRange: _filters.priceRange == option.$1
                            ? SearchPriceRange.any
                            : option.$1,
                      );
                    }),
                  ),
              ],
            ),
            SizedBox(height: 24.w),
            _SectionTitle(context.l10n.dietary),
            SizedBox(height: 12.w),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.w,
              children: [
                for (final option in _dietaryOptions)
                  _Chip(
                    label: option.$2(context.l10n),
                    isSelected: _filters.dietary == option.$1,
                    onTap: () => setState(() {
                      _filters = _filters.copyWith(
                        dietary: _filters.dietary == option.$1
                            ? SearchDietary.any
                            : option.$1,
                      );
                    }),
                  ),
              ],
            ),
            SizedBox(height: 28.w),
            CustomButton(
              label: buttonLabel,
              onPressed: () => Navigator.of(context).pop(_filters),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: context.textTheme.labelMedium.withColor(
        context.colors.textSecondary,
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.w),
        decoration: BoxDecoration(
          color: isSelected
              ? context.colors.primaryLight
              : context.colors.background,
          borderRadius: BorderRadius.circular(99.r),
          border: Border.all(
            color: isSelected
                ? context.colors.primaryLight
                : context.colors.borderTertiary,
          ),
        ),
        child: Text(
          label,
          style: context.textTheme.labelMedium.semiBold.withColor(
            isSelected ? context.colors.primary : context.colors.textPrimary,
          ),
        ),
      ),
    );
  }
}
