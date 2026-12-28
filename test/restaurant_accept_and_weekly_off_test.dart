import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide Response, FormData;
import 'package:saimpex_vendor/configs/Dioclient.dart';
import 'package:saimpex_vendor/controller/order_details_controller.dart';
import 'package:saimpex_vendor/controller/profile_controller.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/model/profile_model.dart';
import 'package:saimpex_vendor/utils/accept_deadline.dart';
import 'package:saimpex_vendor/view/home/widgets/accept_countdown.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Records what the app sends and answers from memory.
class _Server implements HttpClientAdapter {
  final requests = <RequestOptions>[];

  Iterable<RequestOptions> to(String endpoint) =>
      requests.where((r) => r.path.endsWith(endpoint));

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode({'status': 'true', 'data': {}, 'message': {}}),
      200,
      headers: {
        'content-type': ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Future<BuildContext> _pumpApp(WidgetTester tester, {Widget? child}) async {
  late BuildContext context;
  await tester.pumpWidget(
    GetMaterialApp(
      localizationsDelegates: const [
        S.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: S.delegate.supportedLocales,
      locale: const Locale('en'),
      home: Scaffold(
        body: Builder(
          builder: (c) {
            context = c;
            return child ?? const SizedBox();
          },
        ),
      ),
    ),
  );
  await tester.pump();
  return context;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Server server;

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'token': '"test"',
      'vendorType': '"1"',
    });
    server = _Server();
    DioClient().dio.httpClientAdapter = server;
  });
  tearDown(Get.reset);

  group('Restaurant accept asks for the preparation time', () {
    testWidgets('the chosen minutes are sent', (tester) async {
      final context = await _pumpApp(tester);
      final result = OrderDetailsController().acceptRestaurantOrder(
        context,
        '1950',
      );
      await tester.pumpAndSettle();
      expect(server.to('acceptRestaurantOrder'), isEmpty);

      await tester.tap(find.text('30 min'));
      await tester.pump();
      await tester.tap(find.widgetWithText(ElevatedButton, 'Accept'));
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pump(const Duration(seconds: 1));

      expect(await tester.runAsync(() => result), isTrue);
      final sent = server.to('acceptRestaurantOrder').single;
      expect('${sent.queryParameters['order_id']}', '1950');
      expect('${sent.queryParameters['preparation_time']}', '30');
      await tester.pump(const Duration(seconds: 10));
    });

    testWidgets('Cancel does not accept the order', (tester) async {
      final context = await _pumpApp(tester);
      final result = OrderDetailsController().acceptRestaurantOrder(
        context,
        '1950',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(OutlinedButton, 'Cancel'));
      await tester.pumpAndSettle();

      expect(await result, isFalse);
      expect(server.to('acceptRestaurantOrder'), isEmpty);
    });
  });

  group('Accept countdown', () {
    String utc(DateTime t) =>
        t.toUtc().toIso8601String().substring(0, 19).replaceFirst('T', ' ');

    testWidgets('shows the time left to accept', (tester) async {
      final now = DateTime.now();
      AcceptDeadline.update({
        'accept_timeout_minutes': 10,
        'server_time': utc(now),
      });
      final deadline = AcceptDeadline.deadlineFor(
        now.subtract(const Duration(minutes: 4)).toUtc().toIso8601String(),
      );
      await _pumpApp(tester, child: AcceptCountdown(deadline: deadline!));
      expect(
        find.textContaining(RegExp(r'^Accept within 0(5:5\d|6:0\d)$')),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox());
    });

    test('is hidden for the default limit of 24 hours', () {
      AcceptDeadline.update({
        'accept_timeout_minutes': 1440,
        'server_time': utc(DateTime.now()),
      });
      expect(
        AcceptDeadline.deadlineFor(DateTime.now().toIso8601String()),
        isNull,
      );
    });
  });

  group('Weekly off', () {
    test('a day the server marks Closed is read as closed', () {
      final day = WorkingHour.fromJson({
        'day_of_week': 5,
        'is_open_24h': 2,
        'status': 2,
      });
      expect(day.isClosed, isTrue);
    });

    testWidgets('a closed day is sent as closed, the others stay open', (
      tester,
    ) async {
      final context = await _pumpApp(tester);
      final controller = ProfileController();
      controller.workingHours
        ..clear()
        ..addAll([
          for (var d = 1; d <= 7; d++)
            WorkingHour(
              dayOfWeek: d,
              isOpen24h: 2,
              isClosed: d == 5,
              timeSlots: d == 5
                  ? []
                  : [WorkingTimeSlot(openTime: '08:00', closeTime: '22:00')],
            ),
        ]);
      controller.uploadWorkingHours(context);
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }

      final saved = server.requests.firstWhere((r) => r.data is FormData);
      final fields = {
        for (final f in (saved.data as FormData).fields) f.key: f.value,
      };
      final closed = fields.keys.where((k) => k.contains('is_closed'));
      expect(closed, ['days[4][is_closed]']);
      expect(fields['days[4][is_closed]'], '1');
      expect(fields['days[4][day_id]'], '5');
      expect(
        fields.keys.where((k) => k.startsWith('days[4][hours]')),
        isEmpty,
      );
      expect(fields['days[0][hours][0][open_time]'], '08:00');
      await tester.pump(const Duration(seconds: 10));
    });
  });
}
