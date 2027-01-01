import 'package:saimpex_vendor/resources/fonts.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../controller/login_controller.dart';
import '../../../generated/l10n.dart';

class LoginFormCard extends StatelessWidget {
  const LoginFormCard({
    super.key,
    required this.size,
    required this.loginController,
    required this.onLogin,
  });

  final Size size;
  final LoginController loginController;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        width: size.width,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: Offset(0, -5),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  Text(
                    S.of(context).welcomeToSaimpexVendor,
                    style: appFont('Rubik', 
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    S.of(context).pleaseSigninToYourAccountAndStartTheAdventure,
                    textAlign: TextAlign.center,
                    style: appFont('Rubik', 
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            // No vendor type to pick: the server says which type the account
            // is, and that opens the matching section.
            const SizedBox(height: 24),
            Text(
              S.of(context).username,
              style: appFont('Rubik', 
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: loginController.userNameController,
              onChanged: (_) => loginController.clearLoginError(),
              // Usernames are emails or ids: no spaces. The phone keyboard
              // added one after each "." ("grocery. 08"), see K-B1.
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              enableSuggestions: false,
              inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
              decoration: InputDecoration(
                hintText: S.of(context).enterYourUsername,
                hintStyle: appFont('Rubik', fontSize: 14, color: Colors.grey),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.black12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.orange),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              S.of(context).password,
              style: appFont('Rubik', 
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: loginController.passwordController,
              onChanged: (_) => loginController.clearLoginError(),
              obscureText: !loginController.isPasswordVisible,
              decoration: InputDecoration(
                hintText: S.of(context).enterYourPassword,
                hintStyle: appFont('Rubik', fontSize: 14, color: Colors.grey),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.black12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.orange),
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    loginController.isPasswordVisible
                        ? Icons.visibility
                        : Icons.visibility_off,
                    color: Colors.grey,
                  ),
                  onPressed: loginController.togglePasswordVisibility,
                ),
              ),
            ),
            if (loginController.loginError != null) ...[
              const SizedBox(height: 14),
              Semantics(
                liveRegion: true,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 18,
                      color: Color(0xFFBA1B1B),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        loginController.loginError!,
                        style: appFont('Rubik',
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFFBA1B1B),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ] else
              const SizedBox(height: 32),
            SizedBox(
              width: size.width,
              height: size.height * 0.065,
              child: ElevatedButton(
                onPressed: onLogin,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF5216),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  S.of(context).login,
                  style: appFont('Rubik', 
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
