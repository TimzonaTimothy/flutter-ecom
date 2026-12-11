import 'package:ecom_app/auth/service/auth_gate.dart';
import 'package:ecom_app/auth/service/auth_service.dart';
import 'package:ecom_app/auth/views/sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    Get.testMode = true;
    Get.put(AuthService()); // signed out by default
  });
  tearDown(() {
    AuthGate.reset();
    Get.reset();
  });

  Future<void> pumpButton(WidgetTester tester, VoidCallback onTap) async {
    await tester.pumpWidget(GetMaterialApp(
      home: Scaffold(
        body: Center(
          child: ElevatedButton(onPressed: onTap, child: const Text('Save')),
        ),
      ),
    ));
  }

  testWidgets('guests see why sign-in is needed and can decline',
      (tester) async {
    var ran = false;
    await pumpButton(
      tester,
      () => AuthGate.require(
        title: 'Sign in to save this item',
        then: () async => ran = true,
      ),
    );

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in to save this item'), findsOneWidget);
    expect(find.text('Create an account'), findsOneWidget);

    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in to save this item'), findsNothing);
    expect(ran, isFalse);
  });

  testWidgets('choosing sign in opens the sign-in screen', (tester) async {
    await pumpButton(
      tester,
      () => AuthGate.require(title: 'Sign in to add to cart'),
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(InkWell, 'Sign in').first);
    await tester.pumpAndSettle();
    expect(find.byType(SignInScreen), findsOneWidget);
  });

  test('a finished sign-in with no prompt to return to falls back to Home',
      () async {
    expect(await AuthGate.completeSignIn(), isFalse);
  });
}
