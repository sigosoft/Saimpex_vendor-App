import 'dart:io' show Platform;

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:saimpex_vendor/configs/Dioclient.dart';
import 'package:saimpex_vendor/generated/l10n.dart';

import 'call_models.dart';

/// vendorapp/calls/* (backend `docs/IN_APP_CALLS.md`). Uses the app's Dio, whose
/// interceptor adds the vendor's token. The vendor calls the driver assigned to
/// one of their orders.
class CallRepository {
  CallRepository._();

  static final CallRepository instance = CallRepository._();

  Dio get _dio => DioClient().dio;

  Future<({CallInfo call, AgoraJoin agora})> initiate(
    int orderId, {
    CancelToken? cancelToken,
  }) async {
    final device = await deviceInfo();
    return _withToken(
      await _send(
        () => _dio.post(
          'calls/initiate',
          data: {'order_id': orderId, ...device},
          cancelToken: cancelToken,
        ),
      ),
    );
  }

  /// The vendor answers a call from the driver (incoming ring, Accept).
  Future<({CallInfo call, AgoraJoin agora})> accept(int callId) async =>
      _withToken(await _post('calls/$callId/accept', await deviceInfo()));

  /// Decline. [busy]: the vendor is already on another call.
  Future<CallInfo> reject(int callId, {bool busy = false}) async =>
      _call(await _post('calls/$callId/reject', {if (busy) 'reason': 'busy'}));

  /// iOS PushKit token, so the server can ring the phone while the app is
  /// closed. An empty token clears it (before logout).
  Future<void> saveVoipToken(String token) async {
    await _post('calls/voipToken', {'voip_token': token});
  }

  Future<CallInfo> cancel(int callId, {bool noAnswer = false}) async => _call(
    await _post('calls/$callId/cancel', {if (noAnswer) 'reason': 'no_answer'}),
  );

  Future<CallInfo> end(
    int callId, {
    String reason = 'hangup',
    String? agoraError,
  }) async => _call(
    await _post('calls/$callId/end', {
      'reason': reason,
      'agora_error_code': ?agoraError,
    }),
  );

  Future<CallInfo> heartbeat(int callId) async =>
      _call(await _post('calls/$callId/heartbeat', {}));

  Future<CallInfo> show(int callId) async => _call(await _get('calls/$callId'));

  Future<String> refreshToken(int callId) async => _withToken(
    await _get('calls/token/refresh', query: {'call_id': callId}),
  ).agora.token;

  // ------------------------------------------------------------------

  ({CallInfo call, AgoraJoin agora}) _withToken(Map<String, dynamic> data) => (
    call: _call(data),
    agora: AgoraJoin.fromJson(
      Map<String, dynamic>.from((data['agora'] as Map?) ?? const {}),
    ),
  );

  CallInfo _call(Map<String, dynamic> data) => CallInfo.fromJson(
    Map<String, dynamic>.from((data['call'] as Map?) ?? const {}),
  );

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) =>
      _send(() => _dio.post(path, data: body));

  Future<Map<String, dynamic>> _get(
    String path, {
    Map<String, dynamic>? query,
  }) => _send(() => _dio.get(path, queryParameters: query));

  /// Error codes the manager answers with the phone dialer instead of a message:
  /// `network` (no reply: offline, timeout), `server` (the server could not
  /// answer: 5xx, route missing) and `calling_unavailable` (calls switched off
  /// or not set up on the server).
  static const fallbackCodes = {'network', 'server', 'calling_unavailable'};

  Future<Map<String, dynamic>> _send(
    Future<Response<dynamic>> Function() request,
  ) async {
    try {
      final response = await request();
      final body = response.data;
      if (body is! Map || body['status'] != true) {
        throw _refusal(body is Map ? body : null);
      }
      final data = body['data'];
      return data is Map ? Map<String, dynamic>.from(data) : {};
    } on DioException catch (error) {
      final body = error.response?.data;
      final status = error.response?.statusCode ?? 0;
      if (body is Map && body['message'] != null) {
        final refusal = _refusal(body);
        // A 5xx or 404 with a message but no code is the server failing, not
        // refusing this call.
        if (refusal.code.isEmpty && (status >= 500 || status == 404)) {
          throw CallApiException(refusal.message, code: 'server');
        }
        throw refusal;
      }
      throw CallApiException(
        S.current.callFailed,
        code: error.response == null ? 'network' : 'server',
      );
    }
  }

  CallApiException _refusal(Map? body) {
    final data = body?['data'] is Map ? body!['data'] as Map : const {};
    final call = data['call'] is Map
        ? CallInfo.fromJson(Map<String, dynamic>.from(data['call'] as Map))
        : null;
    return CallApiException(
      _message(body?['message']),
      code: '${data['code'] ?? ''}',
      call: call,
    );
  }

  /// message_en / message_fr / message_ar (each a list) in the app language.
  String _message(dynamic message) {
    if (message is Map) {
      final lang =
          FlutterLocalization.instance.currentLocale?.languageCode ?? 'ar';
      final value = message['message_$lang'] ?? message['message_en'];
      if (value is List && value.isNotEmpty) return '${value.first}';
      if (value is String && value.isNotEmpty) return value;
    }
    return S.current.callFailed;
  }

  /// platform, app_version, os_version and network type for the call log.
  static Future<Map<String, dynamic>> deviceInfo() async {
    String version = '';
    try {
      final info = await PackageInfo.fromPlatform();
      version = '${info.version}+${info.buildNumber}';
    } catch (_) {}
    String network = '';
    try {
      final types = await Connectivity().checkConnectivity();
      network = types.contains(ConnectivityResult.wifi)
          ? 'wifi'
          : types.contains(ConnectivityResult.mobile)
          ? 'mobile'
          : (types.isEmpty ? '' : types.first.name);
    } catch (_) {}
    return {
      'platform': Platform.isIOS ? 'ios' : 'android',
      'app_version': version,
      'os_version': Platform.operatingSystemVersion,
      'network': network,
    };
  }
}
