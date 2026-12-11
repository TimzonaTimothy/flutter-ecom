import 'dart:convert';
import 'dart:developer';

import 'package:get/get.dart';

import '../../base/utils/my_request.dart';
import '../models/cart_model.dart';
import '../models/create_cart_model.dart';
import '../../auth/service/auth_gate.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../products/models/product_model.dart';

/// Single source of truth for the cart.
///
/// Signed-in shoppers' carts live on the server. Guests' carts live on the
/// device (SharedPreferences) with negative local ids, and are merged into
/// the account when they sign in ([mergeGuestCart]).
///
/// Registered once, permanently, in `main()`. Always access it with
/// [CartController.to] — never `Get.put` it from a screen, or each screen
/// ends up with its own copy whose lifetime is tied to that route.
class CartController extends GetxController {
  static CartController get to => Get.find();

  final cartItems = <CartModel>[].obs;

  /// True only while loading a cart we have nothing to show for yet.
  /// Background refreshes keep the current list on screen.
  final isLoading = false.obs;

  /// True while an add/clear request is in flight.
  final isMutating = false.obs;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // Incremented on every fetch so a slow, older response can't overwrite
  // a newer one (or repopulate the cart after logout).
  int _fetchGeneration = 0;

  int get cartItemCount => cartItems.length;

  int get totalQuantity =>
      cartItems.fold(0, (sum, item) => sum + (item.quantity ?? 0));

  double get totalPrice {
    return cartItems.fold(0.0, (sum, item) {
      final product = item.product;
      if (product == null) return sum;
      final price = double.tryParse(
            product.discountPrice ?? product.originalPrice ?? '',
          ) ??
          0.0;
      return sum + price * (item.quantity ?? 0);
    });
  }

  // ---------------------------------------------------------------------
  // Guest cart (on the device)
  // ---------------------------------------------------------------------

  static const _guestKey = 'guest_cart';

  bool get _isGuest => !AuthGate.isSignedIn;

  Future<List<CartModel>> _readGuestCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getString(_guestKey);
      if (stored == null) return [];
      return (jsonDecode(stored) as List)
          .whereType<Map<String, dynamic>>()
          .map(CartModel.fromJson)
          .toList();
    } catch (e) {
      log('Unreadable guest cart, starting fresh: $e');
      return [];
    }
  }

  Future<void> _saveGuestCart() async {
    final prefs = await SharedPreferences.getInstance();
    if (cartItems.isEmpty) {
      await prefs.remove(_guestKey);
    } else {
      await prefs.setString(
          _guestKey, jsonEncode(cartItems.map((i) => i.toJson()).toList()));
    }
  }

  int _nextGuestId() =>
      cartItems.fold<int>(0, (low, i) => (i.id ?? 0) < low ? i.id! : low) - 1;

  /// Moves the guest cart into the signed-in account. Lines the server can't
  /// take (sold out, not enough stock) are reported back. Safe to call any
  /// time: it does nothing when there is no guest cart. If the request fails
  /// the guest cart is kept and merged on the next fetch.
  Future<({int merged, int skipped})> mergeGuestCart() async {
    final guest = await _readGuestCart();
    if (guest.isEmpty || _isGuest) return (merged: 0, skipped: 0);
    final response = await MyRequest('cart/merge/', {
      'items': [
        for (final item in guest)
          if (item.product != null)
            {
              'product': item.product!.id,
              'size': item.size ?? '',
              'color': item.color ?? '',
              'quantity': item.quantity ?? 1,
            }
      ],
    }).init(showToast: false).postApi();
    if (response == null) return (merged: 0, skipped: 0);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_guestKey);
    final body = jsonDecode(response) as Map<String, dynamic>;
    return (
      merged: (body['merged'] as List? ?? []).length,
      skipped: (body['skipped'] as List? ?? []).length,
    );
  }

  /// Fetch cart items from the API (or the device, for guests).
  Future<bool> fetchCartItems() async {
    if (_isGuest) {
      final generation = ++_fetchGeneration;
      final guest = await _readGuestCart();
      if (generation == _fetchGeneration) cartItems.assignAll(guest);
      isLoading.value = false;
      return true;
    }
    // A guest cart left over from a failed merge is merged first.
    await mergeGuestCart();
    final generation = ++_fetchGeneration;
    if (cartItems.isEmpty) isLoading.value = true;
    _errorMessage = null;

    try {
      final response =
          await MyRequest('cart/me/', {}, true, 200).getApi();
      if (generation != _fetchGeneration) return false; // superseded

      if (response == null) {
        _errorMessage = 'Failed to fetch cart items';
        return false;
      }
      final List<dynamic> jsonList = jsonDecode(response);
      cartItems.assignAll(jsonList.map((json) => CartModel.fromJson(json)));
      log('Fetched ${cartItems.length} cart items');
      return true;
    } catch (e) {
      if (generation == _fetchGeneration) {
        _errorMessage = 'Error fetching cart items: $e';
      }
      log('Error fetching cart items: $e');
      return false;
    } finally {
      if (generation == _fetchGeneration) isLoading.value = false;
    }
  }

  /// Add an item, then refresh the cart from the server once. Guests need
  /// [product] so the cart can show it without the server.
  Future<bool> addToCart(CreateCartModel cartItem,
      {ProductModel? product}) async {
    if (_isGuest) return _addGuestItem(cartItem, product);
    isMutating.value = true;
    _errorMessage = null;
    try {
      final response =
          await MyRequest('cart/add/', cartItem.toJson(), true, 201)
              .postApi();
      if (response == null) {
        _errorMessage = 'Failed to add item to cart';
        return false;
      }
      await fetchCartItems();
      return true;
    } catch (e) {
      _errorMessage = 'Error adding item to cart: $e';
      log(_errorMessage!);
      return false;
    } finally {
      isMutating.value = false;
    }
  }

  Future<bool> _addGuestItem(CreateCartModel cartItem, ProductModel? product) async {
    if (product == null) {
      _errorMessage = 'Could not add this item. Please try again.';
      return false;
    }
    final quantity = cartItem.quantity ?? 1;
    final inCart = cartItems
        .where((i) => i.product?.id == product.id)
        .fold<int>(0, (sum, i) => sum + (i.quantity ?? 0));
    if (product.stock > 0 && inCart + quantity > product.stock) {
      _errorMessage = 'Only ${product.stock} left in stock.';
      return false;
    }
    final existing =
        findItem(product.id, size: cartItem.size, color: cartItem.color);
    if (existing != null) {
      _setQuantity(existing.id!, (existing.quantity ?? 0) + quantity);
    } else {
      cartItems.add(CartModel(
        id: _nextGuestId(),
        product: product,
        quantity: quantity,
        size: cartItem.size ?? '',
        color: cartItem.color ?? '',
      ));
    }
    await _saveGuestCart();
    return true;
  }

  /// Change an item's quantity optimistically; rolls back on failure.
  Future<bool> updateCartItem(int cartId, int quantity) async {
    final index = cartItems.indexWhere((item) => item.id == cartId);
    if (index == -1) {
      _errorMessage = 'Cart item not found';
      return false;
    }
    if (_isGuest) {
      final stock = cartItems[index].product?.stock ?? 0;
      if (stock > 0 && quantity > stock) {
        _errorMessage = 'Only $stock left in stock.';
        return false;
      }
      _setQuantity(cartId, quantity);
      await _saveGuestCart();
      return true;
    }
    final originalQuantity = cartItems[index].quantity;
    _setQuantity(cartId, quantity);

    try {
      final response = await MyRequest(
        'cart/update/$cartId/',
        {'quantity': quantity},
        true,
        200,
      ).patchApi();
      if (response != null) return true;
      _errorMessage = 'Failed to update cart item';
    } catch (e) {
      _errorMessage = 'Error updating cart item: $e';
      log(_errorMessage!);
    }
    _setQuantity(cartId, originalQuantity);
    return false;
  }

  void _setQuantity(int cartId, int? quantity) {
    // Look the item up again: the list may have changed while we awaited.
    final index = cartItems.indexWhere((item) => item.id == cartId);
    if (index == -1) return;
    cartItems[index] = cartItems[index].copyWith(quantity: quantity);
  }

  /// Remove an item optimistically; puts it back on failure.
  Future<bool> removeFromCart(int cartId) async {
    final index = cartItems.indexWhere((item) => item.id == cartId);
    if (index == -1) {
      _errorMessage = 'Cart item not found';
      return false;
    }
    final removed = cartItems.removeAt(index);
    if (_isGuest) {
      await _saveGuestCart();
      return true;
    }

    try {
      final response = await MyRequest(
        'cart/delete/$cartId/',
        {'id': cartId},
        true,
        204,
      ).deleteApi();
      if (response != null) return true;
      _errorMessage = 'Failed to remove cart item';
    } catch (e) {
      _errorMessage = 'Error removing cart item: $e';
      log(_errorMessage!);
    }
    if (!cartItems.any((item) => item.id == cartId)) {
      cartItems.insert(index.clamp(0, cartItems.length), removed);
    }
    return false;
  }

  /// Clear all cart items on the server.
  Future<bool> clearCart() async {
    if (_isGuest) {
      cartItems.clear();
      await _saveGuestCart();
      return true;
    }
    isMutating.value = true;
    _errorMessage = null;
    try {
      final response =
          await MyRequest('cart/clear/', {}, true, 200).deleteApi();
      if (response == null) {
        _errorMessage = 'Failed to clear cart';
        return false;
      }
      _fetchGeneration++; // drop any in-flight fetch
      cartItems.clear();
      return true;
    } catch (e) {
      _errorMessage = 'Error clearing cart: $e';
      log(_errorMessage!);
      return false;
    } finally {
      isMutating.value = false;
    }
  }

  CartModel? getCartItemByProductId(int productId) =>
      cartItems.firstWhereOrNull((item) => item.product?.id == productId);

  /// The cart line for this exact product + size + colour, if any.
  CartModel? findItem(int productId, {String? size, String? color}) =>
      cartItems.firstWhereOrNull((item) =>
          item.product?.id == productId &&
          (item.size ?? '') == (size ?? '') &&
          (item.color ?? '') == (color ?? ''));

  bool isProductInCart(int productId) =>
      cartItems.any((item) => item.product?.id == productId);

  int getProductQuantityInCart(int productId) =>
      getCartItemByProductId(productId)?.quantity ?? 0;

  /// Clear local cart data (on logout), ignoring any fetch still in flight.
  void clearLocalCart() {
    _fetchGeneration++;
    cartItems.clear();
    _errorMessage = null;
    isLoading.value = false;
    isMutating.value = false;
  }
}
