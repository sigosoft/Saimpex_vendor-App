// Fixes from the vendor and kitchen test of 1 Jan 2027.

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/utils/push_kind.dart';
import 'package:saimpex_vendor/utils/utils.dart';
import 'package:saimpex_vendor/view/home/widgets/prep_time_sheet.dart';

void main() {
  test('a discount only counts below the price', () {
    expect(isRealDiscount('200', '150'), isTrue);
    expect(isRealDiscount('200.00', '900.00'), isFalse);
    expect(isRealDiscount('200.00', '200'), isFalse);
    expect(isRealDiscount('200', '0'), isFalse);
    expect(isRealDiscount('200', null), isFalse);
  });

  test('a discount above the price is caught before saving', () {
    expect(isDiscountAbovePrice('200', '900'), isTrue);
    expect(isDiscountAbovePrice('200', '200.00'), isFalse);
    expect(isDiscountAbovePrice('200', ''), isFalse);
  });

  test('a prescription push is not a new order', () {
    for (final type in prescriptionPushTypes) {
      expect(
        isNewOrderPush(type: type,
            title: 'New prescription', body: 'You received a prescription'),
        isFalse,
      );
    }
  });

  for (final (initial, lang) in [(25, 'en'), (15, 'fr'), (30, 'ar')]) {
    testWidgets('the preparation time starts on $initial min ($lang)', (
      tester,
    ) async {
      int? picked;
      await tester.pumpWidget(MaterialApp(
        locale: Locale(lang),
        supportedLocales: S.delegate.supportedLocales,
        localizationsDelegates: const [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                picked = await askPrepTime(context, initial: initial),
            child: const Text('go'),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      final selected = tester
          .widgetList<ChoiceChip>(find.byType(ChoiceChip))
          .where((c) => c.selected)
          .toList();
      expect(selected, hasLength(1));
      expect((selected.single.label as Text).data, startsWith('$initial '));
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();
      expect(picked, initial);
    });
  }
}
