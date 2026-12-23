import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:saimpex_vendor/controller/order_details_controller.dart';
import 'package:saimpex_vendor/controller/preorders_controller.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/model/OrderDetailsModel.dart';
import 'package:saimpex_vendor/model/OrderStatusModel.dart' as reply;
import 'package:saimpex_vendor/view/home/vendor_order_details.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The details screen must draw whatever the server leaves out: a missing
/// field after "Prepare Order" must never bring up "Something went wrong
/// while showing this screen".
class _Details extends OrderDetailsController {
  @override
  Future<void> getRestaurantOrderDetails(BuildContext c, String id) async {}
  @override
  Future<void> getGroceryOrderDetails(BuildContext c, String id) async {}
}

class _Preorders extends PreordersController {
  @override
  Future<void> fetch() async {}
}

Map<String, dynamic> _order(int status) => {
  'id': 1835,
  'order_code': 'ORD-001835',
  'status': status,
  'placed_at': '2026-12-19 08:00:00',
  'payment_type': 'cod',
  'type': 'normal',
  'delivery_type': 'delivery',
  'is_self_pickup': 0,
  'subtotal': '300.00',
  'tax': '0.00',
  'delivery_fee': '50.00',
  'total': '350.00',
  'user_id': 7,
  'location': 'Tevragh Zeina',
  'created_at': '2026-12-19 08:00:00',
  'customer_note': 'No onions',
  'user_name': 'Test Customer',
  'user_mobile': '22222222',
  'country_code': '+222',
  'delivery_boy_name': 'Test Driver',
  'delivery_boy_phone': '33333333',
  'delivery_boy_image': 'x.jpg',
  'delivery_boy_user_id': 9,
  'delivery_country_code': '+222',
  'orderItems': [
    {
      'order_item_id': 1,
      'product_id': 2,
      'order_item': {'name_en': 'Pizza', 'name_ar': 'بيتزا', 'name_fr': 'Pizza'},
      'unit_price': '150.00',
      'quantity': 2,
      'price': '300.00',
      'image': 'p.jpg',
    },
  ],
  'order_durations': {'id': 1, 'order_id': 1835},
  'status_logs': [
    {'status': 1, 'updated_at': '19 Dec 2026 08:00 AM'},
    {'status': 2, 'updated_at': '19 Dec 2026 08:01 AM'},
  ],
};

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({
      'vendorType': jsonEncode('1'),
      'token': jsonEncode('t'),
    });
  });
  tearDown(Get.reset);

  Future<Set<String>> failures(
    WidgetTester tester,
    String lang,
    Iterable<(String, Map<String, dynamic>)> cases,
  ) async {
    tester.view.physicalSize = const Size(720, 1560);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await FlutterLocalization.instance.ensureInitialized();
    FlutterLocalization.instance.init(
      mapLocales: const [MapLocale('en', {}), MapLocale('fr', {}), MapLocale('ar', {})],
      initLanguageCode: lang,
    );
    Get.put<PreordersController>(_Preorders());
    final c = Get.put<OrderDetailsController>(_Details());
    c.isLoading = true;
    final errors = <String>[];
    final previous = FlutterError.onError;
    FlutterError.onError = (d) {
      final text = d.exceptionAsString();
      if (!text.contains('overflowed') && !text.contains('debugSize')) {
        errors.add(text);
      }
    };
    await tester.pumpWidget(
      GetMaterialApp(
        locale: Locale(lang),
        supportedLocales: S.delegate.supportedLocales,
        localizationsDelegates: const [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const VendorOrderDetails(orderId: '1835'),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
    final bad = <String>{};
    // Overflow and paint notes come from the wide test font, not from the data.
    void collect(String label) {
      for (final e in errors) {
        bad.add('$label: ${e.split('\n').first}');
      }
      errors.clear();
    }

    collect('loading');
    for (final (label, json) in cases) {
      for (final tab in [0, 1]) {
        c.selectedOrderTabIndex = tab;
        c.orderData = Data.fromJson(json);
        c.isLoading = false;
        c.update();
        await tester.pump();
        collect('$label tab $tab');
      }
    }
    // Another order starts loading: the old data is cleared.
    c.orderData = null;
    c.isLoading = true;
    c.update();
    await tester.pump();
    collect('next order loading');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 40));
    FlutterError.onError = previous;
    return bad;
  }

  test('the Prepare reply is read whatever shape its data has', () {
    int? id(dynamic data) => reply.OrderStatusModel.fromJson({
      'status': 'true',
      'data': data,
    }).data?.orderId;
    expect(id({'order_id': 1835}), 1835);
    expect(id({'order_id': '1835'}), 1835);
    expect(id([]), isNull);
    expect(id(null), isNull);
  });

  for (final lang in ['en', 'fr', 'ar']) {
    testWidgets('$lang: every status, each field missing in turn', (
      tester,
    ) async {
      final cases = <(String, Map<String, dynamic>)>[
        for (var s = 1; s <= 10; s++) ...[
          ('status $s', _order(s)),
          for (final key in _order(s).keys)
            ('status $s without $key', _order(s)..[key] = null),
          (
            'status $s empty item',
            _order(s)..['orderItems'] = [<String, dynamic>{}],
          ),
          ('status $s empty log', _order(s)..['status_logs'] = [<String, dynamic>{}]),
        ],
        for (final basket in <dynamic>[
          null,
          <String, dynamic>{},
          {'basket_items': <dynamic>[]},
          {
            'basket_items': [
              <String, dynamic>{},
              {'quantity': 1, 'restaurant_menu': <String, dynamic>{}},
            ],
          },
        ])
          for (final s in [2, 3])
            (
              'status $s basket $basket',
              _order(s)
                ..['type'] = 'basket'
                ..['basket_orders'] = [
                  {'id': 1, 'basket': basket},
                ],
            ),
        ('only a status', {'status': 3}),
        ('nothing', <String, dynamic>{}),
      ];
      final bad = await failures(tester, lang, cases);
      expect(bad, isEmpty, reason: bad.take(40).join('\n'));
    });
  }
}
