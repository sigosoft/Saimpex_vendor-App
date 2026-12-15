import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:saimpex_vendor/utils/photo_quality.dart';

Uint8List _png(img.Image i) => Uint8List.fromList(img.encodePng(i));

/// A textured image: coloured noise with edges, like a sharp photo.
img.Image _sharp(int w, int h, {int base = 110}) {
  final rnd = math.Random(7);
  final i = img.Image(width: w, height: h);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final block = ((x ~/ 6) + (y ~/ 6)) % 2 == 0 ? 40 : -40;
      final v = (base + block + rnd.nextInt(40) - 20).clamp(0, 255);
      i.setPixelRgb(x, y, v, v, v);
    }
  }
  return i;
}

void main() {
  test('a sharp, well lit, large photo has no issues', () {
    final q = analyzePhotoBytes(_png(_sharp(1200, 900)))!;
    expect(q.hasIssues, isFalse, reason: '${q.brightness} ${q.sharpness}');
  });

  test('a blurred photo is flagged as blurry', () {
    final blurred = img.gaussianBlur(_sharp(1200, 900), radius: 14);
    final q = analyzePhotoBytes(_png(blurred))!;
    expect(q.blurry, isTrue, reason: 'sharpness ${q.sharpness}');
  });

  test('a very dark photo is flagged as too dark', () {
    final q = analyzePhotoBytes(_png(_sharp(1200, 900, base: 10)))!;
    expect(q.tooDark, isTrue, reason: 'brightness ${q.brightness}');
    expect(q.blurry, isFalse, reason: 'a dark photo is reported as dark only');
  });

  test('a washed-out photo is flagged as overexposed', () {
    final q = analyzePhotoBytes(_png(_sharp(1200, 900, base: 270)))!;
    expect(q.overexposed, isTrue, reason: 'brightness ${q.brightness}');
  });

  test('a small photo is flagged as low resolution', () {
    final q = analyzePhotoBytes(_png(_sharp(400, 300)))!;
    expect(q.lowResolution, isTrue);
    expect(q.width, 400);
    expect(q.height, 300);
  });

  test('bytes that are not an image give no result (no warning shown)', () {
    expect(analyzePhotoBytes(Uint8List.fromList([1, 2, 3, 4])), isNull);
  });
}
