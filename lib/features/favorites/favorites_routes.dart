import 'package:go_router/go_router.dart';

import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/features/favorites/presentation/pages/favorites_page.dart';

final List<RouteBase> favoritesRoutes = [
  GoRoute(
    path: RoutePaths.favorites,
    builder: (context, state) => const FavoritesPage(),
  ),
];
