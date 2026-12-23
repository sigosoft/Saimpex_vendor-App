import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/pharmacy/view/pharmacy_home.dart';

void main() {
  for (final (lang, caption) in [
    ('en', 'All time · cancelled orders not counted'),
    ('fr', 'Depuis le début · commandes annulées non comptées'),
    ('ar', 'منذ البداية · لا تشمل الطلبات الملغاة'),
  ]) {
    testWidgets('$lang: the totals say which orders they count', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(lang),
          supportedLocales: S.delegate.supportedLocales,
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const Scaffold(
            body: PharmacyTotalsRow(orders: '1', completed: '0', revenue: '0'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(caption), findsOneWidget);
      expect(find.textContaining('1', findRichText: true), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }
}
