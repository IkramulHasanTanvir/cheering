import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:cheering/core/di/service_locator.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/features/cart/cart.dart';
import 'package:cheering/features/food/domain/entities/menu.dart';
import 'package:cheering/features/food/domain/entities/reel.dart';
import 'package:cheering/features/food/domain/entities/restaurant.dart';
import 'package:cheering/features/food/domain/entities/restaurants_query.dart';
import 'package:cheering/features/food/domain/repositories/food_repository.dart';
import 'package:cheering/features/food/presentation/bloc/home_feed_bloc.dart';
import 'package:cheering/features/food/presentation/bloc/home_feed_event.dart';
import 'package:cheering/features/food/presentation/bloc/item_details_bloc.dart';
import 'package:cheering/features/food/presentation/bloc/reels_bloc.dart';
import 'package:cheering/features/food/presentation/bloc/reels_event.dart';
import 'package:cheering/features/food/presentation/bloc/restaurant_details_bloc.dart';
import 'package:cheering/features/food/presentation/bloc/restaurant_details_event.dart';
import 'package:cheering/features/food/presentation/bloc/restaurant_list_bloc.dart';
import 'package:cheering/features/food/presentation/bloc/restaurant_list_event.dart';
import 'package:cheering/features/food/presentation/pages/explore_restaurants_page.dart';
import 'package:cheering/features/food/presentation/pages/food_page.dart';
import 'package:cheering/features/food/presentation/pages/item_details_page.dart';
import 'package:cheering/features/food/presentation/pages/reels_viewer_page.dart';
import 'package:cheering/features/food/presentation/pages/restaurant_details_page.dart';

class ReelsViewerArgs {
  const ReelsViewerArgs({required this.reels, this.initialIndex = 0});

  final List<Reel> reels;
  final int initialIndex;
}

class RestaurantListArgs {
  const RestaurantListArgs({required this.title, required this.params});

  final String title;
  final RestaurantsQuery params;
}

/// The food tab, placed in the bottom-navigation shell.
final GoRoute foodTabRoute = GoRoute(
  path: RoutePaths.foodTab,
  builder: (context, state) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) => getIt<HomeFeedBloc>()..add(const HomeFeedRequested()),
      ),
      BlocProvider(
        create: (_) => getIt<ReelsBloc>()..add(const ReelsRequested()),
      ),
      BlocProvider(
        create: (_) => getIt<RestaurantListBloc>()
          ..add(
            const RestaurantsRequested(
              RestaurantsQuery(limit: 50, radius: 25000),
            ),
          ),
      ),
    ],
    child: const FoodPage(),
  ),
);

/// Screens that need data from the screen before them fall back to the food
/// tab when it is missing (deep link, restored app) instead of crashing.
final List<RouteBase> foodRoutes = [
  GoRoute(
    path: RoutePaths.reelsViewer,
    redirect: (context, state) =>
        state.extra is ReelsViewerArgs ? null : RoutePaths.foodTab,
    builder: (context, state) {
      final args = state.extra! as ReelsViewerArgs;
      return ReelsViewerPage(
        reels: args.reels,
        initialIndex: args.initialIndex,
      );
    },
  ),
  GoRoute(
    path: RoutePaths.restaurantList,
    redirect: (context, state) =>
        state.extra is RestaurantListArgs ? null : RoutePaths.foodTab,
    builder: (context, state) {
      final args = state.extra! as RestaurantListArgs;
      return BlocProvider(
        create: (_) =>
            getIt<RestaurantListBloc>()..add(RestaurantsRequested(args.params)),
        child: ExploreRestaurantsPage(
          title: args.title,
          initialParams: args.params,
        ),
      );
    },
  ),
  GoRoute(
    path: RoutePaths.storeDetailsRoute,
    builder: (context, state) => BlocProvider(
      create: (_) => getIt<RestaurantDetailsBloc>()
        ..add(
          RestaurantDetailsRequested(
            id: state.pathParameters['id'],
            restaurant: switch (state.extra) {
              final Restaurant restaurant => restaurant,
              _ => null,
            },
          ),
        ),
      child: const RestaurantDetailsPage(),
    ),
  ),
  GoRoute(
    path: RoutePaths.itemDetails,
    redirect: (context, state) =>
        state.extra is MenuItem ? null : RoutePaths.foodTab,
    builder: (context, state) {
      final item = state.extra! as MenuItem;
      return BlocProvider(
        create: (context) => ItemDetailsBloc(
          getIt<FoodRepository>(),
          item,
          cartItem: context.read<CartBloc>().state.cart?.itemFor(item.id),
        ),
        child: ItemDetailsPage(menuItem: item),
      );
    },
  ),
];
