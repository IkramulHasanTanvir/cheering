import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:cheering/core/helpers/toast_message_helper.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/utils/assets/assets.gen.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/favorites/presentation/bloc/favorites_bloc.dart';
import 'package:cheering/features/favorites/presentation/bloc/favorites_event.dart';
import 'package:cheering/features/favorites/presentation/bloc/favorites_state.dart';
import 'package:cheering/features/favorites/presentation/widgets/favorites_grid_shimmer.dart';
import 'package:cheering/features/food/food.dart';

/// Grid of the user's favorite restaurants.
class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  @override
  void initState() {
    super.initState();
    context.read<FavoritesBloc>().add(const FavoritesRequested());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<FavoritesBloc, FavoritesState>(
      listenWhen: (previous, current) =>
          current.toggleFailure != null &&
          current.toggleFailure != previous.toggleFailure,
      listener: (context, state) =>
          ToastMessageHelper.show(state.toggleFailure!.localized(context.l10n)),
      child: BlocBuilder<FavoritesBloc, FavoritesState>(
        builder: (context, state) => SliverScaffold(
          onRefresh: () async =>
              context.read<FavoritesBloc>().add(const FavoritesRequested()),
          appBar: CustomSliverAppBar(
            title: context.l10n.favoritesTitle,
            backgroundColor: context.colors.background,
          ),
          bodyList: switch (state) {
            FavoritesState(isLoading: true) => const [FavoritesGridShimmer()],
            FavoritesState(status: FavoritesStatus.failure) => [
              _FavoritesMessage(
                title:
                    state.loadFailure?.localized(context.l10n) ??
                    context.l10n.favoritesLoadFailed,
              ),
            ],
            FavoritesState(favorites: []) => [
              _FavoritesMessage(
                title: context.l10n.favoritesEmptyTitle,
                subtitle: context.l10n.favoritesEmptyMessage,
                actionLabel: context.l10n.favoritesExploreButton,
                onAction: () => context.go(RoutePaths.foodTab),
              ),
            ],
            FavoritesState(:final favorites) => [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(16.w, 16.w, 16.w, 120.w),
                sliver: SliverGrid.builder(
                  gridDelegate: favoritesGridDelegate(),
                  itemCount: favorites.length,
                  itemBuilder: (context, index) => CustomItemAnimator(
                    index: index,
                    animationType: CustomItemAnimationType.slide,
                    child: _FavoriteTile(restaurant: favorites[index]),
                  ),
                ),
              ),
            ],
          },
        ),
      ),
    );
  }
}

class _FavoriteTile extends StatelessWidget {
  const _FavoriteTile({required this.restaurant});

  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    final isFavorite = context.select(
      (FavoritesBloc bloc) => bloc.state.isFavorite(restaurant.id),
    );
    return RestaurantCardWidget(
      restaurant: restaurant,
      isFavorite: isFavorite,
      onFavoriteTap: () =>
          context.read<FavoritesBloc>().add(FavoriteToggled(restaurant)),
    );
  }
}

class _FavoritesMessage extends StatelessWidget {
  const _FavoritesMessage({
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Assets.images.fevEmpty.image(width: 76.w, height: 76.w),
      message: title,
      subMessage: subtitle,
      buttonText: actionLabel,
      onPressed: onAction,
    );
  }
}
