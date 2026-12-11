import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../base/bottom_nav_bar.dart';
import '../../base/res/styles/app_styles.dart';
import '../../base/utils/snackbar.dart';
import '../../base/widgets/filter_card.dart';
import '../../base/widgets/primary_button.dart';
import '../../base/widgets/product_card.dart';
import '../../products/models/audience_filter.dart';
import '../../products/views/product_detail.dart';
import '../controllers/wishlist_controller.dart';
import '../models/wishlist_model.dart';

class WishListScreen extends StatefulWidget {
  const WishListScreen({super.key});

  @override
  State<WishListScreen> createState() => _WishListScreenState();
}

class _WishListScreenState extends State<WishListScreen> {
  // Tracked by name: the set of chips changes as items are added or removed.
  String selectedFilter = AudienceFilter.all;
  late WishlistController wishlistController;

  @override
  void initState() {
    super.initState();
    wishlistController = Get.find<WishlistController>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyles.bgColor,
      appBar: AppBar(
        title: Text("My Wishlist"),
        actions: [
          Obx(() {
            return Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppStyles.primaryColor,
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Text(
                    '${wishlistController.wishlistCount}',
                    style: const TextStyle(
                      color: AppStyles.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
      body: GetBuilder<WishlistController>(
        builder: (controller) {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.wishlistItems.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 64,
                    color: AppStyles.ink,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Your wishlist is empty',
                    style: AppStyles.headLineStyle2,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add some products to your wishlist',
                    style: AppStyles.headLineStyle4,
                  ),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: PrimaryButton(
                        horizontalPadding: 10,
                        text: "Continue Shopping",
                        onTap: () {
                          Get.to(
                            const BottomNavBar(),
                            transition: Transition.rightToLeftWithFade,
                            duration: const Duration(milliseconds: 500),
                          );
                        }),
                  ),
                ],
              ),
            );
          }

          // Only offer chips that actually narrow this wishlist; a short list
          // of one audience gets no filter row at all.
          final filters = AudienceFilter.availableOptions(
            controller.wishlistItems,
            (WishlistModel item) => item.productType,
          );
          final activeFilter = filters.contains(selectedFilter)
              ? selectedFilter
              : AudienceFilter.all;

          return RefreshIndicator(
            onRefresh: controller.refreshWishlist,
            child: ListView(
              padding: const EdgeInsets.only(bottom: 20, top: 20),
              children: [
                if (filters.isNotEmpty) ...[
                  FilterChipsRow(
                    filters: filters,
                    selectedIndex: filters.indexOf(activeFilter),
                    onSelected: (index) {
                      setState(() => selectedFilter = filters[index]);
                    },
                  ),
                  const SizedBox(height: 20),
                ],
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _buildProductGrid(activeFilter),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductGrid(String filter) {
    final List<WishlistModel> filteredProducts =
        wishlistController.getFilteredWishlistItems(filter);

    if (filteredProducts.isEmpty) {
      return Center(
        child: Column(
          children: [
            const SizedBox(height: 40),
            Icon(
              Icons.filter_alt_off,
              size: 48,
              color: AppStyles.ink,
            ),
            const SizedBox(height: 16),
            Text(
              'No products match this filter',
              style: AppStyles.headLineStyle3,
            ),
            const SizedBox(height: 8),
            Text(
              'Try selecting a different filter',
              style: AppStyles.headLineStyle4.copyWith(
                color: AppStyles.whiteSmokeColor,
              ),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      key: ValueKey<String>(filter),
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 15,
        mainAxisSpacing: 20,
        childAspectRatio: 0.76,
      ),
      itemCount: filteredProducts.length,
      itemBuilder: (context, index) {
        final product = filteredProducts[index];

        final imageUrl =
            (product.imageUrls != null && product.imageUrls!.isNotEmpty)
                ? product.imageUrls!.first
                : 'https://via.placeholder.com/200';

        return ProductCard(
          productId: product.id ?? 0,
          imagePath: imageUrl,
          title: product.title ?? 'Unknown Product',
          regularPrice: product.originalPrice,
          salePrice: product.discountPrice,
          rating: product.rating ?? 0,
          stock: product.stock,
          onTap: () {
            if (product.id != null) {
              Get.to(
                () => ProductDetail(
                    productId: product.id!, heroImageUrl: imageUrl),
                transition: Transition.rightToLeftWithFade,
                duration: const Duration(milliseconds: 500),
              );
            } else {
              showFailureSnackbar('Invalid product ID');
            }
          },
        );
      },
    );
  }
}
