import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../base/res/app_info.dart';
import '../../base/res/styles/app_styles.dart';
import '../../base/utils/snackbar.dart';
import '../controllers/profile_controller.dart';

class InviteFriendsScreen extends StatelessWidget {
  const InviteFriendsScreen({super.key});

  static String inviteMessage(String? senderFirstName) {
    final from = (senderFirstName ?? '').trim();
    final opener = from.isEmpty
        ? "I've been shopping on ${AppInfo.name}"
        : "$from here! I've been shopping on ${AppInfo.name}";
    final link =
        AppInfo.shareUrl.isEmpty ? '' : ' Get it here: ${AppInfo.shareUrl}';
    return '$opener: great deals on sneakers, jackets, watches and more, '
        'with fast delivery. Come shop with me!$link';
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
    final message = inviteMessage(firstName);
    final encoded = Uri.encodeComponent(message);

    return Scaffold(
      backgroundColor: AppStyles.bgColor,
      appBar: AppBar(
        backgroundColor: AppStyles.bgColor,
        elevation: 0,
        title: Text('Invite Friends', style: AppStyles.headLineStyle2),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: Get.back,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
        children: [
          Center(
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: AppStyles.primaryColor.withValues(alpha: .15),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.card_giftcard_rounded,
                  size: 44, color: AppStyles.primaryColor),
            ),
          ),
          const SizedBox(height: 20),
          Text('Shopping is better with friends',
              textAlign: TextAlign.center, style: AppStyles.headLineStyle2),
          const SizedBox(height: 8),
          Text(
            'Send your friends an invite to ${AppInfo.name}. '
            'Pick an app below or copy the message.',
            textAlign: TextAlign.center,
            style: AppStyles.textStyle.copyWith(color: AppStyles.greColor),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppStyles.whiteColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child:
                Text(message, style: AppStyles.textStyle.copyWith(height: 1.4)),
          ),
          const SizedBox(height: 24),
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
        ],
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
