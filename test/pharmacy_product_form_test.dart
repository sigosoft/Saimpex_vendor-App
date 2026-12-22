import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/pharmacy/model/pharmacy_product_form.dart';
import 'package:saimpex_vendor/pharmacy/view/pharmacy_add_product_screen.dart';

Map<PharmacyField, PharmacyFieldError> _check({
  bool isEdit = false,
  bool hasImage = true,
  bool hasCategory = true,
  String name = 'Paracetamol',
  String expiry = '12/31/2027',
  String price = '200',
  String offer = '180',
  String stock = '600',
  String lowStock = '50',
}) =>
    validatePharmacyProduct(
      isEdit: isEdit,
      hasImage: hasImage,
      hasCategory: hasCategory,
      name: name,
      expiry: expiry,
      price: price,
      offer: offer,
      stock: stock,
      lowStock: lowStock,
    );

const _categories = [
  PharmacyOption(id: 41, nameEn: 'Vitamins', nameFr: 'Vitamines', nameAr: 'فيتامينات'),
];
const _attributes = [
  PharmacyOption(id: 71, nameEn: 'Tablet', kind: 'form'),
  PharmacyOption(id: 72, nameEn: 'Strip', kind: 'unit'),
];

Widget _app(Widget child) => MaterialApp(
      localizationsDelegates: const [S.delegate],
      supportedLocales: S.delegate.supportedLocales,
      home: child,
    );

void main() {
  test('a valid product passes', () => expect(_check(), isEmpty));

  test("the tester's prices: offer 380 above selling 200", () {
    expect(_check(offer: '380'), {PharmacyField.offer: PharmacyFieldError.offerAbovePrice});
    expect(_check(offer: '200'), isEmpty);
    expect(_check(offer: ''), isEmpty);
  });

  test('prices and stock are positive numbers', () {
    for (final bad in ['', '0', '-5', 'abc', '1,000']) {
      expect(_check(price: bad, offer: '')[PharmacyField.price], PharmacyFieldError.priceInvalid, reason: bad);
      expect(_check(stock: bad, lowStock: '')[PharmacyField.stock], PharmacyFieldError.stockInvalid, reason: bad);
    }
    expect(_check(offer: '0')[PharmacyField.offer], PharmacyFieldError.offerInvalid);
    expect(_check(stock: '1.5', lowStock: '')[PharmacyField.stock], PharmacyFieldError.stockInvalid);
  });

  test('low stock alert is below the stock', () {
    expect(_check(lowStock: '600'), {PharmacyField.lowStock: PharmacyFieldError.lowStockNotBelowStock});
    expect(_check(lowStock: '599'), isEmpty);
    expect(_check(lowStock: ''), isEmpty);
    expect(_check(lowStock: 'x'), {PharmacyField.lowStock: PharmacyFieldError.lowStockInvalid});
  });

  test('edit: sold out, no new photo and a hidden low stock alert are fine', () {
    expect(_check(isEdit: true, hasImage: false, hasCategory: false, stock: '0', lowStock: '10'), isEmpty);
  });

  test('missing image, category and name', () {
    expect(_check(hasImage: false, hasCategory: false, name: ' ').keys,
        {PharmacyField.image, PharmacyField.category, PharmacyField.name});
  });

  test('expiry date', () {
    expect(pharmacyExpiryForApi('6/5/2027'), '2027-06-05');
    expect(pharmacyExpiryForApi('2027-06-05T00:00:00.000000Z'), '2027-06-05');
    expect(pharmacyExpiryForApi(''), '');
    expect(pharmacyExpiryForApi('—'), '');
    for (final bad in ['12/2027', '31/12/2027', '02/30/2027', 'soon']) {
      expect(pharmacyExpiryForApi(bad), isNull, reason: bad);
    }
  });

  test('server lists and server field names', () {
    final list = PharmacyOption.listOf({
      'data': [
        {'id': 9, 'name_en': 'Strip', 'name_fr': 'Strip', 'name_ar': 'شريط', 'kind': 'unit'},
        {'id': null, 'name_en': 'x'},
      ],
    });
    expect(list.single.id, 9);
    expect(list.single.translated('ar'), 'شريط');
    expect(list.single.translated('fr'), isNull, reason: 'a copy of the English name');
    expect(pharmacyFieldOf('images.0'), PharmacyField.image);
    expect(pharmacyFieldOf('unit_id'), PharmacyField.unit);
    expect(pharmacyFieldOf('tags'), isNull);
  });

  testWidgets('the pickers offer the server lists and errors show under the fields', (t) async {
    t.view.physicalSize = const Size(1080, 5000);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(_app(PharmacyAddProductScreen(
      loadOptions: () async => (_categories, _attributes),
    )));
    await t.pumpAndSettle();

    // Category, form, dosage, unit.
    await t.tap(find.text('Select Category').at(0));
    await t.pumpAndSettle();
    expect(find.text('Medical Devices'), findsNothing);
    await t.tap(find.text('Vitamins'));
    await t.pumpAndSettle();
    await t.tap(find.text('Select Category').last);
    await t.pumpAndSettle();
    await t.tap(find.text('Strip'));
    await t.pumpAndSettle();
    expect(find.text('Vitamins'), findsOneWidget);
    expect(find.text('Strip'), findsWidgets);

    final fields = find.byType(TextField);
    final n = t.widgetList(fields).length;
    await t.enterText(fields.at(n - 4), '200');
    await t.enterText(fields.at(n - 3), '380');
    await t.enterText(fields.at(n - 2), '600');
    await t.enterText(fields.at(n - 1), '700');
    await t.tap(find.text('Save Product'));
    await t.pumpAndSettle();
    expect(find.text('Please select at least one product image'), findsOneWidget);
    expect(find.text('Please enter product name'), findsOneWidget);
    expect(find.text('Select a category.'), findsNothing);
    expect(find.text("Offer price can't be more than the selling price."), findsOneWidget);
    expect(find.text('Low stock alert must be less than the available stock.'), findsOneWidget);

    // Correcting a field takes its message away.
    await t.enterText(fields.at(n - 3), '180');
    await t.pump();
    expect(find.text("Offer price can't be more than the selling price."), findsNothing);
  });
}
