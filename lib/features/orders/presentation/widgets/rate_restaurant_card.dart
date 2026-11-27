import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/orders/presentation/widgets/rating_stars_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RateRestaurantCard extends StatelessWidget {
  const RateRestaurantCard({
    super.key,
    required this.restaurantName,
    this.restaurantLogoUrl,
    required this.tags,
    required this.selectedTags,
    required this.onTagToggle,
    required this.rating,
    required this.onRatingChanged,
    this.onCommentChanged,
    this.commentController,
  });

  final String restaurantName;
  final String? restaurantLogoUrl;
  final List<String> tags;
  final Set<String> selectedTags;
  final ValueChanged<String> onTagToggle;
  final int rating;
  final ValueChanged<int> onRatingChanged;
  final ValueChanged<String>? onCommentChanged;
  final TextEditingController? commentController;

  @override
  Widget build(BuildContext context) {
    return CustomContainer(
      color: context.colors.background,
      radiusAll: 16.r,
      paddingAll: 16.w,
      child: Column(
        children: [
          CustomNetworkImage(
            imageUrl: restaurantLogoUrl,
            width: 52.r,
            height: 52.r,
            borderRadius: 10.r,
          ),
          SizedBox(height: 12.w),
          Text(
            context.l10n.howWas(restaurantName),
            style: context.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 4.w),
          Text(
            context.l10n.yourFeedbackHelpsOtherCustomers,
            style: context.textTheme.bodySmall.withColor(
              context.colors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 20.w),
          Text(
            context.l10n.whatWentWell,
            style: context.textTheme.labelLarge,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 12.w),

          // Tags
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8.w,
            runSpacing: 10.w,
            children: tags.map((tag) {
              final isSelected = selectedTags.contains(tag);
              return GestureDetector(
                onTap: () => onTagToggle(tag),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeInOut,
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 8.w,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? context.colors.primary.withValues(alpha: 0.08)
                        : context.colors.bgSecondary,
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: isSelected
                          ? context.colors.primary
                          : context.colors.borderTertiary,
                    ),
                  ),
                  child: Text(
                    tag,
                    style: context.textTheme.labelMedium
                        .withColor(
                          isSelected
                              ? context.colors.primary
                              : context.colors.textSecondary,
                        )
                        ?.copyWith(
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                  ),
                ),
              );
            }).toList(),
          ),
          SizedBox(height: 20.w),
          RatingStarsRow(
            title: context.l10n.rateRestaurant,
            rating: rating,
            onChanged: onRatingChanged,
          ),
          SizedBox(height: 18.w),
          AppTextField(
            controller: commentController,
            onChanged: onCommentChanged,
            labelSpacing: 8.w,
            validatorType: null,
            minLines: 3,
            labelText: context.l10n.leaveACommentOptional,
            hintText: context.l10n.tellUsWhatYouLiked,
            style: FieldStyle(
              borderRadius: 12.r,
              fillColor: context.colors.bgSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
