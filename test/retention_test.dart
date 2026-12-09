import 'dart:convert';
import 'package:ecom_app/auth/service/auth_service.dart';
import 'package:ecom_app/notification/models/notification_models.dart';
import 'package:ecom_app/notification/views/retention_preferences_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
      'notification supports order links in stored records and string push data',
      () {
    final stored = NotificationModel.fromJson({
      'id': 1,
      'orderId': 42,
      'notification_type': 'delivery_followup',
      'data': {'order_id': 42},
    });
    final pushed = NotificationModel.fromJson({
      'id': 2,
      'notification_type': 'delivery_followup',
      'data': {'order_id': '42'},
    });
    expect(stored.orderId, 42);
    expect(pushed.orderId, 42);
    expect(NotificationModel.fromJson(stored.toJson()).orderId, 42);
    final wishlist = NotificationModel.fromJson({
      'data': {'product_id': 7}
    });
    expect(wishlist.orderId, isNull);
    expect(wishlist.data['product_id'], 7);
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Get.put(AuthService());
  });

  tearDown(() => Get.reset());

  testWidgets(
      'shopping preferences load from server and preserve value after failed save',
      (tester) async {
    var failSave = false;
    final requests = <http.Request>[];
    await http.runWithClient(() async {
      await tester.pumpWidget(
          const MaterialApp(home: Scaffold(body: RetentionPreferencesCard())));
      await tester.pumpAndSettle();
      expect(
          tester
              .widgetList<SwitchListTile>(find.byType(SwitchListTile))
              .first
              .value,
          isFalse);
      await tester.tap(find.byType(SwitchListTile).first);
      await tester.pumpAndSettle();
      expect(
          tester
              .widgetList<SwitchListTile>(find.byType(SwitchListTile))
              .first
              .value,
          isTrue);
      expect(jsonDecode(requests.last.body), {'wishlist_alerts': true});
      failSave = true;
      await tester.tap(find.byType(SwitchListTile).first);
      await tester.pumpAndSettle();
      expect(
          tester
              .widgetList<SwitchListTile>(find.byType(SwitchListTile))
              .first
              .value,
          isTrue);
      expect(find.text('Could not save your preference. Please try again.'),
          findsOneWidget);
    },
        () => MockClient((request) async {
              requests.add(request);
              if (failSave) return http.Response('{}', 500);
              return http.Response(
                  jsonEncode({
                    'wishlist_alerts': request.method == 'PATCH',
                    'delivery_followups': false,
                  }),
                  200);
            }));
  });
}
