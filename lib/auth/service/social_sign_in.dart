import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../base/utils/my_request.dart';
import 'sign_in_flow.dart';

/// Sign in with Google or Apple.
///
/// Firebase Auth runs the provider's sign-in; its ID token is exchanged with
/// our API (`auth/social/`) for the app's own session, exactly like a
/// password login. The Firebase session itself isn't kept.
class SocialSignIn {
  SocialSignIn._();

  /// Apple's guidelines require Sign in with Apple on iOS when other social
  /// logins are offered; Android shoppers see Google only.
  static bool get showApple =>
      !kIsWeb && (Platform.isIOS || Platform.isMacOS);

  /// Returns an error to show, or null on success or when the shopper
  /// simply closed the sign-in sheet.
  static Future<String?> google() => _signIn(GoogleAuthProvider()
    ..addScope('email')
    ..setCustomParameters({'prompt': 'select_account'}));

  static Future<String?> apple() => _signIn(AppleAuthProvider()
    ..addScope('email')
    ..addScope('name'));

  static Future<String?> _signIn(AuthProvider provider) async {
    final UserCredential credential;
    try {
      credential = await FirebaseAuth.instance.signInWithProvider(provider);
    } on FirebaseAuthException catch (e) {
      if (_cancelled(e.code)) return null;
      if (e.code == 'account-exists-with-different-credential') {
        return 'This email is already linked to another sign-in method. Try that one, or use your password.';
      }
      return "Couldn't sign in. Please try again.";
    } catch (_) {
      return "Couldn't sign in. Please try again.";
    }

    final user = credential.user;
    final idToken = await user?.getIdToken();
    if (idToken == null) return "Couldn't sign in. Please try again.";

    // Apple shares the name only on the first sign-in, so pass it along.
    final names = (user?.displayName ?? '').trim().split(RegExp(r'\s+'));
    final request = MyRequest('auth/social/', {
      'id_token': idToken,
      'first_name': names.isNotEmpty ? names.first : '',
      'last_name': names.length > 1 ? names.sublist(1).join(' ') : '',
    }, false).init(showToast: false);
    final body = await request.postApi();
    await FirebaseAuth.instance.signOut();

    if (body == null) {
      final response = request.returnResponse();
      return response == null
          ? "Couldn't reach us. Check your connection and try again."
          : apiErrorMessage(response.body,
              fallback: "Couldn't sign in. Please try again.");
    }
    await finishSignIn(jsonDecode(body) as Map<String, dynamic>);
    return null;
  }

  static bool _cancelled(String code) => const {
        'canceled',
        'cancelled',
        'web-context-canceled',
        'web-context-cancelled',
        'user-cancelled',
        'popup-closed-by-user',
      }.contains(code);
}
