import 'package:flutter_test/flutter_test.dart';
import 'package:saimpex_vendor/configs/Dioclient.dart';

void main() {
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
