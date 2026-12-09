import 'dart:convert';

import 'package:ecom_app/base/res/media.dart';
import 'package:ecom_app/base/utils/snackbar.dart';
import 'package:ecom_app/base/widgets/app_double_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:get/get.dart';
import 'package:heroine/heroine.dart';

import '../../base/res/styles/app_styles.dart';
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
          backgroundColor: AppStyles.bgColor,
          elevation: 0,
          title: Text("Product Details", style: AppStyles.headLineStyle2),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Get.back(),
          ),
        ),
        body: widget.heroImageUrl == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.only(left: 16, right: 16, bottom: 20),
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
          backgroundColor: AppStyles.bgColor,
          elevation: 0,
          title: Text("Product Details", style: AppStyles.headLineStyle2),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Get.back(),
          ),
        ),
        body: const Center(
          child: Text('Product not found'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppStyles.bgColor,
      appBar: AppBar(
        backgroundColor: AppStyles.bgColor,
        elevation: 0,
        title: Text("Product Details", style: AppStyles.headLineStyle2),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Get.back();
          },
        ),
        actions: [
          GetBuilder<WishlistController>(
            builder: (wishlistController) {
              final isFavorite =
                  wishlistController.isFavorite(currentProduct!.id);
              return IconButton(
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? AppStyles.primaryColor : Colors.black,
                ),
                onPressed: () {
                  wishlistController.toggleWishlist(currentProduct!.id);
                },
              );
            },
          ),
        ],
      ),
      body: ListView(
          padding: const EdgeInsets.only(left: 16, right: 16, bottom: 20),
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
                    bottom: 10,
                    left: 10,
                    right: 10,
                    // Center + a horizontal scroll view: the strip shrinks to
                    // fit its thumbnails and only scrolls when they overflow.
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: AppStyles.whiteColor,
                          borderRadius: BorderRadius.circular(10),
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
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                    '${currentProduct?.category.title ?? 'Category'} / ${currentProduct?.brand.title ?? 'Brand'}',
                    style: TextStyle(color: AppStyles.greColor)),
                const Spacer(),
                Icon(Icons.star, color: AppStyles.primaryColor, size: 20),
                const SizedBox(width: 4),
                Text(currentProduct?.rating.toStringAsFixed(1) ?? '0.0',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 10),
            Text(currentProduct?.title ?? 'Product Title',
                style: AppStyles.headLineStyle2
                    .copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text("Product Details",
                style: AppStyles.headLineStyle2
                    .copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text.rich(
              TextSpan(
                text: currentProduct?.description ?? "No description available",
                style: AppStyles.textStyle,
                children: [
                  TextSpan(
                    text: "Read more",
                    style: TextStyle(
                        decoration: TextDecoration.underline,
                        color: AppStyles.primaryColor),
                  ),
                ],
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 20),
            const Text("Select Size",
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10.0,
              children: (currentProduct?.sizes ?? []).map((size) {
                final isSelected = size == isSelectedSize;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      isSelectedSize = size;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? AppStyles.primaryColor : Colors.white,
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      size,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.black,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            const Text("Select Color",
                style: TextStyle(fontWeight: FontWeight.w600)),
            Wrap(
              spacing: 10,
              runSpacing: 10.0,
              children: (currentProduct?.colors ?? []).map((color) {
                final isSelected = color == isSelectedColor;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      isSelectedColor = color;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? AppStyles.primaryColor : Colors.white,
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      color,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.black,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Reviews Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Obx(
                  () => AppDoubleText(
                    bigText: "Customer Reviews (${reviews.length})",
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
            const SizedBox(height: 10),
            isLoadingReviews
                ? const Center(child: CircularProgressIndicator())
                : reviews.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          "No reviews yet. Be the first to write one!",
                          style:
                              AppStyles.textStyle.copyWith(color: Colors.grey),
                        ),
                      )
                    : Column(
                        children: reviews
                            .map((review) => _buildReviewCard(review))
                            .toList(),
                      ),
            const SizedBox(height: 20),
            const AppDoubleText(bigText: 'Similar Products'),
            const SizedBox(height: 10),
            isLoading ? const ProductCardShimmer() : _buildProductGrid(),
          ]),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: AppStyles.bgColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              offset: const Offset(0, -2),
              blurRadius: 6,
            )
          ],
        ),
        child: Row(
          children: [
            Row(
              children: [
                Text(
                  "Total ",
                  style: AppStyles.headLineStyle3.copyWith(
                      fontWeight: FontWeight.w900,
                      color: AppStyles.whiteSmokeColor),
                ),
                Text('\$${currentProduct?.originalPrice ?? '0'}',
                    style: AppStyles.headLineStyle3.copyWith(
                      fontWeight: FontWeight.w900,
                    )),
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
                      // addToCart refreshes the cart itself.
                      success = await CartController.to.addToCart(cartItem);
                      success
                          ? showSuccessSnackbar("Added to cart!")
                          : showFailureSnackbar(
                              CartController.to.errorMessage ??
                                  "Couldn't add to cart");
                    }

                    if (mounted) setState(() => isUpdatingCart = false);
                  },
                  icon: Icon(
                    Icons.shopping_bag_outlined,
                    color: AppStyles.whiteColor,
                  ),
                  label: isUpdatingCart
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : Text(
                          _isInCart() ? "Remove from Cart" : "Add to Cart",
                          style: AppStyles.headLineStyle3
                              .copyWith(color: AppStyles.whiteColor),
                        ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppStyles.primaryColor,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ))
          ],
        ),
      ),
    );
  }

  Widget _buildReviewCard(ReviewModel review) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (review.userName case final name? when name.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor:
                        AppStyles.primaryColor.withValues(alpha: .2),
                    child: Text(name[0].toUpperCase(),
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 8),
                  Text(name,
                      style: AppStyles.textStyle
                          .copyWith(fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: Text(review.subject, style: AppStyles.textStyle)),
              RatingBarIndicator(
                rating: review.rating,
                itemBuilder: (context, _) => const Icon(
                  Icons.star,
                  color: Colors.amber,
                ),
                itemCount: 5,
                itemSize: 20.0,
                unratedColor: Colors.grey.shade300,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            review.review,
            style: AppStyles.textStyle.copyWith(color: Colors.grey[600]),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Text(
            'Reviewed on ${review.createdAt.toString().substring(0, 10)}',
            style: AppStyles.textStyle.copyWith(
              color: AppStyles.greColor,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThumbnail(int index) {
    final selected = index == selectedImageIndex;
    return GestureDetector(
      onTap: () => setState(() => selectedImageIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? AppStyles.primaryColor : Colors.transparent,
            width: 2,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: RetryNetworkImage(
          url,
          height: 300,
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
          price: product.originalPrice ?? '0',
          rating: product.rating ?? 0,
          oldPrice: product.discountPrice ?? '0',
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
