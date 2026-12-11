/// A line that can be (or was) returned.
class ReturnItem {
  ReturnItem({
    required this.productId,
    required this.title,
    required this.price,
    required this.quantity,
    this.imageUrl,
    this.size = '',
    this.color = '',
  });

  final int productId;
  final String title;
  final double price;

  /// Still returnable (in [ReturnState.items]) or returned (in a request).
  final int quantity;
  final String? imageUrl;
  final String size;
  final String color;

  String get variant =>
      [size, color].where((v) => v.isNotEmpty).join(' · ');

  factory ReturnItem.fromJson(Map<String, dynamic> json) => ReturnItem(
        productId: (json['product_id'] as num).toInt(),
        title: json['title'] as String? ?? 'Item',
        price: double.tryParse('${json['price']}') ?? 0,
        quantity: (json['quantity'] as num?)?.toInt() ?? 0,
        imageUrl: json['imageUrl'] as String?,
        size: json['size'] as String? ?? '',
        color: json['color'] as String? ?? '',
      );
}

class ReturnRequestModel {
  ReturnRequestModel({
    required this.id,
    required this.orderId,
    required this.items,
    required this.reasonLabel,
    required this.status,
    required this.statusLabel,
    required this.refundAmount,
    this.currency = 'USD',
    this.staffNote = '',
    this.createdDate,
  });

  final int id;
  final int orderId;
  final List<ReturnItem> items;
  final String reasonLabel;
  final String status;
  final String statusLabel;
  final double refundAmount;

  /// The order's currency; the refund is paid in it.
  final String currency;
  final String staffNote;
  final DateTime? createdDate;

  bool get isClosed => status == 'refunded' || status == 'rejected';

  /// Plain-language next step for the shopper.
  String get nextStep => switch (status) {
        'requested' => "We'll review your request within 2 business days.",
        'approved' => 'Approved. Send the item back using the instructions below.',
        'received' =>
          "We've got the item. Your refund will be sent in the next few days.",
        'refunded' =>
          'Refunded to your original payment method. Banks can take 5–10 business days to show it.',
        'rejected' => 'This return was declined.',
        _ => statusLabel,
      };

  factory ReturnRequestModel.fromJson(Map<String, dynamic> json) =>
      ReturnRequestModel(
        id: (json['id'] as num).toInt(),
        orderId: (json['order'] as num).toInt(),
        items: (json['items'] as List? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(ReturnItem.fromJson)
            .toList(),
        reasonLabel: json['reason_label'] as String? ?? '',
        status: json['status'] as String? ?? 'requested',
        statusLabel: json['status_label'] as String? ?? '',
        refundAmount: double.tryParse('${json['refund_amount']}') ?? 0,
        currency: json['currency'] as String? ?? 'USD',
        staffNote: json['staff_note'] as String? ?? '',
        createdDate: DateTime.tryParse('${json['created_date']}'),
      );
}

/// Whether an order can be returned, and what.
class ReturnState {
  ReturnState({
    required this.canReturn,
    required this.items,
    required this.reasons,
    required this.returns,
    required this.windowDays,
    this.reason,
    this.deadline,
  });

  final bool canReturn;

  /// Why it can't be returned, when [canReturn] is false.
  final String? reason;
  final DateTime? deadline;
  final int windowDays;
  final List<ReturnItem> items;

  /// (value, label) pairs for the reason picker.
  final List<(String, String)> reasons;
  final List<ReturnRequestModel> returns;

  factory ReturnState.fromJson(Map<String, dynamic> json) => ReturnState(
        canReturn: json['can_return'] == true,
        reason: json['reason'] as String?,
        deadline: json['deadline'] == null
            ? null
            : DateTime.tryParse(json['deadline'] as String),
        windowDays: (json['window_days'] as num?)?.toInt() ?? 30,
        items: (json['items'] as List? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(ReturnItem.fromJson)
            .toList(),
        reasons: (json['reasons'] as List? ?? [])
            .whereType<Map<String, dynamic>>()
            .map((r) => ('${r['value']}', '${r['label']}'))
            .toList(),
        returns: (json['returns'] as List? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(ReturnRequestModel.fromJson)
            .toList(),
      );
}
