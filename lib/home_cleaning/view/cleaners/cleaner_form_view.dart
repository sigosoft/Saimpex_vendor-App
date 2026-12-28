import 'package:saimpex_vendor/utils/photo_flow.dart';
import 'package:saimpex_vendor/utils/app_error.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/home_cleaning/model/cleaner.dart';
import 'package:saimpex_vendor/home_cleaning/view/cleaners/cleaner_widgets.dart';
import 'package:saimpex_vendor/utils/localization_service.dart';
import 'package:saimpex_vendor/utils/widgets/app_network_image.dart';

/// Add / edit a cleaner (task V16), Figma 10868:11643: photo, full name,
/// phone (+222), Active. API `addServiceCleaner` / `updateServiceCleaner`.
class CleanerFormView extends StatefulWidget {
  const CleanerFormView({super.key, this.initial});

  final Cleaner? initial;

  @override
  State<CleanerFormView> createState() => _CleanerFormViewState();
}

class _CleanerFormViewState extends State<CleanerFormView> {
  late final _name = TextEditingController(text: widget.initial?.name ?? '');
  late final _phone = TextEditingController(text: cleanerLocalPhone(widget.initial?.phone));
  late bool _active = widget.initial?.active ?? true;
  File? _photo;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  // Mauritanian numbers are 8 digits after +222 (HS-16: letters, "+" and
  // longer numbers were accepted and saved as "+222+222…").
  bool get _ready => _name.text.trim().isNotEmpty && _phone.text.length == 8;

  Future<void> _pick() async {
    final x = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80, maxWidth: 800);
    if (x == null || !mounted) return;
    // A person's photo: crop only, no product-style enhancement.
    final processed = await cropAndEnhance(context, x, enhance: false);
    if (processed != null) setState(() => _photo = File(processed.path));
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      final initial = widget.initial;
      final msg = await CleanersApi.save(
        id: initial?.id,
        name: _name.text.trim(),
        phone: '+222${_phone.text}',
        active: initial == null ? _active : (initial.active != _active ? _active : null),
        photo: _photo,
      );
      if (msg != null) messenger.showSnackBar(SnackBar(content: Text(msg)));
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(friendlyError(e))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  InputDecoration _deco(String hint, {String? prefix}) => InputDecoration(
        hintText: hint,
        prefixText: prefix,
        filled: true,
        fillColor: const Color(0xFFF7F8FA),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: cleanerBorder)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: cleanerOrange)),
      );

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final rtl = LocalizationService.currentLanguageCode == 'ar';
    final photoUrl = widget.initial?.photoUrl;
    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: cleanerPageBg,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              CleanerHeader(title: widget.initial == null ? s.addCleaner : s.editCleaner),
              Center(
                child: GestureDetector(
                  onTap: _pick,
                  child: Column(children: [
                    ClipOval(
                      child: Container(
                        width: 88,
                        height: 88,
                        color: const Color(0xFFEFF1F4),
                        child: _photo != null
                            ? Image.file(_photo!, fit: BoxFit.cover)
                            : photoUrl != null
                                ? AppNetworkImage(photoUrl, fit: BoxFit.cover)
                                : const Icon(Icons.photo_camera_outlined, size: 32, color: cleanerMuted),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(s.addPhoto, style: cleanerText(13, FontWeight.w600, cleanerOrange)),
                  ]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text(s.fullName, style: cleanerText(13, FontWeight.w600, cleanerInk)),
                  const SizedBox(height: 6),
                  TextField(controller: _name, onChanged: (_) => setState(() {}), decoration: _deco(s.cleanerNameHint)),
                  const SizedBox(height: 14),
                  Text(s.phoneNumber, style: cleanerText(13, FontWeight.w600, cleanerInk)),
                  const SizedBox(height: 6),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: TextField(
                      controller: _phone,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(8),
                      ],
                      onChanged: (_) => setState(() {}),
                      decoration: _deco('22 11 11 11', prefix: '+222  '),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: cleanerBorder),
                    ),
                    child: Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(s.cleanerActive, style: cleanerText(14, FontWeight.w600, cleanerInk)),
                          Text(s.cleanerActiveHelp, style: cleanerText(12, FontWeight.w400, cleanerMuted)),
                        ]),
                      ),
                      Switch(
                        value: _active,
                        activeThumbColor: Colors.white,
                        activeTrackColor: cleanerOrange,
                        onChanged: (v) => setState(() => _active = v),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: !_ready || _saving ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: cleanerOrange,
                        disabledBackgroundColor: cleanerOrange.withValues(alpha: 0.4),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: _saving
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : Text(s.saveCleaner, style: cleanerText(16, FontWeight.w700, Colors.white)),
                    ),
                  ),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
