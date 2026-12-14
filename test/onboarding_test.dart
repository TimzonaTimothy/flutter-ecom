import 'package:ecom_app/auth/service/auth_service.dart';
import 'package:ecom_app/base/utils/currency.dart';
import 'package:ecom_app/onboarding/models/onboarding_model.dart';
import 'package:ecom_app/onboarding/views/onboarding_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
  });
  tearDown(() {
    Currency.configure(country: 'US');
    Get.reset();
  });

  test('copy uses the real store name and the shopper\'s currency', () {
    Currency.configure(country: 'NG', rate: 1500);
    final slides = onboardingSlides();
    final text = slides.map((s) => '${s.title} ${s.body}').join(' ');
    expect(text, contains('Zona Shop'));
    expect(text, isNot(contains('ShopEase')));
    expect(text, isNot(contains('Follow')));
    expect(text, contains('₦75,000'));
  });

  testWidgets('Next walks the slides; the last offers Start shopping and sign-in',
      (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const GetMaterialApp(home: OnboardingScreen()));
    await tester.pump();

    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Start shopping'), findsOneWidget);
    expect(find.text('I already have an account'), findsOneWidget);
    expect(find.bySemanticsLabel('Page 3 of 3'), findsWidgets);
  });

  testWidgets('Skip marks onboarding as seen', (tester) async {
    Get.put(AuthService());
    await tester.pumpWidget(const GetMaterialApp(home: OnboardingScreen()));
    await tester.pump();
    await tester.tap(find.text('Skip'));
    await tester.pump();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(OnboardingScreen.seenKey), isTrue);
    // Leave the app shell before its start-up timer fires.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });
}
