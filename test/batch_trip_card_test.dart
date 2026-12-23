import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/model/batch_trip.dart';
import 'package:saimpex_vendor/utils/widgets/batch_trip_card.dart';

Map<String, dynamic> _order(int n, int status, List<String> labels) => {
  'position': n,
  'order_id': 1888 + n,
  'order_code': 'ORD-00${1888 + n}',
  'is_this_order': n == 2,
  'status': status,
  'status_label': labels[0],
  'status_label_fr': labels[1],
  'status_label_ar': labels[2],
  'customer_name': 'Customer $n',
};

/// The example of the API note, with a cancelled order added.
Map<String, dynamic> _answer({
  bool driver = true,
  int others = 1,
  int picked = 1,
}) => {
  'status': 'true',
  'data': {
    'batch': {
      'batch_id': 16,
      'status': driver ? 'assigned' : 'waiting',
      'driver': driver ? {'id': 25, 'name': 'Driver name'} : null,
      'orders_count': 2,
      'other_store_orders': others,
      'picked_up_count': picked,
      'delivered_count': 0,
      'all_picked_up': picked == 2,
      'orders': [
        _order(1, 7, ['Picked up', 'Récupérée', 'تم الاستلام']),
        _order(2, 4, ['Ready', 'Prête', 'جاهز']),
        _order(3, 10, ['Cancelled', 'Annulée', 'ملغى']),
      ],
    },
  },
};

const _none = {
  'status': 'true',
  'data': {'batch': null},
};

void main() {
  late StreamController<Object?> pushes;
  late List<int> opened;
  late List<BatchTrip?> changes;
  late int loads;

  setUp(() {
    pushes = StreamController.broadcast();
    opened = [];
    changes = [];
    loads = 0;
  });

  Future<void> pump(
    WidgetTester tester,
    FutureOr<dynamic> Function() answer, {
    String lang = 'en',
  }) async {
    tester.view.physicalSize = const Size(320, 900);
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
        home: Scaffold(
          body: SingleChildScrollView(
            child: BatchTripCard(
              orderId: 1890,
              pushes: pushes.stream,
              load: (id) async {
                loads++;
                expect(id, 1890);
                return answer();
              },
              onOpenOrder: opened.add,
              onChanged: changes.add,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('shows the trip; only the other orders open', (tester) async {
    await pump(tester, _answer);
    expect(find.text('Batch trip #16'), findsOneWidget);
    expect(find.text('Assigned'), findsOneWidget);
    expect(find.text('Driver: Driver name'), findsOneWidget);
    expect(find.text('Picked up 1/2 · Delivered 0/2'), findsOneWidget);
    expect(find.text('This order'), findsOneWidget);
    expect(
      find.text('The driver waits for all orders of this trip.'),
      findsOneWidget,
    );
    expect(
      find.text(
        'The driver also carries orders from other stores on this trip: 1.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Customer 2'));
    await tester.tap(find.text('Customer 1'));
    expect(opened, [1889]);
    expect(changes.single!.hasDriver, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a normal order shows no card', (tester) async {
    await pump(tester, () => _none);
    expect(find.byType(Text), findsNothing);
    expect(changes, [null]);
  });

  testWidgets('no driver yet, no other store', (tester) async {
    await pump(tester, () => _answer(driver: false, others: 0));
    expect(find.text('Waiting for driver'), findsOneWidget);
    expect(find.textContaining('Driver:'), findsNothing);
    expect(find.textContaining('other stores'), findsNothing);
    expect(changes.single!.hasDriver, isFalse);
  });

  testWidgets('refreshes on a push and every 30 seconds', (tester) async {
    var picked = 1;
    await pump(tester, () => _answer(picked: picked));
    picked = 2;
    pushes
      ..add(null)
      ..add(null);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(loads, 2);
    expect(find.text('Picked up 2/2 · Delivered 0/2'), findsOneWidget);
    expect(find.textContaining('waits for all'), findsNothing);
    await tester.pump(const Duration(seconds: 30));
    expect(loads, 3);
  });

  testWidgets('a failed refresh keeps the card', (tester) async {
    var fail = false;
    await pump(tester, () => fail ? throw 'offline' : _answer());
    fail = true;
    await tester.pump(const Duration(seconds: 31));
    await tester.pump();
    expect(loads, 2);
    expect(find.text('Batch trip #16'), findsOneWidget);
  });

  testWidgets('a trip that ends takes the card away', (tester) async {
    dynamic answer = _answer();
    await pump(tester, () => answer);
    answer = _none;
    await tester.pump(const Duration(seconds: 31));
    await tester.pump();
    expect(find.text('Batch trip #16'), findsNothing);
    expect(changes.last, isNull);
  });

  for (final (lang, title, status) in [
    ('fr', 'Tournée groupée n° 16', 'Récupérée'),
    ('ar', 'رحلة مجمّعة رقم 16', 'تم الاستلام'),
  ]) {
    testWidgets('$lang on a narrow phone', (tester) async {
      await pump(tester, _answer, lang: lang);
      expect(find.text(title), findsOneWidget);
      expect(find.text(status), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('list button: gone while a batch driver has the order', (
    tester,
  ) async {
    dynamic answer = _none;
    Future<void> show(Object order) async {
      await tester.pumpWidget(
        MaterialApp(
          home: HiddenOnDriverTrip(
            order: order,
            orderId: 1890,
            load: (_) async => answer,
            child: const Text('Mark as Delivered'),
          ),
        ),
      );
      await tester.pump();
    }

    await show('first list');
    expect(find.text('Mark as Delivered'), findsOneWidget);
    answer = _answer(driver: false);
    await show('second list');
    expect(find.text('Mark as Delivered'), findsOneWidget);
    answer = _answer();
    await show('third list');
    expect(find.text('Mark as Delivered'), findsNothing);
  });
}
