import 'package:flutter_test/flutter_test.dart';
import 'package:saimpex_vendor/configs/ApiConfigs.dart';

void main() {
  // `flutter test` passes no --dart-define, so this is the default build.
  test('a build with no server flag talks to staging', () {
    expect(ApiConfigs.env, 'staging');
    expect(ApiConfigs.isLive, isFalse);
    expect(ApiConfigs.BASE_URL,
        'https://staging.saimpexenterprise.com/api/vendorapp/');
    expect(ApiConfigs.IMAGE_URL,
        'https://staging.saimpexenterprise.com/storage/');
  });
}
