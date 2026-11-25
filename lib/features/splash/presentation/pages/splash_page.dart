import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cheering/core/router/app_router_notifier.dart';
import 'package:cheering/features/authentication/authentication.dart';
import 'package:cheering/core/utils/assets/assets.gen.dart';
import 'package:cheering/core/widgets/widgets.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    // Restores the session; SessionManager then loads the user's data.
    context.read<AppRouterNotifier>().updateAuth(
      isAuthenticated: context.read<AuthRepository>().hasSession,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Assets.images.appLogo.image(width: 61.w, height: 57.w),
            Padding(
              padding: EdgeInsets.only(top: 16.w),
              child: Text(
                'CHEERING',
                style: context.textTheme.titleLarge.withColor(
                  context.colors.textPrimary,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: 4.w),
              child: Text(
                context.l10n.splashSubtitle,
                style: context.textTheme.labelLarge.withColor(
                  context.colors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
