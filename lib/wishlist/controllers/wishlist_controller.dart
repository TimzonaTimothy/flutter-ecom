import 'dart:convert';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../../auth/service/auth_gate.dart';
import '../../auth/service/auth_service.dart';
import '../../base/res/base_url.dart';
import '../../base/utils/snackbar.dart';
import '../models/wishlist_model.dart';
import '../../products/models/audience_filter.dart';

class WishlistController extends GetxController {
  final RxSet<int> favoriteProductIds = <int>{}.obs;
  final RxList<WishlistModel> wishlistItems = <WishlistModel>[].obs;
  final RxBool isLoading = false.obs;
  final String fullUrl = baseUrl;

  int get wishlistCount => wishlistItems.length;

  @override
  void onInit() {
    super.onInit();
    fetchWishlist();
  }

  Future<void> fetchWishlist() async {
    if (!AuthGate.isSignedIn) {
      clearLocal();
      return;
    }
    isLoading.value = true;

    String? authToken = await AuthService.instance.getToken();
    try {
      final response = await http.get(
        Uri.parse('$fullUrl/wishlist/me/'),
        headers: {
          "Authorization": 'Bearer $authToken',
        },
      );
      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);

        // Handle both paginated and direct array responses
        List<dynamic> data;
        if (responseData is Map<String, dynamic> &&
            responseData.containsKey('results')) {
          data = responseData['results'];
        } else if (responseData is List) {
          data = responseData;
        } else {
          print(
              "Unexpected wishlist response format: ${responseData.runtimeType}");
          return;
        }

        wishlistItems.value =
            data.map((item) => WishlistModel.fromJson(item)).toList();
        favoriteProductIds.value = wishlistItems.map((e) => e.id!).toSet();
      } else {
        print(
            "Error fetching wishlist: ${response.statusCode} - ${response.body}");
      }
    } catch (e) {
      print("Error loading wishlist: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshWishlist() async {
    await fetchWishlist();
  }

  List<WishlistModel> getFilteredWishlistItems(String filter) =>
      AudienceFilter.apply(wishlistItems, filter, (item) => item.productType);

  bool isFavorite(int productId) => favoriteProductIds.contains(productId);

  /// Guests are asked to sign in first; after signing in the item is saved
  /// (never un-saved, in case it was already on their wishlist).
  void toggleWishlist(int productId) {
    if (!AuthGate.isSignedIn) {
      AuthGate.require(
        title: 'Sign in to save this item',
        message: 'Your wishlist is kept on your account, on every device.',
        then: () async {
          if (!isFavorite(productId)) await _toggle(productId);
        },
      );
      return;
    }
    _toggle(productId);
  }

  Future<void> _toggle(int productId) async {
    // Use the same endpoint structure that works
    final url = Uri.parse('$fullUrl/wishlist/toggle/?id=$productId');
    String? authToken = await AuthService.instance.getToken();

    try {
      final response = await http.post(
        url,
        headers: {
          "Authorization": 'Bearer $authToken',
        },
      );

      if (response.statusCode == 201) {
        // Product added to wishlist
        favoriteProductIds.add(productId);
        await fetchWishlist();
        // showSuccessSnackbar('Product added to wishlist');
      } else if (response.statusCode == 204) {
        // Product removed from wishlist
        favoriteProductIds.remove(productId);
        wishlistItems.removeWhere((item) => item.id == productId);
        // showSuccessSnackbar('Product removed from wishlist');
      } else {
        // Handle error responses
        try {
          final errorData = json.decode(response.body);
          final errorMessage =
              errorData['message'] ?? 'Failed to update wishlist';
          showFailureSnackbar(errorMessage);
        } catch (e) {
          showFailureSnackbar('Failed to update wishlist');
        }
        print(
            "Wishlist toggle error: ${response.statusCode} - ${response.body}");
      }
      update();
    } catch (e) {
      print("Error toggling wishlist: $e");
      showFailureSnackbar('Network error. Please try again.');
    }
  }

  /// Drops the signed-out shopper's wishlist from memory.
  void clearLocal() {
    isLoading.value = false;
    clearWishlist();
  }

  // Method to clear wishlist (useful for logout)
  void clearWishlist() {
    favoriteProductIds.clear();
    wishlistItems.clear();
    update();
  }

  // Method to get wishlist item by product ID
  WishlistModel? getWishlistItemByProductId(int productId) {
    try {
      return wishlistItems.firstWhere((item) => item.id == productId);
    } catch (e) {
      return null;
    }
  }
}
