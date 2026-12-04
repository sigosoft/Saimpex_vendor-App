import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// A server image, used in place of [Image.network] with the same arguments.
///
/// [Image.network] downloaded every image again on each visit and decoded it
/// at full size: a 1600 px product photo shown as a 74 px thumbnail took
/// about 10 MB of memory, which made long lists slow on small phones.
/// This widget keeps the file in the disk cache (cached_network_image) and
/// decodes it at about the size it is shown.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage(
    this.src, {
    super.key,
    this.width,
    this.height,
    this.fit,
    this.alignment = Alignment.center,
    this.filterQuality = FilterQuality.medium,
    this.errorBuilder,
    this.loadingBuilder,
  });

  final String src;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final AlignmentGeometry alignment;
  final FilterQuality filterQuality;
  final ImageErrorWidgetBuilder? errorBuilder;
  final ImageLoadingBuilder? loadingBuilder;

  /// Longest side, in pixels, to decode the image at.
  ///
  /// Twice the larger shown side, so that a cover crop stays sharp for images
  /// up to 2:1; the screen width when the size isn't fixed.
  int _decodeSide(BuildContext context) {
    final ratio = MediaQuery.maybeDevicePixelRatioOf(context) ?? 2.0;
    final sides = [width, height].whereType<double>().where(
      (v) => v.isFinite && v > 0,
    );
    if (sides.isEmpty) {
      final screen = MediaQuery.maybeSizeOf(context)?.width ?? 400;
      return (screen * ratio).round();
    }
    final longest = sides.reduce((a, b) => a > b ? a : b);
    return (longest * ratio * 2).round();
  }

  @override
  Widget build(BuildContext context) {
    final side = _decodeSide(context);
    return Image(
      image: ResizeImage(
        CachedNetworkImageProvider(src),
        width: side,
        height: side,
        policy: ResizeImagePolicy.fit,
        allowUpscaling: false,
      ),
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      filterQuality: filterQuality,
      errorBuilder: errorBuilder,
      loadingBuilder: loadingBuilder,
    );
  }
}
