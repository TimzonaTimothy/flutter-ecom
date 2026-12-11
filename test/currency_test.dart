import 'package:ecom_app/base/utils/currency.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() => Currency.configure(country: 'US'));

  test('Nigeria sees Naira, converted per unit like the server', () {
    Currency.configure(country: 'NG', rate: 1500);
    expect(Currency.headers, {'X-Country': 'NG'});
    expect(Money.base('10.23'), '₦15,345');
    expect(Money.baseTimes('10.23', 3), '₦46,035');
    expect(Money.local(57285.5), '₦57,285.50');
  });

  test('everyone else sees dollars', () {
    Currency.configure(country: 'GB');
    expect(Money.base('10.23'), r'$10.23');
    expect(Money.local(5), r'$5.00');
  });

  test('server amounts keep their own currency', () {
    Currency.configure(country: 'NG', rate: 1500);
    expect(Money.local(38.19, currency: 'USD'), r'$38.19');
  });

  test('without a rate, Nigeria is shown true dollar prices, not wrong Naira', () {
    Currency.configure(country: 'NG', rate: 1);
    expect(Money.base('25'), r'$25.00');
  });
}
