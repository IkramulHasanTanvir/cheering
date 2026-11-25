import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/common_widgets/common_details_actions.dart';
import 'package:cheering/shared/delivery/rider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:cheering/core/helpers/toast_message_helper.dart';
import 'package:cheering/core/utils/assets/assets.gen.dart';
import 'package:cheering/core/widgets/widgets.dart';

class ChatAppBar extends StatelessWidget {
  const ChatAppBar({super.key, this.rider});
  final Rider? rider;

  Future<void> _makeCall(BuildContext context) async {
    final cleanPhone = rider?.phone?.trim() ?? '';
    if (cleanPhone.isNotEmpty) {
      final uri = Uri(scheme: 'tel', path: cleanPhone);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
        return;
      }
    }
    if (!context.mounted) return;
    ToastMessageHelper.show(context.l10n.cellularCallIsNotAvailable);
  }

  @override
  Widget build(BuildContext context) {
    return CustomSliverAppBar(
      backgroundColor: context.colors.background.withValues(alpha: 0.9),
      toolbarHeight: 64.w,
      titleWidget: Row(
        children: [
          CustomNetworkImage(
            width: 44.r,
            height: 44.r,
            boxShape: BoxShape.circle,
            imageUrl: rider?.photoUrl,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  rider?.name ?? 'Rider',
                  style: context.textTheme.titleSmall
                      .withColor(context.colors.textPrimary)
                      ?.copyWith(fontSize: 16.sp),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 2.h),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.star_rounded,
                      size: 14.r,
                      color: context.colors.ratingColor,
                    ),
                    SizedBox(width: 3.w),
                    Text(
                      rider?.ratingAvg?.toStringAsFixed(1) ?? '4.9',
                      style: context.textTheme.labelLarge
                          .withColor(context.colors.textSecondary)
                          ?.copyWith(fontSize: 12.sp),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 5.w),
                      child: Text(
                        '•',
                        style: context.textTheme.bodyMedium
                            .withColor(context.colors.textTertiary)
                            ?.copyWith(fontSize: 12.sp),
                      ),
                    ),
                    Text(
                      rider != null && rider!.id.length >= 6
                          ? 'ID ${rider!.id.substring(rider!.id.length - 6).toUpperCase()}'
                          : 'RIDER',
                      style: context.textTheme.bodyMedium
                          .withColor(context.colors.textTertiary)
                          ?.copyWith(fontSize: 12.sp),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(width: 10.w),
          CommonActionIcon(
            color: context.colors.bgSecondary,
            onTap: () => _makeCall(context),
            icon: Assets.icons.call.path,
          ),
          SizedBox(width: 16.w),
        ],
      ),
    );
  }
}
