import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:saimpex_vendor/generated/l10n.dart';

/// A quick check of a photo before it is cropped and uploaded: resolution,
/// brightness and sharpness. Thresholds were calibrated on real product photos
/// (a sharp photo scores 360-490 for sharpness at 512 px, a blurred one about
/// 100; a normal photo averages 60-130 brightness).
class PhotoQuality {
  const PhotoQuality({
    required this.width,
    required this.height,
    required this.brightness,
    required this.sharpness,
  });

  final int width;
  final int height;

  /// Mean luminance, 0 (black) to 255 (white).
  final double brightness;

  /// Variance of the Laplacian at 512 px; low means blurry.
  final double sharpness;

  bool get lowResolution => math.min(width, height) < 600;
  bool get tooDark => brightness < 40;
  bool get overexposed => brightness > 235;
  // A very dark photo always scores low for sharpness; report only the darkness.
  bool get blurry => !tooDark && sharpness < 140;
  bool get hasIssues => lowResolution || tooDark || overexposed || blurry;
}

/// Analyse the photo at [path]; null when it cannot be read (then no warning is
/// shown and the photo goes on as before).
Future<PhotoQuality?> analyzePhoto(String path) async {
  try {
    final bytes = await File(path).readAsBytes();
    return await compute(analyzePhotoBytes, bytes);
  } catch (e) {
    debugPrint('[photo_quality] could not analyse $path: $e');
    return null;
  }
}

/// The analysis itself (top level so it can run in an isolate, and be tested).
PhotoQuality? analyzePhotoBytes(Uint8List bytes) {
  try {
    return _analyze(bytes);
  } catch (_) {
    // Not a readable image: no result, so no warning is shown.
    return null;
  }
}

PhotoQuality? _analyze(Uint8List bytes) {
  var image = img.decodeImage(bytes);
  if (image == null) return null;
  image = img.bakeOrientation(image);
  final width = image.width;
  final height = image.height;

  final longest = math.max(width, height);
  final small = longest > 512
      ? img.copyResize(
          image,
          width: width >= height ? 512 : null,
          height: height > width ? 512 : null,
          interpolation: img.Interpolation.average,
        )
      : image;
  final w = small.width;
  final h = small.height;
  if (w < 3 || h < 3) return null;

  final lum = Float64List(w * h);
  var sum = 0.0;
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final p = small.getPixel(x, y);
      final l = 0.299 * p.r + 0.587 * p.g + 0.114 * p.b;
      lum[y * w + x] = l;
      sum += l;
    }
  }
  final mean = sum / (w * h);

  // Variance of the 3x3 Laplacian over the interior pixels.
  var lapSum = 0.0;
  var lapSq = 0.0;
  var n = 0;
  for (var y = 1; y < h - 1; y++) {
    for (var x = 1; x < w - 1; x++) {
      final i = y * w + x;
      final v = lum[i - 1] + lum[i + 1] + lum[i - w] + lum[i + w] - 4 * lum[i];
      lapSum += v;
      lapSq += v * v;
      n++;
    }
  }
  final lapMean = lapSum / n;
  final variance = lapSq / n - lapMean * lapMean;

  return PhotoQuality(
    width: width,
    height: height,
    brightness: mean,
    sharpness: variance,
  );
}

/// Warn the vendor when a photo is blurry, too dark, overexposed or small, and
/// let them choose another one or use it anyway. Returns true to go on with the
/// photo (also when nothing is wrong or it could not be analysed).
Future<bool> confirmPhotoQuality(BuildContext context, XFile photo) async {
  final q = await analyzePhoto(photo.path);
  if (q == null || !q.hasIssues || !context.mounted) return true;

  final s = S.of(context);
  final issues = <String>[
    if (q.blurry) s.photoIssueBlurry,
    if (q.tooDark) s.photoIssueDark,
    if (q.overexposed) s.photoIssueBright,
    if (q.lowResolution) s.photoIssueLowRes(q.width, q.height),
  ];

  final useIt = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: Colors.white,
      title: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: Color(0xFFFF5216)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              s.photoCheckTitle,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final text in issues)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('•  '),
                  Expanded(child: Text(text)),
                ],
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(
            s.photoUseAnyway,
            style: const TextStyle(color: Color(0xFF6B7280)),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(
            s.photoChooseAnother,
            style: const TextStyle(
              color: Color(0xFFFF5216),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
  return useIt ?? true;
}
