/// Shopper-facing "who is it for" filter, shared by every product list.
///
/// Gender is a product attribute, not a category: it cuts across every
/// category, so it is offered as filter chips rather than as categories.
///
/// Unisex products are shown under Men and under Women too. Someone browsing
/// "Men" expects to see everything they could wear, not only items tagged for
/// men; the Unisex chip remains for shoppers who want only those.
class AudienceFilter {
  AudienceFilter._();

  static const String all = 'All';
  static const String men = 'Men';
  static const String women = 'Women';
  static const String unisex = 'Unisex';

  static const List<String> options = [all, men, women, unisex];

  /// Normalizes the API's `product_type` ("Men", "man", " women "…).
  static String? _audienceOf(String? productType) {
    switch (productType?.trim().toLowerCase()) {
      case 'men':
      case 'man':
        return men;
      case 'women':
      case 'woman':
        return women;
      case 'unisex':
        return unisex;
      default:
        return null;
    }
  }

  static bool matches(String? productType, String filter) {
    if (filter == all) return true;
    final audience = _audienceOf(productType);
    if (audience == null) return false;
    if (filter == unisex) return audience == unisex;
    return audience == filter || audience == unisex;
  }

  static List<T> apply<T>(
    List<T> items,
    String filter,
    String? Function(T item) productTypeOf,
  ) {
    if (filter == all) return List<T>.of(items);
    return items.where((item) => matches(productTypeOf(item), filter)).toList();
  }

  /// The chips worth showing for [items]: "All" plus every option that would
  /// return something narrower than "All". Chips that lead to an empty list,
  /// or to the exact same list, are dead ends and are left out. Returns an
  /// empty list when no chip would narrow the results, so the row can be hidden.
  static List<String> availableOptions<T>(
    List<T> items,
    String? Function(T item) productTypeOf,
  ) {
    final narrowing = options.where((option) {
      if (option == all) return false;
      final count =
          items.where((i) => matches(productTypeOf(i), option)).length;
      return count > 0 && count < items.length;
    }).toList();
    return narrowing.isEmpty ? const [] : [all, ...narrowing];
  }
}
