import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cheering/core/utils/assets/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import 'package:cheering/core/widgets/image_preview_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Custom Network Image
// ─────────────────────────────────────────────────────────────────────────────

class CustomNetworkImage extends StatelessWidget {
  const CustomNetworkImage({
    super.key,
    this.child,
    this.colorFilter,
    this.imageUrl,
    this.imageFile,
    this.fallbackAsset,
    this.backgroundColor,
    this.height,
    this.width,
    this.border,
    this.borderRadius,
    this.boxShape = BoxShape.rectangle,
    this.boxShadow,
    this.elevation = false,
    this.fit,
  }) : _enablePreview = false;

  const CustomNetworkImage.view({
    super.key,
    this.child,
    this.colorFilter,
    this.imageUrl,
    this.imageFile,
    this.fallbackAsset,
    this.backgroundColor,
    this.height,
    this.width,
    this.border,
    this.borderRadius,
    this.boxShape = BoxShape.rectangle,
    this.boxShadow,
    this.elevation = false,
    this.fit,
  }) : _enablePreview = true;
  final String? imageUrl;
  final File? imageFile;
  final Widget? fallbackAsset;

  final double? height;
  final double? width;

  final Border? border;
  final double? borderRadius;
  final BoxShape boxShape;

  final Color? backgroundColor;
  final Widget? child;
  final ColorFilter? colorFilter;

  final List<BoxShadow>? boxShadow;
  final bool elevation;
  final BoxFit? fit;

  final bool _enablePreview;

  // ── Helpers ────────────────────────────────────────────────────────────────

  BorderRadius get _radius {
    if (boxShape == BoxShape.circle) return BorderRadius.circular(9999);
    return borderRadius != null
        ? BorderRadius.circular(borderRadius!)
        : BorderRadius.zero;
  }

  String get _heroTag {
    final url = imageUrl?.trim() ?? '';
    return url.isNotEmpty ? 'cni_$url' : 'cni_file_${imageFile?.path ?? ''}';
  }

  // ── Preview ────────────────────────────────────────────────────────────────

  void _openPreview(BuildContext context, ImageProvider provider) {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.transparent,
        transitionDuration: const Duration(milliseconds: 250),
        pageBuilder: (_, _, _) =>
            ImagePreviewScreen(imageProvider: provider, heroTag: _heroTag),
        transitionsBuilder: (_, anim, _, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    if (imageFile != null) {
      return _Preview(
        image: this,
        provider: FileImage(imageFile!),
        child: _ImageBox(
          image: this,
          fileChild: Image.file(imageFile!, fit: fit ?? BoxFit.cover),
        ),
      );
    }

    final url = imageUrl?.trim() ?? '';

    if (url.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: url,
        memCacheWidth: (width != null && width!.isFinite)
            ? width!.toInt()
            : null,
        memCacheHeight: (height != null && height!.isFinite)
            ? height!.toInt()
            : null,
        fadeInDuration: Duration.zero,
        fadeOutDuration: Duration.zero,

        imageBuilder: (ctx, provider) => _Preview(
          image: this,
          provider: provider,
          child: _ImageBox(image: this, provider: provider),
        ),
        placeholder: (_, _) => Shimmer.fromColors(
          baseColor: Colors.grey.shade200,
          highlightColor: Colors.grey.shade50,
          child: _ImageBox(image: this, shimmer: true),
        ),
        errorWidget: (_, _, err) {
          debugPrint('❌ Image load error: $err');
          return _Fallback(image: this);
        },
      );
    }

    return _Fallback(image: this);
  }

  BoxDecoration _decoration({ImageProvider? provider, bool shimmer = false}) {
    return BoxDecoration(
      color: shimmer ? Colors.grey.withValues(alpha: 0.4) : backgroundColor,
      boxShadow:
          boxShadow ??
          (elevation
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 20,
                    spreadRadius: 6,
                  ),
                ]
              : null),
      border: border,
      borderRadius: boxShape == BoxShape.circle ? null : _radius,
      shape: boxShape,
      image: provider != null
          ? DecorationImage(
              image: provider,
              fit: fit ?? BoxFit.cover,
              colorFilter: colorFilter,
            )
          : null,
    );
  }
}

/// Opens a full-screen preview on tap when the image allows it.
class _Preview extends StatelessWidget {
  const _Preview({
    required this.image,
    required this.provider,
    required this.child,
  });

  final CustomNetworkImage image;
  final ImageProvider provider;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!image._enablePreview) return child;
    return GestureDetector(
      onTap: () => image._openPreview(context, provider),
      child: Hero(tag: image._heroTag, child: child),
    );
  }
}

/// The sized, decorated box the picture is painted into.
class _ImageBox extends StatelessWidget {
  const _ImageBox({
    required this.image,
    this.provider,
    this.shimmer = false,
    this.fileChild,
  });

  final CustomNetworkImage image;
  final ImageProvider? provider;
  final bool shimmer;
  final Widget? fileChild;

  @override
  Widget build(BuildContext context) {
    final fileChild = this.fileChild;
    return Container(
      height: image.height,
      width: image.width,
      decoration: image._decoration(provider: provider, shimmer: shimmer),
      child: fileChild != null
          ? ClipRRect(borderRadius: image._radius, child: fileChild)
          : image.child,
    );
  }
}

/// Shown when there is no image or it failed to load.
class _Fallback extends StatelessWidget {
  const _Fallback({required this.image});

  final CustomNetworkImage image;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      height: image.height,
      width: image.width,
      decoration: image._decoration(),
      child: ClipRRect(
        borderRadius: image._radius,
        child:
            image.fallbackAsset ??
            Assets.images.placeholder.image(
              height: image.height,
              width: image.width,
              fit: BoxFit.cover,
            ),
      ),
    );
  }
}
