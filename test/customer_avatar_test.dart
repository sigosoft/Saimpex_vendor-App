import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saimpex_vendor/configs/ApiConfigs.dart';
import 'package:saimpex_vendor/home_cleaning/model/cleaning_booking.dart';
import 'package:saimpex_vendor/pharmacy/model/pharmacy_pending_orders_model.dart';
import 'package:saimpex_vendor/utils/widgets/customer_avatar.dart';
import 'package:saimpex_vendor/water/model/home_order.dart';

/// Booking and order cards showed only a letter for customers with a photo.
void main() {
  const url = 'https://example.test/storage/user/images/c.jpg';

  test('the photo is read from every response shape', () {
    expect(customerPhotoOf({'customer_image': url}), url);
    expect(customerPhotoOf({'user_image': 'user/images/c.jpg'}), 'user/images/c.jpg');
    expect(customerPhotoOf({'customer': {'image': url}}), url);
    expect(customerPhotoOf({'customer': 'Testing Customer'}), isNull);
    expect(customerPhotoOf({'customer_image': null}), isNull);
    expect(customerPhotoOf({'customer_image': ' '}), isNull);
    expect(customerPhotoOf(null), isNull);
  });

  test('bookings, pharmacy orders and subscriptions carry it', () {
    expect(CleaningBooking.fromJson({'order_id': 1, 'status': 2, 'customer_image': url}).customerImage, url);
    expect(PharmacyPendingOrderItem.fromJson({'order_id': 1, 'customer_image': url}).customerImage, url);
    expect(SubscriptionOrder.fromJson({'id': 1, 'customer_name': 'A', 'customer_image': url}).customerAvatar, url);
  });

  Widget avatar(String? image) => MaterialApp(
        home: Center(
          child: CustomerAvatar(
            image: image,
            size: 44,
            background: Colors.pink,
            letter: const Text('T'),
          ),
        ),
      );
  String shownUrl(WidgetTester t) {
    final image = t.widget<Image>(find.byType(Image)).image as ResizeImage;
    return (image.imageProvider as CachedNetworkImageProvider).url;
  }

  testWidgets('no photo: the letter only', (t) async {
    await t.pumpWidget(avatar(null));
    expect(find.text('T'), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('photo: full URL as is, storage path under the server, letter underneath', (t) async {
    await t.pumpWidget(avatar(url));
    expect(shownUrl(t), url);
    expect(find.text('T'), findsOneWidget, reason: 'shown while loading or if it fails');
    await t.pumpWidget(avatar('user/images/c.jpg'));
    expect(shownUrl(t), '${ApiConfigs.IMAGE_URL}user/images/c.jpg');
  });
}
