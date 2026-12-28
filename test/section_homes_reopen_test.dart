import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/home_cleaning/controller/home_cleaning_controller.dart';
import 'package:saimpex_vendor/home_cleaning/view/home_cleaning_home.dart';
import 'package:saimpex_vendor/pharmacy/controller/pharmacy_home_controller.dart';
import 'package:saimpex_vendor/pharmacy/view/pharmacy_home.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The real section homes: they open, survive being opened again from a
/// notification, and leave nothing behind after logout.
void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> check<T extends GetxController>(
    WidgetTester tester,
    Widget Function() home,
  ) async {
    // Wide: the test font is much wider than the app's.
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 1.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const GetMaterialApp(
      localizationsDelegates: [S.delegate],
      home: SizedBox(),
    ));
    for (var i = 0; i < 2; i++) {
      Get.offAll(home);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      expect(Get.isRegistered<T>(), isTrue);
      expect(Get.find<T>().isClosed, isFalse);
    }
    Get.offAll(() => const Text('login'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(Get.isRegistered<T>(), isFalse);
    await tester.pump(const Duration(minutes: 2));
  }

  testWidgets('Pharmacy home', (tester) async {
    await check<PharmacyHomeController>(tester, () => const PharmacyHome());
  });

  testWidgets('Service home', (tester) async {
    await check<HomeCleaningController>(tester, () => const HomeCleaningHome());
  });
}
