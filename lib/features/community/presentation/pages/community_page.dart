import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/utils/assets/assets.gen.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CommunityPage extends StatelessWidget {
  const CommunityPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverScaffold(
      appBar: CustomSliverAppBar(title: context.l10n.community),
      bodyList: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(24.r),
                  decoration: BoxDecoration(
                    color: context.colors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Assets.icons.communityFil.svg(
                    width: 48.r,
                    height: 48.r,
                  ),
                ),
                SizedBox(height: 24.w),
                Text(
                  context.l10n.comingSoon,
                  style: context.textTheme.headlineSmall.withColor(
                    context.colors.textPrimary,
                  ),
                ),
                SizedBox(height: 12.w),
                Text(
                  context.l10n.weAreWorkingHardTo,
                  style: context.textTheme.bodyMedium
                      .withColor(context.colors.textSecondary)
                      ?.copyWith(height: 1.5),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 80.w),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
