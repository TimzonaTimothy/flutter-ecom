import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../base/res/media.dart';
import '../../base/res/styles/app_styles.dart';
import '../../base/utils/my_request.dart';
import '../../base/widgets/filter_card.dart';
import '../../base/widgets/product_card.dart';
import '../../base/widgets/product_shimmer.dart';
import '../models/audience_filter.dart';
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
  String _audience = AudienceFilter.all;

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
        title: Text(widget.category.title),
      ),
      body: RefreshIndicator(
        color: AppStyles.ink,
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

    // Same "who is it for" chips as Home and Wishlist, shown only when they
    // would narrow this category.
    final filters = AudienceFilter.availableOptions(
        products, (ProductModel p) => p.productType);
    final audience =
        filters.contains(_audience) ? _audience : AudienceFilter.all;
    final visible = AudienceFilter.apply(
        products, audience, (ProductModel p) => p.productType);

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        if (filters.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: FilterChipsRow(
                filters: filters,
                selectedIndex: filters.indexOf(audience),
                onSelected: (index) =>
                    setState(() => _audience = filters[index]),
              ),
            ),
          ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
            child: Text(
              _resultLabel(visible.length, audience),
              style: AppType.label.copyWith(color: AppStyles.inkSecondary),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 15,
              mainAxisSpacing: 20,
              childAspectRatio: 0.76,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) => _productCard(visible[index]),
              childCount: visible.length,
            ),
          ),
        ),
      ],
    );
  }

  String _resultLabel(int count, String audience) {
    final items = count == 1 ? '1 item' : '$count items';
    switch (audience) {
      case AudienceFilter.men:
        return '$items for men, including unisex';
      case AudienceFilter.women:
        return '$items for women, including unisex';
      case AudienceFilter.unisex:
        return '$items, unisex only';
      default:
        return items;
    }
  }

  Widget _productCard(ProductModel product) {
    final imageUrl =
        (product.imageUrls != null && product.imageUrls!.isNotEmpty)
            ? product.imageUrls!.first
            : AppMedia.welcomeImage;

    return ProductCard(
      productId: product.id,
      imagePath: imageUrl,
      title: product.title,
      regularPrice: product.originalPrice,
      salePrice: product.discountPrice,
      rating: product.rating,
      stock: product.stock,
      soldCount: product.soldCount,
      onTap: () => Get.to(
        () => ProductDetail(productId: product.id, heroImageUrl: imageUrl),
        transition: Transition.rightToLeftWithFade,
        duration: const Duration(milliseconds: 500),
      ),
    );
  }

  // Scrollable so pull-to-refresh still works on empty/error states.
  Widget _message(
      {required IconData icon, required String text, Widget? action}) {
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
