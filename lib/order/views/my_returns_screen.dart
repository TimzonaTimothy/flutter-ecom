import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../base/res/styles/app_styles.dart';
import '../../base/widgets/app_surfaces.dart';
import '../models/return_model.dart';
import '../service/return_service.dart';
import 'return_request_screen.dart';
import 'track_order_screen.dart';

/// Every return the shopper has made, newest first. Tapping one opens its
/// order, where new returns are started.
class MyReturnsScreen extends StatefulWidget {
  const MyReturnsScreen({super.key});

  @override
  State<MyReturnsScreen> createState() => _MyReturnsScreenState();
}

class _MyReturnsScreenState extends State<MyReturnsScreen> {
  List<ReturnRequestModel>? _returns;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    final returns = await ReturnService.mine();
    if (!mounted) return;
    setState(() {
      _returns = returns ?? _returns;
      _failed = returns == null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final returns = _returns;
    Widget body;
    if (returns == null && _failed) {
      body = EmptyState(
        icon: Icons.wifi_off_rounded,
        title: "Couldn't load your returns",
        action: TextButton(onPressed: _load, child: const Text('Try again')),
      );
    } else if (returns == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (returns.isEmpty) {
      body = const EmptyState(
        icon: Icons.assignment_return_outlined,
        title: 'No returns yet',
        message:
            'To return something, open a delivered order in My Orders and tap "Return items".',
      );
    } else {
      body = ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        itemCount: returns.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final request = returns[index];
          return GestureDetector(
            onTap: () => Get.to(() => TrackOrderPage(orderId: request.orderId)),
            child: ReturnStatusCard(request: request, showOrder: true),
          );
        },
      );
    }
    return Scaffold(
      backgroundColor: AppStyles.bgColor,
      appBar: AppBar(title: const Text('Returns & refunds')),
      body: RefreshIndicator(onRefresh: _load, child: body),
    );
  }
}
