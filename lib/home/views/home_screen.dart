import 'package:fluentui_icons/fluentui_icons.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import '../../base/res/media.dart';
import '../../base/res/styles/app_styles.dart';
import '../../base/widgets/app_badge.dart';
import '../../base/widgets/category_scroller.dart';
import '../../base/widgets/category_shimmer.dart';
import '../../base/widgets/filter_card.dart';
import '../../base/widgets/image_sliders.dart';
import '../../base/widgets/product_card.dart';
import '../../base/widgets/product_shimmer.dart';
import '../../cart/controllers/address_controller.dart';
import '../../notification/controllers/notification_controller.dart';
import '../../notification/views/notification_screen.dart';
import '../../products/controllers/category_controller.dart';
import '../../products/controllers/product_controller.dart';
import '../../products/models/product_model.dart';
import '../../products/views/category_list.dart';
import '../../products/views/product_detail.dart';
import '../../products/views/product_filter.dart';
import '../../products/views/product_list_by_category.dart';
import '../../wishlist/controllers/wishlist_controller.dart';
import 'location_screen.dart';
import '../../products/views/product_search_screen.dart';
import '../../base/utils/snackbar.dart';
import '../../auth/service/auth_gate.dart';
import '../../products/service/recently_viewed.dart';
import '../../base/utils/currency.dart';
import '../../base/widgets/retry_network_image.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isLoading = true;
  late final CategoryController categoryController;
  late final ProductsController productsController;
  late WishlistController wishlistController;
  late final NotificationController notificationController;
  late final AddressController addressController;

  int selectedFilterIndex = 0;

  // Order must match the filter indexes in ProductsController.applyFilter.
  final List<String> filters = [
    'All',
    'Newest',
    'Popular',
    'Men',
    'Women',
    'Unisex'
  ];

  @override
  void initState() {
    super.initState();
    if (!Get.isRegistered<CategoryController>()) {
      Get.put(CategoryController());
    }
    if (!Get.isRegistered<ProductsController>()) {
      Get.put(ProductsController());
    }
    if (!Get.isRegistered<WishlistController>()) {
      Get.put(WishlistController());
    }

    if (!Get.isRegistered<NotificationController>()) {
      Get.put(NotificationController(), permanent: true);
    }
    if (!Get.isRegistered<AddressController>()) {
      Get.put(AddressController(), permanent: true);
    }
    wishlistController = Get.find<WishlistController>();

    categoryController = Get.find<CategoryController>();
    productsController = Get.find<ProductsController>();
    notificationController = Get.find<NotificationController>();

    addressController = Get.find<AddressController>();

    // Simulate a delay like fetching from API
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    });
  }

  Future<void> _onRefresh() async {
    try {
      // Reset loading state
      setState(() {
        isLoading = true;
      });

      // Refresh all controllers' data
      await Future.wait([
        categoryController.fetchCategories(),
        productsController.refreshProducts(),
        wishlistController.fetchWishlist(),
        notificationController.fetchNotifications(),
        addressController.fetchAddresses(),
      ]);

      // Update UI after refresh
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      showFailureSnackbar("Couldn't refresh. Pull down to try again.");
      debugPrint('Failed to refresh data: $e');
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  static const _slideCopy = {
    'jackets': ('New season', 'Layer up for\nthe cold', 'Shop jackets'),
    'sneakers': ('Street ready', 'Fresh pairs,\nevery week', 'Shop sneakers'),
    'watch': ('Timeless', 'Details that\nkeep time', 'Shop watches'),
    't-shirts': ('Everyday', 'The perfect\nbasic tee', 'Shop tees'),
    'pants': ('Tailored', 'A better fit\nstarts here', 'Shop pants'),
    'glasses': ('See clearly', 'Frames with\npersonality', 'Shop glasses'),
  };

  void _openCategory(int id, String title) {
    Get.to(
      () => ProductListByCategory(
          category: CategoryProductModel(id: id, title: title)),
      transition: Transition.rightToLeftWithFade,
      duration: const Duration(milliseconds: 500),
    );
  }

  /// Up to three editorial slides built from real categories, each shown
  /// with one of its own product photos.
  List<HeroSlide> _heroSlides() {
    final slides = <HeroSlide>[];
    for (final category in categoryController.categories) {
      final key = category.slug.toLowerCase();
      final product = productsController.products.firstWhereOrNull((p) =>
          p.category.id == category.id && (p.imageUrls?.isNotEmpty ?? false));
      final image = product?.imageUrls!.first ?? category.image;
      if (image.isEmpty) continue;
      final copy = _slideCopy[key] ??
          ('Featured', category.title, 'Shop ${category.title.toLowerCase()}');
      slides.add(HeroSlide(
        imageUrl: image,
        eyebrow: copy.$1,
        headline: copy.$2,
        cta: copy.$3,
        onTap: () => _openCategory(category.id, category.title),
      ));
      if (slides.length == 3) break;
    }
    return slides;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        automaticallyImplyLeading: false,
        backgroundColor: AppStyles.bgColor,
        toolbarHeight: 72,
        titleSpacing: 20,
        title: Semantics(
          button: true,
          label: 'Change delivery location',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => AuthGate.require(
              title: 'Sign in to set a delivery address',
              message: 'Addresses are saved to your account for checkout.',
              then: () async => Get.to(
                const LocationScreen(),
                transition: Transition.rightToLeftWithFade,
                duration: const Duration(milliseconds: 500),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Deliver to', style: AppType.meta),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(FluentSystemIcons.ic_fluent_location_regular,
                        size: 18, color: AppStyles.ink),
                    const SizedBox(width: 4),
                    Flexible(
                      child: GetX<AddressController>(
                        init: AddressController.to,
                        builder: (controller) {
                          final address =
                              controller.selectedAddress.value?.address;
                          return Text(
                            address ?? 'Choose a location',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppType.titleStrong,
                          );
                        },
                      ),
                    ),
                    const Icon(Icons.keyboard_arrow_down_rounded,
                        size: 20, color: AppStyles.inkSecondary),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          Semantics(
            button: true,
            label: 'Notifications',
            child: GestureDetector(
              onTap: () => AuthGate.require(
                title: 'Sign in to see your notifications',
                message: 'Order updates, price drops and offers show up here.',
                then: () async => Get.to(
                  () => NotificationScreen(),
                  transition: Transition.rightToLeftWithFade,
                  duration: const Duration(milliseconds: 500),
                ),
              ),
              child: Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppStyles.surface,
                  boxShadow: AppStyles.elevation1,
                ),
                alignment: Alignment.center,
                child: Obx(() => AppBadge(
                      count: notificationController.unreadCount.value,
                      child: const Icon(
                        FluentSystemIcons.ic_fluent_alert_regular,
                        size: 22,
                        color: AppStyles.ink,
                      ),
                    )),
              ),
            ),
          ),
          const SizedBox(width: 20),
        ],
      ),
      backgroundColor: AppStyles.bgColor,
      body: RefreshIndicator(
        color: AppStyles.ink,
        backgroundColor: AppStyles.surface,
        onRefresh: _onRefresh,
        // Load the next page when the shopper nears the end of the feed.
        child: NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification.metrics.extentAfter < 800) {
              productsController.loadMore();
            }
            return false;
          },
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.only(top: 8),
                sliver: SliverList.list(children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _SearchField(
                      onSearch: () => Get.to(
                        SearchScreen(),
                        transition: Transition.rightToLeftWithFade,
                        duration: const Duration(milliseconds: 500),
                      ),
                      onFilter: () => Get.to(
                        const FilterScreen(),
                        transition: Transition.rightToLeftWithFade,
                        duration: const Duration(milliseconds: 500),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Obx(() {
                      final loading = categoryController.isLoading.value ||
                          productsController.isLoad.value;
                      final slides =
                          loading ? const <HeroSlide>[] : _heroSlides();
                      if (slides.isEmpty) return const _HeroPlaceholder();
                      return ImageSliders(slides: slides);
                    }),
                  ),
                  const SizedBox(height: 32),
                  _SectionHeader(
                    title: 'Shop by category',
                    onSeeAll: () => Get.to(
                      () => const CategoryList(),
                      transition: Transition.rightToLeftWithFade,
                      duration: const Duration(milliseconds: 500),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Obx(() {
                    if (categoryController.isLoading.value) {
                      return const CategoryShimmer();
                    }
                    final categories = categoryController.categories;
                    return CategoryScroller(
                      items: [
                        for (final c in categories)
                          {'label': c.title, 'slug': c.slug, 'image': c.image},
                      ],
                      onTap: (label) {
                        final c = categories
                            .firstWhereOrNull((c) => c.title == label);
                        if (c != null) _openCategory(c.id, c.title);
                      },
                    );
                  }),
                  const _RecentlyViewedRow(),
                  const SizedBox(height: 28),
                  const _SectionHeader(title: 'Explore'),
                  const SizedBox(height: 14),
                  Obx(() => FilterChipsRow(
                        filters: filters,
                        selectedIndex:
                            productsController.selectedFilterIndex.value,
                        onSelected: productsController.applyFilter,
                      )),
                  const SizedBox(height: 18),
                ]),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: _buildProductGrid(),
              ),
              SliverToBoxAdapter(child: _buildFeedFooter()),
            ],
          ),
        ),
      ),
    );
  }

  /// Under the grid: a spinner while the next page loads, a retry if it
  /// failed, and a clear end once everything has been shown.
  Widget _buildFeedFooter() {
    return Obx(() {
      final c = productsController;
      if (c.isLoad.value || c.products.isEmpty) {
        return const SizedBox(height: 28);
      }
      Widget child;
      if (c.isLoadingMore.value) {
        child = const SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2.4),
        );
      } else if (c.loadFailed.value) {
        child = TextButton.icon(
          onPressed: c.loadMore,
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: const Text("Couldn't load more. Tap to retry"),
        );
      } else if (!c.hasMore.value) {
        child = Text("You've seen it all. Pull down for a fresh mix",
            style: AppType.meta, textAlign: TextAlign.center);
      } else {
        child = const SizedBox(height: 24);
      }
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Center(child: child),
      );
    });
  }

  Widget _buildProductGrid() {
    return Obx(() {
      if (productsController.isLoad.value) {
        return const SliverToBoxAdapter(child: ProductCardShimmer());
      }

      final filteredProducts = productsController.filteredProducts;

      if (filteredProducts.isEmpty && productsController.loadFailed.value) {
        return SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Column(
              children: [
                Text("Couldn't load products", style: AppType.titleStrong),
                TextButton(
                  onPressed: productsController.getProduct,
                  child: const Text('Try again'),
                ),
              ],
            ),
          ),
        );
      }

      if (filteredProducts.isEmpty) {
        return SliverToBoxAdapter(
            child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppStyles.surface,
                  borderRadius: BorderRadius.circular(AppStyles.radiusMd),
                  boxShadow: AppStyles.elevation1,
                ),
                child: const Icon(Icons.shopping_bag_outlined,
                    size: 28, color: AppStyles.inkSecondary),
              ),
              const SizedBox(height: 16),
              Text('No products found', style: AppType.titleStrong),
              const SizedBox(height: 6),
              Text(
                productsController.getFilterDescription(),
                style: AppType.meta,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ));
      }

      return SliverLayoutBuilder(builder: (context, constraints) {
        const spacing = 14.0;
        final cellWidth = (constraints.crossAxisExtent - spacing) / 2;
        return SliverGrid.builder(
          itemCount: filteredProducts.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: spacing,
            mainAxisSpacing: 16,
            mainAxisExtent: ProductCard.extentFor(
                cellWidth, MediaQuery.textScalerOf(context)),
          ),
          itemBuilder: (context, index) {
            final product = filteredProducts[index];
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
              onTap: () {
                Get.to(
                  () => ProductDetail(
                      productId: product.id, heroImageUrl: imageUrl),
                  transition: Transition.rightToLeftWithFade,
                  duration: const Duration(milliseconds: 800),
                );
              },
            );
          },
        );
      });
    });
  }
}

/// Search and filter as one control: a single rounded field with the
/// filter as a ghost action inside it.
class _SearchField extends StatelessWidget {
  const _SearchField({required this.onSearch, required this.onFilter});

  final VoidCallback onSearch;
  final VoidCallback onFilter;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: AppStyles.surface,
        borderRadius: BorderRadius.circular(AppStyles.radiusMd),
        boxShadow: AppStyles.elevation1,
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              label: 'Search products',
              excludeSemantics: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onSearch,
                child: Row(
                  children: [
                    const SizedBox(width: 16),
                    const Icon(FluentSystemIcons.ic_fluent_search_regular,
                        size: 20, color: AppStyles.inkSecondary),
                    const SizedBox(width: 10),
                    Text('Search products',
                        style: AppType.label.copyWith(
                            color: AppStyles.inkTertiary,
                            fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            ),
          ),
          Container(width: 1, height: 24, color: AppStyles.hairline),
          Semantics(
            button: true,
            label: 'Filters',
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onFilter,
              child: const SizedBox(
                width: 54,
                height: 52,
                child: Icon(FluentSystemIcons.ic_fluent_filter_regular,
                    size: 20, color: AppStyles.ink),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.onSeeAll});

  final String title;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(child: Text(title, style: AppType.section)),
          if (onSeeAll != null)
            Semantics(
              button: true,
              label: 'See all ${title.toLowerCase()}',
              excludeSemantics: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onSeeAll,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Text('See all',
                          style: AppType.label
                              .copyWith(color: AppStyles.inkSecondary)),
                      const Icon(Icons.chevron_right_rounded,
                          size: 18, color: AppStyles.inkSecondary),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HeroPlaceholder extends StatelessWidget {
  const _HeroPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppStyles.surfaceSunken,
      highlightColor: AppStyles.surface,
      child: Container(
        height: 196,
        decoration: BoxDecoration(
          color: AppStyles.surfaceSunken,
          borderRadius: BorderRadius.circular(AppStyles.radiusLg),
        ),
      ),
    );
  }
}


/// Products the shopper opened recently, so they can get back to them.
class _RecentlyViewedRow extends StatefulWidget {
  const _RecentlyViewedRow();

  @override
  State<_RecentlyViewedRow> createState() => _RecentlyViewedRowState();
}

class _RecentlyViewedRowState extends State<_RecentlyViewedRow> {
  @override
  void initState() {
    super.initState();
    RecentlyViewed.load();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final items = RecentlyViewed.items.toList();
      if (items.isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(top: 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                      child: Text('Recently viewed', style: AppType.section)),
                  TextButton(
                    onPressed: RecentlyViewed.clear,
                    child: Text('Clear',
                        style: AppType.label
                            .copyWith(color: AppStyles.inkSecondary)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 168,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final product = items[index];
                  final image = (product.imageUrls?.isNotEmpty ?? false)
                      ? product.imageUrls!.first
                      : AppMedia.welcomeImage;
                  return GestureDetector(
                    onTap: () => Get.to(
                      () => ProductDetail(
                          productId: product.id, heroImageUrl: image),
                      transition: Transition.rightToLeftWithFade,
                      duration: const Duration(milliseconds: 500),
                    ),
                    child: SizedBox(
                      width: 112,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius:
                                BorderRadius.circular(AppStyles.radiusMd),
                            child: ColoredBox(
                              color: AppStyles.surfaceSunken,
                              child: RetryNetworkImage(image,
                                  width: 112, height: 112),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(product.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppType.meta),
                          Text(
                            Money.base(product.discountPrice ??
                                product.originalPrice),
                            style: AppType.label,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      );
    });
  }
}
