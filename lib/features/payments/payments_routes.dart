import 'package:go_router/go_router.dart';

import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/features/payments/presentation/pages/eps_payment_page.dart';

/// Push [RoutePaths.epsPayment] with EPS's `redirect_url` as `extra`; the
/// push completes when the customer is done on EPS's page.
final List<RouteBase> paymentsRoutes = [
  GoRoute(
    path: RoutePaths.epsPayment,
    builder: (context, state) => EpsPaymentPage(
      url: state.extra is String ? state.extra! as String : '',
    ),
  ),
];
