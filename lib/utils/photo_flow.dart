import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:saimpex_vendor/configs/Dioclient.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/utils/repeated_photo.dart';
import 'package:saimpex_vendor/utils/utils.dart';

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
}) async {
  final result = await _cropAndEnhance(context, picked, enhance: enhance);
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
}) async {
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
      IOSUiSettings(title: S.current.cropImage, minimumAspectRatio: 1.0),
    ],
  );
  if (cropped == null) return null;
  if (!enhance || !context.mounted) return XFile(cropped.path);

  showImageUploadLoadingDialog(context);
  try {
    final baseName = cropped.path.split(RegExp(r'[/\\]')).last;
    final name =
        baseName.endsWith('.jpg') ||
            baseName.endsWith('.jpeg') ||
            baseName.endsWith('.png')
        ? baseName
        : '${baseName.split('.').first}.jpg';
    final bytes = await DioClient().enhanceImageBytes(cropped.path, name);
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
  for (final p in picked) {
    if (!context.mounted) break;
    final r = await cropAndEnhance(context, p, enhance: enhance);
    if (r != null) out.add(r);
  }
  return out;
}
