import 'dart:convert';

import '../../base/utils/my_request.dart';
import '../models/return_model.dart';

/// Result of submitting a return: the created request, or why it failed.
typedef ReturnSubmitResult = ({ReturnRequestModel? created, String? error});

class ReturnService {
  static Future<ReturnState?> stateFor(int orderId) async {
    final body = await MyRequest('orders/single/$orderId/returns/')
        .init(showToast: false)
        .getApi();
    if (body == null) return null;
    try {
      return ReturnState.fromJson(jsonDecode(body) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  static Future<List<ReturnRequestModel>?> mine() async {
    final body =
        await MyRequest('orders/returns/').init(showToast: false).getApi();
    if (body == null) return null;
    try {
      return (jsonDecode(body) as List)
          .whereType<Map<String, dynamic>>()
          .map(ReturnRequestModel.fromJson)
          .toList();
    } catch (_) {
      return null;
    }
  }

  static Future<ReturnSubmitResult> submit({
    required int orderId,
    required Map<ReturnItem, int> quantities,
    required String reason,
    required String details,
  }) async {
    final request = MyRequest(
      'orders/single/$orderId/returns/',
      {
        'items': [
          for (final entry in quantities.entries)
            if (entry.value > 0)
              {
                'product_id': entry.key.productId,
                'size': entry.key.size,
                'color': entry.key.color,
                'quantity': entry.value,
              }
        ],
        'reason': reason,
        'details': details,
      },
      true,
      201,
    ).init(showToast: false);
    final body = await request.postApi();
    if (body != null) {
      return (
        created: ReturnRequestModel.fromJson(
            jsonDecode(body) as Map<String, dynamic>),
        error: null,
      );
    }
    final response = request.returnResponse();
    return (
      created: null,
      error: response == null
          ? "Couldn't reach us. Check your connection and try again."
          : apiErrorMessage(response.body,
              fallback: "Couldn't send your return. Please try again."),
    );
  }
}
