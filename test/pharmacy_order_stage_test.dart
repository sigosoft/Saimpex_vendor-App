import 'package:flutter_test/flutter_test.dart';
import 'package:saimpex_vendor/pharmacy/model/pharmacy_order_stage.dart';

void main() {
  test('an order stays ready until it is delivered', () {
    final all = [null, for (var s = 1; s <= 10; s++) s];
    expect(all.where(isReadyStage), [4, 5, 6, 7, 8]);
    expect(all.where(isPickedUpStage), [7, 8]);
  });
}
