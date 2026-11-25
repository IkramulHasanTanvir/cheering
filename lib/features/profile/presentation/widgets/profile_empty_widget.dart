import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/router/app_router_notifier.dart';

import 'package:cheering/core/router/route_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:cheering/core/utils/assets/assets.gen.dart';
import 'package:cheering/core/widgets/widgets.dart';

class ProfileEmptyWidget extends StatelessWidget {
  const ProfileEmptyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Assets.images.profileEmpty.image(width: 190.w, height: 176.w),
        Padding(
          padding: EdgeInsets.only(top: 14.w),
          child: Text(
            context.l10n.welcomeToCheering,
            style: context.textTheme.headlineSmall.medium,
            textAlign: TextAlign.center,
          ),
        ),
        Padding(
          padding: EdgeInsets.only(top: 12.w, bottom: 24.w),
          child: Text(
            context.l10n.signInToAccessYour,
            style: context.textTheme.bodyMedium.withColor(
              context.colors.textTertiary,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        CustomButton(
          onPressed: () {
            context.read<AppRouterNotifier>().setPendingRedirect(
              RoutePaths.profileTab,
            );
            context.go(RoutePaths.login);
          },
          label: context.l10n.loginSignUp2,
        ),
      ],
    );
  }
}
