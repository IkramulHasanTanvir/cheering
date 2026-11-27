import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/widgets/widgets.dart';

/// Tells the customer that paying online needs a phone number, with a way to
/// add one to their address.
class OnlinePaymentPhoneNotice extends StatelessWidget {
  const OnlinePaymentPhoneNotice({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomContainer(
      horizontalMargin: 16.w,
      paddingHorizontal: 16.w,
      paddingVertical: 10.w,
      radiusAll: 12.r,
      color: context.colors.error.withValues(alpha: 0.08),
      child: Row(
        children: [
          Icon(Icons.phone_outlined, size: 18.r, color: context.colors.error),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              context.l10n.addPhoneToPayOnline,
              style: context.textTheme.bodySmall.withColor(
                context.colors.error,
              ),
            ),
          ),
          TextButton(
            onPressed: () => context.push(RoutePaths.address),
            child: Text(
              context.l10n.addPhone,
              style: context.textTheme.labelMedium.withColor(
                context.colors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
