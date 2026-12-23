import 'package:flutter/material.dart';
import 'package:saimpex_vendor/resources/colors.dart';
import 'package:saimpex_vendor/resources/fonts.dart';
import 'package:saimpex_vendor/utils/vendor_initials.dart';
import 'package:saimpex_vendor/utils/widgets/app_network_image.dart';

/// The account holder's photo, or the first letter of the name when there is
/// no photo or it fails to load. [image] is a phone file, a URL or a storage path.
class NameLetterAvatar extends StatelessWidget {
  const NameLetterAvatar({
    super.key,
    required this.name,
    required this.image,
    this.size = 80,
    this.radius = 20,
  });

  final String? name;
  final String? image;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final letter = Center(
      child: Text(
        vendorFirstLetter(name),
        style: appFont(
          'Rubik',
          fontSize: size * 0.4,
          fontWeight: FontWeight.bold,
          color: colorPrimary,
        ),
      ),
    );
    final file = storeImageLocalFile(image);
    final url = storeImageNetworkUrl(image);
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1EB),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: file != null
          ? Image.file(
              file,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => letter,
            )
          : url != null
          ? AppNetworkImage(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => letter,
            )
          : letter,
    );
  }
}
