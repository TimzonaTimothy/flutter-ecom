import 'dart:convert';

import 'package:ecom_app/auth/service/auth_service.dart';
import 'package:ecom_app/cart/controllers/cart_controller.dart';
import 'package:ecom_app/cart/models/create_cart_model.dart';
import 'package:ecom_app/products/models/product_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Auth extends AuthService {
  bool signedIn = false;
  @override
  bool get isAuthenticated => signedIn;
  @override
  Future<String?> getToken() async => signedIn ? 'token' : null;
}

ProductModel product(int id, {int stock = 3}) => ProductModel.fromJson({
      'id': id,
      'category': {'id': 1, 'title': 'Bags'},
      'brand': {'id': 1, 'title': 'Brand'},
      'title': 'Item $id',
      'slug': 'item-$id',
      'stock': stock,
      'is_featured': false,
      'is_available': true,
      'original_price': '10.00',
      'rating': 4.0,
      'product_type': 'Men',
      'created_date': '2026-01-01T00:00:00Z',
      'modified_date': '2026-01-01T00:00:00Z',
    });

void main() {
  late _Auth auth;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    auth = _Auth();
    Get.put<AuthService>(auth);
  });
  tearDown(Get.reset);

  test('guests build a cart on the device that survives a restart', () async {
    final cart = CartController();
    final bag = product(1);
    expect(await cart.addToCart(CreateCartModel(product: 1, quantity: 1, size: 'M'), product: bag), isTrue);
    expect(await cart.addToCart(CreateCartModel(product: 1, quantity: 1, size: 'M'), product: bag), isTrue);
    expect(cart.cartItems.single.quantity, 2);
    // Stock is 3 in total across variants.
    expect(await cart.addToCart(CreateCartModel(product: 1, quantity: 2, size: 'L'), product: bag), isFalse);

    final restarted = CartController();
    await restarted.fetchCartItems();
    expect(restarted.cartItems.single.quantity, 2);
    expect(restarted.cartItems.single.product!.title, 'Item 1');
  });

  test('signing in merges the guest cart once and clears it from the device', () async {
    final cart = CartController();
    await cart.addToCart(CreateCartModel(product: 1, quantity: 2), product: product(1));
    auth.signedIn = true;
    final sent = <Map<String, dynamic>>[];
    await http.runWithClient(() async {
      final result = await cart.mergeGuestCart();
      expect(result.merged, 1);
      expect((await cart.mergeGuestCart()).merged, 0); // nothing left to merge
    }, () => MockClient((request) async {
          sent.add(jsonDecode(request.body) as Map<String, dynamic>);
          return http.Response(jsonEncode({'merged': [{'product': 1, 'quantity': 2}], 'skipped': []}), 200);
        }));
    expect(sent, hasLength(1));
    expect(sent.single['items'], [
      {'product': 1, 'size': '', 'color': '', 'quantity': 2}
    ]);
  });
}
