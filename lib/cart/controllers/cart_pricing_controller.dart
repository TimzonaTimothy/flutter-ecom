import 'dart:convert';

import 'package:get/get.dart';

import '../../auth/service/auth_gate.dart';
import '../../base/utils/my_request.dart';
import 'cart_controller.dart';
import 'address_controller.dart';

/// Server-priced cart: subtotal, coupon discount, shipping, tax and total,
/// plus progress towards free shipping. The server does all the maths, so
/// the cart, checkout and the order always show the same numbers.
class CartSummary {
  CartSummary({
    required this.subtotal,
    required this.discount,
    required this.shipping,
    required this.tax,
    required this.total,
    required this.freeShippingThreshold,
    required this.amountToFreeShipping,
    this.currency = 'USD',
    this.couponCode,
    this.couponDescription,
    this.couponError,
    this.deliveryLabel,
    this.deliveryZone,
    this.deliveryIsEstimate = true,
  });

  final double subtotal;
  final double discount;
  final double shipping;
  final double tax;
  final double total;
  final double freeShippingThreshold;
  final double amountToFreeShipping;

  /// Currency of every amount above ("NGN" or "USD").
  final String currency;
  final String? couponCode;
  final String? couponDescription;
  final String? couponError;

  /// "Arrives Dec 18–21" for the shopper's address (or a typical estimate).
  final String? deliveryLabel;
  final String? deliveryZone;
  final bool deliveryIsEstimate;

  bool get hasFreeShipping => shipping == 0;

  /// 0..1 towards the free-shipping threshold.
  double get freeShippingProgress => freeShippingThreshold <= 0
      ? 1
      : ((freeShippingThreshold - amountToFreeShipping) / freeShippingThreshold)
          .clamp(0.0, 1.0);

  static double _d(Object? v) => double.tryParse('$v') ?? 0;

  factory CartSummary.fromJson(Map<String, dynamic> json) {
    final coupon = json['coupon'];
    return CartSummary(
      subtotal: _d(json['subtotal']),
      discount: _d(json['discount']),
      shipping: _d(json['shipping']),
      tax: _d(json['tax']),
      total: _d(json['total']),
      freeShippingThreshold: _d(json['free_shipping_threshold']),
      amountToFreeShipping: _d(json['amount_to_free_shipping']),
      currency: json['currency'] as String? ?? 'USD',
      couponCode: coupon is Map ? coupon['code'] as String? : null,
      couponDescription: coupon is Map ? coupon['description'] as String? : null,
      couponError: json['coupon_error'] as String?,
      deliveryLabel: (json['delivery'] as Map?)?['label'] as String?,
      deliveryZone: (json['delivery'] as Map?)?['zone'] as String?,
      deliveryIsEstimate: (json['delivery'] as Map?)?['estimated'] != false,
    );
  }
}

class CouponOffer {
  CouponOffer({
    required this.code,
    required this.description,
    required this.minSubtotal,
    this.endsAt,
  });

  final String code;
  final String description;
  final double minSubtotal;
  final DateTime? endsAt;

  factory CouponOffer.fromJson(Map<String, dynamic> json) => CouponOffer(
        code: json['code'] as String,
        description: json['description'] as String? ?? '',
        minSubtotal: double.tryParse('${json['min_subtotal']}') ?? 0,
        endsAt: json['ends_at'] == null
            ? null
            : DateTime.tryParse(json['ends_at'] as String),
      );
}

class CartPricingController extends GetxController {
  static CartPricingController get to => Get.isRegistered<CartPricingController>()
      ? Get.find<CartPricingController>()
      : Get.put(CartPricingController(), permanent: true);

  final summary = Rxn<CartSummary>();
  final offers = <CouponOffer>[].obs;
  final isApplying = false.obs;

  /// The code the shopper applied. Kept even if the cart later drops below
  /// its minimum spend, so it re-applies once they add more.
  final couponCode = RxnString();

  /// Inline message under the code field (never a toast).
  final couponMessage = RxnString();

  int _generation = 0;

  @override
  void onInit() {
    super.onInit();
    if (Get.isRegistered<CartController>()) {
      debounce(CartController.to.cartItems, (_) => refreshSummary(),
          time: const Duration(milliseconds: 350));
    }
    // Delivery fee and estimate depend on the chosen address.
    if (Get.isRegistered<AddressController>()) {
      ever(Get.find<AddressController>().selectedAddress,
          (_) => refreshSummary());
    }
  }

  Future<void> refreshSummary() async {
    if (!AuthGate.isSignedIn) {
      summary.value = await _fetchGuest();
      couponMessage.value = null;
      return;
    }
    final result = await _fetch(couponCode.value);
    if (result == null) return;
    summary.value = result;
    couponMessage.value = result.couponError;
  }

  Future<void> loadOffers() async {
    if (!AuthGate.isSignedIn) return;
    final body = await MyRequest('orders/coupons/', {}, true)
        .init(showToast: false)
        .getApi();
    if (body == null) return;
    final decoded = jsonDecode(body);
    if (decoded is List) {
      offers.assignAll(decoded
          .whereType<Map<String, dynamic>>()
          .map(CouponOffer.fromJson));
    }
  }

  /// Returns true when the code was accepted.
  Future<bool> applyCoupon(String code) async {
    final trimmed = code.trim().toUpperCase();
    if (trimmed.isEmpty) {
      couponMessage.value = 'Enter a code first.';
      return false;
    }
    isApplying.value = true;
    final result = await _fetch(trimmed);
    isApplying.value = false;
    if (result == null) {
      couponMessage.value = "Couldn't check that code. Try again.";
      return false;
    }
    if (result.couponError != null) {
      couponMessage.value = result.couponError;
      return false; // keep the previous code and totals
    }
    couponCode.value = trimmed;
    couponMessage.value = null;
    summary.value = result;
    return true;
  }

  Future<void> removeCoupon() async {
    couponCode.value = null;
    couponMessage.value = null;
    await refreshSummary();
  }

  /// Forget everything (sign-out, or after an order is placed).
  void reset() {
    _generation++;
    summary.value = null;
    couponCode.value = null;
    couponMessage.value = null;
    offers.clear();
  }

  /// Guests' carts are on the device, so the items are sent for pricing.
  Future<CartSummary?> _fetchGuest() async {
    if (!Get.isRegistered<CartController>()) return null;
    final items = [
      for (final item in CartController.to.cartItems)
        if (item.product != null)
          {'product': item.product!.id, 'quantity': item.quantity ?? 1}
    ];
    if (items.isEmpty) return null;
    final generation = ++_generation;
    final body = await MyRequest('orders/cart-summary/', {'items': items}, false)
        .init(showToast: false)
        .postApi();
    if (body == null || generation != _generation) return null;
    try {
      return CartSummary.fromJson(jsonDecode(body) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<CartSummary?> _fetch(String? code) async {
    final generation = ++_generation;
    final addressId = Get.isRegistered<AddressController>()
        ? Get.find<AddressController>().selectedAddress.value?.id
        : null;
    final query = Uri(queryParameters: {
      if (code != null && code.isNotEmpty) 'coupon': code,
      if (addressId != null) 'address': '$addressId',
    }).query;
    final body = await MyRequest(
            'orders/cart-summary/${query.isEmpty ? '' : '?$query'}', {}, true)
        .init(showToast: false)
        .getApi();
    if (body == null || generation != _generation) return null;
    try {
      return CartSummary.fromJson(jsonDecode(body) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }
}
