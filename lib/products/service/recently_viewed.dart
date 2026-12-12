import 'dart:convert';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product_model.dart';

/// Products the shopper opened recently, newest first, kept on the device
/// (works signed out too). Shown as a row on Home.
class RecentlyViewed {
  RecentlyViewed._();

  static const _key = 'recently_viewed';
  static const max = 20;

  static final items = <ProductModel>[].obs;
  static bool _loaded = false;

  static Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getString(_key);
      if (stored == null) return;
      items.assignAll((jsonDecode(stored) as List)
          .whereType<Map<String, dynamic>>()
          .map(ProductModel.fromJson));
    } catch (_) {
      items.clear(); // unreadable after an app update: start fresh
    }
  }

  static Future<void> record(ProductModel product) async {
    await load();
    items
      ..removeWhere((p) => p.id == product.id)
      ..insert(0, product);
    if (items.length > max) items.removeRange(max, items.length);
    await _save();
  }

  static Future<void> clear() async {
    items.clear();
    await _save();
  }

  static Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key, jsonEncode(items.map((p) => p.toJson()).toList()));
  }

  /// For tests.
  static void reset() {
    items.clear();
    _loaded = false;
  }
}
