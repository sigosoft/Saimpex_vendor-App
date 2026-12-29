import 'package:flutter_test/flutter_test.dart';
import 'package:saimpex_vendor/home_cleaning/model/cleaning_booking.dart';
import 'package:saimpex_vendor/home_cleaning/view/chat/home_cleaning_conversation_view.dart';
import 'package:saimpex_vendor/model/conversations_model.dart';

/// Booking details -> chat said "isn't available yet" for every customer
/// without an earlier chat: the booking never told the chat who they are.
void main() {
  CleaningBooking booking(Map<String, dynamic> extra) =>
      CleaningBooking.fromJson({'order_id': 7, 'status': 2, 'customer_phone': '46123456', ...extra});

  test('the booking knows its customer', () {
    expect(booking({'customer_id': 42}).customerId, 42);
    expect(booking({'customer_id': 42}).canChat, isTrue);
    expect(booking({}).canChat, isTrue, reason: 'older server: found by phone');
  });

  test('a walk-in without an account cannot be chatted with', () {
    expect(booking({'walk_in': true, 'customer_id': null}).canChat, isFalse);
    expect(booking({'walk_in': true, 'customer_id': 42}).canChat, isTrue);
    expect(booking({'walk_in': true}).canChat, isTrue, reason: 'older server: unknown');
  });

  test('phone lookup takes only one exact match', () {
    final list = [
      Customer(id: 1, name: 'Testing Customer', mobile: '46123456'),
      Customer(id: 2, name: 'Testing Customer', mobile: '461234567'),
    ];
    expect(customerIdByPhone(list, ' 46123456 '), 1);
    expect(customerIdByPhone(list, '4612'), isNull);
    expect(customerIdByPhone(list, null), isNull);
    expect(customerIdByPhone([...list, Customer(id: 3, mobile: '46123456')], '46123456'), isNull);
  });
}
