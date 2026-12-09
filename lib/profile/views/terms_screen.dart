import 'package:flutter/material.dart';

import '../../base/res/app_info.dart';
import 'legal_page.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LegalPage(
      title: 'Terms & Conditions',
      effectiveDate: 'June 26, 2025',
      intro: 'These terms apply when you use ${AppInfo.name}. By creating an '
          'account or placing an order, you agree to them.',
      sections: [
        LegalSection('Your account', [
          'Keep your login details private; you are responsible for activity '
              'on your account.',
          'Give accurate information, including a delivery address you can '
              'receive orders at.',
        ]),
        LegalSection('Orders and pricing', [
          'Prices, discounts and stock can change until your order is placed.',
          'An order is confirmed once payment succeeds and you receive a '
              'confirmation.',
          'We may cancel an order if an item is unavailable or a price was '
              'shown in error; any payment is refunded in full.',
        ]),
        LegalSection('Payments', [
          'Payments are handled securely by our payment providers.',
          'If a payment is interrupted, you can resume it from My Orders '
              'without being charged twice.',
        ]),
        LegalSection('Delivery and returns', [
          'Delivery times are estimates and can vary by location.',
          'Contact us through the Help Center within 7 days of delivery if an '
              'item is damaged, wrong or missing.',
        ]),
        LegalSection('Reviews', [
          'Reviews must be honest and about the product.',
          'We may remove reviews that are abusive, misleading or unrelated.',
        ]),
        LegalSection('Changes', [
          'We may update these terms; the effective date above shows the '
              'latest version.',
        ]),
      ],
    );
  }
}
