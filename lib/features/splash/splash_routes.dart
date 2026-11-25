import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/features/splash/presentation/bloc/onboarding_bloc.dart';
import 'package:cheering/features/splash/presentation/pages/onboarding_page.dart';
import 'package:cheering/features/splash/presentation/pages/splash_page.dart';

final List<RouteBase> splashRoutes = [
  GoRoute(
    path: RoutePaths.splash,
    builder: (context, state) => const SplashPage(),
  ),
  GoRoute(
    path: RoutePaths.onboarding,
    builder: (context, state) => BlocProvider(
      create: (_) => OnboardingBloc(),
      child: const OnboardingPage(),
    ),
  ),
];
