import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SectionHeaderWidget extends StatelessWidget {
  const SectionHeaderWidget({
    super.key,
    required this.title,
    this.subtitle,
    this.onTap,
    this.tapLabel,
  });
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final String? tapLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: context.textTheme.titleMedium),
            if (subtitle != null)
              Padding(
                padding: EdgeInsets.only(top: 4.w),
                child: Text(
                  subtitle!,
                  style: context.textTheme.bodySmall.withColor(
                    context.colors.textSecondary,
                  ),
                ),
              ),
          ],
        ),
        if (onTap != null)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Row(
              children: [
                Text(
                  tapLabel ?? context.l10n.seeAll,
                  style: context.textTheme.titleSmall.withColor(
                    context.colors.textSecondary,
                  ),
                ),
                SizedBox(width: 4.w),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16.r,
                  color: context.colors.iconSecondary,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
