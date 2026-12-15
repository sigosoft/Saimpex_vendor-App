import 'package:flutter_test/flutter_test.dart';
import 'package:saimpex_vendor/configs/Dioclient.dart';

void main() {
  fitWholePhotoTests();
  test('reads enhanced_url from a successful pipeline response', () {
    final url = photoroomResultUrl({
      'status': true,
      'data': {
        'status': 'completed',
        'enhanced_url': 'https://res.cloudinary.com/x/image/upload/a.jpg',
      },
    });
    expect(url, 'https://res.cloudinary.com/x/image/upload/a.jpg');
  });

  test('falls back to cloudinary_url and accepts a JSON string', () {
    final url = photoroomResultUrl(
      '{"status":true,"data":{"cloudinary_url":"https://c.test/b.png"}}',
    );
    expect(url, 'https://c.test/b.png');
  });

  test('returns null when the feature is off or the call failed', () {
    expect(
      photoroomResultUrl({
        'status': false,
        'data': {'status': 'unavailable'},
      }),
      isNull,
    );
    expect(photoroomResultUrl({'status': 'false', 'data': []}), isNull);
    expect(photoroomResultUrl('not json'), isNull);
    expect(photoroomResultUrl(null), isNull);
  });

  test('ignores a link that is not https', () {
    expect(
      photoroomResultUrl({
        'status': true,
        'data': {'enhanced_url': 'http://insecure.test/a.jpg'},
      }),
      isNull,
    );
  });
}

void fitWholePhotoTests() {
  const old =
      'https://res.cloudinary.com/x/image/upload/c_fill,g_auto,ar_1:1,w_1200/e_auto_brightness/e_auto_contrast/q_auto,f_auto/v1/a/b';
  const sharp =
      'https://res.cloudinary.com/x/image/upload/c_lpad,ar_1:1,w_1600,b_white/e_auto_brightness/e_auto_contrast/e_vibrance:20/e_sharpen:60/q_90,f_jpg/v1/a/b';

  test('old square-fill link becomes whole, sharp and rich in colour', () {
    expect(fitWholePhoto(old), sharp);
  });

  test('the #328 c_pad link is upgraded too', () {
    expect(
      fitWholePhoto(
        'https://res.cloudinary.com/x/image/upload/c_pad,ar_1:1,w_1200,b_white/e_auto_brightness/e_auto_contrast/q_auto,f_auto/v1/a/b',
      ),
      sharp,
    );
  });

  test('a link the new backend already made is left alone', () {
    expect(fitWholePhoto(sharp), sharp);
    expect(fitWholePhoto('https://example.com/a.jpg'), 'https://example.com/a.jpg');
  });
}
