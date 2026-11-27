import 'package:cheering/core/l10n/l10n.dart';
import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/widgets/custom_button.dart';
import 'package:cheering/core/widgets/custom_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cheering/core/theme/app_theme_colors.dart';

class ManualAddressLocationSheet extends StatelessWidget {
  const ManualAddressLocationSheet({
    super.key,
    required this.address,
    required this.area,
    required this.onConfirm,
  });

  final String address;
  final String area;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return CustomContainer(
      marginBottom: MediaQuery.paddingOf(context).bottom + 8.w,
      marginLeft: 16.w,
      marginRight: 16.w,
      color: context.colors.background,
      radiusAll: 20.r,
      paddingAll: 20.r,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomContainer(
                width: 44.r,
                height: 44.r,
                color: context.colors.bgSecondary,
                radiusAll: 12.r,
                child: Icon(
                  Icons.location_on_outlined,
                  color: context.colors.textSecondary,
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      address.isEmpty ? context.l10n.loadingText : address,
                      style: context.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4.w),
                    Text(
                      area,
                      style: context.textTheme.bodyMedium.withColor(
                        context.colors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 20.w),
          CustomButton(
            onPressed: onConfirm,
            text: context.l10n.confirmLocation,
            width: double.infinity,
            height: 50.w,
          ),
        ],
      ),
    );
  }
}
