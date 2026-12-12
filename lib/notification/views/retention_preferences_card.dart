import 'dart:convert';
import 'package:flutter/material.dart';
import '../../base/utils/my_request.dart';
import '../../base/utils/snackbar.dart';

class RetentionPreferencesCard extends StatefulWidget {
  const RetentionPreferencesCard({super.key});

  @override
  State<RetentionPreferencesCard> createState() =>
      _RetentionPreferencesCardState();
}

class _RetentionPreferencesCardState extends State<RetentionPreferencesCard> {
  Map<String, dynamic>? _preferences;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final response = await MyRequest('retention/preferences/')
          .init(showToast: false)
          .getApi();
      if (response == null) throw Exception('Could not load preferences');
      if (mounted) {
        setState(
            () => _preferences = jsonDecode(response) as Map<String, dynamic>);
      }
    } catch (_) {
      if (mounted) {
        setState(
            () => _error = 'Could not load shopping alerts. Tap to retry.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _update(String key, bool enabled) async {
    setState(() => _busy = true);
    try {
      final response = await MyRequest('retention/preferences/', {key: enabled})
          .init(showToast: false)
          .patchApi();
      if (response == null) throw Exception('Could not save preference');
      if (mounted) {
        setState(
            () => _preferences = jsonDecode(response) as Map<String, dynamic>);
      }
    } catch (_) {
      if (mounted) {
        showFailureSnackbar(
            'Could not save your preference. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Card(
        child: Column(
          children: [
            const ListTile(
                title: Text('Shopping alerts'),
                subtitle: Text(
                  'Choose reminders in your inbox. Push alerts also require notifications to be enabled. Maximum one shopping reminder per day.',
                )),
            if (_busy) const LinearProgressIndicator(),
            if (_error != null)
              ListTile(title: Text(_error!), onTap: _busy ? null : _load),
            if (_preferences != null) ...[
              SwitchListTile(
                title: const Text('Wishlist alerts'),
                subtitle: const Text('Price drops and items back in stock'),
                value: _preferences!['wishlist_alerts'] == true,
                onChanged:
                    _busy ? null : (value) => _update('wishlist_alerts', value),
              ),
              SwitchListTile(
                title: const Text('Delivery follow-ups'),
                subtitle:
                    const Text('A reminder to review your delivered order'),
                value: _preferences!['delivery_followups'] == true,
                onChanged: _busy
                    ? null
                    : (value) => _update('delivery_followups', value),
              ),
              SwitchListTile(
                title: const Text('Cart reminders'),
                subtitle: const Text(
                    'One nudge if you leave items in your cart for a day'),
                value: _preferences!['cart_reminders'] == true,
                onChanged:
                    _busy ? null : (value) => _update('cart_reminders', value),
              ),
            ],
          ],
        ),
      );
}
