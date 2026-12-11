import 'dart:convert';
import 'dart:developer';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../base/res/base_url.dart';
import '../../base/utils/my_request.dart';
import '../../base/utils/snackbar.dart';
import '../views/sign_in.dart';
import '../views/sign_up_otp_code.dart';

class RegisterController extends GetxController {
  var isLoad = false.obs;

  Future<void> registerUser(
    String firstname,
    String lastname,
    String email,
    String password,
    String confirmPassword,
  ) async {
    isLoad.value = true;
    update();

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/auth/users/"),
        body: {
          "first_name": firstname,
          "last_name": lastname,
          "email": email,
          "password": password,
          "password_confirm": confirmPassword,
        },
      );

      if (response.statusCode == 201) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("otp_email", email);

        showSuccessSnackbar("Account created. Check your email for a 4-digit code.");
        log('Registration success: ${response.body}');
        // Replace, don't clear the stack: after verifying and signing in the
        // shopper returns to the screen they started from.
        Get.off(
          () => const SignUpOtpCode(),
          transition: Transition.rightToLeftWithFade,
          duration: const Duration(milliseconds: 500),
        );
        isLoad.value = false;
        update();
      } else {
        showFailureSnackbar(apiErrorMessage(response.body,
            fallback: "Couldn't create your account. Please try again."));
      }
    } catch (e) {
      log('Registration failed: $e');
      showFailureSnackbar("Registration failed. Please try again.");
    } finally {
      isLoad.value = false;
      update();
    }
  }
}


// class RegisterController extends GetxController {
//   var isLoad = false.obs;

//   Future<void> registerUser(
//     String firstname,
//     String lastname,
//     String email,
//     String password,
//     String confirmPassword,
//   ) async {
//     isLoad.value = true;
//     update();

//     try {
//       final res = await MyRequest(
//         'auth/users/',
//         {
//           "first_name": firstname,
//           "last_name": lastname,
//           "email": email,
//           "password": password,
//           "password_confirm": confirmPassword,
//         },
//         false,  
//         201, 
//       ).init().postApi();

//       if (res != null) {
//         final data = jsonDecode(res);
//         final prefs = await SharedPreferences.getInstance();
//         await prefs.setString("otp_email", email);

//         showSuccessSnackbar("Account created. Check your email for a 4-digit code.");
//         log('Registration success: $res');
//         Get.offAll(
//           () => const SignUpOtpCode(),
//           transition: Transition.rightToLeftWithFade,
//           duration: const Duration(milliseconds: 500),
//         );
//       } else {
//         showFailureSnackbar("Registration failed");
//       }
//     } catch (e) {
//       log('Registration failed: $e');
//       showFailureSnackbar("Registration failed. Please try again.");
//     } finally {
//       isLoad.value = false;
//       update();
//     }
//   }
// }
