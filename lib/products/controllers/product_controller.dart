import 'dart:convert';
import 'dart:math';

import 'package:ecom_app/base/utils/my_request.dart';
import 'package:get/get.dart';

import '../service/product_service.dart';
import '../models/product_model.dart';

/// The home "Explore" feed: loads one page at a time as the shopper scrolls.
///
/// Filters (Newest, Popular, Men…) run on the server so every page respects
/// them. "All" is shuffled with a per-session [_seed], so pages never repeat
/// or skip items; pull-to-refresh picks a new seed for a fresh mix.
class ProductsController extends GetxController {
  static ProductsController get instance => Get.find<ProductsController>();

  static const int pageSize = 20;

  final ProductFilterService _filterService = ProductFilterService();

  /// True while the first page of a feed is loading (shows the shimmer).
  final isLoad = false.obs;

  /// True while a further page is loading (shows a spinner under the grid).
  final isLoadingMore = false.obs;

  /// False once the last page has arrived.
  final hasMore = true.obs;

  /// Set when a page fails, so the footer can offer a retry.
  final loadFailed = false.obs;

  final products = <ProductModel>[].obs;
  final selectedFilterIndex = 0.obs;

  int _page = 0;
  int _generation = 0;
  String _seed = _newSeed();

  List<ProductModel> get filteredProducts => products;

  static String _newSeed() => Random().nextInt(1 << 31).toString();

  @override
  void onInit() {
    super.onInit();
    getProduct();
  }

  /// Query for the selected home chip. Order matches HomeScreen.filters.
  Map<String, String> _filterParams(int index) {
    switch (index) {
      case 1:
        return {'sort': 'newest'};
      case 2:
        return {'sort': 'popular'};
      case 3:
        return {'gender': 'Men'};
      case 4:
        return {'gender': 'Women'};
      case 5:
        return {'gender': 'Unisex'};
      default:
        return {};
    }
  }

  /// Reloads the feed from the first page.
  Future<void> getProduct() async {
    final generation = ++_generation;
    _page = 0;
    hasMore.value = true;
    loadFailed.value = false;
    isLoadingMore.value = false;
    isLoad.value = true;
    update();
    await _fetchNext(generation);
    if (generation == _generation) {
      isLoad.value = false;
      update();
    }
  }

  /// Loads the next page; safe to call repeatedly while scrolling.
  Future<void> loadMore() async {
    if (isLoad.value || isLoadingMore.value || !hasMore.value) return;
    final generation = _generation;
    isLoadingMore.value = true;
    loadFailed.value = false;
    await _fetchNext(generation);
    if (generation == _generation) isLoadingMore.value = false;
  }

  Future<void> _fetchNext(int generation) async {
    final query = Uri(queryParameters: {
      ..._filterParams(selectedFilterIndex.value),
      'seed': _seed,
      'page': '${_page + 1}',
      'page_size': '$pageSize',
    }).query;

    try {
      if (_legacyApi) {
        await _fetchLegacy(generation);
        return;
      }
      final request = MyRequest('products/feed/?$query', {}, false)
          .init(showToast: false);
      final data = await request.getApi();
      if (generation != _generation) return; // filter changed meanwhile
      if (data == null) {
        // A server without the feed endpoint (older backend): use the old
        // product list for the rest of this session.
        if (request.returnResponse()?.statusCode == 404) {
          _legacyApi = true;
          await _fetchLegacy(generation);
          return;
        }
        loadFailed.value = true;
        return;
      }
      final decoded = jsonDecode(data);
      final results = decoded is Map<String, dynamic>
          ? decoded['results']
          : (decoded is List ? decoded : null);
      if (results is! List) {
        loadFailed.value = true;
        return;
      }
      final page = results
          .whereType<Map<String, dynamic>>()
          .map(ProductModel.fromJson)
          .toList();

      // Guard against duplicates if the catalog changed between pages.
      final seen = _page == 0 ? <int>{} : products.map((p) => p.id).toSet();
      final fresh = page.where((p) => seen.add(p.id)).toList();
      if (_page == 0) {
        products.assignAll(fresh);
      } else {
        products.addAll(fresh);
      }
      _page++;
      hasMore.value =
          decoded is Map<String, dynamic> ? decoded['next'] != null : false;
    } catch (e) {
      if (generation == _generation) loadFailed.value = true;
      print("Error fetching products: $e");
    } finally {
      if (generation == _generation) update();
    }
  }

  /// True once the server turned out not to have `products/feed/`.
  bool _legacyApi = false;

  /// Older backends only have `products/` (one unpaged list); the home
  /// chips are then applied on the device.
  Future<void> _fetchLegacy(int generation) async {
    if (_page > 0) {
      hasMore.value = false; // the old list has no further pages
      return;
    }
    final data =
        await MyRequest('products/', {}, false).init(showToast: false).getApi();
    if (generation != _generation) return;
    final decoded = data == null ? null : jsonDecode(data);
    final results = decoded is Map<String, dynamic>
        ? decoded['results']
        : (decoded is List ? decoded : null);
    if (results is! List) {
      loadFailed.value = true;
      return;
    }
    final all = results
        .whereType<Map<String, dynamic>>()
        .map(ProductModel.fromJson)
        .toList();
    products.assignAll(
        _filterService.filterProductsByIndex(all, selectedFilterIndex.value));
    _page = 1;
    hasMore.value = false;
  }

  /// Switches the home chip and reloads the feed for it.
  void applyFilter(int filterIndex) {
    if (filterIndex == selectedFilterIndex.value && products.isNotEmpty) {
      return;
    }
    selectedFilterIndex.value = filterIndex;
    getProduct();
  }

  String getFilterDescription() =>
      _filterService.getFilterDescription(selectedFilterIndex.value);

  String getFilterName() =>
      _filterService.getFilterName(selectedFilterIndex.value);

  /// Pull-to-refresh: a fresh mix of products.
  Future<void> refreshProducts() async {
    _seed = _newSeed();
    await getProduct();
  }
}
