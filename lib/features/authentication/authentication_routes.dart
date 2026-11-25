import 'package:go_router/go_router.dart';

import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/features/authentication/presentation/pages/about_page.dart';
import 'package:cheering/features/authentication/presentation/pages/email_page.dart';
import 'package:cheering/features/authentication/presentation/pages/enable_biometrics_page.dart';
import 'package:cheering/features/authentication/presentation/pages/forgot_page.dart';
import 'package:cheering/features/authentication/presentation/pages/otp_page.dart';
import 'package:cheering/features/authentication/presentation/pages/password_page.dart';
import 'package:cheering/features/authentication/presentation/pages/set_password_page.dart';

/// Steps that need data from the previous step go back to the start of the

/// Arguments for the OTP step of sign-up or password reset.
class OtpPageArgs {
  const OtpPageArgs({required this.email, this.isForgotPassword = false});

  final String email;
  final bool isForgotPassword;
}

class SetPasswordPageArgs {
  const SetPasswordPageArgs({
    required this.email,
    required this.otp,
    this.isForgotPassword = false,
  });

  final String email;
  final String otp;
  final bool isForgotPassword;
}

/// Arguments for the "about you" step that finishes sign-up.
class AboutPageArgs {
  const AboutPageArgs({
    required this.email,
    required this.otp,
    required this.password,
  });

  final String email;
  final String otp;
  final String password;
}

/// flow when it is missing (deep link, restored app) instead of crashing.
final List<RouteBase> authenticationRoutes = [
  GoRoute(
    path: RoutePaths.login,
    builder: (context, state) => const EmailPage(),
  ),
  GoRoute(
    path: RoutePaths.forgotPassword,
    builder: (context, state) => const ForgotPage(),
  ),
  GoRoute(
    path: RoutePaths.password,
    redirect: (context, state) =>
        state.extra is String ? null : RoutePaths.login,
    builder: (context, state) => PasswordPage(email: state.extra! as String),
  ),
  GoRoute(
    path: RoutePaths.otp,
    redirect: (context, state) =>
        state.extra is OtpPageArgs || state.extra is String
        ? null
        : RoutePaths.login,
    builder: (context, state) => switch (state.extra) {
      final OtpPageArgs args => OtpPage(
        email: args.email,
        isForgotPassword: args.isForgotPassword,
      ),
      final email => OtpPage(email: email! as String),
    },
  ),
  GoRoute(
    path: RoutePaths.setPassword,
    redirect: (context, state) =>
        state.extra is SetPasswordPageArgs ? null : RoutePaths.login,
    builder: (context, state) {
      final args = state.extra! as SetPasswordPageArgs;
      return SetPasswordPage(
        email: args.email,
        otp: args.otp,
        isForgotPassword: args.isForgotPassword,
      );
    },
  ),
  GoRoute(
    path: RoutePaths.about,
    redirect: (context, state) =>
        state.extra is AboutPageArgs ? null : RoutePaths.login,
    builder: (context, state) {
      final args = state.extra! as AboutPageArgs;
      return AboutPage(
        email: args.email,
        otp: args.otp,
        password: args.password,
      );
    },
  ),
  GoRoute(
    path: RoutePaths.enableBiometrics,
    builder: (context, state) => const EnableBiometricsPage(),
  ),
];
