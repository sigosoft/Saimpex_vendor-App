import 'package:flutter_test/flutter_test.dart';
import 'package:saimpex_vendor/utils/push_kind.dart';

void main() {
  test('a notification row opens the prescription it is about', () {
    expect(notificationPrescriptionId({'prescription_id': 40}), 40);
    expect(
      notificationPrescriptionId({'link_type': 'prescription', 'link_id': '41'}),
      41,
    );
  });

  test('other rows open no prescription', () {
    expect(notificationPrescriptionId({'link_type': 'order', 'link_id': 7}), isNull);
    expect(notificationPrescriptionId({'prescription_id': null}), isNull);
    expect(notificationPrescriptionId({'prescription_id': 0}), isNull);
    expect(notificationPrescriptionId({}), isNull);
  });
}
