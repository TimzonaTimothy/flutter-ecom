import 'package:ecom_app/products/models/audience_filter.dart';
import 'package:flutter_test/flutter_test.dart';

String? typeOf(String? t) => t;

void main() {
  const catalog = ['Men', 'Women', 'Unisex', 'women', null];

  test('Men and Women include unisex; Unisex is unisex only', () {
    expect(AudienceFilter.apply(catalog, 'Men', typeOf), ['Men', 'Unisex']);
    expect(AudienceFilter.apply(catalog, 'Women', typeOf),
        ['Women', 'Unisex', 'women']);
    expect(AudienceFilter.apply(catalog, 'Unisex', typeOf), ['Unisex']);
    expect(AudienceFilter.apply(catalog, 'All', typeOf), catalog);
  });

  test('women is never matched as men', () {
    expect(AudienceFilter.matches('women', 'Men'), isFalse);
  });

  test('only chips that narrow the list are offered', () {
    expect(AudienceFilter.availableOptions(catalog, typeOf),
        ['All', 'Men', 'Women', 'Unisex']);
    // All men's: every chip would show the same list, so no row.
    expect(AudienceFilter.availableOptions(['Men', 'men'], typeOf), isEmpty);
    // Men + unisex: "Men" equals "All", so only Women and Unisex narrow it.
    expect(AudienceFilter.availableOptions(['Men', 'Unisex'], typeOf),
        ['All', 'Women', 'Unisex']);
  });
}
