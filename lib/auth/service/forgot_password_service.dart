import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../base/res/base_url.dart';
import '../../base/utils/my_request.dart';

/// Result of a password-reset call: [ok] plus a message ready to show.
class ResetResult {
  const ResetResult(this.ok, this.message);
  final bool ok;
  final String message;
}

class PasswordResetService {
  static const String _baseUrl = baseUrl;

  static Future<ResetResult> _post(String path, Map<String, String> body,
      {required String success, required String failure}) async {
    try {
      final response = await http
          .post(
            Uri.parse("$_baseUrl$path"),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 60));
      if (response.statusCode == 200) {
        return ResetResult(true, apiErrorMessage(response.body, fallback: success));
      }
      // Non-JSON bodies (e.g. a proxy error page) fall back to [failure].
      return ResetResult(false, apiErrorMessage(response.body, fallback: failure));
    } catch (_) {
      return const ResetResult(
          false, "Couldn't reach the server. Check your connection and try again.");
    }
  }

  static Future<ResetResult> requestPasswordReset(String email) => _post(
        "/auth/password-reset/",
        {"email": email},
        success: "If an account exists for this email, we've sent a code.",
        failure: "Couldn't send the code. Please try again.",
      );

  static Future<ResetResult> confirmPasswordReset({
    required String email,
    required String otp,
    required String newPassword,
    required String confirmPassword,
  }) =>
      _post(
        "/auth/password-reset-confirm/",
        {
          "email": email,
          "otp": otp,
          "new_password": newPassword,
          "confirm_password": confirmPassword,
        },
        success: "Password updated. You can sign in now.",
        failure: "Couldn't reset your password. Please try again.",
      );
}
