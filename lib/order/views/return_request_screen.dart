import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../base/res/styles/app_styles.dart';
import '../../base/widgets/app_surfaces.dart';
import '../../base/widgets/primary_button.dart';
import '../../base/widgets/retry_network_image.dart';
import '../models/order_model.dart';
import '../models/return_model.dart';
import '../service/return_service.dart';
import '../../base/utils/currency.dart';

/// Pick items, say why, see the estimated refund, send. Returns the created
/// request through Get.back so the order screen can show it immediately.
class ReturnRequestScreen extends StatefulWidget {
  const ReturnRequestScreen({
    super.key,
    required this.order,
    required this.state,
  });

  final OrderModel order;
  final ReturnState state;

  @override
  State<ReturnRequestScreen> createState() => _ReturnRequestScreenState();
}

class _ReturnRequestScreenState extends State<ReturnRequestScreen> {
  late final Map<ReturnItem, int> _quantities;
  final _details = TextEditingController();
  String? _reason;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    // A single returnable line is pre-selected; otherwise nothing is.
    final items = widget.state.items;
    _quantities = {
      for (final item in items) item: items.length == 1 ? item.quantity : 0
    };
  }

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  int get _selectedCount => _quantities.values.fold(0, (a, b) => a + b);

  /// Mirrors the server: items' value less their share of the coupon.
  double get _estimatedRefund {
    final value = _quantities.entries
        .fold<double>(0, (sum, e) => sum + e.key.price * e.value);
    final subtotal = widget.order.subtotal ?? 0;
    final discount = widget.order.discount ?? 0;
    if (subtotal <= 0 || discount <= 0) return value;
    return value - value * discount / subtotal;
  }

  bool get _needsDetails => _reason == 'other';

  String? get _blocker {
    if (_selectedCount == 0) return 'Choose the items you want to return.';
    if (_reason == null) return 'Tell us why you are returning them.';
    if (_needsDetails && _details.text.trim().isEmpty) {
      return 'Add a few words about the problem.';
    }
    return null;
  }

  Future<void> _submit() async {
    if (_sending || _blocker != null) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    final result = await ReturnService.submit(
      orderId: widget.order.id!,
      quantities: _quantities,
      reason: _reason!,
      details: _details.text.trim(),
    );
    if (!mounted) return;
    if (result.created != null) {
      Get.back(result: result.created);
      return;
    }
    setState(() {
      _sending = false;
      _error = result.error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final deadline = widget.state.deadline;
    return Scaffold(
      backgroundColor: AppStyles.bgColor,
      appBar: AppBar(title: Text('Return items · #${widget.order.id}')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          if (deadline != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(
                'Returns are open until ${DateFormat.yMMMd().format(deadline.toLocal())}.',
                style: AppType.meta,
              ),
            ),
          Text('What are you returning?', style: AppType.titleStrong),
          const SizedBox(height: 10),
          for (final item in widget.state.items) _itemRow(item),
          const SizedBox(height: 22),
          Text('Why are you returning it?', style: AppType.titleStrong),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (value, label) in widget.state.reasons)
                ChoiceChip(
                  label: Text(label),
                  selected: _reason == value,
                  onSelected: _sending
                      ? null
                      : (_) => setState(() => _reason = value),
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _details,
            enabled: !_sending,
            onChanged: (_) => setState(() {}),
            maxLength: 1000,
            minLines: 3,
            maxLines: 6,
            decoration: InputDecoration(
              hintText: _needsDetails
                  ? 'Tell us what happened (required)'
                  : 'Anything we should know? (optional)',
            ),
          ),
          const SizedBox(height: 8),
          AppCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Estimated refund', style: AppType.titleStrong),
                    Text(Money.local(_estimatedRefund, currency: widget.order.currency),
                        style: AppType.price),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Refunded to your original payment method once we receive the item. '
                  'Shipping and tax are not refunded'
                  '${(widget.order.discount ?? 0) > 0 ? ', and your coupon discount is shared across the items' : ''}.',
                  style: AppType.meta,
                ),
              ],
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text(_error!,
                  style: AppType.label.copyWith(color: AppStyles.danger)),
            ),
          const SizedBox(height: 18),
          PrimaryButton(
            text: _sending ? 'Sending…' : 'Request return',
            isLoading: _sending,
            onTap: _blocker == null ? _submit : null,
          ),
          if (_blocker != null && !_sending)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(_blocker!,
                  style: AppType.meta, textAlign: TextAlign.center),
            ),
        ],
      ),
    );
  }

  Widget _itemRow(ReturnItem item) {
    final qty = _quantities[item] ?? 0;
    final selected = qty > 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.all(10),
        onTap: _sending
            ? null
            : () => setState(
                () => _quantities[item] = selected ? 0 : item.quantity),
        child: Row(
          children: [
            Checkbox(
              value: selected,
              onChanged: _sending
                  ? null
                  : (v) => setState(
                      () => _quantities[item] = v == true ? item.quantity : 0),
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppStyles.radiusSm),
              child: SizedBox(
                width: 48,
                height: 48,
                child: item.imageUrl == null
                    ? const ColoredBox(color: AppStyles.surfaceSunken)
                    : RetryNetworkImage(item.imageUrl!, width: 48, height: 48),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title,
                      style: AppType.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  Text(
                    [
                      if (item.variant.isNotEmpty) item.variant,
                      '${Money.local(item.price, currency: widget.order.currency)} each',
                    ].join(' · '),
                    style: AppType.meta,
                  ),
                ],
              ),
            ),
            if (item.quantity > 1 && selected)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Fewer',
                    icon: const Icon(Icons.remove_rounded, size: 18),
                    onPressed: _sending || qty <= 1
                        ? null
                        : () => setState(() => _quantities[item] = qty - 1),
                  ),
                  Text('$qty', style: AppType.titleStrong),
                  IconButton(
                    tooltip: 'More',
                    icon: const Icon(Icons.add_rounded, size: 18),
                    onPressed: _sending || qty >= item.quantity
                        ? null
                        : () => setState(() => _quantities[item] = qty + 1),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// Status card for an existing return, used on the order screen and in
/// "Returns & refunds".
class ReturnStatusCard extends StatelessWidget {
  const ReturnStatusCard({super.key, required this.request, this.showOrder = false});

  final ReturnRequestModel request;
  final bool showOrder;

  @override
  Widget build(BuildContext context) {
    final color = switch (request.status) {
      'refunded' => AppStyles.success,
      'rejected' => AppStyles.danger,
      _ => AppStyles.ink,
    };
    final count = request.items.fold<int>(0, (a, i) => a + i.quantity);
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.assignment_return_outlined, size: 20, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  showOrder
                      ? 'Order #${request.orderId} · ${request.statusLabel}'
                      : request.statusLabel,
                  style: AppType.titleStrong.copyWith(color: color),
                ),
              ),
              Text(Money.local(request.refundAmount, currency: request.currency),
                  style: AppType.titleStrong),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${count == 1 ? '1 item' : '$count items'} · ${request.reasonLabel}',
            style: AppType.meta,
          ),
          const SizedBox(height: 8),
          Text(request.nextStep, style: AppType.label),
          if (request.staffNote.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppStyles.bgColor,
                borderRadius: BorderRadius.circular(AppStyles.radiusSm),
              ),
              child: Text(request.staffNote, style: AppType.label),
            ),
          ],
        ],
      ),
    );
  }
}
