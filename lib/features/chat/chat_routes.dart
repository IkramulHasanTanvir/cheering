import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:cheering/core/di/service_locator.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:cheering/features/chat/presentation/bloc/chat_event.dart';
import 'package:cheering/features/chat/presentation/pages/rider_chat_page.dart';
import 'package:cheering/shared/delivery/rider.dart';

final List<RouteBase> chatRoutes = [
  GoRoute(
    path: RoutePaths.riderChat,
    builder: (context, state) => BlocProvider(
      create: (_) => getIt<ChatBloc>()
        ..add(
          ChatOpened(
            orderId: state.pathParameters['id'] ?? '',
            // Optional: the header shows the rider when it is known.
            rider: switch (state.extra) {
              final Rider rider => rider,
              _ => null,
            },
          ),
        ),
      child: const RiderChatPage(),
    ),
  ),
];
