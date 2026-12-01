import 'package:flutter_test/flutter_test.dart';
import 'package:saimpex_vendor/utils/push_kind.dart';

void main() {
  test('a customer cancellation is not a new order', () {
    // What cancelOrder sends to the vendor (type other_order_request).
    expect(
      isCancellationPush(
        title: 'Order Cancelled!',
        body: 'Your order #ORD-001589 has been cancelled.',
      ),
      isTrue,
    );
    expect(isCancellationPush(title: 'Commande annulée'), isTrue);
    expect(isCancellationPush(title: 'تم إلغاء الطلب'), isTrue);
    expect(isCancellationPush(status: 10), isTrue);
    expect(isCancellationPush(status: '10'), isTrue);
  });

  test('a new order is not a cancellation', () {
    expect(
      isCancellationPush(
        title: 'A new order!',
        body: 'New order received: ORD-001590',
        status: 1,
      ),
      isFalse,
    );
    expect(isCancellationPush(), isFalse);
  });
}
