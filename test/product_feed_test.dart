import 'dart:convert';

import 'package:ecom_app/auth/service/auth_service.dart';
import 'package:ecom_app/products/controllers/product_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> product(int id) => {
      'id': id,
      'category': {'id': 1, 'title': 'Bags'},
      'brand': {'id': 1, 'title': 'Brand'},
      'title': 'Item $id',
      'slug': 'item-$id',
      'description': '',
      'stock': 5,
      'is_featured': false,
      'is_available': true,
      'original_price': '10.00',
      'discount_price': null,
      'rating': 4.5,
      'product_type': 'Men',
      'colors': [],
      'sizes': [],
      'imageUrls': [],
      'created_date': '2026-01-01T00:00:00Z',
      'modified_date': '2026-01-01T00:00:00Z',
    };

void main() {
  late List<Uri> requests;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Get.put(AuthService());
    requests = [];
  });
  tearDown(Get.reset);

  MockClient feed() => MockClient((request) async {
        requests.add(request.url);
        final page = int.parse(request.url.queryParameters['page']!);
        final ids = page == 1 ? [1, 2, 3] : [3, 4]; // 3 repeats on page 2
        return http.Response(
          jsonEncode({
            'next': page == 1 ? 'more' : null,
            'results': ids.map(product).toList(),
          }),
          200,
        );
      });

  test('pages append without duplicates and stop at the last page', () async {
    await http.runWithClient(() async {
      final c = ProductsController();
      await c.getProduct();
      expect(c.products.map((p) => p.id), [1, 2, 3]);
      expect(c.hasMore.value, isTrue);

      await c.loadMore();
      expect(c.products.map((p) => p.id), [1, 2, 3, 4]);
      expect(c.hasMore.value, isFalse);

      await c.loadMore(); // nothing left: no request
      expect(requests, hasLength(2));
      // Same session seed on every page, so the shuffled order is stable.
      expect(requests.map((u) => u.queryParameters['seed']).toSet(),
          hasLength(1));
    }, feed);
  });

  test('home chips are sent to the server and restart the feed', () async {
    await http.runWithClient(() async {
      final c = ProductsController();
      await c.getProduct();
      c.applyFilter(4); // Women
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(requests.last.queryParameters['gender'], 'Women');
      expect(requests.last.queryParameters['page'], '1');
      c.applyFilter(1);
      await Future<void>.delayed(Duration.zero);
      expect(requests.last.queryParameters['sort'], 'newest');
    }, feed);
  });

  test('falls back to the old product list when the server has no feed', () async {
    await http.runWithClient(() async {
      final c = ProductsController();
      await c.getProduct();
      expect(c.products.map((p) => p.id), [1, 2]);
      expect(c.hasMore.value, isFalse);
      expect(c.loadFailed.value, isFalse);
      c.applyFilter(3); // Men, applied on the device
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(requests.where((u) => u.path.endsWith('/feed/')), hasLength(1));
    }, () => MockClient((request) async {
          requests.add(request.url);
          if (request.url.path.endsWith('/feed/')) {
            return http.Response('<h1>Not found</h1>', 404);
          }
          return http.Response(
              jsonEncode({'results': [product(1), product(2)]}), 200);
        }));
  });
}
