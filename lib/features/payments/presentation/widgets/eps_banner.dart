import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/widgets/widgets.dart';

/// The "Pay with EPS" notice EPS requires on the checkout screen.
///
/// Text for now; swap the row for EPS's banner image once it arrives.
class EpsBanner extends StatelessWidget {
  const EpsBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomContainer(
      horizontalMargin: 16.w,
      paddingHorizontal: 16.w,
      paddingVertical: 10.w,
      radiusAll: 12.r,
      color: context.colors.background,
      child: Row(
        children: [
          Icon(
            Icons.verified_user_outlined,
            size: 18.r,
            color: context.colors.success,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              context.l10n.payWithEps,
              style: context.textTheme.bodySmall.withColor(
                context.colors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
