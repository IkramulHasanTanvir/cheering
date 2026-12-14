import 'package:card_swiper/card_swiper.dart';
import 'package:cheering/core/constants/app_durations.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/in_app_messages/domain/entities/in_app_message_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Stack of message cards that swipes to the next one every 3 seconds.
/// Returns the message whose button was tapped, or `null` when closed.
class InAppMessageDialog extends StatelessWidget {
  const InAppMessageDialog({super.key, required this.messages});

  final List<InAppMessageEntity> messages;

  static Future<InAppMessageEntity?> show(
    BuildContext context,
    List<InAppMessageEntity> messages,
  ) {
    return showGeneralDialog<InAppMessageEntity>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'In-app messages',
      barrierColor: Colors.black.withValues(alpha: 0.6),
      transitionDuration: AppDurations.normal,
      pageBuilder: (_, _, _) => InAppMessageDialog(messages: messages),
      transitionBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasMany = messages.length > 1;
    final cardWidth = 1.sw - 64.w;
    final cardHeight = cardWidth + 190.w;

    return Material(
      color: Colors.transparent,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            height: cardHeight + 60.w,
            child: Swiper(
              layout: SwiperLayout.TINDER,
              itemWidth: cardWidth,
              itemHeight: cardHeight,
              itemCount: messages.length,
              loop: hasMany,
              autoplay: hasMany,
              autoplayDelay: 3000,
              pagination: hasMany
                  ? SwiperPagination(
                      builder: DotSwiperPaginationBuilder(
                        size: 6.w,
                        activeSize: 8.w,
                        color: context.colors.white.withValues(alpha: 0.4),
                        activeColor: context.colors.white,
                      ),
                    )
                  : null,
              itemBuilder: (_, index) => _MessageCard(message: messages[index]),
            ),
          ),
          SizedBox(height: 12.w),
          IconButton.outlined(
            onPressed: () => Navigator.of(context).pop(),
            color: context.colors.white,
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({required this.message});

  final InAppMessageEntity message;

  @override
  Widget build(BuildContext context) {
    final body = message.body;

    return CustomContainer(
      radiusAll: 24.r,
      color: context.colors.background,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: CustomNetworkImage(
              imageUrl: message.imageUrl,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(20.w),
              child: Column(
                children: [
                  CustomText(
                    text: message.title,
                    fontSize: 18.r,
                    fontWeight: FontWeight.w700,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                  ),
                  if (body != null && body.isNotEmpty)
                    CustomText(
                      top: 6.w,
                      text: body,
                      textAlign: TextAlign.center,
                      color: context.colors.textSecondary,
                      maxLines: 2,
                    ),
                  const Spacer(),
                  if (message.hasButton)
                    CustomButton(
                      height: 48.w,
                      label: message.buttonLabel!,
                      onPressed: () => Navigator.of(context).pop(message),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
