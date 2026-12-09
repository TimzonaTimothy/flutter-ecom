import 'package:ecom_app/auth/views/auth_validators.dart';
import 'package:ecom_app/base/utils/my_request.dart';
import 'package:ecom_app/base/widgets/otp_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthValidators.name', () {
    test('accepts real-world names', () {
      for (final n in ["Adébáyọ̀", "O'Brien", 'Ade-Ola', 'St. John', 'Ngozi']) {
        expect(AuthValidators.name(n, 'first name'), isNull, reason: n);
      }
    });
    test('rejects empty and non-letter input', () {
      expect(AuthValidators.name('  ', 'first name'), isNotNull);
      expect(AuthValidators.name('J0hn', 'first name'), isNotNull);
      expect(AuthValidators.name('-Ada', 'first name'), isNotNull);
    });
  });

  test('email validator needs a domain with a dot', () {
    expect(AuthValidators.email('a@b'), isNotNull);
    expect(AuthValidators.email('ada@example.com'), isNull);
    expect(AuthValidators.email(' ada@example.com '), isNull);
  });

  test('sign-in password is only required, not rule-checked', () {
    expect(AuthValidators.requiredPassword(''), isNotNull);
    expect(AuthValidators.requiredPassword('abc'), isNull);
    expect(AuthValidators.newPassword('abc'), isNotNull);
  });

  group('apiErrorMessage', () {
    test('reads the error envelope', () {
      expect(
        apiErrorMessage('{"error":{"status_code":401,"details":{"detail":"Invalid email or password."}},"detail":"Invalid email or password."}'),
        'Invalid email or password.',
      );
    });
    test('reads field errors (sign-up)', () {
      expect(apiErrorMessage('{"error":{"details":{"email":["Email is already in use."]}}}'),
          'Email is already in use.');
      expect(apiErrorMessage({'email': ['Email is already in use.']}),
          'Email is already in use.');
    });
    test('reads lockout details without showing the code', () {
      expect(
        apiErrorMessage('{"error":{"details":{"detail":"Too many failed login attempts.","code":"account_locked"}}}'),
        'Too many failed login attempts.',
      );
    });
    test('falls back on non-JSON bodies', () {
      expect(apiErrorMessage('<html>502</html>', fallback: 'x'), 'x');
    });
  });

  testWidgets('OtpInput accepts a pasted code and completes once',
      (tester) async {
    final controller = TextEditingController();
    final completed = <String>[];
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: OtpInput(controller: controller, onCompleted: completed.add),
      ),
    ));
    await tester.enterText(find.byType(TextField), '12ab345');
    await tester.pump();
    // Digits only, capped at 4.
    expect(controller.text, '1234');
    expect(completed, ['1234']);
    for (final d in ['1', '2', '3', '4']) {
      expect(find.text(d), findsOneWidget);
    }
  });
}
