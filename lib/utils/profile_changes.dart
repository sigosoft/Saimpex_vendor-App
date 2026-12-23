import 'package:country_picker/country_picker.dart';

String _digits(String? value) => (value ?? '').replaceAll(RegExp(r'\D'), '');

/// The country of a saved dialling code ("+91", "91"); Mauritania when it is
/// missing or unknown.
Country countryForDialCode(String? code) {
  final digits = _digits(code);
  if (digits.isNotEmpty) {
    try {
      return CountryParser.parsePhoneCode(digits);
    } catch (_) {}
  }
  return Country.parse('MR');
}

/// True when the number really changed: it then needs a WhatsApp code.
/// "+222" and "222" are the same code; a missing saved code means +222.
bool phoneNumberChanged({
  required String? savedCode,
  required String? savedMobile,
  required String code,
  required String mobile,
}) {
  final saved = _digits(savedCode).isEmpty ? '222' : _digits(savedCode);
  return _digits(code) != saved || mobile.trim() != (savedMobile ?? '').trim();
}
