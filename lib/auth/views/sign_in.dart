import 'package:ecom_app/auth/views/sign_up.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../base/res/styles/app_styles.dart';
import '../../base/widgets/app_double_text.dart';
import '../../base/widgets/primary_button.dart';
import '../../base/widgets/primary_input.dart';
import '../controllers/login.dart';
import 'auth_validators.dart';
import 'forgot_password.dart';
import 'social_buttons.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  late LoginController loginController;

  @override
  void initState() {
    loginController = Get.put(LoginController());
    super.initState();
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    // Lets iOS/Android offer to save the credentials.
    TextInput.finishAutofillContext();
    loginController.loginUser(
      emailController.text.trim(),
      passwordController.text, // passwords are sent exactly as typed
      loginController.rememberMe.value,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyles.bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 48, 20, 24),
          child: Form(
            key: _formKey,
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Welcome back',
                      style: AppStyles.headLineStyle1,
                      textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  Text('Sign in to continue shopping.',
                      style: AppType.label.copyWith(
                          color: AppStyles.inkSecondary,
                          fontWeight: FontWeight.w500),
                      textAlign: TextAlign.center),
                  const SizedBox(height: 32),
                  const AppDoubleText(bigText: 'Email'),
                  const SizedBox(height: 8),
                  PrimaryInput(
                    validator: AuthValidators.email,
                    controller: emailController,
                    hintText: 'name@example.com',
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email, AutofillHints.username],
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 18),
                  const AppDoubleText(bigText: 'Password'),
                  const SizedBox(height: 8),
                  PrimaryInput(
                    validator: AuthValidators.requiredPassword,
                    controller: passwordController,
                    obscureText: true,
                    hintText: 'Your password',
                    autofillHints: const [AutofillHints.password],
                    textInputAction: TextInputAction.go,
                    onSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      GetBuilder<LoginController>(
                        builder: (controller) => _LabeledCheckbox(
                          label: 'Remember me',
                          value: controller.rememberMe.value,
                          onChanged: controller.toggleRememberMe,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => Get.to(
                          () => const ForgotPasswordScreen(),
                          transition: Transition.rightToLeftWithFade,
                          duration: const Duration(milliseconds: 500),
                        ),
                        child: const Text('Forgot password?'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  GetBuilder<LoginController>(
                    builder: (controller) => PrimaryButton(
                      text: 'Sign in',
                      isLoading: controller.isLoad.value,
                      onTap: _submit,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const SocialSignInButtons(),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Don't have an account?",
                          style: AppType.label.copyWith(
                              color: AppStyles.inkSecondary,
                              fontWeight: FontWeight.w500)),
                      TextButton(
                        onPressed: () => Get.to(
                          const SignUpSreen(),
                          transition: Transition.rightToLeftWithFade,
                          duration: const Duration(milliseconds: 500),
                        ),
                        child: const Text('Sign up'),
                      ),
                    ],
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

/// Checkbox whose label is part of the tap target.
class _LabeledCheckbox extends StatelessWidget {
  const _LabeledCheckbox({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppStyles.radiusSm),
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Checkbox(value: value, onChanged: (v) => onChanged(v ?? false)),
            Text(label,
                style: AppType.label.copyWith(
                    color: AppStyles.inkSecondary,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}
