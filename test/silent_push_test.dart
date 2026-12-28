import 'package:flutter_test/flutter_test.dart';
import 'package:saimpex_vendor/utils/push_kind.dart';

void main() {
  test('silent=1 marks a log-only push', () {
    expect(isSilentPush({'silent': '1', 'type': 'delivery_completed'}), isTrue);
    expect(isSilentPush({'silent': 1}), isTrue);
  });
  test('other pushes are not silent', () {
    expect(isSilentPush({'type': 'new_order_request'}), isFalse);
    expect(isSilentPush({'silent': '0'}), isFalse);
    expect(isSilentPush({}), isFalse);
  });
}
