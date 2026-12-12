import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../base/res/styles/app_styles.dart';
import '../../base/utils/snackbar.dart';
import '../controllers/order_controller.dart';
import '../controllers/review_controller.dart';
import '../models/order_model.dart';
import '../../base/utils/currency.dart';
import 'dart:io';

class LeaveReviewPage extends StatefulWidget {
  final int? orderId;
  final int? productId;
  final OrderProduct? product;
  final VoidCallback? onReviewSubmitted;

  /// Currency the order was paid in, for showing the item's price.
  final String? currency;

  const LeaveReviewPage({
    super.key,
    this.orderId,
    this.productId,
    this.product,
    this.onReviewSubmitted,
    this.currency,
  });

  @override
  State<LeaveReviewPage> createState() => _LeaveReviewPageState();
}

class _LeaveReviewPageState extends State<LeaveReviewPage> {
  late final ReviewController reviewController;
  OrderController? orderController;
  OrderProduct? currentProduct;
  final _formKey = GlobalKey<FormState>();
  bool _isInitialized = false;
  late final String _reviewTag = 'review-${identityHashCode(this)}';
  bool _isDisposed = false; // New flag to track disposal

  void _initializeProduct() {
    if (widget.product != null) {
      currentProduct = widget.product;
      _loadExistingReview();
    } else if (widget.orderId != null) {
      _loadProductFromOrder();
    } else if (widget.productId != null) {
      _loadExistingReview();
    } else {
      showFailureSnackbar('Product information not available');
    }
  }

  Future<void> _loadProductFromOrder() async {
    final orderId = widget.orderId;
    if (orderId == null || orderController == null) return;
    final order = orderController!.getOrderById(orderId) ??
        await orderController!.fetchOrder(orderId);
    if (!mounted) return;
    final product = widget.productId == null
        ? order?.orderProducts.firstOrNull
        : order?.orderProducts
            .firstWhereOrNull((item) => item.id == widget.productId);
    if (product != null) {
      setState(() => currentProduct = product);
      _loadExistingReview();
    }
  }

  void _loadExistingReview() {
    final productId = currentProduct?.id ?? widget.productId;
    if (productId != null) {
      reviewController.loadExistingReview(productId);
    } else {
      showFailureSnackbar('Product ID not available');
    }
  }

  Future<void> _submitReview() async {
    if (!_formKey.currentState!.validate()) return;

    final productId = currentProduct?.id ?? widget.productId;
    if (productId == null) {
      showFailureSnackbar('Product information not available');
      return;
    }

    final success = await reviewController.submitReview(productId);
    if (success) {
      if (!mounted) return;
      widget.onReviewSubmitted?.call();
      Navigator.of(context).pop(true);
    }
  }

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _initializeProduct();
  }

  void _initializeControllers() {
    try {
      reviewController = Get.put(ReviewController(), tag: _reviewTag);
      if (widget.orderId != null) {
        try {
          orderController = Get.find<OrderController>();
          print('Found existing OrderController');
        } catch (e) {
          print('OrderController not found, creating new one: $e');
          orderController = Get.put(OrderController(), permanent: false);
        }
      }
      _isInitialized = true;
    } catch (e) {
      print('Error initializing controllers: $e');
      _isInitialized = false;
    }
  }

  void _safeNavigateBack() {
    try {
      // Do not delete ReviewController here; let dispose handle it
      Get.back();
    } catch (e) {
      print('Error navigating back: $e');
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  void dispose() {
    try {
      // Only delete if no other widgets depend on it
      if (Get.isRegistered<ReviewController>(tag: _reviewTag)) {
        Get.delete<ReviewController>(tag: _reviewTag, force: true);
      }
    } catch (e) {
      print('Error disposing controllers: $e');
    }
    _isDisposed = true; // Mark as disposed
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Scaffold(
        appBar: AppBar(
          title: Text("Leave Review"),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: AppStyles.ink),
            onPressed: _safeNavigateBack,
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                'Initializing...',
                style: AppStyles.textStyle,
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: GetX<ReviewController>(
          init: reviewController,
          tag: _reviewTag,
          builder: (controller) => Text(
            controller.hasExistingReview.value
                ? "Update Review"
                : "Leave Review",
            style: AppStyles.headLineStyle2,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: AppStyles.ink),
          onPressed: _safeNavigateBack,
        ),
      ),
      backgroundColor: AppStyles.bgColor,
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20.0),
        child: GetX<ReviewController>(
          init: reviewController,
          tag: _reviewTag,
          builder: (controller) {
            if (_isDisposed)
              return const SizedBox
                  .shrink(); // Prevent UI updates after disposal
            return Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed:
                        controller.isLoading.value ? null : _safeNavigateBack,
                    child: Text(
                      'Cancel',
                      style: AppStyles.headLineStyle3
                          .copyWith(color: AppStyles.ink),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed:
                        controller.isLoading.value ? null : _submitReview,
                    child: controller.isLoading.value
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                color: AppStyles.ink, strokeWidth: 2),
                          )
                        : Text(
                            controller.hasExistingReview.value
                                ? "Update"
                                : "Submit",
                            style: AppStyles.headLineStyle3
                                .copyWith(color: AppStyles.ink),
                          ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      body: GetX<ReviewController>(
        init: reviewController,
        tag: _reviewTag,
        builder: (controller) {
          if (_isDisposed)
            return const SizedBox.shrink(); // Prevent UI updates after disposal
          if (controller.isLoading.value &&
              !controller.hasExistingReview.value) {
            return Center(
              child: CircularProgressIndicator(),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (currentProduct != null) _buildProductInfo(),
                  if (currentProduct == null && widget.productId != null)
                    _buildGenericProductInfo(),
                  if (currentProduct == null && widget.productId == null)
                    _buildErrorState(),
                  if (currentProduct != null || widget.productId != null) ...[
                    Divider(
                        color: AppStyles.whiteSmokeColor.withOpacity(0.2),
                        height: 32),
                    Center(
                      child: Text(
                        controller.hasExistingReview.value
                            ? "Update your review"
                            : "How is your order?",
                        style: AppStyles.headLineStyle1,
                      ),
                    ),
                    Divider(
                        color: AppStyles.whiteSmokeColor.withOpacity(0.2),
                        height: 32),
                    const SizedBox(height: 8),
                    Text(
                      "Your overall rating",
                      style: AppStyles.headLineStyle4
                          .copyWith(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: RatingBar.builder(
                        initialRating: controller.rating.value,
                        minRating: 1,
                        direction: Axis.horizontal,
                        allowHalfRating: false,
                        itemCount: 5,
                        unratedColor: AppStyles.hairline,
                        itemBuilder: (context, _) =>
                            const Icon(Icons.star_rounded, color: AppStyles.ink),
                        onRatingUpdate: (rating) {
                          controller.updateRating(rating);
                        },
                      ),
                    ),
                    Divider(
                        color: AppStyles.whiteSmokeColor.withOpacity(0.2),
                        height: 32),
                    _buildReviewForm(controller),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildReviewForm(ReviewController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Review Subject',
          style: AppStyles.headLineStyle4.copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller.subjectController,
          decoration: InputDecoration(
            hintText: 'Enter review subject (e.g., "Great product!")',
            filled: true,
            fillColor: AppStyles.surfaceSunken,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppStyles.radiusMd),
              borderSide: BorderSide.none,
            ),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter a subject for your review';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        Text(
          'Detailed Review',
          style: AppStyles.headLineStyle4.copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller.reviewController,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'Tell others about your experience with this product...',
            filled: true,
            fillColor: AppStyles.surfaceSunken,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppStyles.radiusMd),
              borderSide: BorderSide.none,
            ),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter your detailed review';
            }
            if (value.trim().length < 10) {
              return 'Review must be at least 10 characters long';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        Text(
          'Photos (optional, up to ${ReviewController.maxPhotos})',
          style: AppStyles.headLineStyle4.copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final photo in controller.photos)
              Stack(
                clipBehavior: Clip.none,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppStyles.radiusSm),
                    child: Image.file(File(photo.path),
                        width: 76, height: 76, fit: BoxFit.cover),
                  ),
                  Positioned(
                    top: -8,
                    right: -8,
                    child: IconButton.filled(
                      iconSize: 14,
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Remove photo',
                      onPressed: () => controller.removePhoto(photo),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ),
                ],
              ),
            if (controller.photos.length < ReviewController.maxPhotos)
              InkWell(
                borderRadius: BorderRadius.circular(AppStyles.radiusSm),
                onTap: controller.pickPhotos,
                child: Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: AppStyles.surfaceSunken,
                    borderRadius: BorderRadius.circular(AppStyles.radiusSm),
                  ),
                  child: const Icon(Icons.add_a_photo_outlined,
                      color: AppStyles.ink),
                ),
              ),
          ],
        ),
        if (controller.hasExistingReview.value &&
            (controller.existingReview.value?.photos.isNotEmpty ?? false))
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              controller.photos.isEmpty
                  ? 'Your earlier photos stay unless you add new ones.'
                  : 'New photos will replace your earlier ones.',
              style: AppType.meta,
            ),
          ),
        if (controller.hasExistingReview.value)
          Container(
            margin: const EdgeInsets.only(top: 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppStyles.radiusSm),
              border: Border.all(color: Colors.blue.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.blue),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'You have already reviewed this product. Your changes will update your existing review.',
                    style: AppStyles.textStyle.copyWith(
                      color: Colors.blue.shade700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildProductInfo() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppStyles.radiusMd),
          child: currentProduct!.imageUrls.isNotEmpty
              ? Image.network(
                  currentProduct!.imageUrls.first,
                  width: 100,
                  height: 100,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 100,
                      height: 100,
                      color: AppStyles.surfaceSunken,
                      child: const Icon(Icons.image_not_supported,
                          color: AppStyles.inkTertiary),
                    );
                  },
                )
              : Container(
                  width: 100,
                  height: 100,
                  color: AppStyles.surfaceSunken,
                  child: const Icon(Icons.image, color: AppStyles.inkTertiary),
                ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                currentProduct!.title ?? 'Unknown Product',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Size: ${currentProduct!.sizes.isNotEmpty ? currentProduct!.sizes.first : 'N/A'} | Qty: ${currentProduct!.quantity ?? 0}pcs',
                style: TextStyle(color: AppStyles.inkSecondary),
              ),
              const SizedBox(height: 4),
              Text(
                Money.local(currentProduct!.discountPrice,
                    currency: widget.currency),
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGenericProductInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppStyles.surfaceSunken,
        borderRadius: BorderRadius.circular(AppStyles.radiusMd),
      ),
      child: Row(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppStyles.hairline,
              borderRadius: BorderRadius.circular(AppStyles.radiusMd),
            ),
            child: const Icon(Icons.shopping_bag, color: AppStyles.inkTertiary, size: 40),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Product Review',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Share your experience with this product',
                  style: TextStyle(color: AppStyles.inkSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: AppStyles.danger.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppStyles.radiusMd),
        border: Border.all(color: AppStyles.danger.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            color: AppStyles.danger,
            size: 40,
          ),
          const SizedBox(height: 16),
          Text(
            'Unable to Load Product Information',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppStyles.danger,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'We couldn’t load the product details needed to leave a review. Please try again or go back.',
            style: AppStyles.textStyle.copyWith(
              color: AppStyles.inkSecondary,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton(
                onPressed: _safeNavigateBack,
                child: Text(
                  'Go Back',
                  style: AppStyles.headLineStyle3.copyWith(
                    color: AppStyles.ink,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _isInitialized = false; // Reset initialization state
                  });
                  setState(() => _isInitialized = true);
                  _initializeProduct(); // Retry product initialization
                },
                child: Text(
                  'Retry',
                  style: AppStyles.headLineStyle3.copyWith(
                    color: AppStyles.ink,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
