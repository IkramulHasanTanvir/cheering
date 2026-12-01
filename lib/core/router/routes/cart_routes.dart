import 'package:cheering/core/router/route_args.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/features/address/presentation/bloc/address_bloc.dart';
import 'package:cheering/features/cart/domain/entities/checkout_summary_params.dart';
import 'package:cheering/features/cart/presentation/blocs/cart/cart_bloc.dart';
import 'package:cheering/features/cart/presentation/blocs/cart/cart_event.dart';
import 'package:cheering/features/cart/presentation/blocs/checkout_summary/checkout_summary_bloc.dart';
import 'package:cheering/features/cart/presentation/blocs/checkout_summary/checkout_summary_event.dart';
import 'package:cheering/features/cart/presentation/screens/cart_screen.dart';
import 'package:cheering/features/cart/presentation/screens/checkout_screen.dart';
import 'package:cheering/features/cart/presentation/screens/order_placed_screen.dart';
import 'package:cheering/features/cart/presentation/screens/placing_order_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

final List<RouteBase> cartRoutes = [
  GoRoute(
    path: RoutePaths.cart,
    builder: (context, state) {
      context.read<CartBloc>().add(const LoadCart());
      return const CartScreen();
    },
  ),
  GoRoute(
    path: RoutePaths.checkout,
    builder: (context, state) {
      final addressId = context.read<AddressBloc>().state.activeDefaultId;
      final bloc = context.read<CheckoutSummaryBloc>();
      final current = bloc.state.currentParams;
      // The bloc lives for the whole app, so its params can still hold the
      // address from an earlier checkout. Reload whenever the selected address
      // differs, otherwise the server checks delivery range against (and the
      // order is placed to) the old address.
      if (addressId != null && current?.addressId != addressId) {
        bloc.add(
          LoadCheckoutSummary(
            CheckoutSummaryParams(
              addressId: addressId,
              promoCode: current?.promoCode,
              tip: current?.tip,
              deliveryType: current?.deliveryType ?? 'STANDARD',
            ),
          ),
        );
      }
      return const CheckoutScreen();
    },
  ),
  GoRoute(
    path: RoutePaths.placingOrder,
    builder: (context, state) {
      final checkoutBloc = state.extra as CheckoutSummaryBloc;
      return BlocProvider.value(
        value: checkoutBloc,
        child: const PlacingOrderScreen(),
      );
    },
  ),
  GoRoute(
    path: RoutePaths.orderPlaced,
    builder: (context, state) => OrderPlacedScreen(
      args: state.extra is OrderPlacedArgs ? state.extra as OrderPlacedArgs : null,
    ),
  ),
];
