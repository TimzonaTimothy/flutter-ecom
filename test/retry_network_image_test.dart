import 'package:ecom_app/base/widgets/retry_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('retries a failed image, then shows the failed placeholder',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: RetryNetworkImage('https://example.com/missing.png',
          width: 100, height: 100, maxRetries: 2),
    ));

    // Every load fails in tests (HTTP 400). Let each attempt fail, then
    // advance past its backoff timer (1s, 2s) to trigger the next one.
    Future<void> failOnce() async {
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 200)));
      await tester.pump();
    }

    await failOnce();
    expect(find.byIcon(Icons.image_not_supported_outlined), findsNothing,
        reason: 'still retrying: no failure icon yet');
    await tester.pump(const Duration(seconds: 1));
    await failOnce();
    await tester.pump(const Duration(seconds: 2));
    await failOnce();

    expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);
  });

  testWidgets('empty url shows the failed placeholder without loading',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: RetryNetworkImage('')));
    expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);
  });
}
