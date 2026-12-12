import 'dart:convert';

import 'package:ecom_app/base/res/media.dart';
import 'package:ecom_app/base/utils/snackbar.dart';
import 'package:ecom_app/base/widgets/app_double_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:get/get.dart';
import 'package:heroine/heroine.dart';

import '../../base/res/styles/app_styles.dart';
import '../../base/widgets/app_surfaces.dart';
import '../../base/utils/my_request.dart';
import '../../base/widgets/product_card.dart';
import '../../base/widgets/product_image_viewer.dart';
import '../../base/widgets/retry_network_image.dart';
import '../../base/widgets/product_shimmer.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../cart/models/cart_model.dart';
import '../../cart/models/create_cart_model.dart';
import '../../order/controllers/review_controller.dart';
import '../../order/models/review_model.dart';
import '../../order/service/review_service.dart';
import '../../order/views/review_screen.dart';
import '../../wishlist/controllers/wishlist_controller.dart';
import '../controllers/product_controller.dart';
import '../models/product_model.dart';
import '../../base/utils/currency.dart';
import 'delivery_estimate_row.dart';
import '../service/recently_viewed.dart';

class ProductDetail extends StatefulWidget {
  final int productId;

  /// Image already shown by the screen we came from. Displayed while the
  /// product is still loading so the heroine transition has a landing spot.
  final String? heroImageUrl;

  const ProductDetail({
    super.key,
    required this.productId,
    this.heroImageUrl,
  });

  @override
  State<ProductDetail> createState() => _ProductDetailState();
}

class _ProductDetailState extends State<ProductDetail> {
  late List<String> imageList;
  ProductModel? currentProduct;
  List<ReviewModel> reviews = [];
  int selectedImageIndex = 0;
  String isSelectedSize = "";
  String isSelectedColor = "";
  bool isLoading = true; // similar products loading
  List<ProductModel> similarProducts = [];
  bool isLoadingProduct = false;
  bool isLoadingReviews = false;
  bool isUpdatingCart = false; // add/remove-from-cart button spinner

  final ReviewController reviewController = Get.put(ReviewController());

  @override
  void initState() {
    super.initState();
    _fetchProductById(widget.productId);
    _fetchReviews(widget.productId);
  }

  void _initializeWithProduct() {
    _fetchSimilarProducts();
  }

  /// Up to 6 random products from the same category, from the API.
  Future<void> _fetchSimilarProducts() async {
    final categoryId = currentProduct?.category.id;
    if (categoryId == null) {
      if (mounted) setState(() => isLoading = false);
      return;
    }
    try {
      final body = await MyRequest(
              'products/recommendations/?category=$categoryId', {}, false)
          .getApi();
      final list = body == null
          ? <ProductModel>[]
          : (jsonDecode(body) as List)
              .map(
                  (json) => ProductModel.fromJson(json as Map<String, dynamic>))
              .where((p) => p.id != widget.productId)
              .toList();
      if (mounted) setState(() => similarProducts = list);
    } catch (e) {
      debugPrint('Failed to load similar products: $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _fetchProductById(int productId) async {
    setState(() {
      isLoadingProduct = true;
    });

    try {
      // First check if product exists in ProductsController
      final productsController = Get.find<ProductsController>();
      final existingProduct = productsController.products.firstWhereOrNull(
        (p) => p.id == productId,
      );

      if (existingProduct != null) {
        // Product found in existing products
        currentProduct = existingProduct;
        imageList = currentProduct?.imageUrls ?? [];
        _initializeWithProduct();
      } else {
        // Fetch from API
        final data = await MyRequest('products/$productId/', {}, true).getApi();

        if (data != null) {
          final Map<String, dynamic> productData = jsonDecode(data);
          // Convert the API response to ProductModel
          currentProduct = ProductModel.fromJson(productData);
          imageList = currentProduct?.imageUrls ?? [];
          _initializeWithProduct();
        }
      }
      if (currentProduct != null) RecentlyViewed.record(currentProduct!);
    } catch (e) {
      print("Error fetching product: $e");
      // Handle error - maybe show error message or go back
    } finally {
      setState(() {
        isLoadingProduct = false;
      });
    }
  }

  Future<void> _fetchReviews(int productId) async {
    setState(() {
      isLoadingReviews = true;
    });

    try {
      final fetchedReviews = await ReviewService.getProductReviews(productId);

      setState(() {
        reviews = fetchedReviews ?? [];
      });
      await reviewController.loadExistingReview(productId);
    } catch (e) {
      showFailureSnackbar('Failed to load reviews');
    } finally {
      setState(() {
        isLoadingReviews = false;
      });
    }
  }

  CartModel? _cartLine() => currentProduct == null
      ? null
      : CartController.to.findItem(currentProduct!.id,
          size: isSelectedSize, color: isSelectedColor);

  bool _isInCart() => _cartLine() != null;

  @override
  Widget build(BuildContext context) {
    if (isLoadingProduct) {
      return Scaffold(
        backgroundColor: AppStyles.bgColor,
        appBar: AppBar(
          title: Text("Product Details"),
        ),
        body: widget.heroImageUrl == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                children: [
                  _buildHeroImage(widget.heroImageUrl!),
                  const SizedBox(height: 32),
                  const Center(child: CircularProgressIndicator()),
                ],
              ),
      );
    }

    if (currentProduct == null) {
      return Scaffold(
        backgroundColor: AppStyles.bgColor,
        appBar: AppBar(
          title: Text("Product Details"),
        ),
        body: const Center(
          child: Text('Product not found'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppStyles.bgColor,
      appBar: AppBar(
        title: Text("Product Details"),
        actions: [
          GetBuilder<WishlistController>(
            builder: (wishlistController) {
              final isFavorite =
                  wishlistController.isFavorite(currentProduct!.id);
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Semantics(
                  button: true,
                  toggled: isFavorite,
                  label: isFavorite ? 'Remove from wishlist' : 'Add to wishlist',
                  child: GestureDetector(
                    onTap: () =>
                        wishlistController.toggleWishlist(currentProduct!.id),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        color: AppStyles.surface,
                        shape: BoxShape.circle,
                        boxShadow: AppStyles.elevation1,
                      ),
                      child: Icon(
                        isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: 20,
                        color: isFavorite
                            ? AppStyles.primaryColor
                            : AppStyles.ink,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            Stack(
              children: [
                GestureDetector(
                  onTap: () => ProductImageViewer.open(
                    context,
                    images: imageList,
                    heroTag: productHeroTag(widget.productId),
                    initialIndex: selectedImageIndex,
                    onIndexChanged: (index) {
                      if (mounted) setState(() => selectedImageIndex = index);
                    },
                  ),
                  child: _buildHeroImage(
                    imageList.isNotEmpty
                        ? imageList[selectedImageIndex]
                        : (widget.heroImageUrl ??
                            'https://via.placeholder.com/300'),
                  ),
                ),
                // Only worth showing when there's more than one image.
                if (imageList.length > 1)
                  Positioned(
                    bottom: 12,
                    left: 12,
                    right: 12,
                    // Center + a horizontal scroll view: the strip shrinks to
                    // fit its thumbnails and only scrolls when they overflow.
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: AppStyles.surface.withValues(alpha: .94),
                          borderRadius:
                              BorderRadius.circular(AppStyles.radiusMd),
                          boxShadow: AppStyles.elevation1,
                        ),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (var index = 0;
                                  index < imageList.length;
                                  index++) ...[
                                if (index > 0) const SizedBox(width: 5),
                                _buildThumbnail(index),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${currentProduct?.category.title ?? 'Category'}  ·  ${currentProduct?.brand.title ?? 'Brand'}'
                        .toUpperCase(),
                    style: AppType.meta.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.1),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(8, 5, 10, 5),
                  decoration: BoxDecoration(
                    color: AppStyles.surface,
                    borderRadius: BorderRadius.circular(AppStyles.radiusPill),
                    boxShadow: AppStyles.elevation1,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star_rounded,
                          size: 16, color: AppStyles.ink),
                      const SizedBox(width: 4),
                      Text(currentProduct?.rating.toStringAsFixed(1) ?? '0.0',
                          style: AppType.label),
                      if (reviews.isNotEmpty)
                        Text('  (${reviews.length})', style: AppType.meta),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(currentProduct?.title ?? 'Product Title',
                style: AppStyles.headLineStyle1.copyWith(fontSize: 24)),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(Money.base(_price),
                    style: AppType.price.copyWith(fontSize: 22)),
                if (_hasDiscount) ...[
                  const SizedBox(width: 8),
                  Text(Money.base(currentProduct!.originalPrice),
                      style: AppType.meta.copyWith(
                          fontSize: 14,
                          decoration: TextDecoration.lineThrough,
                          decorationColor: AppStyles.inkTertiary)),
                ],
              ],
            ),
            const DeliveryEstimateRow(),
            const SizedBox(height: 26),
            Text('Description', style: AppType.section.copyWith(fontSize: 16)),
            const SizedBox(height: 8),
            Text.rich(
              TextSpan(
                text: currentProduct?.description ?? "No description available",
                style: AppType.label.copyWith(
                    color: AppStyles.inkSecondary,
                    fontWeight: FontWeight.w400,
                    height: 1.55),
                children: [
                  TextSpan(
                    text: " Read more",
                    style: AppType.label.copyWith(
                        decoration: TextDecoration.underline),
                  ),
                ],
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            if (currentProduct?.sizes?.isNotEmpty ?? false) ...[
              const SizedBox(height: 26),
              Text('Size', style: AppType.section.copyWith(fontSize: 16)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final size in currentProduct!.sizes!)
                    _optionChip(size, size == isSelectedSize,
                        () => setState(() => isSelectedSize = size)),
                ],
              ),
            ],
            if (currentProduct?.colors?.isNotEmpty ?? false) ...[
              const SizedBox(height: 22),
              Text('Color', style: AppType.section.copyWith(fontSize: 16)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final color in currentProduct!.colors!)
                    _optionChip(color, color == isSelectedColor,
                        () => setState(() => isSelectedColor = color)),
                ],
              ),
            ],
            const SizedBox(height: 30),

            // Reviews Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Obx(
                  () => AppDoubleText(
                    bigText: "Customer Reviews (${reviews.length})",
                    section: true,
                    smallText: reviewController.hasExistingReview.value
                        ? "Update Your Review"
                        : "Write a Review",
                    func: () {
                      Get.to(
                        () => LeaveReviewPage(
                          productId: currentProduct!.id,
                          onReviewSubmitted: () =>
                              _fetchReviews(widget.productId),
                        ),
                        transition: Transition.rightToLeftWithFade,
                        duration: const Duration(milliseconds: 500),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            isLoadingReviews
                ? const Center(child: CircularProgressIndicator())
                : reviews.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          "No reviews yet. Be the first to write one!",
                          style: AppType.meta,
                        ),
                      )
                    : Column(
                        children: reviews
                            .map((review) => _buildReviewCard(review))
                            .toList(),
                      ),
            const SizedBox(height: 24),
            const AppDoubleText(bigText: 'Similar Products', section: true),
            const SizedBox(height: 14),
            isLoading ? const ProductCardShimmer() : _buildProductGrid(),
          ]),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
        decoration: const BoxDecoration(
          color: AppStyles.surface,
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(AppStyles.radiusLg)),
          boxShadow: AppStyles.elevation2,
        ),
        child: SafeArea(
          top: false,
          child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Price', style: AppType.meta),
                const SizedBox(height: 2),
                Text(Money.base(_price),
                    style: AppType.price.copyWith(fontSize: 20)),
              ],
            ),
            const Spacer(),
            // Obx: the label follows the shared cart, wherever it changes.
            Obx(() => ElevatedButton.icon(
                  onPressed: () async {
                    if (currentProduct == null || isUpdatingCart) return;

                    if ((currentProduct!.sizes?.isNotEmpty ?? false) &&
                        isSelectedSize.isEmpty) {
                      showFailureSnackbar("Please select a size");
                      return;
                    }

                    if ((currentProduct!.colors?.isNotEmpty ?? false) &&
                        isSelectedColor.isEmpty) {
                      showFailureSnackbar("Please select a color");
                      return;
                    }

                    final cartItem = CreateCartModel(
                      product: currentProduct!.id,
                      size: isSelectedSize.isNotEmpty ? isSelectedSize : null,
                      color:
                          isSelectedColor.isNotEmpty ? isSelectedColor : null,
                      quantity: 1,
                    );

                    setState(() => isUpdatingCart = true);
                    bool success = false;

                    final existing = _cartLine();
                    if (existing?.id != null) {
                      // Optimistic: the cart updates immediately.
                      success =
                          await CartController.to.removeFromCart(existing!.id!);
                      success
                          ? showSuccessSnackbar("Removed from cart!")
                          : showFailureSnackbar(
                              CartController.to.errorMessage ??
                                  "Couldn't remove from cart");
                    } else {
                      // addToCart refreshes the cart itself. Guests' carts
                      // are kept on the device, so they need the product.
                      success = await CartController.to
                          .addToCart(cartItem, product: currentProduct);
                      success
                          ? showSuccessSnackbar("Added to cart!")
                          : showFailureSnackbar(
                              CartController.to.errorMessage ??
                                  "Couldn't add to cart");
                    }

                    if (mounted) setState(() => isUpdatingCart = false);
                  },
                  icon: Icon(
                    _isInCart()
                        ? Icons.remove_shopping_cart_outlined
                        : Icons.shopping_bag_outlined,
                    size: 20,
                    color: AppStyles.ink,
                  ),
                  label: isUpdatingCart
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              color: AppStyles.ink, strokeWidth: 2),
                        )
                      : Text(
                          _isInCart() ? "Remove from cart" : "Add to cart",
                          style: AppType.label
                              .copyWith(fontSize: 15, color: AppStyles.ink),
                        ),
                ))
          ],
        ),
        ),
      ),
    );
  }

  Widget _buildReviewCard(ReviewModel review) {
    final name = review.userName ?? '';
    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppStyles.surfaceSunken,
                child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?',
                    style: AppType.label),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name.isNotEmpty ? name : 'Customer',
                        style: AppType.label),
                    Text(review.createdAt.toString().substring(0, 10),
                        style: AppType.meta.copyWith(fontSize: 11)),
                  ],
                ),
              ),
              RatingBarIndicator(
                rating: review.rating,
                itemBuilder: (context, _) =>
                    const Icon(Icons.star_rounded, color: AppStyles.ink),
                itemCount: 5,
                itemSize: 16.0,
                unratedColor: AppStyles.hairline,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(review.subject, style: AppType.titleStrong.copyWith(fontSize: 14)),
          const SizedBox(height: 4),
          Text(
            review.review,
            style: AppType.label.copyWith(
                color: AppStyles.inkSecondary,
                fontWeight: FontWeight.w400,
                height: 1.5),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          if (review.photos.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                for (final url in review.photos)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => _showReviewPhoto(url),
                      child: ClipRRect(
                        borderRadius:
                            BorderRadius.circular(AppStyles.radiusSm),
                        child: ColoredBox(
                          color: AppStyles.surfaceSunken,
                          child: RetryNetworkImage(url, width: 64, height: 64),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _showReviewPhoto(String url) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(12),
        child: Stack(
          children: [
            InteractiveViewer(
              child: Center(
                child: RetryNetworkImage(url,
                    width: double.infinity, height: 480),
              ),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: IconButton(
                tooltip: 'Close',
                color: Colors.white,
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Pill option matching the home filter chips: ink when selected.
  Widget _optionChip(String label, bool selected, VoidCallback onTap) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: () {
          if (!selected) HapticFeedback.selectionClick();
          onTap();
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 52),
          child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
          decoration: BoxDecoration(
            color: selected ? AppStyles.ink : AppStyles.surface,
            border:
                Border.all(color: selected ? AppStyles.ink : AppStyles.hairline),
            borderRadius: BorderRadius.circular(AppStyles.radiusPill),
          ),
          child: Text(label,
              textAlign: TextAlign.center,
              style: AppType.label.copyWith(
                  color: selected ? AppStyles.surface : AppStyles.ink)),
        ),
        ),
      ),
    );
  }

  String get _price =>
      currentProduct?.discountPrice ?? currentProduct?.originalPrice ?? '0';

  bool get _hasDiscount {
    final now = double.tryParse(currentProduct?.discountPrice ?? '') ?? 0;
    final was = double.tryParse(currentProduct?.originalPrice ?? '') ?? 0;
    return now > 0 && was > now;
  }

  Widget _buildThumbnail(int index) {
    final selected = index == selectedImageIndex;
    return GestureDetector(
      onTap: () => setState(() => selectedImageIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppStyles.ink : Colors.transparent,
            width: 2,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(9),
          child: RetryNetworkImage(
            imageList[index],
            width: 52,
            height: 52,
          ),
        ),
      ),
    );
  }

  Widget _buildHeroImage(String url) {
    return Heroine(
      tag: productHeroTag(widget.productId),
      motion: productHeroMotion,
      flightShuttleBuilder: productHeroShuttle,
      child: Container(
        height: 360,
        decoration: BoxDecoration(
          color: AppStyles.surfaceSunken,
          borderRadius: BorderRadius.circular(AppStyles.radiusLg),
          boxShadow: AppStyles.elevation1,
        ),
        clipBehavior: Clip.antiAlias,
        child: RetryNetworkImage(
          url,
          height: 360,
          width: double.infinity,
        ),
      ),
    );
  }

  Widget _buildProductGrid() {
    if (similarProducts.isEmpty) return const SizedBox.shrink();
    return GridView.count(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      crossAxisCount: 2,
      crossAxisSpacing: 15,
      mainAxisSpacing: 20,
      childAspectRatio: 0.76,
      children: similarProducts.map((product) {
        final imageUrl =
            (product.imageUrls != null && product.imageUrls!.isNotEmpty)
                ? product.imageUrls!.first
                : AppMedia.welcomeImage;
        return ProductCard(
          productId: product.id,
          imagePath: imageUrl,
          title: product.title ?? '',
          regularPrice: product.originalPrice,
          salePrice: product.discountPrice,
          rating: product.rating ?? 0,
          stock: product.stock,
          soldCount: product.soldCount,
          onTap: () {
            Get.to(
                () => ProductDetail(
                    productId: product.id, heroImageUrl: imageUrl),
                transition: Transition.rightToLeftWithFade,
                duration: const Duration(milliseconds: 500));
          },
        );
      }).toList(),
    );
  }
}
