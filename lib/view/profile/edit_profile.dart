import 'package:saimpex_vendor/utils/widgets/name_letter_avatar.dart';
import 'package:saimpex_vendor/utils/profile_changes.dart';
import 'package:saimpex_vendor/resources/colors.dart';
import 'package:saimpex_vendor/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:get/get.dart';
import 'package:saimpex_vendor/controller/profile_controller.dart';
import 'package:saimpex_vendor/view/profile/widgets/editable_name_field.dart';
import 'package:saimpex_vendor/view/profile/widgets/editable_phone_field.dart';
import 'package:saimpex_vendor/view/profile/widgets/otp_verfication_alert_dialog.dart';
import 'package:saimpex_vendor/view/profile/widgets/select_image_alert_dialog.dart';
import 'package:saimpex_vendor/view/profile/widgets/update_profile_button.dart';
import 'package:saimpex_vendor/view/login/widgets/country_code_mobile_number.dart';
import 'package:saimpex_vendor/utils/widgets/common_background.dart';
import 'package:saimpex_vendor/utils/widgets/custom_app_bar.dart';

import '../../generated/l10n.dart';

class EditProfile extends StatefulWidget {
  const EditProfile({super.key});

  @override
  State<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile> {
  final FlutterLocalization localization = FlutterLocalization.instance;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return Directionality(
      textDirection: localization.currentLocale!.languageCode.toString() == "ar"
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: CommonBackground(
        appBar: CustomAppBar(
          title: S.of(context).editProfile,
          onTap: () => Get.back(),
        ),
        child: GetBuilder<ProfileController>(
          init: ProfileController(),
          initState: (state) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              // A photo picked earlier but not saved must not be sent now.
              state.controller?.imageSource = null;
              state.controller?.isNameEditable = false;
              state.controller?.isPhoneEditable = false;
              state.controller?.getProfile(context);
            });
          },
          builder: (controller) {
            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    SizedBox(height: media.size.height * 0.04),
                    Semantics(
                      button: true,
                      label: S.of(context).editProfile,
                      child: GestureDetector(
                        onTap: () => SelectImageAlertDialog.show(
                          context,
                          onGallery: controller.onGalleryTapped,
                          onCamera: controller.onCameraTapped,
                        ),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            NameLetterAvatar(
                              name: controller.nameController.text,
                              image: controller.profilePicture,
                              size: 100,
                            ),
                            const PositionedDirectional(
                              end: -6,
                              bottom: -6,
                              child: CircleAvatar(
                                radius: 16,
                                backgroundColor: colorPrimary,
                                child: Icon(
                                  Icons.photo_camera_outlined,
                                  size: 17,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: media.size.height * 0.06),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        EditableNameField(
                          media: media,
                          controller: controller.nameController,
                          onEditChanged: (value) {
                            setState(() {
                              controller.isNameEditable = value;
                              controller.update();
                            });
                          },
                        ),
                        SizedBox(height: media.size.height * 0.03),
                        controller.isPhoneEditable
                            ? CountryCodeMobileNumber(
                                selectedCountry: controller.selectedCountry,
                                phoneController: controller.phoneController,
                                onCountryChanged: (country) {
                                  controller.selectedCountry = country;
                                  controller.update();
                                },
                              )
                            : EditablePhoneField(
                                isEditable: controller.isPhoneEditable,
                                media: media,
                                controller: controller.phoneController,
                                countryCode: controller.countryCode.isNotEmpty
                                    ? controller.countryCode
                                    : '+222',
                                onEditChanged: (value) {
                                  setState(() {
                                    controller.isPhoneEditable = value;
                                    controller.update();
                                  });
                                },
                              ),
                        SizedBox(height: media.size.height * 0.06),
                        UpdateProfileButton(
                          media: media,
                          onPressed: () {
                            final currentName = controller.nameController.text
                                .trim();
                            final currentPhone = controller.phoneController.text
                                .trim();
                            if (currentName.isEmpty) {
                              showToast(
                                context,
                                S.of(context).pleaseEnterYourName,
                              );
                              return;
                            }
                            if (currentPhone.isEmpty) {
                              showToast(context, S.of(context).rsEnterMobile);
                              return;
                            }
                            controller.isNameEditable = false;
                            controller.isPhoneEditable = false;
                            controller.isOtpSent = false;
                            final currentCountryCode =
                                '+${controller.selectedCountry.phoneCode}';
                            final nameChanged =
                                currentName !=
                                (controller.profileData?.name ?? '').trim();
                            final imageChanged = controller.imageSource != null;
                            if (phoneNumberChanged(
                              savedCode: controller.profileData?.countryCode,
                              savedMobile: controller.profileData?.mobile,
                              code: currentCountryCode,
                              mobile: currentPhone,
                            )) {
                              controller
                                  .sendOtp(
                                    context,
                                    currentCountryCode,
                                    currentPhone,
                                  )
                                  .then((_) {
                                    if (controller.isOtpSent) {
                                      OtpVerficationAlertDialog.show(
                                        context,
                                        otpController: controller.otpController,
                                        phoneNumber: currentPhone,
                                        onPressed: () {
                                          controller.verifyOtp(
                                            context,
                                            currentCountryCode,
                                            currentPhone,
                                            controller.otpController.text,
                                          );
                                        },
                                      );
                                    }
                                  });
                            } else if (nameChanged || imageChanged) {
                              controller.postEditProfile(
                                context,
                                currentName,
                                currentCountryCode,
                                currentPhone,
                              );
                            } else {
                              showToast(
                                context,
                                S.of(context).profileNothingChanged,
                              );
                            }
                          },
                        ),
                        SizedBox(height: media.size.height * 0.04),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
