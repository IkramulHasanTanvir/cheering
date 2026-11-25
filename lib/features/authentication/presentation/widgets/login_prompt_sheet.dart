import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:cheering/core/router/app_router_notifier.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/widgets/widgets.dart';

class LoginPromptSheet extends StatelessWidget {
  const LoginPromptSheet({
    super.key,
    required this.currentPath,
    this.title = 'Login Required',
    this.subtitle = 'Please log in or sign up to continue.',
  });
  final String title;
  final String subtitle;
  final String currentPath;

  static void show(BuildContext context, {String? title, String? subtitle}) {
    final path = GoRouterState.of(context).uri.toString();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => LoginPromptSheet(
        currentPath: path,
        title: title ?? 'Login Required',
        subtitle: subtitle ?? 'Please log in or sign up to continue.',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: context.colors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48.w,
              height: 4.w,
              decoration: BoxDecoration(
                color: context.colors.borderSecondary,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            SizedBox(height: 24.w),
            Text(title, style: context.textTheme.titleLarge),
            SizedBox(height: 12.w),
            Text(
              subtitle,
              style: context.textTheme.bodyMedium.withColor(
                context.colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 32.w),
            CustomButton(
              label: context.l10n.loginSignUp,
              onPressed: () {
                context.read<AppRouterNotifier>().setPendingRedirect(
                  currentPath,
                );
                Navigator.of(context).pop();
                context.push(RoutePaths.login);
              },
            ),
          ],
        ),
      ),
    );
  }
}
