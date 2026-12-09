import 'package:ecom_app/base/widgets/product_image_viewer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:heroine/heroine.dart';

/// Regression: popping a product page while the list underneath rebuilds
/// used to throw "Null check operator used on a null value" from heroine's
/// FadeShuttleBuilder.
void main() {
  testWidgets('back flight survives the source list rebuilding mid-flight',
      (tester) async {
    final generation = ValueNotifier(0);
    final navKey = GlobalKey<NavigatorState>();

    Widget tile() => Heroine(
          tag: productHeroTag(1),
          motion: productHeroMotion,
          flightShuttleBuilder: productHeroShuttle,
          child: const SizedBox(
              width: 80, height: 80, child: ColoredBox(color: Colors.red)),
        );

    await tester.pumpWidget(MaterialApp(
      navigatorKey: navKey,
      navigatorObservers: [HeroineController()],
      home: Scaffold(
        // Like a GetX list refreshing: new keys => cards are unmounted and
        // recreated, killing the element the flight was pointing at.
        body: ValueListenableBuilder<int>(
          valueListenable: generation,
          builder: (_, g, __) =>
              Center(child: KeyedSubtree(key: ValueKey(g), child: tile())),
        ),
      ),
    ));

    navKey.currentState!.push(MaterialPageRoute(
      builder: (_) => Scaffold(
        body: Align(
          alignment: Alignment.topCenter,
          child: Heroine(
            tag: productHeroTag(1),
            motion: productHeroMotion,
            flightShuttleBuilder: productHeroShuttle,
            child: const SizedBox(
                width: 300, height: 300, child: ColoredBox(color: Colors.blue)),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    navKey.currentState!.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    generation.value++; // list rebuilds while the image is flying back
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
