import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../base/res/app_info.dart';
import '../../base/res/styles/app_styles.dart';
import '../../base/utils/snackbar.dart';
import '../../base/widgets/app_surfaces.dart';
import '../../retention/referral_service.dart';
import '../controllers/profile_controller.dart';

/// Invite friends: both people get money off, paid as coupons.
class InviteFriendsScreen extends StatefulWidget {
  const InviteFriendsScreen({super.key});

  static String inviteMessage(String? senderFirstName, {String? code}) {
    final from = (senderFirstName ?? '').trim();
    final opener = from.isEmpty
        ? "I've been shopping on ${AppInfo.name}"
        : "$from here! I've been shopping on ${AppInfo.name}";
    final reward = code == null || code.isEmpty
        ? ''
        : ' Use my code $code when you sign up for money off your first order.';
    final link =
        AppInfo.shareUrl.isEmpty ? '' : ' Get it here: ${AppInfo.shareUrl}';
    return '$opener: great deals on sneakers, jackets, watches and more, '
        'with fast delivery. Come shop with me!$reward$link';
  }

  @override
  State<InviteFriendsScreen> createState() => _InviteFriendsScreenState();
}

class _InviteFriendsScreenState extends State<InviteFriendsScreen> {
  ReferralInfo? _info;
  bool _loading = true;
  final _friendCode = TextEditingController();
  bool _applying = false;
  String? _applyError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _friendCode.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final info = await ReferralService.mine();
    if (!mounted) return;
    setState(() {
      _info = info ?? _info;
      _loading = false;
    });
  }

  Future<void> _apply() async {
    if (_applying || _friendCode.text.trim().isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _applying = true;
      _applyError = null;
    });
    final (ok, error) = await ReferralService.apply(_friendCode.text);
    if (!mounted) return;
    setState(() {
      _applying = false;
      _applyError = error;
    });
    if (ok != null) {
      showSuccessSnackbar(ok);
      _friendCode.clear();
      _load();
    }
  }

  Future<void> _open(Uri uri, String message) async {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication)
        .catchError((_) => false);
    if (!ok) {
      await Clipboard.setData(ClipboardData(text: message));
      showInfoSnackbar(
          "Couldn't open that app, so we copied the invite for you");
    }
  }

  @override
  Widget build(BuildContext context) {
    final firstName = Get.isRegistered<ProfileController>()
        ? Get.find<ProfileController>().userProfile.value?.firstName
        : null;
    final info = _info;
    final message =
        InviteFriendsScreen.inviteMessage(firstName, code: info?.code);
    final encoded = Uri.encodeComponent(message);

    return Scaffold(
      backgroundColor: AppStyles.bgColor,
      appBar: AppBar(title: const Text('Invite Friends')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
          children: [
            Center(
              child: Container(
                width: 88,
                height: 88,
                decoration: const BoxDecoration(
                  color: AppStyles.surfaceSunken,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.card_giftcard_rounded,
                    size: 40, color: AppStyles.ink),
              ),
            ),
            const SizedBox(height: 18),
            Text('Give money off, get money off',
                textAlign: TextAlign.center, style: AppType.section),
            const SizedBox(height: 16),
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else if (info == null)
              Text("Couldn't load your invite code. Pull down to try again.",
                  textAlign: TextAlign.center, style: AppType.meta)
            else ...[
              AppCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _RewardLine(
                        icon: Icons.person_add_alt_1_outlined,
                        title: 'Your friend gets',
                        text: info.friendReward),
                    const SizedBox(height: 12),
                    _RewardLine(
                        icon: Icons.redeem_outlined,
                        title: 'You get',
                        text: info.yourReward),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _CodeBox(code: info.code),
              const SizedBox(height: 8),
              Text(
                info.joined == 0
                    ? 'No friends have joined with your code yet.'
                    : '${info.joined} joined · ${info.rewarded} reward${info.rewarded == 1 ? '' : 's'} earned',
                textAlign: TextAlign.center,
                style: AppType.meta,
              ),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                _ShareOption(
                  icon: Icons.chat_rounded,
                  label: 'WhatsApp',
                  color: const Color(0xFF25D366),
                  onTap: () =>
                      _open(Uri.parse('https://wa.me/?text=$encoded'), message),
                ),
                _ShareOption(
                  icon: Icons.sms_outlined,
                  label: 'Message',
                  color: const Color(0xFF3B82F6),
                  onTap: () => _open(Uri.parse('sms:?body=$encoded'), message),
                ),
                _ShareOption(
                  icon: Icons.mail_outline,
                  label: 'Email',
                  color: const Color(0xFFF97316),
                  onTap: () => _open(
                    Uri.parse(
                        'mailto:?subject=${Uri.encodeComponent('Join me on ${AppInfo.name}')}'
                        '&body=$encoded'),
                    message,
                  ),
                ),
                _ShareOption(
                  icon: Icons.copy_rounded,
                  label: 'Copy',
                  color: AppStyles.blackColor,
                  onTap: () async {
                    await Clipboard.setData(ClipboardData(text: message));
                    showSuccessSnackbar('Invite copied');
                  },
                ),
              ],
            ),
            if (info?.canApplyCode == true) ...[
              const SizedBox(height: 28),
              Text('Have a friend\'s code?', style: AppType.titleStrong),
              const SizedBox(height: 8),
              TextField(
                controller: _friendCode,
                textCapitalization: TextCapitalization.characters,
                onSubmitted: (_) => _apply(),
                decoration: InputDecoration(
                  hintText: 'Enter it before your first order',
                  suffixIcon: Padding(
                    padding: const EdgeInsets.all(6),
                    child: FilledButton(
                      onPressed: _applying ? null : _apply,
                      child: Text(_applying ? '…' : 'Apply'),
                    ),
                  ),
                ),
              ),
              if (_applyError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(_applyError!,
                      style: AppType.meta.copyWith(color: AppStyles.danger)),
                ),
            ],
            const SizedBox(height: 20),
            Text(
              'Your reward is a coupon that appears in your cart offers once your friend\'s first order is paid.',
              textAlign: TextAlign.center,
              style: AppType.meta,
            ),
          ],
        ),
      ),
    );
  }
}

class _RewardLine extends StatelessWidget {
  const _RewardLine(
      {required this.icon, required this.title, required this.text});

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22, color: AppStyles.ink),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppType.meta),
              Text(text, style: AppType.label),
            ],
          ),
        ),
      ],
    );
  }
}

class _CodeBox extends StatelessWidget {
  const _CodeBox({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        await Clipboard.setData(ClipboardData(text: code));
        showSuccessSnackbar('Code copied');
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: AppStyles.accentTint,
          borderRadius: BorderRadius.circular(AppStyles.radiusMd),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Your invite code', style: AppType.meta),
                  Text(code,
                      style: AppType.section.copyWith(letterSpacing: 2)),
                ],
              ),
            ),
            const Icon(Icons.copy_rounded, color: AppStyles.ink),
          ],
        ),
      ),
    );
  }
}

class _ShareOption extends StatelessWidget {
  const _ShareOption({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(height: 6),
              Text(label, style: AppStyles.textStyle.copyWith(fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }
}
