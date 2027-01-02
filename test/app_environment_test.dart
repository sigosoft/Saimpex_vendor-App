import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saimpex_vendor/configs/ApiConfigs.dart';
import 'package:saimpex_vendor/configs/Dioclient.dart';
import 'package:saimpex_vendor/configs/app_environment.dart';
import 'package:saimpex_vendor/configs/secure_credentials.dart';
import 'package:saimpex_vendor/utils/utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BrokenKeystore extends EnvironmentSecrets {
  const BrokenKeystore();

  @override
  Future<void> load(String environment) async => throw Exception('keystore');
}

void main() {

  const dev = 'https://dev.saimpexenterprise.com';
  const live = 'https://api.saimpexenterprise.com';

  Future<Object?> Function() answer(String? name, [String? origin]) => () async => {
        'status': true,
        'data': {
          'app': AppEnvironment.app,
          'environment': name,
          'api_origin': origin,
          'version': 2,
        },
      };
  Future<Object?> offline() async => throw Exception('offline');

  /// A cold start of the app.
  Future<void> start(
    Future<Object?> Function() fetch, {
    String pinned = '',
    String fallback = 'dev',
    String previous = 'staging',
    EnvironmentSecrets secrets = const EnvironmentSecrets(),
  }) async {
    AppEnvironment.reset();
    await AppEnvironment.init(
      fetch: fetch,
      pinned: pinned,
      fallback: fallback,
      previous: previous,
      secrets: secrets,
      wait: const Duration(milliseconds: 50),
    );
  }

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });
  tearDown(AppEnvironment.reset);

  Future<void> signIn(String user) async {
    await savename('token', '$user-token');
    await savename('username', user);
    await savename('vendorType', '1');
    await SecureCredentials.savePassword('$user-password');
  }

  test('DEV to LIVE and back: URLs follow, password and token stay with their server', () async {
    await start(answer('dev', dev));
    await signIn('dev');

    await start(answer('live', live));
    expect(ApiConfigs.BASE_URL, '$live/api/vendorapp/');
    expect(ApiConfigs.IMAGE_URL, '$live/storage/');
    expect(ApiConfigs.isLive, isTrue);
    // DioClient is a process-wide singleton: one instance per cold start.
    expect(DioClient().dio.options.baseUrl, '$live/api/vendorapp/');
    expect(await getSavedObject('token'), isNull);
    expect(await SecureCredentials.readPassword(), isNull);
    await signIn('live');

    await start(answer('dev', dev));
    expect(ApiConfigs.BASE_URL, '$dev/api/vendorapp/');
    expect(await getSavedObject('token'), 'dev-token');
    expect(await SecureCredentials.readPassword(), 'dev-password');

    await start(answer('live', live));
    expect(await getSavedObject('token'), 'live-token');
    expect(await SecureCredentials.readPassword(), 'live-password');
  });

  test('logout keeps the server choice and the other server\'s session', () async {
    await start(answer('dev', dev));
    await signIn('dev');
    await start(answer('live', live));
    await signIn('live');

    await clearPrefsKeepLanguage(await SharedPreferences.getInstance());
    await SecureCredentials.clear();

    await start(offline);
    expect(AppEnvironment.name, 'live');
    expect(await getSavedObject('token'), isNull);
    await start(answer('dev', dev));
    expect(await getSavedObject('token'), 'dev-token');
    expect(await SecureCredentials.readPassword(), 'dev-password');
  });

  test('offline with no saved answer uses the build default', () async {
    await start(offline, fallback: 'live');
    expect(AppEnvironment.origin, live);
  });

  test('offline after an answer keeps that answer', () async {
    await start(answer('live', live));
    await start(offline);
    expect(AppEnvironment.name, 'live');
  });

  test('when Admin clears the choice the build default returns', () async {
    await start(answer('live', live));
    await start(answer(null));
    expect(AppEnvironment.name, 'dev');
  });

  test('a host outside SAIMPEX or a bad answer is ignored', () async {
    await start(answer('live', live));
    for (final origin in [
      'https://evil.com',
      'http://dev.saimpexenterprise.com',
      'https://saimpexenterprise.com.evil.com',
      'https://dev.saimpexenterprise.com/api',
    ]) {
      await start(answer('dev', origin));
      expect(AppEnvironment.origin, live, reason: origin);
    }
    await start(() async => '<html>maintenance</html>');
    expect(AppEnvironment.origin, live);
  });

  test('a slow answer applies at the next start, not under a running app', () async {
    final slow = Completer<Object?>();
    await start(() => slow.future);
    expect(AppEnvironment.name, 'dev');
    slow.complete(await answer('live', live)());
    await pumpEventQueue();
    expect(AppEnvironment.name, 'dev');
    await start(offline);
    expect(AppEnvironment.name, 'live');
  });

  test('a pinned build never asks Admin', () async {
    var asked = false;
    await start(() async {
      asked = true;
      return answer('live', live)();
    }, pinned: 'dev');
    expect(AppEnvironment.origin, dev);
    expect(asked, isFalse);
  });

  test('a background isolate uses the server of the saved session', () async {
    await start(answer('live', live));
    AppEnvironment.reset();
    await AppEnvironment.loadForBackground();
    expect(AppEnvironment.origin, live);
  });

  test('the push token is dropped once after a switch, retried if it fails', () async {
    await start(answer('dev', dev));
    await start(answer('live', live));
    var deletes = 0;
    await AppEnvironment.resetPushTokenIfSwitched(() async => throw Exception('offline'));
    await AppEnvironment.resetPushTokenIfSwitched(() async => deletes++);
    await AppEnvironment.resetPushTokenIfSwitched(() async => deletes++);
    expect(deletes, 1);
  });

  test('an install from before this feature keeps its login on staging', () async {
    for (final pinned in ['', 'live']) {
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({});
      await signIn('old');

      await start(offline, fallback: 'live', pinned: pinned);
      expect(AppEnvironment.name, 'live');
      expect(await getSavedObject('token'), isNull);
      expect(await SecureCredentials.readPassword(), isNull);

      await start(answer('staging', 'https://staging.saimpexenterprise.com'), fallback: 'live');
      expect(await getSavedObject('token'), 'old-token');
      expect(await SecureCredentials.readPassword(), 'old-password');
    }
  });

  test('a keystore failure leaves the old server with its own session', () async {
    await start(answer('dev', dev));
    await signIn('dev');

    await start(answer('live', live), secrets: const BrokenKeystore());
    expect(AppEnvironment.origin, dev);
    expect(await getSavedObject('token'), 'dev-token');
    expect(await SecureCredentials.readPassword(), 'dev-password');

    await start(answer('live', live));
    expect(AppEnvironment.origin, live);
    expect(await getSavedObject('token'), isNull);
    expect(await SecureCredentials.readPassword(), isNull);
  });

  test('a half-finished switch that cannot be completed holds no credentials', () async {
    await start(answer('dev', dev));
    await signIn('dev');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('env_pending', 'live');

    expect(await AppEnvironment.loadForBackground(), isFalse);
    await start(answer('live', live), secrets: const BrokenKeystore());
    expect(await getSavedObject('token'), isNull);
    expect(await getSavedObject('username'), isNull);
  });

  test('before the updated app is first opened, background work uses the old server', () async {
    AppEnvironment.reset();
    expect(await AppEnvironment.loadForBackground(), isTrue);
    expect(AppEnvironment.name, 'staging');
  });
}
