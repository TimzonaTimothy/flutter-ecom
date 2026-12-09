import 'package:ecom_app/auth/service/auth_service.dart';
import 'package:ecom_app/base/utils/app_routes.dart';
import 'package:ecom_app/base/utils/app_settings.dart';
import 'package:ecom_app/profile/views/invite_friends_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// [settle]: false for screens that keep a loading spinner running while
/// their (unavailable in tests) network request is pending.
Future<void> _open(WidgetTester tester, String route,
    {bool settle = true}) async {
  await tester.pumpWidget(GetMaterialApp(
    initialRoute: route,
    getPages: RouteNames.routes,
  ));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Get.reset();
    Get.put(AuthService()); // registered in main() in the real app
  });

  for (final (route, title) in [
    (RouteNames.settings, 'Settings'),
    (RouteNames.terms, 'Terms & Conditions'),
    (RouteNames.privacyPolicy, 'Privacy Policy'),
    (RouteNames.inviteFriends, 'Invite Friends'),
    (RouteNames.helpCenter, 'Help Center'),
  ]) {
    testWidgets('$route opens "$title"', (tester) async {
      await _open(tester, route);
      expect(find.widgetWithText(AppBar, title), findsOneWidget);
    });
  }

  // These screens look up a controller that normally only exists after the
  // Profile/Wishlist tab has been opened; the route must provide it.
  for (final (route, title) in [
    (RouteNames.editProfile, 'Profile'),
    (RouteNames.passwordManager, 'Password Manager'),
    (RouteNames.wishlist, 'My Wishlist'),
    (RouteNames.forgotPassword, 'Forgot Password'),
  ]) {
    testWidgets('$route opens without a pre-registered controller',
        (tester) async {
      await _open(tester, route, settle: false);
      expect(tester.takeException(), isNull);
      expect(find.textContaining(title), findsWidgets);
    });
  }

  testWidgets('Password Manager "Forgot Password?" opens the reset flow',
      (tester) async {
    await _open(tester, RouteNames.passwordManager, settle: false);
    await tester.tap(find.text('Forgot Password?'));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(Get.currentRoute, RouteNames.forgotPassword);
  });

  testWidgets('Help Center search filters FAQs and handles no results',
      (tester) async {
    await _open(tester, RouteNames.helpCenter);
    expect(find.text('How do I track my order?'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'payment');
    await tester.pumpAndSettle();
    expect(find.text('What payment methods can I use?'), findsOneWidget);
    expect(find.text('How do I track my order?'), findsNothing);

    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pumpAndSettle();
    expect(find.text('No answers for "zzzz"'), findsOneWidget);
  });

  testWidgets('Help Center hides contact channels that are not configured',
      (tester) async {
    await _open(tester, RouteNames.helpCenter);
    await tester.tap(find.text('Contact Us'));
    await tester.pumpAndSettle();
    expect(find.text('Help with an order'), findsOneWidget);
    expect(find.text('Reach us directly'), findsNothing);
  });

  testWidgets('haptics switch toggles and is saved', (tester) async {
    await AppSettings.load();
    expect(AppSettings.haptics.value, isTrue);
    await _open(tester, RouteNames.settings);

    await tester.tap(find.text('Haptic feedback'));
    await tester.pumpAndSettle();

    expect(AppSettings.haptics.value, isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('settings_haptics_enabled'), isFalse);
  });

  test('invite message names the sender and has no placeholder link', () {
    final msg = InviteFriendsScreen.inviteMessage('Amaka');
    expect(msg, startsWith('Amaka here!'));
    expect(msg, contains('Zona Shop'));
    expect(msg, isNot(contains('null')));
    expect(InviteFriendsScreen.inviteMessage(null),
        startsWith("I've been shopping on Zona Shop"));
  });
}
