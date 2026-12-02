import 'package:flutter/material.dart';
import 'package:saimpex_vendor/utils/localization_service.dart';
import 'package:get/get.dart';
import 'package:saimpex_vendor/configs/Dioclient.dart';
import 'package:saimpex_vendor/utils/widgets/common_background.dart';
import '../../utils/utils.dart';
import '../../utils/vendor_app_router.dart';
import '../login/login.dart';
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
      // Push notifications in the app language (BUG-081), also for
      // accounts saved in another language before this fix.
      LocalizationService.syncServerLanguage();
      await VendorAppRouter.goToSelectedApp();
    } else {
      Get.offAll(() => LoginScreen());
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
