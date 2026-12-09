import 'package:ecom_app/base/utils/snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../base/res/styles/app_styles.dart';
import '../../base/widgets/app_double_text.dart';
import '../../base/widgets/primary_button.dart';
import '../../base/widgets/primary_input.dart';
import '../service/forgot_password_service.dart';
import 'auth_validators.dart';
import 'reset_password_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    if (isLoading || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final email = emailController.text.trim();
    setState(() => isLoading = true);
    final result = await PasswordResetService.requestPasswordReset(email);
    if (!mounted) return;
    setState(() => isLoading = false);

    if (result.ok) {
      Get.to(
        () => ResetPasswordScreen(email: email),
        transition: Transition.rightToLeftWithFade,
        duration: const Duration(milliseconds: 500),
      );
    } else {
      showFailureSnackbar(result.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyles.bgColor,
      appBar: AppBar(),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: AppStyles.surface,
                      borderRadius: BorderRadius.circular(AppStyles.radiusMd),
                      boxShadow: AppStyles.elevation1,
                    ),
                    child: const Icon(Icons.lock_reset_rounded,
                        size: 30, color: AppStyles.ink),
                  ),
                ),
                const SizedBox(height: 20),
                Text('Forgot password?',
                    style: AppStyles.headLineStyle1,
                    textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text(
                  "Enter the email you signed up with and we'll send you a code to reset your password.",
                  style: AppType.label.copyWith(
                      color: AppStyles.inkSecondary,
                      fontWeight: FontWeight.w500,
                      height: 1.5),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                const AppDoubleText(bigText: 'Email'),
                const SizedBox(height: 8),
                PrimaryInput(
                  validator: AuthValidators.email,
                  controller: emailController,
                  hintText: 'name@example.com',
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _sendOtp(),
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  text: 'Send code',
                  isLoading: isLoading,
                  onTap: _sendOtp,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
