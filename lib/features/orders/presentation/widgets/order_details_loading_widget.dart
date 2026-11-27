import 'package:cheering/core/theme/app_theme_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

class OrderDetailsLoadingWidget extends StatelessWidget {
  const OrderDetailsLoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: context.colors.borderTertiary,
      highlightColor: context.colors.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Box(height: 180.w),
          SizedBox(height: 20.w),
          _Box(width: 110.w, height: 16.w),
          SizedBox(height: 12.w),
          _Box(height: 100.w),
          SizedBox(height: 20.w),
          _Box(width: 110.w, height: 16.w),
          SizedBox(height: 12.w),
          _Box(height: 160.w),
        ],
      ),
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({this.width, required this.height});

  final double? width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
      ),
    );
  }
}
