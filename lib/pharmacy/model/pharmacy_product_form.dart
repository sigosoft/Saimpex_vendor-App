/// One entry of a server list: a pharmacy category (`getPharmacyCategories`)
/// or a form / unit (`getPharmacyAttributes`, by `kind`). The server refuses
/// ids that are not in these lists, so the form must offer only these.
class PharmacyOption {
  const PharmacyOption({
    required this.id,
    required this.nameEn,
    this.nameFr = '',
    this.nameAr = '',
    this.kind = '',
  });

  final int id;
  final String nameEn;
  final String nameFr;
  final String nameAr;
  final String kind;

  static PharmacyOption? tryParse(dynamic json) {
    if (json is! Map) return null;
    final id = int.tryParse(json['id']?.toString() ?? '');
    String text(String key) => (json[key] ?? '').toString().trim();
    if (id == null || text('name_en').isEmpty) return null;
    return PharmacyOption(
      id: id,
      nameEn: text('name_en'),
      nameFr: text('name_fr'),
      nameAr: text('name_ar'),
      kind: text('kind'),
    );
  }

  static List<PharmacyOption> listOf(dynamic body) {
    final data = body is Map ? body['data'] : null;
    if (data is! List) return const [];
    return [for (final row in data) ?tryParse(row)];
  }

  /// The name for [lang], or null when the server has no translation (it
  /// copies the English name into the other languages in that case).
  String? translated(String lang) {
    final name = switch (lang) { 'fr' => nameFr, 'ar' => nameAr, _ => nameEn };
    return name.isEmpty || (lang != 'en' && name == nameEn) ? null : name;
  }
}

enum PharmacyField { image, category, form, unit, dosage, name, expiry, barcode, description, price, offer, stock, lowStock }

enum PharmacyFieldError {
  imageRequired,
  categoryRequired,
  nameRequired,
  expiryInvalid,
  priceInvalid,
  offerInvalid,
  offerAbovePrice,
  stockInvalid,
  stockWholeNumber,
  lowStockInvalid,
  lowStockNotBelowStock,
}

/// `yyyy-mm-dd` for the API from `mm/dd/yyyy`, `yyyy/mm/dd` or an ISO date.
/// Empty for no date, null when it is not a real date.
String? pharmacyExpiryForApi(String input) {
  final text = input.trim();
  if (text.isEmpty || text == '-' || text == '—' || text == 'null') return '';
  int? y, m, d;
  final slash = text.split('/');
  final iso = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})(?:[T ].*)?$').firstMatch(text);
  if (iso != null) {
    y = int.parse(iso[1]!);
    m = int.parse(iso[2]!);
    d = int.parse(iso[3]!);
  } else if (slash.length == 3 && slash[2].length == 4) {
    m = int.tryParse(slash[0]);
    d = int.tryParse(slash[1]);
    y = int.tryParse(slash[2]);
  } else if (slash.length == 3 && slash[0].length == 4) {
    y = int.tryParse(slash[0]);
    m = int.tryParse(slash[1]);
    d = int.tryParse(slash[2]);
  }
  if (y == null || m == null || d == null || y < 1900) return null;
  final date = DateTime(y, m, d);
  if (date.month != m || date.day != d) return null;
  return '$y-${'$m'.padLeft(2, '0')}-${'$d'.padLeft(2, '0')}';
}

final _decimal = RegExp(r'^\d+(\.\d+)?$');
final _whole = RegExp(r'^\d+$');

/// Checks the form before saving. On edit the low stock alert is not on the
/// screen and a product may be set to 0 (sold out), so those rules are for a
/// new product only.
Map<PharmacyField, PharmacyFieldError> validatePharmacyProduct({
  required bool isEdit,
  required bool hasImage,
  required bool hasCategory,
  required String name,
  required String expiry,
  required String price,
  required String offer,
  required String stock,
  required String lowStock,
}) {
  final errors = <PharmacyField, PharmacyFieldError>{};
  num? number(String s) => _decimal.hasMatch(s.trim()) ? num.parse(s.trim()) : null;
  int? whole(String s) => _whole.hasMatch(s.trim()) ? int.tryParse(s.trim()) : null;

  if (!isEdit && !hasImage) errors[PharmacyField.image] = PharmacyFieldError.imageRequired;
  if (!isEdit && !hasCategory) errors[PharmacyField.category] = PharmacyFieldError.categoryRequired;
  if (name.trim().isEmpty) errors[PharmacyField.name] = PharmacyFieldError.nameRequired;
  if (pharmacyExpiryForApi(expiry) == null) errors[PharmacyField.expiry] = PharmacyFieldError.expiryInvalid;

  final p = number(price);
  if (p == null || p <= 0) errors[PharmacyField.price] = PharmacyFieldError.priceInvalid;

  if (offer.trim().isNotEmpty) {
    final o = number(offer);
    if (o == null || o <= 0) {
      errors[PharmacyField.offer] = PharmacyFieldError.offerInvalid;
    } else if (p != null && p > 0 && o > p) {
      errors[PharmacyField.offer] = PharmacyFieldError.offerAbovePrice;
    }
  }

  final st = whole(stock);
  if (isEdit) {
    if (stock.trim().isNotEmpty && st == null) errors[PharmacyField.stock] = PharmacyFieldError.stockWholeNumber;
  } else {
    if (st == null || st <= 0) errors[PharmacyField.stock] = PharmacyFieldError.stockInvalid;
    if (lowStock.trim().isNotEmpty) {
      final low = whole(lowStock);
      if (low == null) {
        errors[PharmacyField.lowStock] = PharmacyFieldError.lowStockInvalid;
      } else if (st != null && st > 0 && low >= st) {
        errors[PharmacyField.lowStock] = PharmacyFieldError.lowStockNotBelowStock;
      }
    }
  }
  return errors;
}

/// The form field for a key of the server's validation reply.
PharmacyField? pharmacyFieldOf(String serverKey) => switch (serverKey.split('.').first) {
      'image' || 'images' => PharmacyField.image,
      'category_id' => PharmacyField.category,
      'form_id' || 'form' => PharmacyField.form,
      'unit_id' || 'unit' => PharmacyField.unit,
      'dosage' => PharmacyField.dosage,
      'name' || 'name_en' => PharmacyField.name,
      'expiry_date' => PharmacyField.expiry,
      'barcode' || 'serial_number' => PharmacyField.barcode,
      'description' => PharmacyField.description,
      'price' || 'mrp' => PharmacyField.price,
      'offer_price' || 'discount_price' => PharmacyField.offer,
      'stock' => PharmacyField.stock,
      'low_stock_alert' => PharmacyField.lowStock,
      _ => null,
    };
