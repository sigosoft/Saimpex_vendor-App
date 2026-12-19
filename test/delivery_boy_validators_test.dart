import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saimpex_vendor/utils/delivery_boy_validators.dart';

void main() {
  test('names: any script, spaces, apostrophe, dash', () {
    for (final ok in ['Mohamed Ould Sidi', 'محمد ولد سيدي', "N'Diaye", 'Jean-Luc', 'Émile']) {
      expect(DeliveryBoyValidators.name(ok), isNull, reason: ok);
    }
    expect(DeliveryBoyValidators.name('Ali2'), DeliveryBoyFieldError.nameLetters);
    expect(DeliveryBoyValidators.name('A'), DeliveryBoyFieldError.nameLength);
    expect(DeliveryBoyValidators.name('  '), DeliveryBoyFieldError.required);
  });
  test('email like the server', () {
    expect(DeliveryBoyValidators.email('a.b@demo.saimpex.test'), isNull);
    expect(DeliveryBoyValidators.email('abc@'), DeliveryBoyFieldError.emailInvalid);
  });
  test('mobile length per country', () {
    expect(DeliveryBoyValidators.mobile('12345678', 8), isNull);
    expect(DeliveryBoyValidators.mobile('1234567', 8), DeliveryBoyFieldError.mobileLength);
    expect(DeliveryBoyValidators.mobile('12a45678', 8), DeliveryBoyFieldError.mobileDigits);
    expect(DeliveryBoyValidators.mobile('123456', 0), isNull);
    expect(DeliveryBoyValidators.mobile('12345', 0), DeliveryBoyFieldError.mobileLength);
  });
  test('account: digits or IBAN', () {
    expect(DeliveryBoyValidators.account('12345678'), isNull);
    expect(DeliveryBoyValidators.account('MR13 0002 0001 0100 0012 3456 753'), isNull);
    expect(DeliveryBoyValidators.account('12ab'), DeliveryBoyFieldError.accountFormat);
    expect(DeliveryBoyValidators.account('12345'), DeliveryBoyFieldError.accountFormat);
  });
  test('swift optional, 8 or 11', () {
    expect(DeliveryBoyValidators.swift(''), isNull);
    expect(DeliveryBoyValidators.swift('BMMRMRMR'), isNull);
    expect(DeliveryBoyValidators.swift('BMMRMRMRXXX'), isNull);
    expect(DeliveryBoyValidators.swift('BMMR12'), DeliveryBoyFieldError.swiftFormat);
  });
  test('bank, country, licence, salary', () {
    expect(DeliveryBoyValidators.bank('Banque Populaire de Mauritanie (BPM)'), isNull);
    expect(DeliveryBoyValidators.bank('Bank#1'), DeliveryBoyFieldError.bankFormat);
    expect(DeliveryBoyValidators.country('Mauritanie'), isNull);
    expect(DeliveryBoyValidators.country('MR1'), DeliveryBoyFieldError.countryLetters);
    expect(DeliveryBoyValidators.licence(''), isNull);
    expect(DeliveryBoyValidators.licence('AB-123'), isNull);
    expect(DeliveryBoyValidators.licence('AB 123'), DeliveryBoyFieldError.licenceFormat);
    expect(DeliveryBoyValidators.salary('15000'), isNull);
    expect(DeliveryBoyValidators.salary('0'), DeliveryBoyFieldError.salaryRange);
    expect(DeliveryBoyValidators.salary('2000000'), DeliveryBoyFieldError.salaryRange);
  });
  test('Arabic-Indic digits become 0-9', () {
    final out = LatinDigitsFormatter().formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(text: '٩٥٢٠٠٠٤١'),
    );
    expect(out.text, '95200041');
  });
}
