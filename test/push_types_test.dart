import 'package:flutter_test/flutter_test.dart';
import 'package:saimpex_vendor/utils/push_kind.dart';

void main() {
  test('order_status_changed and chat_message pushes are not new orders', () {
    // Kitchen Prepare / Ready (backend #206).
    expect(
      isNewOrderPush(
        type: 'order_status_changed',
        title: 'Order is ready for pickup!',
        body: 'Order #ORD-001593 is ready.',
        hasOrderInfo: true,
      ),
      isFalse,
    );
    // A customer's chat message (backend #219) may contain the word "order".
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
