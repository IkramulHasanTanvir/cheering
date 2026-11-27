import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/utils/assets/assets.gen.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/address/domain/entities/address.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AddAddressLocationCard extends StatelessWidget {
  const AddAddressLocationCard({
    super.key,
    required this.onChangeTap,
    this.address,
    this.color,
  });

  final Address? address;
  final VoidCallback onChangeTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return CustomContainer(
      onTap: onChangeTap,
      color: color ?? context.colors.bgSecondary,
      radiusAll: 12.r,
      paddingAll: 16.r,
      child: Row(
        children: [
          CustomContainer(
            alignment: Alignment.center,
            width: 32.r,
            height: 32.r,
            color: context.colors.primary.withValues(alpha: 0.10),
            radiusAll: 8.r,
            child: Assets.icons.foodLocation.svg(
              height: 20.r,
              width: 20.r,
              colorFilter: ColorFilter.mode(
                context.colors.primary,
                BlendMode.srcIn,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  address?.city ?? context.l10n.selectDeliveryAddress,
                  style: context.textTheme.labelLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (address != null)
                  Padding(
                    padding: EdgeInsets.only(top: 2.w),
                    child: Text(
                      address!.formattedAddress,
                      style: context.textTheme.bodySmall.withColor(
                        context.colors.textTertiary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  )
                else
                  Padding(
                    padding: EdgeInsets.only(top: 2.w),
                    child: Text(
                      context.l10n.tapToAddYourLocation,
                      style: context.textTheme.bodySmall.withColor(
                        context.colors.textTertiary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onChangeTap,
            child: Text(
              context.l10n.change,
              style: context.textTheme.labelLarge.withColor(
                context.colors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
