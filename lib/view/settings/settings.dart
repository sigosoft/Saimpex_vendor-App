import 'package:saimpex_vendor/utils/vendor_initials.dart';
import 'package:saimpex_vendor/resources/fonts.dart';
import 'package:saimpex_vendor/utils/bidi_text.dart' show ltrIsolate;
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:get/get.dart';
import 'package:saimpex_vendor/configs/ApiConfigs.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:saimpex_vendor/controller/profile_controller.dart';
import 'package:saimpex_vendor/resources/colors.dart';
import 'package:saimpex_vendor/utils/utils.dart';
// import 'package:saimpex_vendor/view/settings/about_us.dart';
import 'package:saimpex_vendor/view/profile/edit_profile.dart';
import 'package:saimpex_vendor/view/settings/help_and_support.dart';
import 'package:saimpex_vendor/view/settings/privacy_policy.dart';
import 'package:saimpex_vendor/view/settings/terms_and_conditions.dart';
import 'package:saimpex_vendor/view/settings/restaurant_business_settings.dart';
import 'package:saimpex_vendor/view/settings/coupons_screen.dart';
import 'package:saimpex_vendor/view/settings/delivery_boys.dart';
import 'package:saimpex_vendor/view/settings/earnings.dart';
import 'package:saimpex_vendor/view/settings/widgets/printer_picker_dialog.dart';
import 'package:saimpex_vendor/utils/localization_service.dart';
import 'package:saimpex_vendor/controller/home_controller.dart';
import '../../generated/l10n.dart';
import 'package:saimpex_vendor/view/restaurant/restaurant_management_screen.dart';
import 'package:saimpex_vendor/view/settings/order_rules_screen.dart';
import 'package:saimpex_vendor/utils/widgets/app_network_image.dart';

class Settings extends StatefulWidget {
  const Settings({super.key});

  @override
  State<Settings> createState() => _SettingsState();
}

class _SettingsState extends State<Settings> {
  final FlutterLocalization localization = FlutterLocalization.instance;
  String selectedLanguage = 'English';
  // Grocery and local store share these settings; "Restaurant Management"
  // was shown to them too (test day V18).
  bool _isRestaurant = true;

  @override
  void initState() {
    super.initState();
    _loadSelectedLanguage();
    getSavedObject("vendorType").then((type) {
      if (mounted) setState(() => _isRestaurant = '$type' == '1');
    });
  }

  Future<void> _loadSelectedLanguage() async {
    dynamic lang = await getSavedObject("selected_locale");
    setState(() {
      if (lang == "ar") {
        selectedLanguage = "Arabic";
      } else if (lang == "fr") {
        selectedLanguage = "French";
      } else {
        selectedLanguage = "English";
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: LocalizationService().getTextDirection(),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: GetBuilder<ProfileController>(
          init: ProfileController(),
          didChangeDependencies: (state) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              state.controller?.getProfile(context);
            });
          },
          builder: (controller) => Stack(
            children: [
              // Custom Top Background (Circular Curve)
              Positioned.directional(
                textDirection: LocalizationService().getTextDirection(),
                top: -400,
                start: -context.width * 0.2,
                end: -context.width * 0.2,
                child: Container(
                  height: MediaQuery.of(context).size.height * 0.7,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFEF2E2),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              // Main Content
              SingleChildScrollView(
                child: Column(
                  children: [
                    // Spacing for the curve, holding the back button. The
                    // button floated over the menu when scrolled and stayed
                    // on the left in Arabic; it now scrolls with the page
                    // and sits at the start side.
                    SizedBox(
                      height: MediaQuery.of(context).size.height * 0.15,
                      child: Align(
                        alignment: AlignmentDirectional.topStart,
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(
                            top: 50,
                            start: 20,
                          ),
                          child: InkWell(
                            onTap: () {
                              if (Navigator.canPop(context)) {
                                Get.back();
                              } else {
                                Get.find<HomeController>().onTabTapped(
                                  0,
                                  context,
                                );
                              }
                            },
                            child: const Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Icon(
                                Icons.arrow_back_ios,
                                size: 22,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Profile R1 Icon
                    Center(
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8EEFF),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          // VA-13: logo from any server path or URL; the
                          // initials only when there is none.
                          child: storeImageLocalFile(controller.profilePicture) != null
                              ? Image.file(
                                  storeImageLocalFile(controller.profilePicture)!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => _initials(
                                    controller.profileData?.name,
                                  ),
                                )
                              : storeImageNetworkUrl(controller.profilePicture) != null
                              ? AppNetworkImage(
                                  storeImageNetworkUrl(controller.profilePicture)!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => _initials(
                                    controller.profileData?.name,
                                  ),
                                )
                              : _initials(controller.profileData?.name),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Restaurant Name
                    Text(
                      controller.profileData?.name ?? "",
                      style: appFont('Rubik', 
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF333E63),
                      ),
                    ),
                    const SizedBox(height: 15),
                    // Details Card
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Container(
                        width: MediaQuery.of(context).size.width * 0.9,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: borderColor, width: 1),
                        ),
                        child: Column(
                          children: [
                            _buildDetailRow(
                              context,
                              S.of(context).name,
                              controller.profileData?.name ?? "",
                            ),
                            const SizedBox(height: 10),
                            _buildDetailRow(
                              context,
                              S.of(context).owner,
                              controller.profileData?.owner ?? "",
                            ),
                            const SizedBox(height: 10),
                            _buildDetailRow(
                              context,
                              S.of(context).idNumber,
                              controller.profileData?.id?.toString() ?? "",
                            ),
                            const SizedBox(height: 10),
                            _buildDetailRow(
                              context,
                              S.of(context).contact,
                              (controller.profileData?.countryCode != null ||
                                      controller.profileData?.mobile != null)
                                  ? ltrIsolate("${controller.profileData?.countryCode ?? '+222'} ${controller.profileData?.mobile ?? ''}")
                                  : "",
                            ),
                            const SizedBox(height: 10),
                            _buildDetailRow(
                              context,
                              S.of(context).email,
                              controller.profileData?.email ?? "",
                            ),
                            const SizedBox(height: 10),
                            _buildStatusRow(
                              context,
                              S.of(context).status,
                              _statusLabel(context, controller.profileData?.status),
                            ),
                            const SizedBox(height: 10),
                            _buildDetailRow(
                              context,
                              S.of(context).address,
                              _formatLongText(controller.profileData?.address),
                              maxLines: 2,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Figma: "Edit Profile Details" under the details card.
                    // Opens the name / photo / phone (WhatsApp code) editor
                    // on vendorapp/profile/update.
                    ElevatedButton.icon(
                      onPressed: () => Get.to(() => const EditProfile())
                          ?.then((_) {
                            if (context.mounted) controller.getProfile(context);
                          }),
                      icon: const Icon(
                        Icons.edit_outlined,
                        size: 16,
                        color: Colors.white,
                      ),
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            S.of(context).editProfileDetails,
                            style: appFont('Rubik',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.chevron_right,
                            size: 18,
                            color: Colors.white,
                          ),
                        ],
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorPrimary,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),
                    // Language Header
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Align(
                        // Start side: it stayed on the left in Arabic.
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          S.of(context).language,
                          style: appFont('Rubik', 
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF333E63),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Language Buttons
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Container(
                        width: MediaQuery.of(context).size.width * 0.9,
                        height: 45,
                        decoration: BoxDecoration(
                          color: const Color(
                            0xFFFFE0D8,
                          ), // Changed from Color(0xFFFFE0D8) if needed, but keeping it for now
                          borderRadius: BorderRadius.circular(35),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildLanguageButton("English", 'en'),
                            _buildLanguageButton("French", 'fr'),
                            _buildLanguageButton("Arabic", 'ar'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),
                    // Settings Options Card
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Container(
                        width: MediaQuery.of(context).size.width * 0.9,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: Colors.grey.withOpacity(0.1),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.02),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            _buildMenuItem(
                              context,
                              _isRestaurant
                                  ? S.of(context).restaurantManagement
                                  : S.of(context).storeManagement,
                              null,
                              () {
                                Get.to(
                                  () => const RestaurantManagementScreen(),
                                );
                              },
                              leadingIcon: Icons.storefront_outlined,
                            ),
                            _buildMenuItem(
                              context,
                              S.of(context).deliveryPartners,
                              const AssetImage(
                                "lib/assets/images/DeliveryBoys.png",
                              ),
                              () {
                                Get.to(() => const DeliveryBoysScreen());
                              },
                            ),
                            _buildMenuItem(
                              context,
                              S.of(context).earnings,
                              const AssetImage(
                                "lib/assets/images/earnings.png",
                              ),
                              () {
                                Get.to(() => const EarningsScreen());
                              },
                            ),
                            // Bluetooth printer for order tickets (V7).
                            _buildMenuItem(
                              context,
                              S.of(context).printer,
                              null,
                              () => showPrinterPicker(context),
                              leadingIcon: Icons.print_outlined,
                            ),
                            // Minimum order, preparation time, delivery fee
                            // (V10). Its only entry was the unused Profile
                            // screen, so restaurant/grocery couldn't reach it.
                            _buildMenuItem(
                              context,
                              S.of(context).orderRules,
                              null,
                              OrderRulesScreen.open,
                              leadingIcon: Icons.rule_outlined,
                            ),
                            _buildMenuItem(
                              context,
                              S.of(context).coupons,
                              const AssetImage("lib/assets/images/Coupons.png"),
                              () {
                                Get.to(() => const CouponsScreen());
                              },
                            ),
                            _buildMenuItem(
                              context,
                              S.of(context).waterBusinessSettings,
                              const AssetImage(
                                "lib/assets/images/SettingsVendor.png",
                              ),
                              () {
                                Get.to(
                                  () => const RestaurantBusinessSettings(),
                                );
                              },
                            ),
                            // const Divider(height: 1),
                            _buildMenuItem(
                              context,
                              S.of(context).helpSupport,
                              AssetImage("lib/assets/images/Help&Support.png"),
                              () {
                                Get.to(() => HelpAndSupport());
                              },
                            ),
                            // const Divider(height: 1),
                            _buildMenuItem(
                              context,
                              S.of(context).termsConditions,
                              AssetImage(
                                "lib/assets/images/Terms&Conditions.png",
                              ),
                              () {
                                Get.to(() => const TermsandConditions());
                              },
                            ),
                            // const Divider(height: 1),
                            _buildMenuItem(
                              context,
                              S.of(context).privacyPolicy,
                              AssetImage(
                                "lib/assets/images/Privacy policy.png",
                              ),
                              () {
                                Get.to(() => const PrivacyPolicy());
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),
                    // Logout
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 17),
                      child: InkWell(
                        onTap: () =>
                            _showLogoutBottomSheet(context, controller),
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width * 0.8,
                          height: 33,
                          child: Row(
                            children: [
                              Image.asset(
                                "lib/assets/images/Logout.png",
                                height: 24,
                                width: 24,
                              ),
                              const SizedBox(width: 15),
                              Text(
                                S.of(context).logout,
                                style: appFont('Rubik', 
                                  color: colorPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                    // Version
                    Text(
                      "${S.of(context).version} ${controller.version}",
                      style: appFont('Rubik', 
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _openStore(context),
                      child: Text(
                        S.of(context).checkForUpdate,
                        style: appFont('Rubik', 
                          fontSize: 12,
                          color: Colors.grey,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openStore(BuildContext context) async {
    final Uri url;
    if (Platform.isAndroid) {
      url = Uri.parse(
        "https://play.google.com/store/apps/details?id=${ApiConfigs.androidPackageName}",
      );
    } else if (Platform.isIOS) {
      url = Uri.parse(
        "https://apps.apple.com/app/id${ApiConfigs.androidPackageName}",
      );
    } else {
      return;
    }
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      if (context.mounted) {
        showToast(context, friendlyError(e));
      }
    }
  }

  void _showLogoutBottomSheet(
    BuildContext context,
    ProfileController controller,
  ) {
    showConfirmationBottomSheet(
      context: context,
      title: S.of(context).logout,
      message: S.of(context).areYouSureYouWantToLogout,
      leftButtonText: S.of(context).no,
      rightButtonText: S.of(context).logout,
      onConfirm: () => controller.logout(context),
    );
  }

  String _formatLongText(String? text) {
    if (text == null || text.length <= 20) return text ?? "";
    return "${text.substring(0, 20)}\n${text.substring(20)}";
  }

  Widget _buildDetailRow(
    BuildContext context,
    String label,
    String value, {
    int maxLines = 1,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: maxLines > 1
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: appFont('Rubik', 
            fontSize: 13,
            color: const Color(0xFF8E99AF),
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            style: appFont('Rubik', 
              fontSize: 13,
              color: const Color(0xFF333E63),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  /// The profile keeps ACTIVE / INACTIVE in English; show it translated.
  String _statusLabel(BuildContext context, String? status) =>
      switch (status?.toUpperCase()) {
        'ACTIVE' => S.of(context).active,
        'INACTIVE' => S.of(context).inactive,
        _ => status ?? '',
      };

  Widget _buildStatusRow(BuildContext context, String label, String status) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: appFont('Rubik', 
            fontSize: 13,
            color: const Color(0xFF8E99AF),
            fontWeight: FontWeight.w400,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: lightgreen,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            status,
            style: appFont('Rubik', 
              fontSize: 11,
              color: greenlight,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLanguageButton(String title, String langCode) {
    bool isSelected = selectedLanguage == title;
    return InkWell(
      onTap: () async {
        await LocalizationService().updateLocale(langCode);
        setState(() => selectedLanguage = title);
      },
      child: Container(
        width: 99,
        height: 37,
        decoration: BoxDecoration(
          color: isSelected ? colorPrimary : Colors.transparent,
          borderRadius: BorderRadius.circular(35),
        ),
        child: Center(
          child: Text(
            LocalizationService.nativeName(title),
            style: appFont('Rubik', 
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              color: isSelected ? Colors.white : Colors.grey[700],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context,
    String title,
    ImageProvider? image,
    VoidCallback onTap, {
    IconData? leadingIcon,
  }) {
    return Material(
      color: Colors.transparent,
      child: ListTile(
        leading: leadingIcon != null
            ? Icon(leadingIcon, color: Colors.grey, size: 24)
            : ImageIcon(image, color: Colors.grey[900], size: 24),
        title: Text(
          title,
          style: appFont('Rubik', 
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF333E63),
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: Colors.grey,
        ),
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8),
        visualDensity: VisualDensity.compact,
      ),
    );
  }

  Widget _initials(String? name) {
    return Center(
      child: Text(
        // Same initials as My Restaurant ("LM"); no "R1" sample text.
        vendorInitials(name),
        style: TextStyle(
          color: colorPrimary,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
