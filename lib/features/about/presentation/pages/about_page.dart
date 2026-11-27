import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/utils/assets/assets.gen.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/profile/profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class AboutUsPage extends StatelessWidget {
  const AboutUsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverScaffold(
      sideContentPadding: 16.w,
      appBar: CustomSliverAppBar(
        backgroundColor: context.colors.background.withValues(alpha: 0.4),
        title: context.l10n.aboutUs,
      ),
      bodyList: [
        SizedBox(height: 100.w),
        Assets.images.appLogo.image(width: 61.w, height: 57.w),
        Padding(
          padding: EdgeInsets.only(top: 16.w),
          child: Text(
            'CHEERING',
            style: context.textTheme.titleLarge.withColor(
              context.colors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        Padding(
          padding: EdgeInsets.only(top: 4.w),
          child: Text(
            context.l10n.splashSubtitle,
            style: context.textTheme.labelLarge.withColor(
              context.colors.primary,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        Padding(
          padding: EdgeInsets.only(top: 12.w),
          child: Text(
            context.l10n.appVersion('1.0.0'),
            style: context.textTheme.labelLarge.withColor(
              context.colors.textTertiary,
            ),
            textAlign: TextAlign.center,
          ),
        ),

        SizedBox(height: 44.w),

        ProfileMenuContent(
          list: [
            ProfileMenuTile(
              title: context.l10n.ourStory,
              isLocked: true,
              onTap: () {
                context.push(RoutePaths.ourStory);
              },
            ),
            ProfileMenuTile(
              title: context.l10n.termsConditions,
              isLocked: true,
              onTap: () {
                context.push(RoutePaths.terms);
              },
            ),
            ProfileMenuTile(
              title: context.l10n.privacyPolicy,
              isLocked: true,
              onTap: () {
                context.push(RoutePaths.privacy);
              },
              isBorder: false,
            ),
          ],
        ),

        SizedBox(height: 82.w),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: EdgeInsets.only(right: 12.w),
              child: Text(
                context.l10n.aConcernOf,
                style: context.textTheme.labelLarge.withColor(
                  context.colors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            Assets.images.fosol.image(width: 32.w, height: 32.w),
          ],
        ),
      ],
    );
  }
}
