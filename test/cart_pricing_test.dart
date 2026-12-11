import 'dart:convert';

import 'package:ecom_app/auth/service/auth_service.dart';
import 'package:ecom_app/cart/controllers/cart_pricing_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _SignedIn extends AuthService {
  @override
  bool get isAuthenticated => true;
  @override
  Future<String?> getToken() async => 'token';
}

Map<String, dynamic> summary({String? coupon, String? error, String discount = '0.00'}) => {
      'subtotal': '40.00',
      'discount': discount,
      'shipping': '5.00',
      'tax': '2.50',
      'total': '47.50',
      'free_shipping_threshold': '50.00',
      'amount_to_free_shipping': '10.00',
      'coupon': coupon == null ? null : {'code': coupon, 'description': '10% off'},
      if (error != null) 'coupon_error': error,
    };

void main() {
  setUp(() => Get.put<AuthService>(_SignedIn()));
  tearDown(Get.reset);

  final client = MockClient((request) async {
    final code = request.url.queryParameters['coupon'];
    final body = switch (code) {
      'SAVE10' => summary(coupon: 'SAVE10', discount: '4.00'),
      'NOPE' => summary(error: "That code isn't valid."),
      _ => summary(),
    };
    return http.Response(jsonEncode(body), 200);
  });

  test('a valid code is applied; an invalid one is explained inline and keeps the last good code',
      () async {
    await http.runWithClient(() async {
      final c = CartPricingController();
      expect(await c.applyCoupon(' save10 '), isTrue);
      expect(c.couponCode.value, 'SAVE10');
      expect(c.summary.value!.discount, 4.0);

      expect(await c.applyCoupon('nope'), isFalse);
      expect(c.couponMessage.value, "That code isn't valid.");
      expect(c.couponCode.value, 'SAVE10');
      expect(c.summary.value!.discount, 4.0);

      await c.removeCoupon();
      expect(c.couponCode.value, isNull);
      expect(c.summary.value!.discount, 0);
    }, () => client);
  });

  test('free shipping progress', () {
    final s = CartSummary.fromJson(summary());
    expect(s.freeShippingProgress, closeTo(0.8, 0.001));
    expect(s.hasFreeShipping, isFalse);
  });
}
