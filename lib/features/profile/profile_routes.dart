import 'package:go_router/go_router.dart';

import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/features/profile/presentation/pages/account_settings_page.dart';
import 'package:cheering/features/profile/presentation/pages/profile_page.dart';

/// The profile tab, placed in the bottom-navigation shell.
final GoRoute profileTabRoute = GoRoute(
  path: RoutePaths.profileTab,
  builder: (context, state) => const ProfilePage(),
);

final List<RouteBase> profileRoutes = [
  GoRoute(
    path: RoutePaths.accountSettings,
    builder: (context, state) => const AccountSettingsPage(),
  ),
];
