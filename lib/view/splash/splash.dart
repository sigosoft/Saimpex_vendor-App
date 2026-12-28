import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:saimpex_vendor/calls/call_permissions.dart';
import 'package:saimpex_vendor/calls/call_system.dart';
import 'package:saimpex_vendor/configs/Dioclient.dart';
import 'package:saimpex_vendor/utils/widgets/common_background.dart';
import '../../utils/utils.dart';
import '../../utils/vendor_app_router.dart';
import '../login/login.dart';
import 'language_choice.dart';
import '../notifications/notification.dart';

class Splash extends StatefulWidget {
  const Splash({super.key});

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> {
  String? isFirstLaunch;
  @override
  void initState() {
    final firebaseMessaging = FCM();
    firebaseMessaging.setNotifications();
    splashNavigation();
    super.initState();
  }

  splashNavigation() async {
    var loginStatus = await getSavedObject("loginStatus");
    var token = await getSavedObject("token");
    debugPrint("loginStatus: $loginStatus");
    if (loginStatus != null && loginStatus == "true") {
      if (token != null && token.toString().isNotEmpty) {
        DioClient().updateToken(token.toString());
      }
      await VendorAppRouter.goToSelectedApp();
      // Accept was tapped on a driver's call while the app was closed: join it.
      // Then, once, ask for lock-screen calls (Android 14+).
      Future.delayed(const Duration(milliseconds: 600), () async {
        await CallSystem.resumeAcceptedCall();
        await CallPermissions.ensureFullScreenCalls();
      });
    } else {
      // First open (no language chosen yet): ask, Arabic preselected.
      final chosen = await getSavedObject("selected_locale");
      if (chosen == null || chosen.toString().isEmpty) {
        Get.offAll(() => const LanguageChoiceScreen());
      } else {
        Get.offAll(() => LoginScreen());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context).size;
    return CommonBackground(
      child: SizedBox.expand(
        child: Center(
          child: Image.asset(
            'lib/assets/images/logo.png',
            width: media.height * 0.8,
            height: media.width * 0.8,
          ),
        ),
      ),
    );
  }
}
