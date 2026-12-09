import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../base/res/styles/app_styles.dart';
import '../../base/utils/snackbar.dart';
import '../../base/widgets/otp_input.dart';
import '../../base/widgets/primary_button.dart';
import '../controllers/verify_otp.dart';

class SignUpOtpCode extends StatefulWidget {
  const SignUpOtpCode({super.key});

  @override
  State<SignUpOtpCode> createState() => _SignUpOtpCodeState();
}

class _SignUpOtpCodeState extends State<SignUpOtpCode> {
  static const _codeLength = 4;

  final otpController = Get.put(OtpController());
  final _code = TextEditingController();
  String email = '';

  @override
  void initState() {
    super.initState();
    loadEmail();
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> loadEmail() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => email = prefs.getString("otp_email") ?? "");
  }

  Future<void> _verify() async {
    if (otpController.isLoading.value) return;
    final code = _code.text;
    if (code.length != _codeLength) {
      showFailureSnackbar('Enter the $_codeLength-digit code.');
      return;
    }
    FocusScope.of(context).unfocus();
    final ok = await otpController.verifyOtp(email, code);
    // Wrong or expired: clear the boxes so the next attempt starts fresh.
    if (!ok && mounted) _code.clear();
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
                  child: const Icon(Icons.mark_email_unread_outlined,
                      size: 30, color: AppStyles.ink),
                ),
              ),
              const SizedBox(height: 20),
              Text('Check your email',
                  style: AppStyles.headLineStyle1, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text.rich(
                TextSpan(
                  text: 'Enter the $_codeLength-digit code we sent to\n',
                  children: [
                    TextSpan(
                        text: email.isEmpty ? 'your email' : email,
                        style: AppType.label),
                  ],
                ),
                textAlign: TextAlign.center,
                style: AppType.label.copyWith(
                    color: AppStyles.inkSecondary,
                    fontWeight: FontWeight.w500,
                    height: 1.5),
              ),
              const SizedBox(height: 28),
              Obx(() => OtpInput(
                    controller: _code,
                    length: _codeLength,
                    enabled: !otpController.isLoading.value,
                    onCompleted: (_) => _verify(),
                  )),
              const SizedBox(height: 8),
              Text('The code expires in 10 minutes.',
                  style: AppType.meta, textAlign: TextAlign.center),
              const SizedBox(height: 28),
              Obx(() => PrimaryButton(
                    text: 'Verify',
                    isLoading: otpController.isLoading.value,
                    onTap: _verify,
                  )),
              const SizedBox(height: 8),
              ResendCodeButton(
                // Signing up just sent a code; the server enforces a cooldown.
                onResend: () => otpController.resendOtp(email),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
