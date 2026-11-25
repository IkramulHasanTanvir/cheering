import 'package:go_router/go_router.dart';

import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/features/community/presentation/pages/community_page.dart';

/// The community tab, placed in the bottom-navigation shell.
final GoRoute communityTabRoute = GoRoute(
  path: RoutePaths.communityTab,
  builder: (context, state) => const CommunityPage(),
);
