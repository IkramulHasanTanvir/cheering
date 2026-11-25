import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Modular Profile menu item tile widget.
class ProfileMenuContent extends StatelessWidget {
  const ProfileMenuContent({super.key, this.title, required this.list});
  final String? title;
  final List<Widget> list;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Padding(
              padding: EdgeInsets.only(bottom: 12.w),
              child: Text(title!, style: context.textTheme.titleMedium),
            ),

          CustomContainer(
            radiusAll: 12.r,
            bordersColor: context.colors.borderTertiary,
            child: Column(children: list),
          ),
        ],
      ),
    );
  }
}
