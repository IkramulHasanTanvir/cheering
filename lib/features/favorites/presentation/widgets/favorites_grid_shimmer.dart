import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

import 'package:cheering/core/widgets/widgets.dart';

/// Grid layout shared by the favorites grid and its loading placeholder.
SliverGridDelegate favoritesGridDelegate() =>
    SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      mainAxisSpacing: 16.w,
      crossAxisSpacing: 12.w,
      childAspectRatio: 174 / 200,
    );

/// Placeholder tiles while favorites load, as a sliver grid.
class FavoritesGridShimmer extends StatelessWidget with BuildsSliver {
  const FavoritesGridShimmer({super.key, this.count = 6});

  final int count;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: EdgeInsets.all(16.w),
      sliver: SliverGrid.builder(
        gridDelegate: favoritesGridDelegate(),
        itemCount: count,
        itemBuilder: (context, index) => Shimmer.fromColors(
          baseColor: context.colors.borderTertiary,
          highlightColor: context.colors.background,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Bone(height: 124.w, radius: 12.r),
              SizedBox(height: 10.w),
              _Bone(width: 110.w, height: 14.w),
              SizedBox(height: 6.w),
              _Bone(width: 140.w, height: 12.w),
            ],
          ),
        ),
      ),
    );
  }
}

class _Bone extends StatelessWidget {
  const _Bone({required this.height, this.width, this.radius});

  final double height;
  final double? width;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width ?? double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius ?? 4.r),
      ),
    );
  }
}
