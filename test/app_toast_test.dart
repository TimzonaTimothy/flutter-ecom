import 'dart:io';
import 'dart:ui' as ui;

import 'package:ecom_app/base/utils/snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

Widget _app() => GetMaterialApp(
      home: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
                colors: [Color(0xFFFFB067), Color(0xFF8EC5FC)]),
          ),
        ),
      ),
    );

void main() {
  testWidgets('shows, auto-dismisses, and one toast replaces another',
      (tester) async {
    await tester.pumpWidget(_app());
    showSuccessSnackbar('Added to cart!');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Added to cart!'), findsOneWidget);

    showFailureSnackbar('Could not add to cart', title: 'Oops');
    await tester.pump(); // starts the old toast's exit animation
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Added to cart!'), findsNothing);
    expect(find.text('Oops'), findsOneWidget);

    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
    expect(find.text('Could not add to cart'), findsNothing);
  });

  testWidgets('tap dismisses the toast', (tester) async {
    await tester.pumpWidget(_app());
    showInfoSnackbar('Password reset is coming soon');
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    await tester.tap(find.text('Password reset is coming soon'));
    await tester.pumpAndSettle();
    expect(find.text('Password reset is coming soon'), findsNothing);
  });

  testWidgets('screenshot', (tester) async {
    final out = Platform.environment['TOAST_SHOT'];
    if (out == null) return;
    tester.view.physicalSize = const Size(1179, 700);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key: key, child: _app()));
    showSuccessSnackbar('Added to cart!');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 1);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File(out).writeAsBytesSync(bytes!.buffer.asUint8List());
    });
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });
}
