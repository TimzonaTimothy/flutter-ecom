import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import '../../auth/service/auth_service.dart';
import 'package:ecom_app/base/utils/snackbar.dart';
import 'package:ecom_app/base/utils/token.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';

import '../res/base_url.dart';
import 'currency.dart';

const fullUrl = baseUrl;
const baseURLGeneral = fullUrl;

class MyRequest {
  String path;
  Map body;

  bool auth;
  int successCode;
  String baseURL;
  bool showToast = true;
  bool _retryingAfterRefresh = false;
  http.Response? returnResponseEvenOnError;

  MyRequest(
    this.path, [
    this.body = const {},
    this.auth = true,
    this.successCode = 200,
    this.baseURL = baseURLGeneral,
  ]);

  MyRequest init({
    bool showToast = true,
  }) {
    this.showToast = showToast;
    return this;
  }

  static const int timeoutTime = 60;

  // Future<bool> refreshAccessToken() async {
  //   try {
  //     String? authToken = getRefreshToken();
  //     // change this to the endpoint to get refresh token
  //     final response = await http
  //         .post(
  //           Uri.parse('$baseURL/auth/jwt/refresh/'),
  //           body: jsonEncode({"refresh": authToken ?? ""}),
  //         )
  //         .timeout(const Duration(seconds: timeoutTime));

  //     log('refresh_token response ${response.body}');

  //     Map resp = jsonDecode(response.body);
  //     if (response.statusCode != 200) {
  //       return false;
  //     }

  //     // todo, check the response
  //     AuthService.saveTokens(resp['access_token'], authToken!);

  //     return true;
  //   } catch (e) {
  //     return false;
  //   }
  // }


Future<bool> refreshAccessToken() async {
    try {
      String? authToken = await AuthService.instance.getRefreshToken();
      if (authToken == null) {
        log('No refresh token found', name: 'MyRequest');
        return false;
      }

      // Use /auth/refresh/ as per your comment
      final url = Uri.parse('$baseURL/auth/refresh/');
      log('Sending refresh request to: $url', name: 'MyRequest');
      log('Request body: refresh=$authToken', name: 'MyRequest');

      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/x-www-form-urlencoded',
              'Accept': 'application/json',
            },
            body: 'refresh=$authToken', // Form-encoded body
          )
          .timeout(const Duration(seconds: timeoutTime));

      log('Refresh response: ${response.body}', name: 'MyRequest');
      log('Refresh status: ${response.statusCode}', name: 'MyRequest');

      if (response.statusCode == 200) {
        final resp = jsonDecode(response.body);
        final newAccessToken = resp['access']; // Adjust key based on backend response
        final newRefreshToken = resp['refresh'] ?? authToken;

        // Use AuthService instance
        await AuthService.instance.saveTokens(newAccessToken, newRefreshToken, rememberMe: await AuthService.instance.getRememberMe());
        log('Tokens saved successfully', name: 'MyRequest');
        return true;
      } else {
        log('Token refresh failed: ${response.statusCode} - ${response.body}', name: 'MyRequest');
        await AuthService.instance.removeTokens();
        if (showToast) {
          showFailureSnackbar('Session expired, please login again');
        }
        return false;
      }
    } catch (e) {
      log('Error refreshing token: $e', name: 'MyRequest');
      await AuthService.instance.removeTokens();
      if (showToast) {
        showFailureSnackbar('Session expired, please login again');
      }
      return false;
    }
  }

  http.Response? returnResponse() {
    return returnResponseEvenOnError;
  }

  Future<String?> parse(http.Response response, bool auth, String method,
      [int successCode = 200]) async {
    // set to the current response
    returnResponseEvenOnError = response;

    if (response.statusCode != successCode) {
      String message = 'Request failed. Please try again.';
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map) {
          message = apiErrorMessage(decoded, fallback: message);
        }
      } catch (_) {
        // Proxies can return a non-JSON error page.
      }
      if (showToast && response.statusCode != 401) {
        showFailureSnackbar(message);
      }
      if (auth && response.statusCode == 401) {
        // Guests have no session to refresh; the caller handles the null.
        if (await AuthService.instance.getToken() == null) return null;
        if (_retryingAfterRefresh) {
          await AuthService.instance.removeTokens();
          return null;
        }
        _retryingAfterRefresh = true;
        try {
          if (await refreshAccessToken()) {
            switch (method.toLowerCase()) {
              case 'post':
                return await postApi();
              case 'get':
                return await getApi();
              case 'put':
                return await putApi();
              case 'patch':
                return await patchApi();
              case 'delete':
                return await deleteApi();
            }
          }
        } finally {
          _retryingAfterRefresh = false;
        }
      }
      return null;
    }
    return response.body;
  }

  Future<String?> postApi() async {
    try {
      String? authToken = await AuthService.instance.getToken();
      Map<String, String> headers = {
        ...Currency.headers,
        'Content-Type': 'application/json',
        if (auth && authToken != null) 'Authorization': 'Bearer $authToken',
      };
      log('body: $body');
      log(Uri.parse('$baseURL/$path').toString());

      final response = await http
          .post(
            Uri.parse('$baseURL/$path'),
            body: jsonEncode(body),
            headers: headers,
          )
          .timeout(const Duration(seconds: timeoutTime));

      log('response body: ${response.body}');
      log('status: ${response.statusCode.toString()}');

      return parse(response, auth, 'post', successCode);
    } on SocketException {
      if (showToast) {
        // showFailureSnackbar("Check your internet");
        showFailureSnackbar(
          "Check your internet",
        );
      }
    } on TimeoutException {
      if (showToast) {
        showFailureSnackbar("Request timed out");
      }
    } catch (e) {
      if (showToast) {
        showFailureSnackbar("Something went wrong");
      }
    }
    return null;
  }

  Future<String?> getApi() async {
    try {
      String? authToken = await AuthService.instance.getToken();
      Map<String, String> headers = {
        if (authToken != null) 'Authorization': 'Bearer $authToken'
      };

      log('body: $body');
      log(Uri.parse('$baseURL/$path').toString());

      final response = await http
          .get(Uri.parse('$baseURL/$path'),
              headers: {...Currency.headers, if (auth) ...headers})
          .timeout(const Duration(seconds: timeoutTime));

      log('response body: ${response.body}');
      log('status: ${response.statusCode.toString()}');

      return parse(response, auth, 'get');
    } on SocketException {
      if (showToast) {
        showFailureSnackbar("Check your internet");
      }
    } on TimeoutException {
      if (showToast) {
        showFailureSnackbar("Request timed out");
      }
    } catch (e) {
      if (showToast) {
        showFailureSnackbar("Something went wrong");
      }
    }
    return null;
  }

  Future<String?> putApi() async {
    try {
      String? authToken = await AuthService.instance.getToken();
      Map<String, String> headers = {
        if (authToken != null) 'Authorization': 'Bearer $authToken'
      };

      log('body: $body');
      log(Uri.parse('$baseURL/$path').toString());

      final response = await http.put(
        Uri.parse('$baseURL/$path'),
        body: jsonEncode(body),
        headers: {
          ...Currency.headers,
          "Content-Type": "application/json",
          if (auth) ...headers,
        },
      ).timeout(const Duration(seconds: timeoutTime));

      log('response body: ${response.body}');
      log('status: ${response.statusCode.toString()}');

      return parse(response, auth, 'put');
    } on SocketException {
      if (showToast) {
        showFailureSnackbar("Check your internet");
      }
    } on TimeoutException {
      if (showToast) {
        showFailureSnackbar("Request timed out");
      }
    } catch (e) {
      if (showToast) {
        showFailureSnackbar("Something went wrong");
      }
    }
    return null;
  }

  Future<String?> patchApi() async {
    try {
      String? authToken = await AuthService.instance.getToken();
      Map<String, String> headers = {
      ...Currency.headers,
      'Content-Type': 'application/json', 
      if (auth && authToken != null) 'Authorization': 'Bearer $authToken',
    };

      log('body: $body');

      log(Uri.parse('$baseURL/$path').toString());
      final response = await http
          .patch(Uri.parse('$baseURL/$path'),
              body: jsonEncode(body), headers: headers,)
          .timeout(const Duration(seconds: timeoutTime));

      log('response body: ${response.body}');
      log('status: ${response.statusCode.toString()}');
      return parse(response, auth, 'patch');
    } on SocketException {
      if (showToast) {
        showFailureSnackbar("Check your internet");
      }
    } on TimeoutException {
      if (showToast) {
        showFailureSnackbar("Request timed out");
      }
    } catch (e) {
      if (showToast) {
        showFailureSnackbar("Something went wrong");
      }
      log('PATCH API Error: $e');
    }
    return null;
  }

  Future<String?> deleteApi() async {
    try {
      String? authToken = await AuthService.instance.getToken();
      Map<String, String> headers = {
        if (authToken != null) 'Authorization': 'Bearer $authToken'
      };
      final response = await http.delete(
        Uri.parse('$baseURL/$path'),
        body: jsonEncode(body),
        headers: {
          ...Currency.headers,
          "Content-Type": "application/json",
          if (auth) ...headers,
        },
      ).timeout(const Duration(seconds: timeoutTime));
      return parse(response, auth, 'delete');
    } on SocketException {
      if (showToast) {
        showFailureSnackbar("Check your internet");
      }
    } on TimeoutException {
      if (showToast) {
        showFailureSnackbar("Request timed out");
      }
    } catch (e) {
      if (showToast) {
        showFailureSnackbar("Something went wrong");
      }
    }
    return null;
  }

  Future<http.StreamedResponse> sendFile(XFile image,
      {String fieldName = 'file'}) async {
    log('body: $body');
    log(Uri.parse('$baseURL/$path').toString());

    final url = Uri.parse('$baseURL/$path');
    final request = http.MultipartRequest('POST', url);
    // request.headers.addAll(authHeader()); 
    request.headers.addAll({
      ...Currency.headers,
      'Authorization': 'Bearer ${await AuthService.instance.getToken()}',
    });

    request.files.add(http.MultipartFile(
      fieldName,
      image.readAsBytes().asStream(),
      await image.length(),
      filename: 'image.jpg',
      contentType: MediaType('image', 'jpeg'),
    ));

    final http.StreamedResponse response = await request.send();
    // don't call because it is to be called once await response.stream.bytesToString();

    if (response.statusCode == 401) {
      final res = await refreshAccessToken();
      if (!res) {
        await AuthService.instance.removeTokens();
        // await UserController.instance.removeUser();
        // toLogin();
      }
    }

    if (response.statusCode != 200) {
      showFailureSnackbar("Upload failed");
    }

    log('status: ${response.statusCode.toString()}');

    return response;
  }
}


String extractErrorMessage(String responseBody) {
  try {
    final json = jsonDecode(responseBody);

    if (json is Map<String, dynamic>) {
      if (json.containsKey('message')) {
        final message = json['message'];
        if (message is List) return message.first.toString(); // <-- ✅ FIX
        return message.toString();
      }
      if (json.containsKey('detail')) return json['detail'].toString();

      final firstKey = json.keys.first;
      final value = json[firstKey];
      if (value is List) return value.first.toString();
      return value.toString();
    }

    return "Unexpected error format.";
  } catch (_) {
    return "Failed to parse error.";
  }
}


/// A human-readable message from an API error body, whatever its shape:
/// the `{"error": {"details": ...}}` envelope, a top-level `detail`, or
/// field errors such as `{"email": ["Email is already in use."]}`.
String apiErrorMessage(Object? body, {String fallback = 'Something went wrong. Please try again.'}) {
  Object? decoded = body;
  if (body is String) {
    try {
      decoded = jsonDecode(body);
    } catch (_) {
      return fallback;
    }
  }

  String? fromValue(Object? v) {
    if (v == null) return null;
    if (v is String) return v.trim().isEmpty ? null : v;
    if (v is List) {
      for (final item in v) {
        final m = fromValue(item);
        if (m != null) return m;
      }
      return null;
    }
    if (v is Map) {
      for (final key in ['detail', 'message', 'non_field_errors']) {
        final m = fromValue(v[key]);
        if (m != null) return m;
      }
      if (v['error'] is Map) return fromValue((v['error'] as Map)['details']);
      for (final entry in v.entries) {
        if (entry.key == 'code' || entry.key == 'status_code') continue;
        final m = fromValue(entry.value);
        if (m != null) return m;
      }
    }
    return null;
  }

  return fromValue(decoded) ?? fallback;
}
