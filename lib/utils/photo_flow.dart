import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:saimpex_vendor/configs/Dioclient.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/utils/photo_quality.dart';
import 'package:saimpex_vendor/utils/repeated_photo.dart';
import 'package:saimpex_vendor/utils/utils.dart';

/// What to do with a photo after it is cropped.
enum PhotoEnhanceChoice {
  /// Improve light, colour and sharpness; keep the photo's own background.
  keepBackground,

  /// Also remove the background: the product on a clean white background.
  removeBackground,

  /// Use the cropped photo as it is.
  asIs,
}

const _choiceKey = 'photo_enhance_choice';

/// Ask the vendor how the photo should be improved (they decide whether the
/// background is removed). Remembers the last choice. Null when dismissed.
Future<PhotoEnhanceChoice?> askPhotoEnhanceChoice(BuildContext context) async {
  final saved = (await getSavedObject(_choiceKey))?.toString();
  var selected = PhotoEnhanceChoice.values.firstWhere(
    (c) => c.name == saved,
    orElse: () => PhotoEnhanceChoice.keepBackground,
  );
  if (!context.mounted) return null;
  final s = S.of(context);
  final choice = await showDialog<PhotoEnhanceChoice>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        Widget option(PhotoEnhanceChoice c, String title, String subtitle) {
          return RadioListTile<PhotoEnhanceChoice>(
            value: c,
            groupValue: selected,
            onChanged: (v) => setState(() => selected = v!),
            activeColor: const Color(0xFFFF5216),
            contentPadding: EdgeInsets.zero,
            title: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
          );
        }

        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          backgroundColor: Colors.white,
          title: Text(
            s.photoEnhanceTitle,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              option(
                PhotoEnhanceChoice.keepBackground,
                s.photoEnhanceKeep,
                s.photoEnhanceKeepHint,
              ),
              option(
                PhotoEnhanceChoice.removeBackground,
                s.photoEnhanceRemove,
                s.photoEnhanceRemoveHint,
              ),
              option(
                PhotoEnhanceChoice.asIs,
                s.photoEnhanceAsIs,
                s.photoEnhanceAsIsHint,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(selected),
              child: Text(
                s.photoEnhanceContinue,
                style: const TextStyle(
                  color: Color(0xFFFF5216),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
  if (choice != null) await savename(_choiceKey, choice.name);
  return choice;
}

/// One place for what happens to a photo after the vendor picks it:
/// crop, then (optionally) Photoroom enhancement.
///
/// Every item, product, service and category photo goes through this so the
/// crop screen and the enhancement are always applied together. If enhancement
/// is unavailable, the cropped photo is used as it is.
///
/// Returns null when the vendor cancels the crop.
Future<XFile?> cropAndEnhance(
  BuildContext context,
  XFile picked, {
  bool enhance = true,
  PhotoEnhanceChoice? choice,
}) async {
  final result = await _cropAndEnhance(
    context,
    picked,
    enhance: enhance,
    choice: choice,
  );
  if (result != null) {
    await rememberPickedPhoto(
      pickedPath: picked.path,
      uploadPath: result.path,
    );
  }
  return result;
}

Future<XFile?> _cropAndEnhance(
  BuildContext context,
  XFile picked, {
  bool enhance = true,
  PhotoEnhanceChoice? choice,
}) async {
  // Warn about a blurry, dark, overexposed or small photo before cropping it.
  if (!context.mounted || !await confirmPhotoQuality(context, picked)) {
    return null;
  }
  final cropped = await ImageCropper().cropImage(
    sourcePath: picked.path,
    uiSettings: [
      AndroidUiSettings(
        toolbarTitle: S.current.cropImage,
        toolbarColor: const Color(0xFFFF5216),
        toolbarWidgetColor: Colors.white,
        activeControlsWidgetColor: const Color(0xFFFF5216),
        initAspectRatio: CropAspectRatioPreset.original,
        lockAspectRatio: false,
      ),
      IOSUiSettings(title: S.current.cropImage),
    ],
  );
  if (cropped == null) return null;
  if (!enhance || !context.mounted) return XFile(cropped.path);

  // The vendor decides: keep the background, remove it, or leave the photo as it is.
  final chosen = choice ?? await askPhotoEnhanceChoice(context);
  if (chosen == null) return null;
  if (chosen == PhotoEnhanceChoice.asIs || !context.mounted) {
    return XFile(cropped.path);
  }

  showImageUploadLoadingDialog(context);
  try {
    final baseName = cropped.path.split(RegExp(r'[/\\]')).last;
    final name =
        baseName.endsWith('.jpg') ||
            baseName.endsWith('.jpeg') ||
            baseName.endsWith('.png')
        ? baseName
        : '${baseName.split('.').first}.jpg';
    final bytes = await DioClient().enhanceImageBytes(
      cropped.path,
      name,
      removeBackground: chosen == PhotoEnhanceChoice.removeBackground,
    );
    if (bytes == null) return XFile(cropped.path);
    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}/enhanced_${DateTime.now().millisecondsSinceEpoch}_$name',
    );
    await file.writeAsBytes(bytes);
    return XFile(file.path);
  } catch (e) {
    debugPrint('[photo_flow] enhancement failed, using the cropped photo: $e');
    return XFile(cropped.path);
  } finally {
    Get.back();
  }
}

/// [cropAndEnhance] for each of several photos, skipping any the vendor
/// cancels.
Future<List<XFile>> cropAndEnhanceAll(
  BuildContext context,
  List<XFile> picked, {
  bool enhance = true,
}) async {
  final out = <XFile>[];
  // Ask once for the whole batch.
  final choice = enhance ? await askPhotoEnhanceChoice(context) : null;
  if (enhance && choice == null) return out;
  for (final p in picked) {
    if (!context.mounted) break;
    final r = await cropAndEnhance(context, p, enhance: enhance, choice: choice);
    if (r != null) out.add(r);
  }
  return out;
}
