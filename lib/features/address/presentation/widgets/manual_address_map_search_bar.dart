import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/common_widgets/common_details_actions.dart';
import 'package:cheering/core/utils/assets/assets.gen.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class ManualAddressMapSearchBar extends StatelessWidget {
  const ManualAddressMapSearchBar({
    super.key,
    required this.controller,
    required this.onClear,
    this.focusNode,
    this.searchResults,
  });

  final TextEditingController controller;
  final VoidCallback onClear;
  final FocusNode? focusNode;
  final Widget? searchResults;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top + 16.w;

    return Positioned(
      top: top,
      left: 16.w,
      right: 16.w,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CommonActionIcon(
                  icon: Assets.icons.arrowBack.path,
                  onTap: () => context.pop(),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: AppTextField(
                    maxLines: 1,
                    validatorType: null,
                    controller: controller,
                    focusNode: focusNode,
                    hintText: context.l10n.searchYourArea,
                    prefixIcon: Assets.icons.search.svg(),
                    suffixIcon: IconButton(
                      onPressed: onClear,
                      icon: Text(
                        context.l10n.clear,
                        style: context.textTheme.labelLarge.withColor(
                          context.colors.primary,
                        ),
                      ),
                    ),
                    style: FieldStyle(
                      borderRadius: 99.r,
                      fillColor: context.colors.background,
                    ),
                  ),
                ),
              ],
            ),
            if (searchResults != null) ...[
              SizedBox(height: 16.w),
              searchResults!,
            ],
          ],
        ),
      ),
    );
  }
}
