import 'package:cheering/features/community/community.dart';
import 'package:cheering/features/food/food.dart';
import 'package:cheering/features/orders/orders.dart';
import 'package:cheering/features/profile/profile.dart';
import 'package:go_router/go_router.dart';
import 'package:cheering/app/shell/bottom_nav_page.dart';

/// The bottom-navigation shell and its tabs. Each feature provides its tab.
final RouteBase shellRoute = StatefulShellRoute.indexedStack(
  builder: (context, state, navigationShell) =>
      BottomNavPage(navigationShell: navigationShell),
  branches: [
    StatefulShellBranch(routes: [foodTabRoute]),
    // The store tab is not launched yet:
    // StatefulShellBranch(routes: [storeTabRoute]),
    StatefulShellBranch(routes: [ordersTabRoute]),
    StatefulShellBranch(routes: [communityTabRoute]),
    StatefulShellBranch(routes: [profileTabRoute]),
  ],
);
