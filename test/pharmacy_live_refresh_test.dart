import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saimpex_vendor/configs/Dioclient.dart';
import 'package:saimpex_vendor/pharmacy/controller/pharmacy_home_controller.dart';
import 'package:saimpex_vendor/utils/live_refresh.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Answers the vendor API from memory.
class _Server implements HttpClientAdapter {
  bool paid = false;
  bool refuse = false;

  /// While set, answers wait for it.
  Completer<void>? hold;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.path;
    final status = '${options.queryParameters['status']}';
    // What the server knew when it was asked.
    final wasPaid = paid;
    await hold?.future;
    dynamic data = <String, dynamic>{};
    if (path.endsWith('pharmacyPrescriptions')) {
      data = {
        'prescriptions': {
          'data': [
            if (status == 'quoted' && !wasPaid)
              {'prescription_id': 34, 'status': 'quoted'},
          ],
        },
      };
    } else if (path.endsWith('pharmacyOrders')) {
      data = {
        'orders': {
          'data': [
            if (status == '1' && wasPaid) {'order_id': 1901, 'status': 1},
          ],
        },
      };
    }
    return ResponseBody.fromString(
      jsonEncode({'status': !refuse, 'data': data, 'message': {}}),
      refuse ? 422 : 200,
      headers: {
        'content-type': ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _Live extends StatefulWidget {
  const _Live(this.pushes, this.onRefresh);
  final Stream<Object?> pushes;
  final VoidCallback onRefresh;
  @override
  State<_Live> createState() => _LiveState();
}

class _LiveState extends State<_Live> with LiveRefresh<_Live> {
  @override
  Stream<Object?> get livePushes => widget.pushes;
  @override
  Future<void> refreshLive() async => widget.onRefresh();
  @override
  Widget build(BuildContext context) => const SizedBox();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Awaiting Payment', () {
    late _Server server;
    late PharmacyHomeController c;

    setUp(() async {
      SharedPreferences.setMockInitialValues({'token': '"test"'});
      server = _Server();
      DioClient().dio.httpClientAdapter = server;
      c = PharmacyHomeController()
        ..selectedOrderType = 0
        ..selectedFilterIndex = 3;
      await c.refreshVisibleList();
      expect(c.quotedPrescriptionsList, hasLength(1));
    });

    test('a paid prescription moves to To Prepare by itself', () async {
      server.paid = true;
      final done = c.refreshQuietly();
      expect(c.isLoadingQuotedPrescriptions, isFalse);
      expect(c.isLoadingHome, isFalse);
      await done;
      expect(c.quotedPrescriptionsList, isEmpty);
      expect(c.prescriptionToPrepareOrdersList, hasLength(1));
    });

    test('a refused quiet reload keeps the list', () async {
      server.refuse = true;
      await c.refreshQuietly();
      expect(c.quotedPrescriptionsList, hasLength(1));
      expect(c.ordersLoadError, isNull);
    });

    test('an old quiet answer does not undo a newer load', () async {
      final hold = server.hold = Completer<void>();
      final quiet = c.refreshQuietly();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      server
        ..hold = null
        ..paid = true;
      await c.refreshVisibleList();
      expect(c.quotedPrescriptionsList, isEmpty);
      hold.complete();
      await quiet;
      expect(c.quotedPrescriptionsList, isEmpty);
    });
  });

  testWidgets('reloads on a push, every 30 seconds, not under another page', (
    tester,
  ) async {
    final pushes = StreamController<Object?>.broadcast();
    final nav = GlobalKey<NavigatorState>();
    var count = 0;
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: nav,
        home: _Live(pushes.stream, () => count++),
      ),
    );
    pushes
      ..add(null)
      ..add(null);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(count, 1);
    await tester.pump(const Duration(seconds: 30));
    expect(count, 2);
    nav.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => const SizedBox()),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 31));
    expect(count, 2);
  });
}
