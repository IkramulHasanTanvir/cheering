import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:cheering/core/di/service_locator.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/features/search/presentation/bloc/search_bloc.dart';
import 'package:cheering/features/search/presentation/bloc/search_event.dart';
import 'package:cheering/features/search/presentation/pages/search_page.dart';

final List<RouteBase> searchRoutes = [
  GoRoute(
    path: RoutePaths.search,
    builder: (context, state) => BlocProvider(
      create: (_) => getIt<SearchBloc>()..add(const RecentSearchesRequested()),
      child: const SearchPage(),
    ),
  ),
];
