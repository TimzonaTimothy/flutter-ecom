import 'dart:convert';
import 'package:ecom_app/auth/service/auth_service.dart';
import 'package:ecom_app/base/utils/my_request.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _TestAuthService extends AuthService {
  String token = 'expired';
  int logouts = 0;

  @override
  Future<String?> getToken() async => token;
  @override
  Future<String?> getRefreshToken() async => 'refresh-token';
  @override
  Future<bool> getRememberMe() async => false;
  @override
  Future<void> saveTokens(String accessToken, String refreshToken,
      {bool rememberMe = false}) async {
    token = accessToken;
  }

  @override
  Future<void> removeTokens() async {
    logouts++;
  }
}

void main() {
  late _TestAuthService auth;
  setUp(() {
    auth = _TestAuthService();
    Get.put<AuthService>(auth);
  });
  tearDown(() => Get.reset());

  for (final method in ['GET', 'PATCH', 'POST']) {
    test(
        '$method returns the successful result after refreshing an expired token',
        () async {
      var refreshes = 0;
      var attempts = 0;
      await http.runWithClient(() async {
        final request =
            MyRequest('retention/preferences/', {'wishlist_alerts': true})
                .init(showToast: false);
        final String? response;
        switch (method) {
          case 'GET':
            response = await request.getApi();
          case 'PATCH':
            response = await request.patchApi();
          default:
            response = await request.postApi();
        }
        expect(jsonDecode(response!), {'wishlist_alerts': true});
        expect(attempts, 2);
        expect(refreshes, 1);
        expect(auth.logouts, 0);
      },
          () => MockClient((request) async {
                if (request.url.path.endsWith('/auth/refresh/')) {
                  refreshes++;
                  return http.Response(
                      '{"access":"fresh","refresh":"new-refresh"}', 200);
                }
                attempts++;
                expect(request.method, method);
                if (request.headers['Authorization'] == 'Bearer expired') {
                  return http.Response('{"detail":"Expired token"}', 401);
                }
                return http.Response('{"wishlist_alerts":true}', 200);
              }));
    });
  }

  test('a second unauthorized response stops retries and clears the session',
      () async {
    var refreshes = 0;
    var attempts = 0;
    await http.runWithClient(() async {
      expect(
          await MyRequest('retention/preferences/')
              .init(showToast: false)
              .getApi(),
          isNull);
      expect(refreshes, 1);
      expect(attempts, 2);
      expect(auth.logouts, 1);
    },
        () => MockClient((request) async {
              if (request.url.path.endsWith('/auth/refresh/')) {
                refreshes++;
                return http.Response('{"access":"fresh"}', 200);
              }
              attempts++;
              return http.Response('<html>Unauthorized</html>', 401);
            }));
  });
}
