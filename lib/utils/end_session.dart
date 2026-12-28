import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:saimpex_vendor/configs/Dioclient.dart';
import 'package:saimpex_vendor/configs/secure_credentials.dart';
import 'package:saimpex_vendor/controller/chat_controller.dart';
import 'package:saimpex_vendor/utils/utils.dart';
import 'package:saimpex_vendor/view/notifications/notification.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Everything a logout must undo on this phone. Call it after the `logout`
/// API (which needs the session) and before going to the login screen.
///
/// Pushes kept arriving after logout (an "order cancelled" push, 4 Dec):
/// - The phone kept its push token, so any server record still holding it
///   (an older session, or a logout the server never got, e.g. offline)
///   could still reach it. The token is now deleted at Firebase, which makes
///   every such record dead; the next login gets a new token. Other phones
///   of the same vendor keep theirs.
/// - The home-service logout only blanked the saved token and kept the
///   username and password, so the next "session expired" answer (a
///   background refresh) logged in again silently, with this phone's push
///   token. The saved password and session are now always cleared.
/// - The live connection (Pusher) stayed open and could still show chat
///   notifications.
Future<void> endVendorSession() async {
  try {
    if (Get.isRegistered<ChatController>()) {
      await Get.delete<ChatController>(force: true);
    }
  } catch (e) {
    debugPrint('Logout: closing chat failed: $e');
  }
  try {
    await FirebaseMessaging.instance.deleteToken();
  } catch (e) {
    debugPrint('Logout: deleting the push token failed: $e');
  }
  try {
    await FCM.flutterLocalNotificationsPlugin.cancelAll();
  } catch (_) {}
  await SecureCredentials.clear();
  final prefs = await SharedPreferences.getInstance();
  await clearPrefsKeepLanguage(prefs);
  await savename('@isFirstLaunch', 'true');
  DioClient().dio.options.headers.remove('Authorization');
}
