import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../base/res/styles/app_styles.dart';
import '../../base/widgets/app_surfaces.dart';
import '../../base/widgets/primary_button.dart';
import '../../cart/controllers/address_controller.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../notification/controllers/notification_controller.dart';
import '../../profile/controllers/profile_controller.dart';
import '../../wishlist/controllers/wishlist_controller.dart';
import '../views/sign_in.dart';
import '../views/sign_up.dart';
import 'auth_service.dart';

/// Lets people browse without an account and asks them to sign in only when
/// an action needs one (saving an item, adding to cart, checking out…).
///
/// After signing in they come back to the screen they were on and the action
/// they started is completed, instead of landing on Home and starting over.
class AuthGate {
  AuthGate._();

  static Route<dynamic>? _origin;
  static Future<void> Function()? _pending;

  static bool get isSignedIn =>
      Get.isRegistered<AuthService>() && AuthService.instance.isAuthenticated;

  /// Runs [then] straight away when signed in. Otherwise explains why an
  /// account is needed ([title], [message]) and runs [then] after sign-in.
  static Future<void> require({
    required String title,
    String? message,
    Future<void> Function()? then,
  }) async {
    if (isSignedIn) {
      await then?.call();
      return;
    }
    final origin = Get.routing.route;
    final choice = await Get.bottomSheet<_Choice>(
      _SignInSheet(title: title, message: message),
      backgroundColor: AppStyles.surface,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppStyles.radiusLg)),
      ),
    );
    if (choice == null) return;
    _start(choice, origin: origin, then: then);
  }

  /// Opens sign-in (or sign-up) from a signed-out screen, returning there after.
  static void signIn({bool createAccount = false}) => _start(
        createAccount ? _Choice.createAccount : _Choice.signIn,
        origin: Get.routing.route,
      );

  static void _start(_Choice choice,
      {Route<dynamic>? origin, Future<void> Function()? then}) {
    _origin = origin;
    _pending = then;
    Get.to(
      () => choice == _Choice.createAccount
          ? const SignUpSreen()
          : const SignInScreen(),
      transition: Transition.rightToLeftWithFade,
      duration: const Duration(milliseconds: 400),
    );
  }

  /// Called once sign-in succeeds. Loads the shopper's data, returns to the
  /// screen sign-in was started from and finishes the pending action.
  /// Returns false when there is nowhere to return to (e.g. sign-in was opened
  /// directly), so the caller can fall back to opening Home.
  static Future<bool> completeSignIn() async {
    final origin = _origin;
    final pending = _pending;
    _origin = null;
    _pending = null;

    await refreshUserData();

    if (origin == null || !origin.isActive) return false;
    Get.key.currentState?.popUntil((route) => route == origin);
    if (pending != null) await pending();
    return true;
  }

  /// Reloads everything that belongs to the signed-in shopper.
  static Future<void> refreshUserData() async {
    await Future.wait([
      if (Get.isRegistered<CartController>())
        CartController.to.fetchCartItems(),
      if (Get.isRegistered<WishlistController>())
        Get.find<WishlistController>().fetchWishlist(),
      if (Get.isRegistered<NotificationController>())
        Get.find<NotificationController>().fetchNotifications(),
      if (Get.isRegistered<AddressController>())
        Get.find<AddressController>().fetchAddresses(),
      if (Get.isRegistered<ProfileController>())
        Get.find<ProfileController>().fetchUserProfile(),
    ]);
  }

  /// Forget a sign-in that was abandoned (e.g. on sign-out).
  static void reset() {
    _origin = null;
    _pending = null;
  }
}

enum _Choice { signIn, createAccount }

class _SignInSheet extends StatelessWidget {
  const _SignInSheet({required this.title, this.message});

  final String title;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppStyles.hairline,
                borderRadius: BorderRadius.circular(AppStyles.radiusPill),
              ),
            ),
            const SizedBox(height: 20),
            Text(title, style: AppType.section, textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(
              message ?? 'It only takes a minute, and you can keep browsing.',
              style: AppType.label.copyWith(
                  color: AppStyles.inkTertiary, fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: PrimaryButton(
                text: 'Sign in',
                onTap: () => Get.back(result: _Choice.signIn),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: PrimaryButton(
                text: 'Create an account',
                isBorder: true,
                onTap: () => Get.back(result: _Choice.createAccount),
              ),
            ),
            TextButton(
              onPressed: () => Get.back(),
              child: Text('Not now',
                  style: AppType.label.copyWith(color: AppStyles.inkSecondary)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Full-screen prompt for tabs that need an account (Wishlist, Cart, Profile).
class SignedOutState extends StatelessWidget {
  const SignedOutState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: icon,
      title: title,
      message: message,
      action: Column(
        children: [
          SizedBox(
            width: 240,
            child: PrimaryButton(text: 'Sign in', onTap: AuthGate.signIn),
          ),
          TextButton(
            onPressed: () => AuthGate.signIn(createAccount: true),
            child: Text('New here? Create an account',
                style: AppType.label.copyWith(color: AppStyles.inkSecondary)),
          ),
        ],
      ),
    );
  }
}
