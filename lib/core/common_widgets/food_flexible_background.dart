import 'dart:io';

import 'package:cheering/core/utils/assets/assets.gen.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';

class FoodFlexibleBackground extends StatelessWidget {
  const FoodFlexibleBackground({
    super.key,
    required this.imageUrl,
    this.mediaType,
    this.fallbackAsset,
  });

  final String imageUrl;
  final String? mediaType;
  final Widget? fallbackAsset;

  bool get _isLottie =>
      mediaType?.toUpperCase() == 'LOTTIE' ||
      imageUrl.toLowerCase().endsWith('.json');

  @override
  Widget build(BuildContext context) {
    final defaultFallback =
        fallbackAsset ??
        Assets.lotties.banner.lottie(
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.cover,
        );

    final Widget content;
    if (_isLottie && imageUrl.isNotEmpty) {
      content = _CachedLottie(url: imageUrl, fallback: defaultFallback);
    } else {
      content = CustomNetworkImage(
        imageUrl: imageUrl,
        fallbackAsset: defaultFallback,
      );
    }

    return CustomContainer(
      height: 300.w,
      bottomRight: 20.w,
      bottomLeft: 20.w,
      paddingBottom: 24.w,
      child: ClipRRect(
        borderRadius: BorderRadius.only(
          bottomRight: Radius.circular(20.w),
          bottomLeft: Radius.circular(20.w),
        ),
        child: content,
      ),
    );
  }
}

/// `Lottie.network` only caches in memory, so the banner was downloaded again
/// on every app open. This keeps the file on disk and plays it from there.
class _CachedLottie extends StatefulWidget {
  const _CachedLottie({required this.url, required this.fallback});

  final String url;
  final Widget fallback;

  @override
  State<_CachedLottie> createState() => _CachedLottieState();
}

class _CachedLottieState extends State<_CachedLottie> {
  late Future<File> _file = DefaultCacheManager().getSingleFile(widget.url);

  @override
  void didUpdateWidget(_CachedLottie oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _file = DefaultCacheManager().getSingleFile(widget.url);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<File>(
      future: _file,
      builder: (context, snapshot) {
        if (snapshot.hasError) return widget.fallback;
        final file = snapshot.data;
        if (file == null) return widget.fallback;
        return Lottie.file(
          file,
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => widget.fallback,
        );
      },
    );
  }
}
