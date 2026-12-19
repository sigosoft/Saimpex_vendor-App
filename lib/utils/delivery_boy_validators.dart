import 'package:flutter/services.dart';

/// Turns Arabic-Indic (٠-٩) and Persian (۰-۹) digits into 0-9, so an Arabic
/// keyboard works in the number fields.
class LatinDigitsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final t = newValue.text.replaceAllMapped(RegExp('[\u0660-\u0669\u06F0-\u06F9]'), (m) {
      final c = m[0]!.codeUnitAt(0);
      return String.fromCharCode(0x30 + (c >= 0x06F0 ? c - 0x06F0 : c - 0x0660));
    });
    return t == newValue.text ? newValue : newValue.copyWith(text: t);
  }
}

/// Rules for the Add / Edit Delivery Boy form (tester report, 19 Dec).
/// The server applies the same rules (backend `DeliveryBoyController::fieldRules`).
/// Each check returns an error kind, or null when the value is fine.
enum DeliveryBoyFieldError {
  required,
  nameLetters,
  nameLength,
  emailInvalid,
  mobileDigits,
  mobileLength,
  addressLength,
  holderLetters,
  accountFormat,
  bankFormat,
  swiftFormat,
  countryLetters,
  licenceFormat,
  salaryRange,
}

class DeliveryBoyValidators {
  DeliveryBoyValidators._();

  // Letters of any script (Arabic, accents), spaces, ' and - (N'Diaye, Ould-Mohamed).
  static final _personName = RegExp(r"^[\p{L}\p{M}\s'\-]+$", unicode: true);
  static final _country = RegExp(r"^[\p{L}\p{M}\s\-]+$", unicode: true);
  static final _bankName = RegExp(r"^[\p{L}\p{M}\s.&'(),\-]+$", unicode: true);
  // Same pattern as the server.
  static final _email = RegExp(
    r'^([a-z0-9\+_\-]+)(\.[a-z0-9\+_\-]+)*@([a-z0-9\-]+\.)+[a-z]{2,6}$',
    caseSensitive: false,
  );
  static final _digits = RegExp(r'^\d+$');
  static final _account = RegExp(r'^(\d{6,30}|[A-Z]{2}\d{2}[A-Z0-9]{10,30})$');
  static final _swift = RegExp(r'^[A-Za-z]{6}[A-Za-z0-9]{2}([A-Za-z0-9]{3})?$');
  static final _licence = RegExp(r'^[A-Za-z0-9\-]{1,20}$');

  static const nameMax = 50;
  static const holderMax = 100;
  static const bankMax = 100;
  static const countryMax = 60;
  static const addressMax = 255;
  static const emailMax = 200;
  static const accountMax = 40;
  static const swiftMax = 11;
  static const licenceMax = 20;
  static const salaryMax = 1000000.0;

  static DeliveryBoyFieldError? name(String v) {
    final t = v.trim();
    if (t.isEmpty) return DeliveryBoyFieldError.required;
    if (!_personName.hasMatch(t)) return DeliveryBoyFieldError.nameLetters;
    if (t.length < 2 || t.length > nameMax) return DeliveryBoyFieldError.nameLength;
    return null;
  }

  static DeliveryBoyFieldError? email(String v) {
    final t = v.trim();
    if (t.isEmpty) return DeliveryBoyFieldError.required;
    if (t.length > emailMax || !_email.hasMatch(t)) {
      return DeliveryBoyFieldError.emailInvalid;
    }
    return null;
  }

  /// [length] = the selected country's mobile length (0 = unknown: 6 to 15 digits).
  static DeliveryBoyFieldError? mobile(String v, int length) {
    final t = v.trim();
    if (t.isEmpty) return DeliveryBoyFieldError.required;
    if (!_digits.hasMatch(t)) return DeliveryBoyFieldError.mobileDigits;
    final ok = length > 0 ? t.length == length : t.length >= 6 && t.length <= 15;
    return ok ? null : DeliveryBoyFieldError.mobileLength;
  }

  static DeliveryBoyFieldError? address(String v) {
    final t = v.trim();
    if (t.isEmpty) return DeliveryBoyFieldError.required;
    if (t.length < 3 || t.length > addressMax) return DeliveryBoyFieldError.addressLength;
    return null;
  }

  static DeliveryBoyFieldError? holder(String v) {
    final t = v.trim();
    if (t.isEmpty) return DeliveryBoyFieldError.required;
    if (t.length > holderMax || !_personName.hasMatch(t)) {
      return DeliveryBoyFieldError.holderLetters;
    }
    return null;
  }

  /// Account number without spaces or dashes, upper case: what is sent.
  static String cleanAccount(String v) =>
      v.toUpperCase().replaceAll(RegExp(r'[\s\-]'), '');

  static DeliveryBoyFieldError? account(String v) {
    if (v.trim().isEmpty) return DeliveryBoyFieldError.required;
    return _account.hasMatch(cleanAccount(v)) ? null : DeliveryBoyFieldError.accountFormat;
  }

  static DeliveryBoyFieldError? bank(String v) {
    final t = v.trim();
    if (t.isEmpty) return DeliveryBoyFieldError.required;
    if (t.length > bankMax || !_bankName.hasMatch(t)) return DeliveryBoyFieldError.bankFormat;
    return null;
  }

  /// Optional.
  static DeliveryBoyFieldError? swift(String v) {
    final t = v.trim();
    if (t.isEmpty) return null;
    return _swift.hasMatch(t) ? null : DeliveryBoyFieldError.swiftFormat;
  }

  static DeliveryBoyFieldError? country(String v) {
    final t = v.trim();
    if (t.isEmpty) return DeliveryBoyFieldError.required;
    if (t.length > countryMax || !_country.hasMatch(t)) {
      return DeliveryBoyFieldError.countryLetters;
    }
    return null;
  }

  /// Optional.
  static DeliveryBoyFieldError? licence(String v) {
    final t = v.trim();
    if (t.isEmpty) return null;
    return _licence.hasMatch(t) ? null : DeliveryBoyFieldError.licenceFormat;
  }

  static DeliveryBoyFieldError? salary(String v) {
    final t = v.trim();
    if (t.isEmpty) return DeliveryBoyFieldError.required;
    final n = double.tryParse(t);
    if (n == null || n <= 0 || n > salaryMax) return DeliveryBoyFieldError.salaryRange;
    return null;
  }
}
