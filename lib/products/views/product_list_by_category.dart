import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../base/res/media.dart';
import '../../base/res/styles/app_styles.dart';
import '../../base/utils/my_request.dart';
import '../../base/widgets/product_card.dart';
import '../../base/widgets/product_shimmer.dart';
import '../models/product_model.dart';
import 'product_detail.dart';

/// All products in one category, loaded from the API.
///
/// This used to filter the home screen's product list, which only holds the
/// first 20 (random) products, so each category showed just 2–3 items.
class ProductListByCategory extends StatefulWidget {
  final CategoryProductModel category;

  const ProductListByCategory({super.key, required this.category});

  @override
  State<ProductListByCategory> createState() => _ProductListByCategoryState();
}

class _ProductListByCategoryState extends State<ProductListByCategory> {
  List<ProductModel>? _products;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final body = await MyRequest(
        'products/category/?category=${widget.category.id}',
        {},
        false,
      ).getApi();
      if (body == null) throw Exception('No response');
      final list = (jsonDecode(body) as List)
          .map((json) => ProductModel.fromJson(json as Map<String, dynamic>))
          .toList();
      if (mounted) setState(() => _products = list);
    } catch (e) {
      debugPrint('Failed to load category ${widget.category.id}: $e');
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyles.bgColor,
      appBar: AppBar(
        backgroundColor: AppStyles.bgColor,
        elevation: 0,
        title: Text(widget.category.title, style: AppStyles.headLineStyle2),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Get.back(),
        ),
      ),
      body: RefreshIndicator(
        color: AppStyles.primaryColor,
        onRefresh: _load,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    final products = _products;

    if (products == null && _failed) {
      return _message(
        icon: Icons.wifi_off_rounded,
        text: "Couldn't load products",
        action: TextButton(onPressed: _load, child: const Text('Try again')),
      );
    }
    if (products == null) {
      return ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        children: const [ProductCardShimmer()],
      );
    }
    if (products.isEmpty) {
      return _message(
        icon: Icons.shopping_bag_outlined,
        text: 'No products in this category',
      );
    }

    return GridView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 15,
        mainAxisSpacing: 20,
        childAspectRatio: 0.76,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        final imageUrl =
            (product.imageUrls != null && product.imageUrls!.isNotEmpty)
                ? product.imageUrls!.first
                : AppMedia.welcomeImage;

        return ProductCard(
          productId: product.id,
          imagePath: imageUrl,
          title: product.title,
          price: product.originalPrice ?? '0',
          rating: product.rating,
          oldPrice: product.discountPrice ?? '0',
          onTap: () => Get.to(
            () => ProductDetail(productId: product.id, heroImageUrl: imageUrl),
            transition: Transition.rightToLeftWithFade,
            duration: const Duration(milliseconds: 500),
          ),
        );
      },
    );
  }

  // Scrollable so pull-to-refresh still works on empty/error states.
  Widget _message({required IconData icon, required String text, Widget? action}) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 160),
        Icon(icon, size: 64, color: AppStyles.whiteSmokeColor),
        const SizedBox(height: 16),
        Center(
          child: Text(
            text,
            style: AppStyles.textStyle
                .copyWith(color: AppStyles.whiteSmokeColor, fontSize: 16),
          ),
        ),
        if (action != null) Center(child: action),
      ],
    );
  }
}
