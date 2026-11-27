import 'package:cheering/core/utils/assets/assets.gen.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/food/food.dart';
import 'package:cheering/features/search/domain/entities/search_filters.dart';
import 'package:cheering/features/search/presentation/bloc/search_bloc.dart';
import 'package:cheering/features/search/presentation/bloc/search_event.dart';
import 'package:cheering/features/search/presentation/bloc/search_state.dart';
import 'package:cheering/features/search/presentation/helpers/search_result_filter.dart';
import 'package:cheering/features/search/presentation/widgets/search_filter_bar.dart';
import 'package:cheering/features/search/presentation/widgets/search_filter_sheet.dart';
import 'package:cheering/features/search/presentation/widgets/search_idle_view.dart';
import 'package:cheering/features/search/presentation/widgets/search_results_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // The bloc debounces typing and cancels stale searches.
  void _onQueryChanged(String value) => context.read<SearchBloc>().add(
    value.trim().isEmpty ? const SearchCleared() : SearchTyped(value),
  );

  void _search(String query) {
    _controller
      ..text = query
      ..selection = TextSelection.collapsed(offset: query.length);
    context.read<SearchBloc>().add(SearchSubmitted(query));
  }

  void _apply(SearchFilterSelection filters) =>
      context.read<SearchBloc>().add(SearchFiltersApplied(filters));

  Future<void> _openFilterSheet() async {
    final bloc = context.read<SearchBloc>();
    final selected = await SearchFilterSheet.show(
      context,
      initial: bloc.state.filters,
      result: bloc.state.result,
    );
    if (selected == null || !mounted) return;
    _apply(selected);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SearchBloc, SearchState>(
      builder: (context, state) {
        final result = state.result == null
            ? null
            : SearchResultFilter.apply(
                result: state.result!,
                filters: state.filters,
              );

        return SliverScaffold(
          appBar: CustomSliverAppBar(
            title: context.l10n.searchFood,
            toolbarHeight: 40.w,
            expandedHeight: 160.w,
            flexibleChild: const SizedBox.shrink(),
            bottom: PreferredSize(
              preferredSize: Size.fromHeight(100.w),
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.w),
                    child: AppTextField(
                      controller: _controller,
                      autofocus: true,
                      validatorType: null,
                      maxLines: 1,
                      textInputAction: TextInputAction.search,
                      prefixIcon: Assets.icons.search.svg(),
                      suffixIcon: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _openFilterSheet,
                        child: Assets.icons.filtter.svg(),
                      ),
                      hintText: 'Pizza, burger, biryani...',
                      onChanged: _onQueryChanged,
                      onFieldSubmitted: _search,
                      style: FieldStyle(
                        verticalPadding: 12.w,
                        fillColor: context.colors.bgSecondary,
                        borderColor: Colors.transparent,
                        borderRadius: 99.r,
                      ),
                    ),
                  ),
                  SearchFilterBar(
                    filters: state.filters,
                    onSortTap: _openFilterSheet,
                    onChanged: _apply,
                  ),
                  SizedBox(height: 8.w),
                ],
              ),
            ),
          ),
          bodyList: switch (state.status) {
            SearchStatus.initial => [
              SearchIdleView(
                recentSearches: state.recentSearches,
                onRecentTap: _search,
                onClearTap: () {
                  context.read<SearchBloc>().add(const RecentSearchesCleared());
                },
              ),
            ],
            SearchStatus.loading => [const HRestaurantCardShimmer(count: 6)],
            SearchStatus.failure => [
              EmptyState(
                message:
                    state.failure?.localized(context.l10n) ??
                    context.l10n.errorGeneric,
              ),
            ],
            SearchStatus.success when result == null || result.isEmpty => [
              EmptyState(message: context.l10n.noResultsFound),
            ],
            SearchStatus.success => [
              SearchResultsView(
                query: state.query,
                result: result!,
                onCategoryTap: (category) => _search(category.name),
              ),
            ],
          },
        );
      },
    );
  }
}
