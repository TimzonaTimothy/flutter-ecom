import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../base/utils/my_request.dart';
import '../../base/utils/snackbar.dart';
import '../views/sign_in.dart';

class OtpController extends GetxController {
  var isLoading = false.obs;

  /// Returns true when the account was activated.
  Future<bool> verifyOtp(String email, String otp) async {
    isLoading.value = true;

    final res = await MyRequest(
            'auth/activate-otp/',
            {
              "email": email,
              "otp": otp,
            },
            false,
            200)
        .init()
        .postApi();

    isLoading.value = false;

    if (res != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('otp_email');
      showSuccessSnackbar("Email verified. You can sign in now.");
      Get.offAll(
        () => const SignInScreen(),
        transition: Transition.rightToLeftWithFade,
        duration: const Duration(milliseconds: 500),
      );
      return true;
    }
    return false;
  }

  /// Returns true when the request went through (the server answers the
  /// same way whether or not a code was actually due).
  Future<bool> resendOtp(String email) async {
    isLoading.value = true;

    final res = await MyRequest(
            'auth/resend-otp/',
            {
              "email": email,
            },
            false,
            200)
        .init()
        .postApi();

    isLoading.value = false;

    if (res != null) {
      showSuccessSnackbar("If a code was due, it's on its way.");
      return true;
    }
    return false;
  }
}
