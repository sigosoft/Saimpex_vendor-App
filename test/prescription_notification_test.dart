import 'package:flutter_test/flutter_test.dart';
import 'package:saimpex_vendor/pharmacy/model/pharmacy_order_stage.dart';
import 'package:saimpex_vendor/utils/push_kind.dart';

void main() {
  test('a notification row opens the prescription it is about', () {
    expect(notificationPrescriptionId({'prescription_id': 40}), 40);
    expect(
      notificationPrescriptionId({'link_type': 'prescription', 'link_id': '41'}),
      41,
    );
  });

  test('a declined or cancelled prescription has ended', () {
    expect(endedPrescription('rejected'), EndedPrescription.rejected);
    expect(endedPrescription(' Cancelled '), EndedPrescription.cancelled);
    for (final open in ['uploaded', 'under_review', 'reviewed', 'quoted', 'accepted', null]) {
      expect(endedPrescription(open), isNull);
    }
  });

  test('other rows open no prescription', () {
    expect(notificationPrescriptionId({'link_type': 'order', 'link_id': 7}), isNull);
    expect(notificationPrescriptionId({'prescription_id': null}), isNull);
    expect(notificationPrescriptionId({'prescription_id': 0}), isNull);
    expect(notificationPrescriptionId({}), isNull);
  });
}
