import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/resources/fonts.dart';
import 'package:saimpex_vendor/utils/utils.dart';

/// Microphone access for calls: a short reason first, then the system prompt;
/// when it was refused for good, a link to the app's settings.
class CallPermissions {
  CallPermissions._();

  static Future<bool> ensureMicrophone() async {
    var status = await Permission.microphone.status;
    if (status.isGranted) return true;

    if (status.isPermanentlyDenied || status.isRestricted) {
      await _askForSettings();
      return false;
    }

    final go = await _dialog(
      title: S.current.callMicTitle,
      body: S.current.callMicRationale,
      confirm: S.current.callContinue,
    );
    if (go != true) return false;

    status = await Permission.microphone.request();
    if (status.isGranted) return true;
    if (status.isPermanentlyDenied) {
      await _askForSettings();
    } else {
      Fluttertoast.showToast(msg: S.current.callMicDenied);
    }
    return false;
  }

  /// Android 14+: full-screen intent is off by default for apps whose main
  /// purpose is not calling, so an incoming call on a locked phone only shows
  /// a notification. Ask the vendor to allow it, at most once a day; "Open
  /// settings" goes to the system switch.
  static Future<void> ensureFullScreenCalls() async {
    if (!Platform.isAndroid) return;
    try {
      if (await FlutterCallkitIncoming.canUseFullScreenIntent()) return;
      const key = 'fsi_asked_day';
      final today = DateTime.now().toIso8601String().substring(0, 10);
      if ((await getSavedObject(key))?.toString() == today) return;
      await savename(key, today);
      final open = await _dialog(
        title: S.current.callFullScreenTitle,
        body: S.current.callFullScreenBody,
        confirm: S.current.callOpenSettings,
      );
      if (open == true) {
        await FlutterCallkitIncoming.requestFullIntentPermission();
      }
    } catch (_) {}
  }

  static Future<void> _askForSettings() async {
    final open = await _dialog(
      title: S.current.callMicTitle,
      body: S.current.callMicDenied,
      confirm: S.current.callOpenSettings,
    );
    if (open == true) await openAppSettings();
  }

  static Future<bool?> _dialog({
    required String title,
    required String body,
    required String confirm,
  }) => Get.dialog<bool>(
    AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        title,
        style: appFont(
          'Rubik',
          color: const Color(0xff111827),
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: Text(
        body,
        style: appFont('Rubik', color: const Color(0xff6B7280), fontSize: 14),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(result: false),
          child: Text(
            S.current.callNotNow,
            style: appFont('Rubik', color: const Color(0xff6B7280)),
          ),
        ),
        TextButton(
          onPressed: () => Get.back(result: true),
          child: Text(
            confirm,
            style: appFont(
              'Rubik',
              color: const Color(0xffFF5216),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}
