import 'package:flutter_test/flutter_test.dart';
import 'package:saimpex_vendor/model/settings_model.dart';
import 'package:saimpex_vendor/utils/app_gate.dart';

SettingsModel _model({
  Object? maintenanceAndroid = 0,
  Object? updateAndroid = 0,
  String? versionAndroid = '1.0.10',
  Object? maintenanceIos = 0,
  Object? updateIos = 0,
  String? versionIos = '1.0',
  String? reason,
  Object? status = true,
}) => SettingsModel.fromJson({
  'status': status,
  'data': {
    'settings': [
      {
        'maintenance_android_vendor': maintenanceAndroid,
        'maintenance_reason_android_vendor': reason,
        'play_store_update_vendor': updateAndroid,
        'play_store_version_vendor': versionAndroid,
        'maintenance_ios_vendor': maintenanceIos,
        'app_store_update_vendor': updateIos,
        'app_store_version_vendor': versionIos,
      },
    ],
  },
});

AppGateKind _kind(
  SettingsModel? m, {
  String version = '1.0.10',
  String build = '20',
  bool android = true,
}) => AppGate.decide(m, isAndroid: android, appVersion: version, appBuild: build).kind;

void main() {
  group('AppVersion.parse', () {
    test('reads plain, +build and four-part versions', () {
      expect(AppVersion.parse('1.0.10').patch, 10);
      expect(AppVersion.parse('1.0.10').build, isNull);
      expect(AppVersion.parse('1.0.10+21').build, 21);
      expect(AppVersion.parse('1.0.10.22').build, 22);
      expect(AppVersion.parse('1.0.10', build: '20').build, 20);
    });
    test('junk or empty gives an empty version', () {
      expect(AppVersion.parse(null).isEmpty, isTrue);
      expect(AppVersion.parse('').isEmpty, isTrue);
      expect(AppVersion.parse('abc').isEmpty, isTrue);
    });
  });

  group('AppVersion.serverIsNewer', () {
    bool newer(String? server, {String v = '1.0.10', String b = '20'}) =>
        AppVersion.serverIsNewer(server: server, appVersion: v, appBuild: b);

    test('a newer major.minor.patch forces an update', () {
      expect(newer('1.0.11'), isTrue);
      expect(newer('1.1.0'), isTrue);
      expect(newer('2.0.0'), isTrue);
    });
    test('the same or an older version does not', () {
      expect(newer('1.0.10'), isFalse);
      expect(newer('1.0.9'), isFalse);
      expect(newer('0.9.99'), isFalse);
    });
    test('the build number decides when the version is the same', () {
      expect(newer('1.0.10+21'), isTrue); // app is build 20
      expect(newer('1.0.10+20'), isFalse);
      expect(newer('1.0.10+19'), isFalse);
    });
    test('an empty or unreadable server version never forces an update', () {
      expect(newer(null), isFalse);
      expect(newer(''), isFalse);
      expect(newer('abc'), isFalse);
    });
  });

  group('AppGate.decide', () {
    test('nothing set: opens normally', () {
      expect(_kind(_model()), AppGateKind.ok);
    });
    test('no settings (null, status false, empty list): opens normally', () {
      expect(_kind(null), AppGateKind.ok);
      expect(_kind(_model(status: false)), AppGateKind.ok);
      expect(
        _kind(SettingsModel.fromJson({'status': true, 'data': {'settings': []}})),
        AppGateKind.ok,
      );
    });
    test('update ON with a newer build forces the update', () {
      expect(
        _kind(_model(updateAndroid: 1, versionAndroid: '1.0.10+21')),
        AppGateKind.updateRequired,
      );
      expect(
        _kind(_model(updateAndroid: 1, versionAndroid: '1.0.11')),
        AppGateKind.updateRequired,
      );
    });
    test('update OFF never forces, even with a newer version', () {
      expect(
        _kind(_model(updateAndroid: 0, versionAndroid: '9.9.9')),
        AppGateKind.ok,
      );
    });
    test('update ON but the app is already current: opens normally', () {
      expect(
        _kind(_model(updateAndroid: 1, versionAndroid: '1.0.10+20')),
        AppGateKind.ok,
      );
    });
    test('maintenance wins over update and carries the reason', () {
      final d = AppGate.decide(
        _model(
          maintenanceAndroid: 1,
          updateAndroid: 1,
          versionAndroid: '9.9.9',
          reason: 'Back at 10:00',
        ),
        isAndroid: true,
        appVersion: '1.0.10',
        appBuild: '20',
      );
      expect(d.kind, AppGateKind.maintenance);
      expect(d.reason, 'Back at 10:00');
      expect(d.blocks, isTrue);
    });
    test('iOS reads its own fields', () {
      final m = _model(
        updateAndroid: 0,
        updateIos: 1,
        versionIos: '2.0.0',
      );
      expect(_kind(m, android: false, version: '1.0'), AppGateKind.updateRequired);
      expect(_kind(m, android: true), AppGateKind.ok);
    });
    test('string flags from the server ("1") work too', () {
      expect(
        _kind(_model(updateAndroid: '1', versionAndroid: '1.0.10+21')),
        AppGateKind.updateRequired,
      );
    });
  });
}
