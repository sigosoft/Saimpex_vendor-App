import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/utils/app_error.dart';

DioException _dio({
  int? status,
  dynamic data,
  DioExceptionType type = DioExceptionType.badResponse,
  Object? error,
}) {
  final options = RequestOptions(path: '/api/vendorapp/home');
  return DioException(
    requestOptions: options,
    type: type,
    error: error,
    message: 'DioException [bad response]: https://example.test/api/vendorapp/home',
    response: status == null
        ? null
        : Response(requestOptions: options, statusCode: status, data: data),
  );
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await S.load(const Locale('en'));
  });

  test('server message in the app language is shown', () {
    final e = _dio(status: 422, data: {
      'status': false,
      'message': {
        'message_en': ['Stock is too low'],
        'message_fr': ['Stock insuffisant'],
        'message_ar': ['المخزون غير كافٍ'],
      },
    });
    expect(friendlyError(e), 'Stock is too low');
  });

  test('field-keyed validation messages are picked by name', () {
    final e = _dio(status: 422, data: {
      'message': {
        'password_ar': ['كلمة المرور خاطئة'],
        'password_en': ['Wrong password'],
      },
    });
    expect(friendlyError(e), 'Wrong password');
  });

  test('plain field errors with no language show the server text', () {
    const text = 'The selected unit is not in the list. Reload the list and pick again.';
    final body = {'status': false, 'data': [], 'message': {'unit_id': [text]}};
    expect(friendlyError(_dio(status: 422, data: body)), text);
    expect(serverFieldErrors(body), {'unit_id': text});
  });

  test('a database error is never shown', () {
    final e = _dio(status: 400, data: {'message': 'SQLSTATE[23000]: Integrity constraint violation'});
    expect(friendlyError(e), S.current.somethingWentWrong);
  });

  test('never the URL or the exception text', () {
    expect(friendlyError(_dio(status: 404, data: '<html>Not found</html>')),
        S.current.somethingWentWrong);
    expect(friendlyError(_dio(status: 500, data: {'message': 'SQLSTATE'})),
        S.current.errorServer);
    expect(
      friendlyError(_dio(type: DioExceptionType.connectionError)),
      S.current.noInternetConnection,
    );
    expect(
      friendlyError(_dio(
          type: DioExceptionType.unknown,
          error: const SocketException('Failed host lookup'))),
      S.current.noInternetConnection,
    );
    expect(friendlyError(_dio(type: DioExceptionType.receiveTimeout)),
        S.current.requestTimedOut);
  });

  test('raw strings and exceptions are cleaned', () {
    expect(friendlyError('Order accepted'), 'Order accepted');
    expect(friendlyError(Exception('boom')), S.current.somethingWentWrong);
    expect(
      friendlyError("type 'Null' is not a subtype of type 'String'"),
      S.current.somethingWentWrong,
    );
    expect(friendlyError('Unexpected error occurred: https://x.test/api/a'),
        S.current.somethingWentWrong);
    expect(friendlyError(kUnauthorizedError), S.current.errorSessionExpired);
    expect(friendlyError(null), S.current.somethingWentWrong);
  });

  test('serverMessage returns null without a usable message', () {
    expect(serverMessage(null), isNull);
    expect(serverMessage({'message': {}}), isNull);
    expect(serverMessage('{"message":{"message_en":"Saved"}}'), 'Saved');
  });
}
