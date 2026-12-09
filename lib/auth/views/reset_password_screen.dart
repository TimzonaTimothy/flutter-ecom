import 'package:ecom_app/auth/views/sign_in.dart';
import 'package:ecom_app/base/utils/snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../base/res/styles/app_styles.dart';
import '../../base/widgets/app_double_text.dart';
import '../../base/widgets/otp_input.dart';
import '../../base/widgets/primary_button.dart';
import '../../base/widgets/primary_input.dart';
import '../service/forgot_password_service.dart';
import 'auth_validators.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String email;
  const ResetPasswordScreen({super.key, required this.email});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  static const _codeLength = 4;

  final TextEditingController otpController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool isLoading = false;

  @override
  void dispose() {
    otpController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _resetPassword() async {
    if (isLoading) return;
    if (otpController.text.length != _codeLength) {
      showFailureSnackbar('Enter the $_codeLength-digit code from your email.');
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    TextInput.finishAutofillContext();

    setState(() => isLoading = true);
    final result = await PasswordResetService.confirmPasswordReset(
      email: widget.email,
      otp: otpController.text,
      newPassword: passwordController.text,
      confirmPassword: confirmPasswordController.text,
    );
    if (!mounted) return;
    setState(() => isLoading = false);

    if (result.ok) {
      showSuccessSnackbar(result.message);
      Get.offAll(
        () => const SignInScreen(),
        transition: Transition.rightToLeftWithFade,
        duration: const Duration(milliseconds: 500),
      );
    } else {
      // A wrong or used-up code: clear it so the next try starts fresh.
      otpController.clear();
      showFailureSnackbar(result.message);
    }
  }

  Future<bool> _resend() async {
    final result =
        await PasswordResetService.requestPasswordReset(widget.email);
    result.ok
        ? showSuccessSnackbar("If a code was due, it's on its way.")
        : showFailureSnackbar(result.message);
    return result.ok;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyles.bgColor,
      appBar: AppBar(title: const Text('Reset password')),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Form(
            key: _formKey,
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text.rich(
                    TextSpan(
                      text: 'Enter the $_codeLength-digit code sent to\n',
                      children: [
                        TextSpan(text: widget.email, style: AppType.label),
                      ],
                    ),
                    textAlign: TextAlign.center,
                    style: AppType.label.copyWith(
                        color: AppStyles.inkSecondary,
                        fontWeight: FontWeight.w500,
                        height: 1.5),
                  ),
                  const SizedBox(height: 20),
                  OtpInput(controller: otpController, length: _codeLength),
                  const SizedBox(height: 4),
                  ResendCodeButton(onResend: _resend),
                  const SizedBox(height: 16),
                  const AppDoubleText(bigText: 'New password'),
                  const SizedBox(height: 8),
                  PrimaryInput(
                    validator: AuthValidators.newPassword,
                    controller: passwordController,
                    hintText:
                        'At least ${AuthValidators.minPasswordLength} characters',
                    obscureText: true,
                    autofillHints: const [AutofillHints.newPassword],
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  const AppDoubleText(bigText: 'Confirm password'),
                  const SizedBox(height: 8),
                  PrimaryInput(
                    validator:
                        AuthValidators.confirm(() => passwordController.text),
                    controller: confirmPasswordController,
                    hintText: 'Repeat your password',
                    obscureText: true,
                    autofillHints: const [AutofillHints.newPassword],
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _resetPassword(),
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    text: 'Reset password',
                    isLoading: isLoading,
                    onTap: _resetPassword,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
