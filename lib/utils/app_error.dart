import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/utils/api_message.dart';

/// User-facing error text.
///
/// Toasts, snackbars, dialogs and error views show only a clean message in
/// the app language: the server's own message when it sent one, otherwise a
/// short localized line (no internet / timed out / server problem / generic).
/// Never an API path, a status code, or exception text such as
/// "DioException [...]", "Exception:", "type 'X' is not a subtype…".
///
/// Log the raw error with debugPrint for developers; show [friendlyError].

/// Sentinel DioClient throws for HTTP 401 (screens compare against it).
const String kUnauthorizedError = 'Unauthorized';

/// The server's message in the current app language from the API envelope
/// `{status, data, message: {message_en, message_fr, message_ar}}` (values may
/// be strings or lists; validation errors are `{field_en: [..], ...}`).
/// Keys are picked by name, never by position. Null when there is none.
String? serverMessage(dynamic body) {
  var map = body;
  if (map is String) {
    try {
      map = jsonDecode(map);
    } catch (_) {
      return null;
    }
  }
  if (map is! Map) return null;
  final text = ApiMessage.fromMessage(map['message']);
  return text != null && _looksClean(text) ? text : null;
}

/// The server's validation errors by field, from the plain form
/// `message: {field: ["..."]}` (English only) some endpoints send.
Map<String, String> serverFieldErrors(dynamic body) {
  final message = body is Map ? body['message'] : null;
  if (message is! Map) return const {};
  final out = <String, String>{};
  message.forEach((key, value) {
    final text = value is List && value.isNotEmpty
        ? value.first?.toString().trim() ?? ''
        : '';
    if (text.isNotEmpty && _looksClean(text)) out[key.toString()] = text;
  });
  return out;
}

/// A clean, localized message for any error. See the file comment.
String friendlyError(Object? error) {
  if (error is DioException) return _fromDio(error);
  if (error is SocketException || error is HttpException) {
    return S.current.noInternetConnection;
  }
  if (error is TimeoutException) return S.current.requestTimedOut;
  if (error is String) {
    final text = error.trim();
    if (text == kUnauthorizedError) return S.current.errorSessionExpired;
    if (text.isNotEmpty && _looksClean(text)) return text;
  } else if (error is Exception) {
    // The app's own exceptions (e.g. CleaningApiException) carry a message
    // ready to show; Dart's "Exception: …", FormatException etc. don't pass
    // the check below.
    final text = error.toString().trim();
    if (text.isNotEmpty && _looksClean(text)) return text;
  }
  return S.current.somethingWentWrong;
}

String _fromDio(DioException e) {
  final status = e.response?.statusCode;
  if (status == 401) return S.current.errorSessionExpired;
  if (status != null && status >= 500) return S.current.errorServer;
  if (e.response != null) {
    final data = e.response!.data;
    final local = serverMessage(data);
    if (local != null) return local;
    final english = _englishFallback(data);
    if (english != null) return english;
  }
  switch (e.type) {
    case DioExceptionType.connectionError:
      return S.current.noInternetConnection;
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return S.current.requestTimedOut;
    case DioExceptionType.unknown:
      if (e.error is SocketException || e.error is HttpException) {
        return S.current.noInternetConnection;
      }
      return S.current.somethingWentWrong;
    default:
      return S.current.somethingWentWrong;
  }
}

/// Older replies only carry English (plain string or `*_en` lists). Used for
/// 4xx replies with no text in the app language, as DioClient did before.
String? _englishFallback(dynamic data) {
  if (data is! Map) return null;
  final msg = data['message'];
  String? first(dynamic v) {
    if (v is List && v.isNotEmpty) return v.first?.toString().trim();
    if (v is String) return v.trim();
    return null;
  }

  String? pick(String? s) => s != null && s.isNotEmpty && _looksClean(s) ? s : null;

  if (msg is String) return pick(msg);
  if (msg is! Map) return null;
  final direct = pick(first(msg['message_en']));
  if (direct != null) return direct;
  for (final entry in msg.entries) {
    final value = entry.value;
    if (value is Map) {
      final s = pick(first(value['message_en']));
      if (s != null) return s;
    } else if (entry.key.toString().endsWith('_en')) {
      final s = pick(first(value));
      if (s != null) return s;
    }
  }
  // {field: ["..."]} with no language in the key: `category_id: ["The
  // selected category is not in the list…"]`.
  final langKey = RegExp(r'_(fr|ar)$');
  for (final e in serverFieldErrors(data).entries) {
    if (!langKey.hasMatch(e.key)) return e.value;
  }
  return null;
}

const _technicalMarkers = <String>[
  'http',
  '://',
  '/api/',
  'exception',
  'sqlstate',
  'error:',
  '{',
  '}',
  'instance of',
  'subtype',
  'null check',
  'nosuchmethod',
  'no such method',
  'stack',
  '#0',
  '.dart',
  'failed host lookup',
  'errno',
  "type '",
  'unexpected error occurred',
  'status code',
  'null value',
  'rangeerror',
  'formatexception',
];

bool _looksClean(String text) {
  if (text.length > 300) return false;
  final lower = text.toLowerCase();
  for (final marker in _technicalMarkers) {
    if (lower.contains(marker)) return false;
  }
  return true;
}
