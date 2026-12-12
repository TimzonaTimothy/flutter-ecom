import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../base/bottom_nav_bar.dart';
import '../../base/utils/snackbar.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../retention/referral_service.dart';
import 'auth_gate.dart';
import 'auth_service.dart';

/// What happens after any successful sign-in (password, Google or Apple):
/// save the session, move the guest cart into the account, use a pending
/// invite code, and return to where the shopper was (or open Home).
Future<void> finishSignIn(Map<String, dynamic> data,
    {bool rememberMe = true}) async {
  await AuthService.instance.handleSuccessfulLogin(
    data['access'] as String,
    data['refresh'] as String,
    rememberMe: rememberMe,
  );
  final prefs = await SharedPreferences.getInstance();
  await prefs.setInt('user_id', (data['user'] as Map)['id'] as int);

  final merge = await CartController.to.mergeGuestCart();
  if (merge.skipped > 0) {
    showFailureSnackbar(merge.skipped == 1
        ? "One item from your cart is out of stock and wasn't added."
        : "${merge.skipped} items from your cart are out of stock and weren't added.");
  }

  // An invite code typed at sign-up is used on the first sign-in.
  final reward = await ReferralService.applyPendingCode();
  if (reward != null) showSuccessSnackbar(reward);

  if (await AuthGate.completeSignIn()) return;
  Get.offAll(
    () => const BottomNavBar(),
    transition: Transition.rightToLeftWithFade,
    duration: const Duration(milliseconds: 500),
  );
}
