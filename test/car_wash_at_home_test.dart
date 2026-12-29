import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/home_cleaning/model/cleaning_booking.dart';
import 'package:saimpex_vendor/home_cleaning/model/service_kind.dart';
import 'package:saimpex_vendor/home_cleaning/view/customer_visit_actions.dart';

CleaningBooking _booking(int status, {String? place = 'home', int? next, String? label}) => CleaningBooking.fromJson({
      'order_id': 5,
      'status': status,
      'place': place,
      'service_location': label,
      'next_status': next,
      'customer_phone': '95100001',
      'latitude': '20.9270',
      'longitude': '-11.6230',
    });

Widget _app(Widget child, {String lang = 'en'}) => MaterialApp(
      locale: Locale(lang),
      localizationsDelegates: const [S.delegate, ...GlobalMaterialLocalizations.delegates],
      supportedLocales: S.delegate.supportedLocales,
      home: Scaffold(body: Center(child: SizedBox(width: 300, child: child))),
    );

void main() {
  setUp(() => ServiceKinds.current = ServiceKind.carWash);
  tearDown(() => ServiceKinds.current = ServiceKind.homeCleaning);

  Future<BuildContext> context(WidgetTester t) async {
    late BuildContext ctx;
    await t.pumpWidget(_app(Builder(builder: (c) {
      ctx = c;
      return const SizedBox();
    })));
    return ctx;
  }

  String action(BuildContext ctx, CleaningBooking b) => ServiceKinds.actionLabel(
        ctx,
        b.status,
        atCustomer: b.isAtCustomer,
        nextStatus: b.resolvedNextStatus,
      );

  testWidgets('at home: Start Trip, Reached Location, Start Wash, Completed', (t) async {
    final ctx = await context(t);
    expect([2, 8, 6, 3].map((s) => action(ctx, _booking(s))).toList(),
        ['Start Trip', 'Reached Location', 'Start Wash', 'Mark as Completed']);
    expect([2, 8, 6, 3].map((s) => _booking(s).resolvedNextStatus).toList(), [8, 6, 3, 9]);
    expect([2, 8, 6].map((s) => ServiceKinds.statusPill(ctx, s, atCustomer: true).label).toList(),
        ['ACCEPTED', 'ON THE WAY', 'ARRIVED']);
    expect([2, 8, 6].every((s) => _booking(s).isAccepted), isTrue);
  });

  testWidgets('at home on a server without the new steps still names the real next step', (t) async {
    final ctx = await context(t);
    expect(action(ctx, _booking(2, next: 3)), 'Start Wash');
    expect(action(ctx, _booking(3, next: 4)), 'Mark as Ready for Pickup');
  });

  testWidgets('wash station keeps Mark Vehicles Received', (t) async {
    final ctx = await context(t);
    final b = _booking(2, place: 'station');
    expect(b.isAtCustomer, isFalse);
    expect(action(ctx, b), 'Mark Vehicles Received');
    expect(b.resolvedNextStatus, 3);
    expect(ServiceKinds.statusPill(ctx, 2).label, 'Waiting for Vehicle');
  });

  test('which bookings are at the customer', () {
    for (final place in ['home', 'workplace', 'other']) {
      expect(_booking(2, place: place).isAtCustomer, isTrue);
    }
    expect(_booking(2, place: null, label: 'At Home/Workplace').isAtCustomer, isTrue);
    expect(_booking(2, place: null, label: 'At Wash Station').isAtCustomer, isFalse);
    // Laundry and home cleaning also store place = home.
    ServiceKinds.current = ServiceKind.laundry;
    expect(_booking(2).isAtCustomer, isFalse);
  });

  test('on the way and arrived stay in the second tab', () {
    expect(CleaningBookingTab.values[1].statuses, [2, 8, 6]);
  });

  test('directions go to the exact pin', () {
    expect(directionsUri(20.927, -11.623).toString(),
        'https://www.google.com/maps/dir/?api=1&destination=20.927%2C-11.623');
  });

  testWidgets('directions and call buttons in EN, FR and AR', (t) async {
    for (final (lang, go, call) in [
      ('en', 'Get Directions', 'Call Customer'),
      ('fr', 'Itinéraire', 'Appeler le client'),
      ('ar', 'الاتجاهات', 'اتصل بالعميل'),
    ]) {
      await t.pumpWidget(_app(const CustomerVisitButtons(latitude: 20.9, longitude: -11.6, phone: '95100001'), lang: lang));
      await t.pumpAndSettle();
      expect(find.text(go), findsOneWidget);
      expect(find.text(call), findsOneWidget);
    }
    await t.pumpWidget(_app(const CustomerVisitButtons(latitude: 0, longitude: 0)));
    expect(find.byType(InkWell), findsNothing);
  });
}
