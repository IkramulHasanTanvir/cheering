import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:cheering/core/di/service_locator.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/services/current_location_service.dart';
import 'package:cheering/core/services/map_location_service.dart';
import 'package:cheering/features/address/domain/entities/address.dart';
import 'package:cheering/features/address/presentation/bloc/address_form_cubit.dart';
import 'package:cheering/features/address/presentation/bloc/map_picker_cubit.dart';
import 'package:cheering/features/address/presentation/pages/add_address_page.dart';
import 'package:cheering/features/address/presentation/pages/address_page.dart';
import 'package:cheering/features/address/presentation/pages/manual_address_map_page.dart';

final List<RouteBase> addressRoutes = [
  GoRoute(
    path: RoutePaths.address,
    builder: (context, state) => const AddressPage(),
    routes: [
      GoRoute(
        path: 'manual-map',
        builder: (context, state) => BlocProvider(
          create: (_) => MapPickerCubit(),
          child: ManualAddressMapPage(
            mapService: getIt<MapLocationService>(),
            currentLocation: getIt<CurrentLocationService>(),
            autoFocusSearch: state.extra == true,
          ),
        ),
      ),
      GoRoute(
        path: 'add',
        // The form needs a location picked on the previous screen.
        redirect: (context, state) =>
            state.extra is Address ? null : RoutePaths.address,
        builder: (context, state) {
          final address = state.extra! as Address;
          return BlocProvider(
            create: (_) => AddressFormCubit(address),
            child: AddAddressPage(args: address),
          );
        },
      ),
    ],
  ),
];
