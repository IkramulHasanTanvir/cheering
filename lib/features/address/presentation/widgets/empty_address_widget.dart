import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/utils/assets/assets.gen.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EmptyAddressWidget extends StatelessWidget {
  const EmptyAddressWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Assets.icons.emptyLocation.svg(),
          SizedBox(height: 44.w),
          Text(
            context.l10n.noSavedAddress,
            style: context.textTheme.titleLarge.semiBold,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 12.w),
          Text(
            context.l10n.addYourDeliveryAddressFor,
            style: context.textTheme.bodyLarge.withColor(
              context.colors.textTertiary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
