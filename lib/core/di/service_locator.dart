import 'package:get_it/get_it.dart';

/// The app's service locator.
///
/// Registrations live in `lib/app/di/`. Only composition code (app, routes,
/// modules) should look things up here; classes receive their dependencies
/// through constructors.
final GetIt getIt = GetIt.instance;
