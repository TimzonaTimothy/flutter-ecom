import 'package:ecom_app/auth/controllers/register.dart';
import 'package:ecom_app/auth/views/sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../base/res/styles/app_styles.dart';
import '../../base/widgets/app_double_text.dart';
import '../../base/widgets/primary_button.dart';
import '../../base/widgets/primary_input.dart';
import '../../base/utils/app_routes.dart';
import 'auth_validators.dart';
import 'social_buttons.dart';
import '../../retention/referral_service.dart';

class SignUpSreen extends StatefulWidget {
  const SignUpSreen({super.key});

  @override
  State<SignUpSreen> createState() => _SignUpSreenState();
}

class _SignUpSreenState extends State<SignUpSreen> {
  bool isChecked = false;
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final TextEditingController inviteCodeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    Get.put(RegisterController());
    super.initState();
  }

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    inviteCodeController.dispose();
    super.dispose();
  }

  bool _showTermsError = false;

  void _submit(RegisterController registerController) {
    final valid = _formKey.currentState!.validate();
    setState(() => _showTermsError = !isChecked);
    if (!valid || !isChecked) return;
    FocusScope.of(context).unfocus();
    TextInput.finishAutofillContext();
    // Used automatically at the first sign-in, once the email is verified.
    ReferralService.savePendingCode(inviteCodeController.text);
    registerController.registerUser(
      firstNameController.text.trim(),
      lastNameController.text.trim(),
      emailController.text.trim(),
      passwordController.text, // passwords are sent exactly as typed
      confirmPasswordController.text,
    );
  }

  Widget _field(String label, Widget input) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppDoubleText(bigText: label),
            const SizedBox(height: 8),
            input,
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyles.bgColor,
      appBar: AppBar(),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Form(
            key: _formKey,
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Create account',
                      style: AppStyles.headLineStyle1,
                      textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  Text("We'll email you a code to confirm it's you.",
                      style: AppType.label.copyWith(
                          color: AppStyles.inkSecondary,
                          fontWeight: FontWeight.w500),
                      textAlign: TextAlign.center),
                  const SizedBox(height: 28),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _field(
                          'First name',
                          PrimaryInput(
                            validator: (v) => AuthValidators.name(v, 'first name'),
                            controller: firstNameController,
                            hintText: 'Ada',
                            autofillHints: const [AutofillHints.givenName],
                            textInputAction: TextInputAction.next,
                            textCapitalization: TextCapitalization.words,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _field(
                          'Last name',
                          PrimaryInput(
                            validator: (v) => AuthValidators.name(v, 'last name'),
                            controller: lastNameController,
                            hintText: 'Obi',
                            autofillHints: const [AutofillHints.familyName],
                            textInputAction: TextInputAction.next,
                            textCapitalization: TextCapitalization.words,
                          ),
                        ),
                      ),
                    ],
                  ),
                  _field(
                    'Email',
                    PrimaryInput(
                      validator: AuthValidators.email,
                      controller: emailController,
                      hintText: 'name@example.com',
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      textInputAction: TextInputAction.next,
                    ),
                  ),
                  _field(
                    'Password',
                    PrimaryInput(
                      validator: AuthValidators.newPassword,
                      controller: passwordController,
                      hintText:
                          'At least ${AuthValidators.minPasswordLength} characters',
                      obscureText: true,
                      autofillHints: const [AutofillHints.newPassword],
                      textInputAction: TextInputAction.next,
                    ),
                  ),
                  _field(
                    'Confirm password',
                    PrimaryInput(
                      validator:
                          AuthValidators.confirm(() => passwordController.text),
                      controller: confirmPasswordController,
                      hintText: 'Repeat your password',
                      obscureText: true,
                      autofillHints: const [AutofillHints.newPassword],
                      textInputAction: TextInputAction.next,
                    ),
                  ),
                  _field(
                    'Invite code (optional)',
                    PrimaryInput(
                      controller: inviteCodeController,
                      hintText: "A friend's code gets you money off",
                      textCapitalization: TextCapitalization.characters,
                      textInputAction: TextInputAction.done,
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(AppStyles.radiusSm),
                    onTap: () => setState(() {
                      isChecked = !isChecked;
                      if (isChecked) _showTermsError = false;
                    }),
                    child: Row(
                      children: [
                        Checkbox(
                          value: isChecked,
                          isError: _showTermsError,
                          onChanged: (v) => setState(() {
                            isChecked = v ?? false;
                            if (isChecked) _showTermsError = false;
                          }),
                        ),
                        Text('I agree to the ',
                            style: AppType.label.copyWith(
                                color: AppStyles.inkSecondary,
                                fontWeight: FontWeight.w500)),
                        GestureDetector(
                          onTap: () => Get.toNamed(RouteNames.terms),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Text(
                              'Terms & Conditions',
                              style: AppType.label.copyWith(
                                  decoration: TextDecoration.underline),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_showTermsError)
                    Padding(
                      padding: const EdgeInsets.only(left: 12, bottom: 4),
                      child: Text('Please accept the terms to continue',
                          style: AppType.meta.copyWith(color: AppStyles.danger)),
                    ),
                  const SizedBox(height: 12),
                  GetBuilder<RegisterController>(
                    builder: (registerController) => PrimaryButton(
                      text: 'Create account',
                      isLoading: registerController.isLoad.value,
                      onTap: () => _submit(registerController),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SocialSignInButtons(
                    beforeSignIn: () => ReferralService.savePendingCode(
                        inviteCodeController.text),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Already have an account?',
                          style: AppType.label.copyWith(
                              color: AppStyles.inkSecondary,
                              fontWeight: FontWeight.w500)),
                      TextButton(
                        onPressed: () => Get.off(
                          () => const SignInScreen(),
                          transition: Transition.leftToRightWithFade,
                          duration: const Duration(milliseconds: 500),
                        ),
                        child: const Text('Sign in'),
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
