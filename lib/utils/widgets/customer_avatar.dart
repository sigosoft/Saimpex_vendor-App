import 'package:flutter/material.dart';
import 'package:saimpex_vendor/utils/vendor_initials.dart';
import 'package:saimpex_vendor/utils/widgets/app_network_image.dart';

/// The customer's photo in an order, booking or subscription row, or null.
String? customerPhotoOf(Map<dynamic, dynamic>? json) {
  if (json == null) return null;
  final customer = json['customer'];
  final user = json['user'];
  for (final value in [
    json['customer_image'],
    json['user_image'],
    if (customer is Map) customer['image'],
    if (user is Map) user['image'],
  ]) {
    final text = value?.toString().trim() ?? '';
    if (text.isNotEmpty && text != 'null') return text;
  }
  return null;
}

/// Round customer photo over the [letter]: the letter shows when there is no
/// photo, while it loads and when it fails. [image] is a URL or a storage path.
class CustomerAvatar extends StatelessWidget {
  const CustomerAvatar({
    super.key,
    required this.image,
    required this.size,
    required this.background,
    required this.letter,
  });

  final String? image;
  final double size;
  final Color background;
  final Widget letter;

  @override
  Widget build(BuildContext context) {
    final url = storeImageNetworkUrl(image);
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Center(child: letter),
          if (url != null)
            AppNetworkImage(
              url,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
        ],
      ),
    );
  }
}
