import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:saimpex_vendor/controller/preorders_controller.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/view/home/widgets/preorder_badge.dart';

/// Answers fetch() with ORD-001943 (order 1943), for 28 Dec 14:00.
class _Preorders extends PreordersController {
  int fetches = 0;
  bool loaded = false;

  @override
  PreOrder? forOrder(String? orderId) => loaded && orderId == '1943'
      ? PreOrder.fromJson({
          'order_id': 1943,
          'order_code': 'ORD-001943',
          'status': 4,
          'total': 150,
          'scheduled_for': '2026-12-28T14:00:00+00:00',
        })
      : null;

  @override
  Future<void> fetch() async {
    fetches++;
    loaded = true;
    update();
  }
}

Widget _app(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
  locale: locale,
  supportedLocales: S.delegate.supportedLocales,
  localizationsDelegates: const [
    S.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  home: Scaffold(body: Column(children: [child])),
);

void main() {
  late _Preorders preorders;

  setUp(() {
    preorders = _Preorders();
    Get.put<PreordersController>(preorders);
  });
  tearDown(Get.reset);

  for (final code in ['en', 'fr', 'ar']) {
    testWidgets('the slot shows once the pre-orders load ($code)', (t) async {
      await t.pumpWidget(
        _app(const PreorderBadgeForOrder(orderId: 1943), locale: Locale(code)),
      );
      await t.pumpAndSettle();
      expect(find.byType(PreorderBadge), findsNothing);
      expect(preorders.fetches, 0);

      await preorders.fetch();
      await t.pumpAndSettle();
      expect(find.textContaining('28/12 14:00'), findsOneWidget);
    });
  }

  testWidgets('the badge keeps its own width in a list', (t) async {
    await preorders.fetch();
    await t.pumpWidget(
      _app(
        Expanded(
          child: ListView(
            children: const [PreorderBadgeForOrder(orderId: 1943)],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final badge = t.getRect(find.byType(PreorderBadge));
    expect(badge.left, 0);
    expect(badge.width, lessThan(400));
    expect(badge.height, lessThan(40));
  });

  testWidgets('a normal order shows nothing and takes no space', (t) async {
    await preorders.fetch();
    await t.pumpWidget(
      _app(
        const PreorderBadgeForOrder(
          orderId: 5,
          padding: EdgeInsets.only(top: 10),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byType(PreorderBadge), findsNothing);
    expect(t.getSize(find.byType(PreorderBadgeForOrder)).height, 0);
  });

  testWidgets('order details load the pre-orders themselves', (t) async {
    await t.pumpWidget(
      _app(const PreorderBadgeForOrder(orderId: '1943', loadIfUnknown: true)),
    );
    await t.pumpAndSettle();
    expect(preorders.fetches, 1);
    expect(find.textContaining('28/12 14:00'), findsOneWidget);
  });
}
