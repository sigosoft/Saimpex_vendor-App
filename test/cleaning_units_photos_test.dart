import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/home_cleaning/model/cleaning_booking.dart';
import 'package:saimpex_vendor/home_cleaning/model/service_item_model.dart';
import 'package:saimpex_vendor/home_cleaning/view/add_service_view.dart';
import 'package:saimpex_vendor/home_cleaning/view/cleaning_booking_format.dart';
import 'package:saimpex_vendor/home_cleaning/view/service_form_view.dart';

/// HOME-03: price per m² or for the whole property, photos on options.
Widget _app(Widget child, {String lang = 'en'}) => MaterialApp(
      locale: Locale(lang),
      localizationsDelegates: const [S.delegate, ...GlobalMaterialLocalizations.delegates],
      supportedLocales: S.delegate.supportedLocales,
      home: child,
    );

CleaningServiceItem _item() => CleaningServiceItem.fromJson({
      'id': 5,
      'service_type_id': 3,
      'name_en': 'Deep Clean',
      'price': 200,
      'spaces': [
        {'name': 'Bedrooms', 'unit': 'Room', 'price': 200, 'image': 'services/a.jpg', 'image_url': 'https://x.test/a.jpg'},
        {'name': 'Villa', 'unit': 'Whole property', 'price': 4000, 'image': null},
      ],
      'addons': [
        {'name': 'Windows', 'price': 50, 'unit': 'hour', 'detail': 'Inside', 'image': 'services/b.jpg'},
      ],
    })!;

void main() {
  void tall(WidgetTester t) {
    t.view.physicalSize = const Size(1200, 5000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  // The photo loads forever in tests, so pumpAndSettle would time out.
  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  test('saving sends the stored photo and add-on detail back', () {
    final item = _item();
    expect(item.spaces.first.toJson(), {'name': 'Bedrooms', 'unit': 'Room', 'price': 200.0, 'image': 'services/a.jpg'});
    expect(item.spaces.last.toJson().containsKey('image'), isFalse);
    expect(item.addons.first.toJson()['image'], 'services/b.jpg');
    expect(item.addons.first.toJson()['detail'], 'Inside');
  });

  for (final (lang, metre, whole) in [
    ('en', 'm²', 'Whole property'),
    ('fr', 'm²', 'Logement entier'),
    ('ar', 'م²', 'العقار بالكامل'),
  ]) {
    testWidgets('units and area quantity in $lang', (t) async {
      late BuildContext c;
      await t.pumpWidget(_app(Builder(builder: (context) {
        c = context;
        return const SizedBox();
      }), lang: lang));
      await t.pumpAndSettle();
      expect(cleaningUnitLabel(c, 'm²'), metre);
      expect(cleaningUnitLabel(c, 'Whole property'), whole);
      CleaningBookingLine line(String unit, int q) =>
          CleaningBookingLine(kind: 'space', name: 'Salon', quantity: q, price: 10, unit: unit);
      expect(CleaningBookingFormat.quantity(c, line('m²', 80)), '80 $metre');
      expect(CleaningBookingFormat.quantity(c, line('Room', 2)), '2');
    });
  }

  testWidgets('a space can be priced per m², edited and deleted; its photo stays', (t) async {
    tall(t);
    await t.pumpWidget(_app(AddServiceView(initialService: _item())));
    await settle(t);
    expect(find.byWidgetPredicate((w) => w is Text && w.textSpan?.toPlainText() == '4000 MRU/Whole property'), findsOneWidget);
    expect(find.byType(ClipRRect), findsWidgets);

    Finder icon(String label) => find.bySemanticsLabel(label);
    await t.tap(icon('Edit').first);
    await settle(t);
    expect(find.text('Photo (optional)'), findsOneWidget);
    await t.tap(find.byType(DropdownButton<String>).last);
    await settle(t);
    await t.tap(find.text('m²').last);
    await settle(t);
    await t.tap(find.text('Save Space'));
    await settle(t);
    expect(find.byWidgetPredicate((w) => w is Text && w.textSpan?.toPlainText() == '200 MRU/m²'), findsOneWidget);

    await t.tap(icon('Edit').first);
    await settle(t);
    expect(find.byTooltip('Delete'), findsOneWidget, reason: 'the photo is still there after an edit');
    await t.tap(find.byTooltip('Delete'));
    await settle(t);
    expect(find.byTooltip('Delete'), findsNothing);
    await t.tap(find.text('Save Space'));
    await settle(t);

    await t.tap(icon('Delete').first);
    await settle(t);
    expect(find.text('Bedrooms'), findsNothing);
    expect(find.text('Villa'), findsWidgets);
  });

  testWidgets('photo box shows the upload hint when empty', (t) async {
    await t.pumpWidget(_app(Scaffold(body: servicePhotoBox(height: 96, onTap: () {}))));
    await t.pumpAndSettle();
    expect(find.text('Tap to upload image'), findsOneWidget);
  });
}
