import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/utils/assets/fonts.gen.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/food/domain/entities/reel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

import 'package:cheering/features/food/presentation/widgets/preview_video.dart';

class ReelItemView extends StatelessWidget {
  const ReelItemView({super.key, required this.reel, this.isActive = false});
  final Reel reel;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final imageUrl = reel.thumbnailUrl?.isNotEmpty == true
        ? reel.thumbnailUrl!
        : (reel.restaurant.logoUrl ?? reel.restaurant.coverImageUrl ?? '');

    return PreviewVideo(
      videoUrl: reel.videoUrl,
      isActive: isActive,
      isMuted: false,
      enableTapToPlayPause: true,
      placeholder: CustomNetworkImage(imageUrl: imageUrl, fit: BoxFit.cover),
      overlayBuilder: (context, controller) {
        final isInitialized =
            controller != null && controller.value.isInitialized;

        return Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: 200.h,
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.8),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Content & action details
            Positioned(
              bottom: MediaQuery.of(context).padding.bottom + 10.h,
              left: 16.w,
              right: 16.w,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          reel.restaurant.name,
                          style: context.textTheme.titleSmall
                              .withColor(context.colors.white)
                              ?.copyWith(fontSize: 16.sp),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      CustomContainer(
                        radiusAll: 10.r,
                        paddingVertical: 6.h,
                        paddingHorizontal: 10.w,
                        color: context.colors.white,
                        onTap: () async {
                          controller?.pause();
                          await context.push(
                            RoutePaths.storeDetails(reel.restaurant.id),
                          );
                          if (isActive && context.mounted) {
                            controller?.play();
                          }
                        },
                        child: Text(
                          context.l10n.view,
                          style: context.textTheme.labelLarge.withColor(
                            context.colors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10.h),
                  if (isInitialized)
                    VideoProgressIndicator(
                      controller,
                      allowScrubbing: true,
                      colors: VideoProgressColors(
                        playedColor: context.colors.white,
                        bufferedColor: context.colors.white.withValues(
                          alpha: 0.3,
                        ),
                        backgroundColor: context.colors.white.withValues(
                          alpha: 0.5,
                        ),
                      ),
                    ),
                  SizedBox(height: 12.h),
                  Text.rich(
                    TextSpan(
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        color: context.colors.white,
                        fontFamily: FontFamily.sFPro,
                      ),
                      children: [
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Icon(
                            Icons.star,
                            color: context.colors.ratingColor,
                            size: 12.r,
                          ),
                        ),
                        TextSpan(
                          text:
                              ' ${reel.restaurant.ratingAvg} (${reel.restaurant.ratingCount})  •  ',
                        ),
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Icon(
                            Icons.access_time,
                            color: context.colors.white,
                            size: 12.r,
                          ),
                        ),
                        TextSpan(
                          text: context.l10n.prepTime(
                            reel.restaurant.avgPrepTimeMins,
                          ),
                        ),
                        if (reel.restaurant.distanceKm > 0)
                          TextSpan(
                            text: context.l10n.distanceDot(
                              reel.restaurant.distanceKm % 1 == 0
                                  ? reel.restaurant.distanceKm.toInt()
                                  : reel.restaurant.distanceKm.toStringAsFixed(
                                      1,
                                    ),
                            ),
                          ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
