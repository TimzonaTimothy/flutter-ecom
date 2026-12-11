import 'package:ecom_app/base/widgets/product_card.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('one honest signal: sold out, then low stock, then sold count', () {
    expect(ProductCard.signalFor(stock: 0, soldCount: 5000), ('Sold out', true));
    expect(ProductCard.signalFor(stock: 3, soldCount: 5000), ('Only 3 left', true));
    expect(ProductCard.signalFor(stock: 50, soldCount: 1234), ('1.2k sold', false));
    expect(ProductCard.signalFor(stock: 50, soldCount: 9), isNull); // too few to help
    expect(ProductCard.signalFor(), isNull);
  });

  test('compact counts', () {
    expect(ProductCard.compactCount(999), '999');
    expect(ProductCard.compactCount(1000), '1k');
    expect(ProductCard.compactCount(25400), '25k');
  });
}
