import 'dart:async';
import 'package:saimpex_vendor/configs/secure_credentials.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart' hide Response, FormData;
import 'package:saimpex_vendor/configs/ApiConfigs.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/model/login_model.dart';
import 'package:saimpex_vendor/utils/localization_service.dart';
import 'package:saimpex_vendor/utils/utils.dart';
import 'package:saimpex_vendor/view/login/login.dart';
import 'package:saimpex_vendor/utils/end_session.dart';

class RetryInterceptor extends Interceptor {
  final Dio dio;
  static Future<bool>? _reauthFuture;

  RetryInterceptor({required this.dio});

  Future<bool> _hasInternet() async {
    final connectivity = await Connectivity().checkConnectivity();
    return connectivity.isNotEmpty && connectivity.any((r) => r != ConnectivityResult.none);
  }

  /// Repeats the request as it was sent. `extra` carries the local store key
  /// rename flag (without it a retried localStore* reply kept its
  /// local_store_menu… keys and the store screens showed empty lists), and a
  /// sent FormData can't be sent again, so it is cloned.
  Future<Response?> _retry(RequestOptions requestOptions) async {
    final data = requestOptions.data;
    return dio.request(
      requestOptions.path,
      data: data is FormData ? data.clone() : data,
      queryParameters: requestOptions.queryParameters,
      options: Options(
        method: requestOptions.method,
        headers: requestOptions.headers,
        extra: requestOptions.extra,
        responseType: requestOptions.responseType,
        contentType: requestOptions.contentType,
        validateStatus: requestOptions.validateStatus,
      ),
    );
  }

  Future<bool> _getReauthFuture() {
    if (_reauthFuture != null) {
      return _reauthFuture!;
    }
    _reauthFuture = _performReauth().then((success) {
      _reauthFuture = null;
      return success;
    }).catchError((e) {
      _reauthFuture = null;
      return false;
    });
    return _reauthFuture!;
  }

  Future<bool> _performReauth() async {
    try {
      final username = await getSavedObject("username");
      final password = await SecureCredentials.readPassword();
      if (username == null || password == null) {
        return false;
      }

      String? fcmToken;
      try {
        fcmToken = await FirebaseMessaging.instance.getToken();
      } catch (e) {
        // Safe to ignore if firebase is not fully loaded or returns error
      }

      final loginDio = Dio(BaseOptions(
        baseUrl: ApiConfigs.BASE_URL,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
      ));

      final response = await loginDio.post(
        ApiEndPoints.login,
        data: {
          "username": username,
          "password": password,
          "fcm": fcmToken,
          "language": await LocalizationService.savedLanguageCode(),
        },
      );

      if (response.data != null) {
        final loginModel = LoginModel.fromJson(response.data);
        if (loginModel.status == true) {
          String token = loginModel.data?.details?.token ?? "";
          if (token.isEmpty && response.data is Map) {
            final d = response.data['data'];
            if (d is Map) {
              token = d['token']?.toString() ?? d['details']?['token']?.toString() ?? "";
            }
          }
          final vendorType = loginModel.data?.details?.vendorType;
          debugPrint("==================================================");
          debugPrint("[REAUTH LOGIN SUCCESS] API Vendor Type: $vendorType");
          debugPrint("==================================================");
          await savename("token", token);
          await savename("loginStatus", loginModel.status?.toString() ?? "false");
          await savename("name", loginModel.data?.details?.name ?? "");
          await savename("roleId", loginModel.data?.details?.roleId ?? 0);
          await savename("vendorType", loginModel.data?.details?.vendorType.toString() ?? "0");
          await savename("vendorId", loginModel.data?.details?.vendorId ?? 0);
          await savename("userId", loginModel.data?.details?.id ?? 0);
          return true;
        }
      }
    } catch (e) {
      print("Reauth error in RetryInterceptor: $e");
    }
    return false;
  }

  Future<void> _logoutAndRedirect() async {
    try {
      // The server ended the session: end it on the phone too, push token
      // included, so this phone gets no more pushes for the account.
      await endVendorSession();

      Fluttertoast.showToast(
        msg: S.current.errorSessionExpired,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.black,
        textColor: Colors.white,
        fontSize: 16.0,
      );
      
      Get.offAll(() => const LoginScreen());
    } catch (e) {
      print("Logout and redirect error in RetryInterceptor: $e");
    }
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // 401 Unauthorized case
    if (err.response?.statusCode == 401) {
      final path = err.requestOptions.path;
      if (path.contains(ApiEndPoints.login) || path.contains('/login')) {
        // If login request itself returned 401, don't try to auto-authenticate
        return handler.next(err);
      }

      // If the request had no token or an empty token, try attaching the saved token first
      final currentAuth = err.requestOptions.headers["Authorization"]?.toString();
      final savedToken = (await getSavedObject("token"))?.toString();
      if ((currentAuth == null ||
              currentAuth.isEmpty ||
              currentAuth == "Bearer " ||
              currentAuth == "Bearer null") &&
          savedToken != null &&
          savedToken.isNotEmpty &&
          savedToken != "null" &&
          savedToken != "home_cleaning_mock_token") {
        err.requestOptions.headers["Authorization"] = "Bearer $savedToken";
        dio.options.headers["Authorization"] = "Bearer $savedToken";
        try {
          final retryResponse = await _retry(err.requestOptions);
          return handler.resolve(retryResponse!);
        } on DioException catch (retryErr) {
          if (retryErr.response?.statusCode != 401) {
            return handler.next(retryErr);
          }
        }
      }

      final success = await _getReauthFuture();
      if (success) {
        final newToken = await getSavedObject("token");
        dio.options.headers["Authorization"] = "Bearer $newToken";
        err.requestOptions.headers["Authorization"] = "Bearer $newToken";
        try {
          final retryResponse = await _retry(err.requestOptions);
          return handler.resolve(retryResponse!);
        } on DioException catch (retryErr) {
          return handler.next(retryErr);
        }
      } else {
        await _logoutAndRedirect();
        return handler.next(err);
      }
    }

    // No internet case
    if (err.type == DioExceptionType.unknown ||
        err.type == DioExceptionType.connectionError) {
      if (!await _hasInternet()) {
        // Wait a short while for the connection to come back. Waiting forever
        // left screens on an endless loader; after the limit the error goes
        // through so the screen can show "No internet" with Retry.
        if (await _waitOnce()) {
          try {
            final retryResponse = await _retry(err.requestOptions);
            return handler.resolve(retryResponse!);
          } on DioException catch (retryErr) {
            return handler.next(retryErr);
          }
        }
      }
    }

    return handler.next(err);
  }

  /// How long a request waits for the connection to return before failing.
  static const Duration _internetWaitLimit = Duration(seconds: 10);

  /// One wait shared by every request that fails while offline, and none for
  /// 30 s after a wait ran out. Requests that each waited on their own, one
  /// after another, made a screen take about a minute to say "No internet"
  /// (kitchen app phone test, 1 Dec 2026).
  static Future<bool>? _sharedWait;
  static DateTime? _gaveUpAt;
  static const Duration _skipWaitAfterGivingUp = Duration(seconds: 30);

  Future<bool> _waitOnce() {
    final gaveUp = _gaveUpAt;
    if (gaveUp != null &&
        DateTime.now().difference(gaveUp) < _skipWaitAfterGivingUp) {
      return Future.value(false);
    }
    return _sharedWait ??= _waitForInternet().then((back) {
      _sharedWait = null;
      _gaveUpAt = back ? null : DateTime.now();
      return back;
    });
  }

  /// True when the connection came back within [_internetWaitLimit].
  Future<bool> _waitForInternet() async {
    final completer = Completer<bool>();

    final subscription = Connectivity()
        .onConnectivityChanged
        .listen((List<ConnectivityResult> result) {
      if (!completer.isCompleted &&
          result.isNotEmpty &&
          result.any((r) => r != ConnectivityResult.none)) {
        completer.complete(true);
      }
    });

    final back = await completer.future
        .timeout(_internetWaitLimit, onTimeout: () => false);
    await subscription.cancel();
    return back;
  }
}
