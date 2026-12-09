import 'package:ecom_app/base/widgets/product_image_viewer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:heroine/heroine.dart';

const _images = ['https://e.x/1.png', 'https://e.x/2.png', 'https://e.x/3.png'];

Future<List<int>> _openViewer(WidgetTester tester) async {
  final changes = <int>[];
  await tester.pumpWidget(MaterialApp(
    navigatorObservers: [HeroineController()],
    home: Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () => ProductImageViewer.open(
              context,
              images: _images,
              heroTag: productHeroTag(7),
              onIndexChanged: changes.add,
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return changes;
}

void main() {
  testWidgets('viewer swipes between images and reports the index',
      (tester) async {
    final changes = await _openViewer(tester);
    expect(find.text('1 / 3'), findsOneWidget);

    await tester.fling(find.byType(PageView), const Offset(-400, 0), 1500);
    await tester.pumpAndSettle();

    expect(find.text('2 / 3'), findsOneWidget);
    expect(changes, [1]);
  });

  testWidgets('close button dismisses the viewer', (tester) async {
    await _openViewer(tester);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.byType(ProductImageViewer), findsNothing);
  });

  testWidgets('dragging an image down dismisses the viewer', (tester) async {
    await _openViewer(tester);
    await tester.drag(
      find.byType(DragDismissable).first,
      const Offset(0, 400),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ProductImageViewer), findsNothing);
  });

  test('product cards, detail and viewer share one tag per product', () {
    expect(productHeroTag(7), productHeroTag(7));
    expect(productHeroTag(7), isNot(productHeroTag(8)));
  });
}
