import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/resources/colors.dart';
import 'package:saimpex_vendor/utils/localization_service.dart';
import 'package:saimpex_vendor/utils/widgets/common_background.dart';
import '../login/login.dart';

/// First open: choose the app language (Arabic preselected, then Français,
/// English). Decision V2_DECISIONS_AND_PLAN §17; the choice can be changed
/// later in Account / Settings. Shown once, before the first login.
class LanguageChoiceScreen extends StatefulWidget {
  const LanguageChoiceScreen({super.key});

  @override
  State<LanguageChoiceScreen> createState() => _LanguageChoiceScreenState();
}

class _LanguageChoiceScreenState extends State<LanguageChoiceScreen> {
  String _code = 'ar';

  // Language names are written in their own language on purpose.
  static const _options = [
    ('ar', 'العربية'),
    ('fr', 'Français'),
    ('en', 'English'),
  ];

  Future<void> _select(String code) async {
    setState(() => _code = code);
    // Applies the language at once, so this screen's texts follow the choice.
    await LocalizationService().updateLocale(code);
  }

  Future<void> _continue() async {
    await LocalizationService().updateLocale(_code); // also saves it
    Get.offAll(() => LoginScreen());
  }

  @override
  Widget build(BuildContext context) {
    return CommonBackground(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                S.of(context).language,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 24),
              for (final o in _options)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    onTap: () => _select(o.$1),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _code == o.$1 ? colorPrimary : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              o.$2,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1F1F1F),
                              ),
                            ),
                          ),
                          Icon(
                            _code == o.$1
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            color: _code == o.$1
                                ? colorPrimary
                                : const Color(0xFF9CA3AF),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: _continue,
                  child: Text(
                    S.of(context).continueText,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
