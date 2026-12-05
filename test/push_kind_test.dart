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

  test('kitchen Prepare / Ready pushes are not new orders', () {
    // What the kitchen OrderController sends to the vendor.
    expect(
      isNewOrderPush(
        type: 'other_order_request',
        title: 'Order preparation started!',
        body: 'Order #ORD-001593 preparation has started.',
        hasOrderInfo: true,
      ),
      isFalse,
    );
    expect(
      isNewOrderPush(
        type: 'other_order_request',
        title: 'Order is ready for pickup!',
        body: 'Order #ORD-001593 is ready for pickup.',
        hasOrderInfo: true,
      ),
      isFalse,
    );
  });

  test('a customer cancellation is not a new order push', () {
    expect(
      isNewOrderPush(
        type: 'other_order_request',
        title: 'Order Cancelled!',
        body: 'Your order #ORD-001589 has been cancelled.',
        hasOrderInfo: true,
      ),
      isFalse,
    );
    expect(isNewOrderPush(status: 10, hasOrderInfo: true), isFalse);
  });

  test('a real new order rings', () {
    // VendorNewOrderNotifier sends type new_order_request.
    expect(
      isNewOrderPush(
        type: 'new_order_request',
        title: 'New Order Received!',
        body: 'You have a new order #ORD-001600.',
        hasOrderInfo: true,
      ),
      isTrue,
    );
    expect(isNewOrderPush(type: 'order_request'), isTrue);
    // Older pushes without a type still count when they carry an order.
    expect(isNewOrderPush(hasOrderInfo: true), isTrue);
    expect(isNewOrderPush(title: 'Hello', body: 'Welcome'), isFalse);
  });

  test('order_status_changed and chat_message pushes are not new orders', () {
    expect(
      isNewOrderPush(
        type: 'order_status_changed',
        title: 'Order is ready for pickup!',
        body: 'Order #ORD-001593 is ready.',
        hasOrderInfo: true,
      ),
      isFalse,
    );
    expect(
      isNewOrderPush(
        type: 'chat_message',
        title: 'Aminata Sow',
        body: 'Where is my order?',
      ),
      isFalse,
    );
  });
}
