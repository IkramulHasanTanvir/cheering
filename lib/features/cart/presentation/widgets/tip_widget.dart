import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/utils/assets/assets.gen.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TipWidget extends StatefulWidget {
  const TipWidget({
    super.key,
    required this.selectedTip,
    required this.onTipSelected,
  });

  final double selectedTip;
  final ValueChanged<double> onTipSelected;

  @override
  State<TipWidget> createState() => _TipWidgetState();
}

class _TipWidgetState extends State<TipWidget> {
  bool saveForNextOrder = true;

  final List<double> tipOptions = [0, 10, 20, 30, 40, 50, 100];

  @override
  Widget build(BuildContext context) {
    return CustomContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: Row(
              children: [
                Assets.icons.tip.svg(),
                SizedBox(width: 8.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.tipToYourRider,
                        style: context.textTheme.titleMedium.medium,
                      ),
                      Text(
                        context.l10n.tipGoesRightToThe,
                        style: context.textTheme.bodySmall.withColor(
                          context.colors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 8.w),

          SizedBox(
            height: 46.w,
            child: ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: tipOptions.length,
              itemBuilder: (context, index) {
                final tipAmount = tipOptions[index];
                final isSelected = widget.selectedTip == tipAmount;
                final text = tipAmount == 0
                    ? 'Not now'
                    : '৳${tipAmount.toInt()}';
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.w),
                  child: GestureDetector(
                    onTap: () => widget.onTipSelected(tipAmount),
                    child: CustomContainer(
                      alignment: Alignment.center,
                      paddingHorizontal: 10.w,
                      radiusAll: 99.r,
                      color: isSelected
                          ? context.colors.primary
                          : context.colors.background,
                      bordersColor: isSelected
                          ? context.colors.primary
                          : context.colors.borderSecondary,
                      child: Text(
                        text,
                        style: context.textTheme.labelLarge
                            .withColor(
                              isSelected
                                  ? context.colors.white
                                  : context.colors.textPrimary,
                            )
                            ?.copyWith(fontSize: 12.w),
                      ),
                    ),
                  ),
                );
              },
              separatorBuilder: (context, index) {
                return SizedBox(width: 12.w);
              },
            ),
          ),
        ],
      ),
    );
  }
}
