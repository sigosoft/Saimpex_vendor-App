import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide Response, FormData;
import 'package:saimpex_vendor/configs/Dioclient.dart';
import 'package:saimpex_vendor/controller/login_controller.dart';
import 'package:saimpex_vendor/controller/profile_controller.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/home_cleaning/model/cleaning_booking.dart';
import 'package:saimpex_vendor/home_cleaning/view/booking_details_view.dart';
import 'package:saimpex_vendor/model/profile_model.dart';
import 'package:saimpex_vendor/utils/widgets/announcement_tag.dart';
import 'package:saimpex_vendor/view/login/widgets/login_form_card.dart';
import 'package:saimpex_vendor/view/restaurant/Widgets/vendor_restaurant_reusable_widgets.dart';
import 'package:saimpex_vendor/water/view/notifications/notifications_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Offline implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    jsonEncode({'status': false, 'data': {}, 'message': {}}),
    200,
    headers: {
      'content-type': ['application/json'],
    },
  );

  @override
  void close({bool force = false}) {}
}

Future<void> _pump(WidgetTester tester, Widget child, [String lang = 'en']) =>
    tester.pumpWidget(
      GetMaterialApp(
        localizationsDelegates: const [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: S.delegate.supportedLocales,
        locale: Locale(lang),
        home: Scaffold(body: child),
      ),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({'token': '"test"'});
    DioClient().dio.httpClientAdapter = _Offline();
  });
  tearDown(Get.reset);

  for (final size in const [Size(360, 740), Size(320, 568)]) {
    testWidgets('a login error is above the Login button, never on it ($size)', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      late BuildContext context;
      await _pump(
        tester,
        GetBuilder<LoginController>(
          init: LoginController(),
          builder: (c) => Builder(
            builder: (ctx) {
              context = ctx;
              return Stack(
                children: [
                  LoginFormCard(size: size, loginController: c, onLogin: () {}),
                ],
              );
            },
          ),
        ),
      );
      await tester.pump();

      final c = Get.find<LoginController>();
      await c.Login(context, 'food.05@demo.saimpex.test', '');
      await tester.pump();

      final error = find.text(S.current.loginEnterPassword);
      expect(error, findsOneWidget);
      final button = find.byType(ElevatedButton);
      expect(
        tester.getRect(error).bottom,
        lessThanOrEqualTo(tester.getRect(button).top),
      );
      expect(button.hitTestable(), findsOneWidget);

      // Typing again takes the old error away.
      await tester.enterText(find.byType(TextField).last, 'x');
      await tester.pump();
      expect(error, findsNothing);
    });
  }

  for (final (lang, closed) in const [
    ('en', 'Closed'),
    ('fr', 'Fermé'),
    ('ar', 'مغلق'),
  ]) {
    testWidgets('a weekly off day says "$closed"', (tester) async {
      tester.view.physicalSize = const Size(400, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final profile = Get.put(ProfileController());
      profile.workingHours = [
        WorkingHour.fromJson({'id': 1, 'day_of_week': 1, 'status': 2}),
        for (var d = 2; d <= 7; d++)
          WorkingHour.fromJson({
            'id': d,
            'day_of_week': d,
            'status': 1,
            'is_open_24h': 1,
          }),
      ];
      await _pump(
        tester,
        const SingleChildScrollView(child: VendorWorkingHoursList()),
        lang,
      );
      await tester.pump();
      expect(find.text(closed), findsOneWidget);
      expect(find.text('-'), findsNothing);
    });
  }

  testWidgets('a booking cancelled by Admin says so', (tester) async {
    Future<void> open(String by) async {
      await _pump(
        tester,
        BookingDetailsView(
          key: ValueKey(by),
          booking: CleaningBooking.fromJson({
            'order_id': 7,
            'status': 10,
            'cancelled_by': by,
          }),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
    }

    await open('admin');
    expect(
      find.text('Cancelled by SAIMPEX', skipOffstage: false),
      findsOneWidget,
    );
    await open('customer');
    expect(
      find.text('Cancelled by SAIMPEX', skipOffstage: false),
      findsNothing,
    );
  });

  test('only a message without a user is an announcement', () {
    expect(isSentToEveryone(null), isTrue);
    expect(isSentToEveryone(42), isFalse);
    expect(
      AppNotification.fromJson({'title_en': 'Hi', 'user_id': null}, 'en')
          .announcement,
      isTrue,
    );
    expect(
      AppNotification.fromJson({'title_en': 'Order', 'user_id': 9}, 'en')
          .announcement,
      isFalse,
    );
  });
}
