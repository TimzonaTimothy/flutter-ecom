import 'package:get/get.dart';

import '../../auth/views/sign_in.dart';
import '../../auth/views/forgot_password.dart';
import '../../auth/views/sign_up.dart';
import '../../base/bottom_nav_bar.dart';
import '../../profile/controllers/profile_controller.dart';
import '../../wishlist/controllers/wishlist_controller.dart';
import '../../cart/controllers/address_controller.dart';
import '../../cart/views/shipping_address_screen.dart';
import '../../notification/views/notification_settings_screen.dart';
import '../../order/views/my_orders_screen.dart';
import '../../profile/views/help_center_screen.dart';
import '../../profile/views/invite_friends_screen.dart';
import '../../profile/views/password_manager_screen.dart';
import '../../profile/views/privacy_screen.dart';
import '../../profile/views/profile_update_screen.dart';
import '../../profile/views/settings_screen.dart';
import '../../profile/views/terms_screen.dart';
import '../../wishlist/views/wishlist.dart';
import '../../onboarding/views/onboarding_screen.dart';
import '../../onboarding/views/welcome_screen.dart';
import '../../splashscreen/splash_screen.dart';

class RouteNames {
  static const String initial = "/";
  static const String splashPage = "/splash-page";
  static const String homePage = "/home-page";
  static const String onboardingPage = "/onboarding-Page";
  static const String welcomePage = "/welcome-page";
  static const String signInPage = "/sign-in-screen-page";
  static const String signUpPage = "/sign-up-screen-page";
  static const String forgotPassword = "/forgot-password";

  // Profile
  static const String editProfile = "/profile/edit";
  static const String orders = "/profile/orders";
  static const String addresses = "/profile/addresses";
  static const String wishlist = "/profile/wishlist";
  static const String notificationSettings = "/profile/notifications";
  static const String passwordManager = "/profile/password";
  static const String settings = "/profile/settings";
  static const String helpCenter = "/profile/help";
  static const String privacyPolicy = "/profile/privacy";
  static const String terms = "/profile/terms";
  static const String inviteFriends = "/profile/invite";

  String getInitial() => initial;
  String getsplashPage() => splashPage;
  String gethomePage() => homePage;
  String getOnboardingPage() => onboardingPage;
  String getWelcomePage() => welcomePage;
  String getsignInPage() => signInPage;
  String getsignUpPage() => signUpPage;

  static List<GetPage> routes = [
    GetPage(name: initial, page: () => const SplashScreen()),
    GetPage(name: splashPage, page: () => const SplashScreen()),
    // The tabbed home (Home, Wishlist, Cart, Profile), not the bare home tab.
    GetPage(name: homePage, page: () => const BottomNavBar()),
    GetPage(name: onboardingPage, page: () => const OnboardingScreen()),
    GetPage(name: welcomePage, page: () => const WelcomeScreen()),
    GetPage(name: signInPage, page: () => const SignInScreen()),
    GetPage(name: signUpPage, page: () => const SignUpSreen()),
    ..._profilePages,
  ];

  /// Registers a controller the page expects, unless another screen already
  /// did. Lets these pages be opened from anywhere (deep links, Settings,
  /// Help Center) instead of only from the screen that normally creates it.
  static Bindings _ensure<T extends GetxController>(T Function() create) =>
      BindingsBuilder(() {
        if (!Get.isRegistered<T>()) Get.put<T>(create());
      });

  static GetPage _profilePage(String name, GetPageBuilder page,
          {Bindings? binding}) =>
      GetPage(
        name: name,
        page: page,
        binding: binding,
        transition: Transition.rightToLeftWithFade,
        transitionDuration: const Duration(milliseconds: 400),
      );

  static final List<GetPage> _profilePages = [
    _profilePage(editProfile, () => const ProfileUpdateScreen(),
        binding: _ensure<ProfileController>(ProfileController.new)),
    _profilePage(orders, () => const OrdersScreen()),
    _profilePage(
      addresses,
      () => const ShippingAddressScreen(),
      // The address screen expects a controller; checkout normally creates it.
      binding: _ensure<AddressController>(AddressController.new),
    ),
    _profilePage(wishlist, () => const WishListScreen(),
        binding: _ensure<WishlistController>(WishlistController.new)),
    _profilePage(
        notificationSettings, () => const NotificationSettingsScreen()),
    _profilePage(passwordManager, () => const PasswordManagerScreen(),
        binding: _ensure<ProfileController>(ProfileController.new)),
    _profilePage(forgotPassword, () => const ForgotPasswordScreen()),
    _profilePage(settings, () => const SettingsScreen()),
    _profilePage(helpCenter, () => const HelpCenterScreen()),
    _profilePage(privacyPolicy, () => const PrivacyScreen()),
    _profilePage(terms, () => const TermsScreen()),
    _profilePage(inviteFriends, () => const InviteFriendsScreen()),
  ];
}
