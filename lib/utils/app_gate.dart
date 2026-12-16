import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:saimpex_vendor/configs/ApiConfigs.dart';
import 'package:saimpex_vendor/configs/Dioclient.dart';
import 'package:saimpex_vendor/model/settings_model.dart';
import 'package:saimpex_vendor/view/settings/maintenance.dart';
import 'package:saimpex_vendor/view/settings/need_an_update.dart';

/// A version such as `1.0.10`, `1.0.10+20` (Flutter style) or `1.0.10.20`.
///
/// The build number matters: every recent release is `1.0.10` and differs only
/// by build (+13 ... +20), so comparing `major.minor.patch` alone could never
/// force an update from one of them to the next.
class AppVersion {
  const AppVersion(this.major, this.minor, this.patch, this.build);

  final int major;
  final int minor;
  final int patch;

  /// Null when the text had no build number.
  final int? build;

  /// Nothing readable in the text (null, empty or not a version).
  bool get isEmpty => major == 0 && minor == 0 && patch == 0 && build == null;

  static AppVersion parse(String? raw, {String? build}) {
    var text = (raw ?? '').trim();
    int? b = int.tryParse((build ?? '').trim());
    final plus = text.indexOf('+');
    if (plus >= 0) {
      b = int.tryParse(text.substring(plus + 1).trim()) ?? b;
      text = text.substring(0, plus).trim();
    }
    final parts = text.split('.');
    int at(int i) => i < parts.length ? (int.tryParse(parts[i].trim()) ?? 0) : 0;
    // A fourth dotted part is the build when there is no "+build".
    if (plus < 0 && parts.length > 3) {
      b = int.tryParse(parts[3].trim()) ?? b;
    }
    return AppVersion(at(0), at(1), at(2), b);
  }

  /// Compares `major.minor.patch` only: negative, zero or positive.
  int compareMainTo(AppVersion other) {
    if (major != other.major) return major.compareTo(other.major);
    if (minor != other.minor) return minor.compareTo(other.minor);
    return patch.compareTo(other.patch);
  }

  /// True when [server] is newer than this app. A server value without a build
  /// number (`1.0.10`) only forces an update when its `major.minor.patch` is
  /// newer, as before; `1.0.10+21` also forces it for build 20.
  static bool serverIsNewer({
    required String? server,
    required String appVersion,
    required String appBuild,
  }) {
    final s = AppVersion.parse(server);
    if (s.isEmpty) return false;
    final a = AppVersion.parse(appVersion, build: appBuild);
    final c = s.compareMainTo(a);
    if (c != 0) return c > 0;
    if (s.build == null) return false;
    return s.build! > (a.build ?? 0);
  }
}

enum AppGateKind { ok, maintenance, updateRequired }

/// What the app must do before it lets the vendor in.
class AppGateDecision {
  const AppGateDecision(this.kind, {this.reason});

  static const ok = AppGateDecision(AppGateKind.ok);

  final AppGateKind kind;

  /// The maintenance reason from the server, if any.
  final String? reason;

  bool get blocks => kind != AppGateKind.ok;
}

/// Maintenance mode and force update, checked at app start (Splash), on the
/// Login screen and on Home. The server settings call needs no login, so it
/// works before a vendor is signed in.
class AppGate {
  /// Longest wait for the server. A slow or missing network never keeps a
  /// vendor out: after this the app goes on as normal.
  static const Duration timeout = Duration(seconds: 5);

  /// Pure decision from the server settings (testable without a phone).
  static AppGateDecision decide(
    SettingsModel? model, {
    required bool isAndroid,
    required String appVersion,
    required String appBuild,
  }) {
    if (model == null || model.status.toString() != 'true') {
      return AppGateDecision.ok;
    }
    final s = (model.data?.settings ?? const []).isEmpty
        ? null
        : model.data!.settings![0];
    if (s == null) return AppGateDecision.ok;

    final maintenance = isAndroid
        ? s.maintenanceAndroidVendor
        : s.maintenanceIosVendor;
    if (maintenance.toString() == '1') {
      return AppGateDecision(
        AppGateKind.maintenance,
        reason: (isAndroid
                ? s.maintenanceReasonAndroidVendor
                : s.maintenanceReasonIosVendor)
            ?.toString(),
      );
    }

    final updateOn = isAndroid ? s.playStoreUpdateVendor : s.appStoreUpdateVendor;
    final serverVersion =
        isAndroid ? s.playStoreVersionVendor : s.appStoreVersionVendor;
    if (updateOn.toString() == '1' &&
        AppVersion.serverIsNewer(
          server: serverVersion,
          appVersion: appVersion,
          appBuild: appBuild,
        )) {
      return const AppGateDecision(AppGateKind.updateRequired);
    }
    return AppGateDecision.ok;
  }

  /// Asks the server and decides. Never throws and never waits longer than
  /// [timeout]; on any problem it answers "ok" so the app opens normally.
  static Future<AppGateDecision> check() async {
    try {
      final info = await PackageInfo.fromPlatform();
      final response = await DioClient()
          .get(ApiEndPoints.vendorappSettings)
          .timeout(timeout);
      final model = SettingsModel.fromJson(response.data);
      final decision = decide(
        model,
        isAndroid: Platform.isAndroid,
        appVersion: info.version,
        appBuild: info.buildNumber,
      );
      debugPrint(
        '[AppGate] app ${info.version}+${info.buildNumber} -> ${decision.kind.name}',
      );
      return decision;
    } catch (e) {
      debugPrint('[AppGate] check skipped: $e');
      return AppGateDecision.ok;
    }
  }

  /// Replaces every screen with the maintenance or update screen.
  static void show(AppGateDecision decision) {
    switch (decision.kind) {
      case AppGateKind.maintenance:
        Get.offAll(() => Maintenance(serverDownReason: decision.reason));
      case AppGateKind.updateRequired:
        Get.offAll(() => NeedAnUpdate());
      case AppGateKind.ok:
        break;
    }
  }
}
