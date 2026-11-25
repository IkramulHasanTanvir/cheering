import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:flutter/material.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppAuthTitle extends StatelessWidget {
  const AppAuthTitle({super.key, required this.subtitle, required this.title});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 32.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          //SizedBox(height: 20.w),
          Text(
            title,
            style: context.textTheme.headlineSmall.semiBold.withColor(
              context.colors.textPrimary,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Padding(
            padding: EdgeInsets.only(top: 8.w),
            child: Text(
              subtitle,
              style: context.textTheme.bodyMedium.withColor(
                context.colors.textSecondary,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
