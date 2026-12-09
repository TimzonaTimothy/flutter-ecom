import 'package:ecom_app/base/widgets/primary_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:heroine/heroine.dart';

import '../../base/bottom_nav_bar.dart';
import '../../base/res/styles/app_styles.dart';
import '../../base/widgets/app_surfaces.dart';
import '../../base/widgets/product_image_viewer.dart';
import '../../base/widgets/retry_network_image.dart';
import '../../base/utils/snackbar.dart';
import '../../home/views/home_screen.dart';
import '../../products/views/product_detail.dart';
import '../controllers/cart_controller.dart';
import '../models/cart_model.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  late CartController cartController;

  final TextEditingController promoCodeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    cartController = CartController.to;
    // Fetch cart items when screen loads
    _loadCartItems();
  }

  // Future<void> _loadCartItems() async {
  //   await cartController.fetchCartItems();
  //   setState(() {});
  // }

  Future<void> _updateQuantity(int cartId, int newQuantity) async {
    if (newQuantity < 1) return;

    final success = await cartController.updateCartItem(cartId, newQuantity);
    if (!success) {
      showFailureSnackbar(
          cartController.errorMessage ?? "Failed to update quantity");
    }
    // No need for setState() - GetX will handle UI updates automatically
  }

  Future<void> _removeItem(CartModel item) async {
    if (item.id == null) return;

    final success = await cartController.removeFromCart(item.id!);
    if (success) {
      showSuccessSnackbar("${item.product?.title ?? 'Item'} removed from cart");
    } else {
      showFailureSnackbar(
          cartController.errorMessage ?? "Failed to remove item");
    }
    // No need for setState() - GetX will handle UI updates automatically
  }

  Future<void> _loadCartItems() async {
    await cartController.fetchCartItems();
    // No need for setState() - GetX will handle UI updates automatically
  }

  double getCartSubTotal() => cartController.totalPrice;

  String getImageUrl(CartModel item) {
    // Try to get image from imageUrls first, then from images
    if (item.product?.imageUrls != null &&
        item.product!.imageUrls!.isNotEmpty) {
      return item.product!.imageUrls!.first;
    } else if (item.product?.imageUrls != null &&
        item.product!.imageUrls!.isNotEmpty) {
      return item.product!.imageUrls!.first ?? '';
    }
    return '';
  }

  double parsePrice(String priceString) {
    // Remove currency symbols and commas
    final cleaned = priceString.replaceAll(RegExp(r'[^\d.]'), '');
    return double.tryParse(cleaned) ?? 0.0;
  }

  double getItemPrice(CartModel item) {
    if (item.product?.discountPrice != null) {
      return parsePrice(item.product!.discountPrice!);
    } else if (item.product?.originalPrice != null) {
      return parsePrice(item.product!.originalPrice!);
    }
    return 0.0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyles.bgColor,
      appBar: AppBar(
        title: Text("My Cart"),
        actions: [
          Obx(() => cartController.cartItems.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: 'Refresh',
                  icon: const Icon(Icons.refresh_rounded),
                  onPressed: _loadCartItems,
                )),
        ],
      ),
      body: Obx(() {
        if (cartController.isLoading.value) {
          return Center(
              child: CircularProgressIndicator());
        }

        if (cartController.cartItems.isEmpty) {
          return _buildEmptyCart();
        }
        return Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                color: AppStyles.ink,
                onRefresh: _loadCartItems,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: cartController.cartItems.length,
                  itemBuilder: (context, index) {
                    final item = cartController.cartItems[index];
                    return Dismissible(
                      key: ValueKey(item.id),
                      background: Container(
                        margin: const EdgeInsets.fromLTRB(20, 6, 20, 6),
                        decoration: BoxDecoration(
                          color: AppStyles.danger,
                          borderRadius:
                              BorderRadius.circular(AppStyles.radiusLg),
                        ),
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 24),
                        child: const Icon(Icons.delete_outline_rounded,
                            color: Colors.white),
                      ),
                      direction: DismissDirection.endToStart,
                      confirmDismiss: (_) async {
                        return await _showDeleteConfirmation(item);
                      },
                      child: _buildCartItem(item, index),
                    );
                  },
                ),
              ),
            ),
            _buildCartSummary(),
          ],
        );
      }),
    );
  }

  Widget _buildEmptyCart() {
    return EmptyState(
      icon: Icons.shopping_bag_outlined,
      title: 'Your cart is empty',
      message: 'Items you add will show up here.',
    );
  }

  Widget _buildCartItem(CartModel item, int index) {
    final hasDiscount = item.product?.discountPrice != null &&
        item.product?.originalPrice != null;
    final details = [
      if (item.size != null) 'Size ${item.size}',
      if (item.color != null) item.color!,
    ].join('  ·  ');

    return AppCard(
      margin: const EdgeInsets.fromLTRB(20, 6, 20, 6),
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          GestureDetector(
            onTap: item.product == null
                ? null
                : () => Get.to(
                      () => ProductDetail(
                        productId: item.product!.id,
                        heroImageUrl: getImageUrl(item),
                      ),
                      transition: Transition.rightToLeftWithFade,
                      duration: const Duration(milliseconds: 500),
                    ),
            child: Heroine(
              tag: productHeroTag(item.product?.id ?? -1),
              motion: productHeroMotion,
              flightShuttleBuilder: productHeroShuttle,
              // Same product can be in the cart in several sizes/colours.
              duplicatePolicy: DuplicateHeroinePolicy.first,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppStyles.radiusSm),
                child: ColoredBox(
                  color: AppStyles.surfaceSunken,
                  child: RetryNetworkImage(
                    getImageUrl(item),
                    width: 88,
                    height: 88,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product?.title ?? 'Unknown Product',
                  style: AppType.cardTitle.copyWith(fontWeight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
                if (details.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(details, style: AppType.meta),
                ],
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.end,
                        spacing: 6,
                        children: [
                          Text(
                            "\$${getItemPrice(item).toStringAsFixed(2)}",
                            style: AppType.price,
                          ),
                          if (hasDiscount)
                            Text(
                              "\$${item.product!.originalPrice}",
                              style: AppType.meta.copyWith(
                                decoration: TextDecoration.lineThrough,
                                decorationColor: AppStyles.inkTertiary,
                              ),
                            ),
                        ],
                      ),
                    ),
                    _buildQuantityControls(item),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityControls(CartModel item) {
    final qty = item.quantity ?? 0;
    final canDecrease = qty > 1 && item.id != null;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppStyles.surfaceSunken,
        borderRadius: BorderRadius.circular(AppStyles.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          RoundIconButton(
            icon: Icons.remove_rounded,
            size: 28,
            semanticLabel: 'Decrease quantity',
            onTap: canDecrease
                ? () => _updateQuantity(item.id!, qty - 1)
                : null,
          ),
          SizedBox(
            width: 28,
            child: Text(
              '$qty',
              textAlign: TextAlign.center,
              style: AppType.label,
            ),
          ),
          RoundIconButton(
            icon: Icons.add_rounded,
            size: 28,
            filled: true,
            semanticLabel: 'Increase quantity',
            onTap: item.id == null
                ? null
                : () => _updateQuantity(item.id!, qty + 1),
          ),
        ],
      ),
    );
  }

  Widget _buildCartSummary() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      decoration: const BoxDecoration(
        color: AppStyles.surface,
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppStyles.radiusLg)),
        boxShadow: AppStyles.elevation2,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: promoCodeController,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(
                hintText: 'Promo code',
                fillColor: AppStyles.bgColor,
                prefixIcon: const Icon(Icons.local_offer_outlined, size: 20),
                suffixIcon: Padding(
                  padding: const EdgeInsets.all(6),
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(72, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    onPressed: () {
                      final promoCode = promoCodeController.text.trim();
                      if (promoCode.isNotEmpty) {
                        // Implement promo code logic here
                        showSuccessSnackbar("Promo code applied!");
                      }
                    },
                    child: const Text('Apply'),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _buildPriceRow(
              "Subtotal",
              "\$${getCartSubTotal().toStringAsFixed(2)}",
              isBold: true,
            ),
            const SizedBox(height: 2),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Shipping and tax are calculated at checkout.',
                  style: AppType.meta),
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              text: 'Proceed to checkout',
              onTap: () {
                if (cartController.cartItems.isNotEmpty) {
                  Get.to(
                    const CheckoutPage(),
                    transition: Transition.rightToLeftWithFade,
                    duration: const Duration(milliseconds: 500),
                  );
                } else {
                  showFailureSnackbar("Your cart is empty");
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: isBold
                  ? AppType.titleStrong
                  : AppType.label.copyWith(
                      color: AppStyles.inkSecondary,
                      fontWeight: FontWeight.w500)),
          Text(value, style: isBold ? AppType.price : AppType.label),
        ],
      ),
    );
  }

  Future<bool> _showDeleteConfirmation(CartModel item) async {
    final confirm = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return AlertDialog(
          title: const Text('Remove item?'),
          content: Text(
            '${item.product?.title ?? 'This item'} will be removed from your cart.',
          ),
          actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          actions: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: AppStyles.danger),
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text('Remove'),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      await _removeItem(item);
    }
    return false; // Always return false to prevent automatic dismissal
  }

  @override
  void dispose() {
    promoCodeController.dispose();
    super.dispose();
  }
}
