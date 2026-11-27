import 'package:cheering/core/common_widgets/common_widgets.dart';
import 'package:cheering/features/address/address.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/utils/assets/assets.gen.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/food/domain/entities/restaurants_query.dart';
import 'package:cheering/features/food/presentation/bloc/restaurant_list_bloc.dart';
import 'package:cheering/features/food/presentation/bloc/restaurant_list_event.dart';
import 'package:cheering/features/food/presentation/widgets/all_restaurants_section.dart';
import 'package:go_router/go_router.dart';
import 'package:cheering/features/food/presentation/widgets/bites_section.dart';
import 'package:cheering/features/food/presentation/widgets/home_feed_loading_widget.dart';
import 'package:cheering/features/food/presentation/widgets/home_feed_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cheering/features/food/presentation/bloc/home_feed_bloc.dart';
import 'package:cheering/features/food/presentation/bloc/home_feed_event.dart';
import 'package:cheering/features/food/presentation/bloc/home_feed_state.dart';
import 'package:cheering/features/food/presentation/bloc/reels_bloc.dart';
import 'package:cheering/features/food/presentation/bloc/reels_event.dart';

class FoodPage extends StatelessWidget {
  const FoodPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AddressBloc, AddressState>(
      listenWhen: (previous, current) =>
          previous.activeAddress != current.activeAddress,
      listener: (context, state) {
        context.read<HomeFeedBloc>().add(const HomeFeedRequested());
        context.read<ReelsBloc>().add(const ReelsRequested());
      },
      child: BlocBuilder<HomeFeedBloc, HomeFeedState>(
        builder: (context, state) {
          return SliverScaffold(
            onRefresh: () async {
              context.read<HomeFeedBloc>().add(const HomeFeedRequested());
              context.read<RestaurantListBloc>().add(
                const RestaurantsRequested(
                  RestaurantsQuery(limit: 50, radius: 25000),
                ),
              );
              context.read<ReelsBloc>().add(const ReelsRequested());
            },
            appBar: CustomSliverAppBar(
              toolbarHeight: 0,
              expandedHeight: 254.w,
              backgroundColor: context.colors.background,
              collapsedBgColor: context.colors.primary,
              flexibleChild: const DeliveryTitleWidget(),
              flexibleBackground: FoodFlexibleBackground(
                imageUrl: state.feed?.banners.firstOrNull?.mediaUrl ?? '',
                mediaType: state.feed?.banners.firstOrNull?.mediaType,
              ),
              bottom: PreferredSize(
                preferredSize: Size.fromHeight(58.w),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 6.w),
                  child: AppTextField(
                    onTap: () => context.push(RoutePaths.search),
                    readOnly: true,
                    prefixIcon: Assets.icons.search.svg(),
                    suffixIcon: Assets.icons.filtter.svg(),
                    hintText: context.l10n.searchForRestaurant,
                    style: FieldStyle(
                      borderRadius: 99.r,
                      fillColor: context.colors.background,
                      borderColor: context.colors.borderSecondary,
                    ),
                  ),
                ),
              ),
            ),
            bodyList: switch (state.status) {
              HomeFeedStatus.initial ||
              HomeFeedStatus.loading => [const HomeFeedLoadingWidget()],
              HomeFeedStatus.failure => [
                EmptyState(
                  message:
                      state.failure?.localized(context.l10n) ??
                      context.l10n.errorGeneric,
                ),
              ],
              HomeFeedStatus.success when state.feed == null => [
                EmptyState(
                  message:
                      state.failure?.localized(context.l10n) ??
                      context.l10n.errorGeneric,
                ),
              ],
              HomeFeedStatus.success => [
                // SizedBox(height: 16.w),
                if (state.feed!.categories.isNotEmpty)
                  CategoriesSection(categories: state.feed!.categories),

                if (state.feed!.nearby.isNotEmpty)
                  NearbyRestaurantsSection(nearby: state.feed!.nearby),

                const BitesSection(),

                if (state.feed!.promoted.isNotEmpty)
                  SuperDealsSection(promoted: state.feed!.promoted),

                if (state.feed!.topRated.isNotEmpty)
                  TopRestaurantsSection(topRated: state.feed!.topRated),

                const AllRestaurantsSection(),

                SizedBox(height: 120.w),
              ],
            },
          );
        },
      ),
    );
  }
}
