import 'package:go_router/go_router.dart';

import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/features/about/presentation/pages/about_page.dart';
import 'package:cheering/features/about/presentation/pages/our_story_page.dart';
import 'package:cheering/features/about/presentation/pages/privacy_page.dart';
import 'package:cheering/features/about/presentation/pages/terms_page.dart';

final List<RouteBase> aboutRoutes = [
  GoRoute(
    path: RoutePaths.aboutAs,
    builder: (context, state) => const AboutUsPage(),
  ),
  GoRoute(
    path: RoutePaths.ourStory,
    builder: (context, state) => const OurStoryPage(),
  ),
  GoRoute(
    path: RoutePaths.privacy,
    builder: (context, state) => const PrivacyPage(),
  ),
  GoRoute(
    path: RoutePaths.terms,
    builder: (context, state) => const TermsPage(),
  ),
];
