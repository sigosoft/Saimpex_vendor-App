import 'package:flutter/material.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:saimpex_vendor/controller/profile_controller.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/model/profile_model.dart';
import 'package:saimpex_vendor/utils/profile_changes.dart';
import 'package:saimpex_vendor/view/profile/edit_profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeProfile extends ProfileController {
  final calls = <String>[];

  @override
  Future<void> getProfile(BuildContext context,
      {int page = 1, int limit = 10, bool isLoadMore = false}) async {
    profileData = ProfileData.fromJson({
      'name': 'Testing Pharmacy',
      'mobile': '9876543210',
      'country_code': '+91',
    });
    nameController.text = 'Testing Pharmacy';
    phoneController.text = '9876543210';
    countryCode = '+91';
    selectedCountry = countryForDialCode(countryCode);
    update();
  }

  @override
  Future<void> sendOtp(BuildContext c, String code, String mobile) async =>
      calls.add('otp $code $mobile');

  @override
  Future<void> postEditProfile(
          BuildContext c, String name, String code, String mobile) async =>
      calls.add('save $name');
}

void main() {
  testWidgets('changing only the name on a +91 account saves it, no code',
      (tester) async {
    tester.view.physicalSize = const Size(720, 1560);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'v', packageName: 'v', version: '1', buildNumber: '1', buildSignature: '');
    await FlutterLocalization.instance.ensureInitialized();
    FlutterLocalization.instance.init(
      mapLocales: const [MapLocale('en', {})], initLanguageCode: 'en');
    final fake = _FakeProfile();
    Get.put<ProfileController>(fake);
    await tester.pumpWidget(GetMaterialApp(
      supportedLocales: S.delegate.supportedLocales,
      localizationsDelegates: const [
        S.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const EditProfile(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('T'), findsOneWidget);
    expect(find.byIcon(Icons.photo_camera_outlined), findsOneWidget);
    expect(find.text('+91'), findsOneWidget);

    await tester.tap(find.text('Edit').first);
    await tester.pump();
    await tester.enterText(find.byType(TextFormField).first, 'New Name');
    await tester.tap(find.text('Update'));
    await tester.pump();
    expect(fake.calls, ['save New Name']);

    await tester.tap(find.byIcon(Icons.photo_camera_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Gallery'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
