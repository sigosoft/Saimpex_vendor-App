import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:saimpex_vendor/generated/l10n.dart';

/// Warns when the vendor picked the same photo for several options or extras
/// of one item (e.g. the chilli photo on FANTA, COCA and RIZ).
///
/// The crop and the enhancement give a new file every time, so the photo is
/// recognised by the picture the vendor picked, not by the file we upload.
final Map<String, String> _pickedPhotoOf = {};

/// Remember which picked photo ([pickedPath]) the upload file [uploadPath]
/// was made from. A photo that cannot be read is simply never reported.
Future<void> rememberPickedPhoto({
  required String pickedPath,
  required String uploadPath,
}) async {
  try {
    final bytes = await File(pickedPath).readAsBytes();
    _pickedPhotoOf[uploadPath] = md5.convert(bytes).toString();
  } catch (e) {
    debugPrint('[repeated_photo] could not read the picked photo: $e');
  }
}

/// Names that share one picked photo, one list per repeated photo.
/// Rows without a newly picked photo are ignored.
List<List<String>> namesSharingAPhoto(
  Iterable<({String name, String? imagePath})> rows,
) {
  final byPhoto = <String, List<String>>{};
  for (final row in rows) {
    final photo = _pickedPhotoOf[row.imagePath?.trim() ?? ''];
    if (photo != null) (byPhoto[photo] ??= []).add(row.name);
  }
  return byPhoto.values.where((names) => names.length > 1).toList();
}

/// True when the item can be saved: no photo is repeated, or the vendor chose
/// to save anyway.
Future<bool> confirmRepeatedPhotos(
  BuildContext context,
  Iterable<({String name, String? imagePath})> rows,
) async {
  final repeated = namesSharingAPhoto(rows);
  if (repeated.isEmpty) return true;
  final s = S.of(context);
  final save = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      title: Text(s.repeatedPhotoTitle),
      content: SingleChildScrollView(
        child: Text(
          [
            for (final names in repeated)
              s.repeatedPhotoMessage(names.join(', ')),
          ].join('\n\n'),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(
            s.repeatedPhotoSaveAnyway,
            style: const TextStyle(color: Color(0xFF475569)),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(
            s.repeatedPhotoCheck,
            style: const TextStyle(color: Color(0xFFFF5216)),
          ),
        ),
      ],
    ),
  );
  return save ?? false;
}
