import 'package:go_router/go_router.dart';

import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/features/store/presentation/pages/store_page.dart';

/// The store tab. Not in the bottom navigation yet (see the shell route).
final GoRoute storeTabRoute = GoRoute(
  path: RoutePaths.storeTab,
  builder: (context, state) => const StorePage(),
);
