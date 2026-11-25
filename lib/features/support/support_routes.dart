import 'package:go_router/go_router.dart';

import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/features/support/presentation/pages/support_page.dart';

final List<RouteBase> supportRoutes = [
  GoRoute(
    path: RoutePaths.helpCenter,
    builder: (context, state) => SupportPage(),
  ),
];
