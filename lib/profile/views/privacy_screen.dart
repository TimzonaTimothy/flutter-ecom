import 'package:flutter/material.dart';

import '../../base/res/app_info.dart';
import 'legal_page.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LegalPage(
      title: 'Privacy Policy',
      effectiveDate: 'June 26, 2025',
      intro: 'At ${AppInfo.name}, your privacy is important to us. This '
          'policy explains what we collect, how we use it, and the choices '
          'you have.',
      sections: [
        LegalSection('Information we collect', [
          'Account details you give us: name, email, phone and profile photo.',
          'Shipping addresses and order history.',
          'Your device location, only when you choose to use it for an address.',
          'Device and usage data, such as app version and crash reports.',
        ]),
        LegalSection('How we use it', [
          'To process orders, payments, deliveries and returns.',
          'To personalise what you see, like recommendations and wishlist alerts.',
          'To send order updates and, if you opt in, offers and reminders.',
          'To keep the app secure and improve its performance.',
        ]),
        LegalSection('Sharing', [
          'We never sell your personal data.',
          'Payment details go directly to our payment providers (Paystack, '
              'Flutterwave or Stripe); we do not store card numbers.',
          'Delivery partners receive only what they need to deliver your order.',
        ]),
        LegalSection('Your choices', [
          'Update your details any time in Your Profile.',
          'Turn notification types on or off in Notification settings.',
          'Ask us to access, correct or delete your data through the Help Center.',
        ]),
      ],
    );
  }
}
