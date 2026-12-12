import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../base/res/styles/app_styles.dart';
import '../../base/utils/currency.dart';
import '../../base/utils/my_request.dart';
import '../../cart/controllers/address_controller.dart';

/// "Arrives Dec 18–21 · Shipping ₦4,500 · Free over ₦75,000" on the product
/// page, for the shopper's chosen address (or a typical estimate).
class DeliveryEstimateRow extends StatefulWidget {
  const DeliveryEstimateRow({super.key});

  @override
  State<DeliveryEstimateRow> createState() => _DeliveryEstimateRowState();
}

class _DeliveryEstimateRowState extends State<DeliveryEstimateRow> {
  Map<String, dynamic>? _estimate;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final addressId = Get.isRegistered<AddressController>()
        ? Get.find<AddressController>().selectedAddress.value?.id
        : null;
    final body = await MyRequest(
      'orders/delivery-estimate/${addressId == null ? '' : '?address=$addressId'}',
      {},
      true,
    ).init(showToast: false).getApi();
    if (body == null || !mounted) return;
    try {
      setState(() => _estimate = jsonDecode(body) as Map<String, dynamic>);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final estimate = _estimate;
    if (estimate == null) return const SizedBox.shrink();
    final currency = estimate['currency'] as String?;
    final fee = double.tryParse('${estimate['fee']}') ?? 0;
    final parts = [
      fee == 0
          ? 'Free shipping'
          : 'Shipping ${Money.local(fee, currency: currency)}',
      'free over ${Money.local(estimate['free_shipping_threshold'], currency: currency)}',
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.local_shipping_outlined,
              size: 20, color: AppStyles.ink),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  estimate['estimated'] == true
                      ? '${estimate['label']} (typical)'
                      : '${estimate['label']}',
                  style: AppType.label,
                ),
                Text(parts.join(' · '), style: AppType.meta),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
