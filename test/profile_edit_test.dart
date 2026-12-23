import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saimpex_vendor/utils/profile_changes.dart';
import 'package:saimpex_vendor/utils/vendor_initials.dart';
import 'package:saimpex_vendor/utils/widgets/name_letter_avatar.dart';

void main() {
  test('the first letter of the name, whatever the language', () {
    expect(vendorFirstLetter('Le Méchoui du Ksar'), 'L');
    expect(vendorFirstLetter('  élite pharmacy'), 'É');
    expect(vendorFirstLetter('صيدلية'), 'ص');
    expect(vendorFirstLetter(''), '');
    expect(vendorFirstLetter(null), '');
  });

  test('the editor starts on the saved country, not always +222', () {
    expect(countryForDialCode('+91').phoneCode, '91');
    expect(countryForDialCode('222').phoneCode, '222');
    expect(countryForDialCode(null).phoneCode, '222');
    expect(countryForDialCode('+99999').phoneCode, '222');
  });

  test('a name change on an Indian number does not ask for a code', () {
    final code = '+${countryForDialCode('+91').phoneCode}';
    expect(
      phoneNumberChanged(
        savedCode: '+91',
        savedMobile: '9876543210',
        code: code,
        mobile: '9876543210',
      ),
      isFalse,
    );
  });

  test('a new number or a new country does ask for a code', () {
    bool changed(String code, String mobile) => phoneNumberChanged(
      savedCode: '222',
      savedMobile: '44112233',
      code: code,
      mobile: mobile,
    );
    expect(changed('+222', '44112233'), isFalse);
    expect(changed('+222', '44112234'), isTrue);
    expect(changed('+91', '44112233'), isTrue);
  });

  for (final image in [null, '', 'null']) {
    testWidgets('no photo ($image): the letter is shown', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: NameLetterAvatar(name: 'testing Pharmacy', image: image)),
      );
      expect(find.text('T'), findsOneWidget);
      expect(find.byType(Image), findsNothing);
    });
  }
}
