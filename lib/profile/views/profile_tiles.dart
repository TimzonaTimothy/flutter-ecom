import 'package:flutter/material.dart';

import '../../base/res/styles/app_styles.dart';

/// Small grey label above a group of profile/settings rows.
class ProfileSectionHeader extends StatelessWidget {
  const ProfileSectionHeader(this.title, {super.key});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 4),
      child: Text(
        title.toUpperCase(),
        style: AppStyles.textStyle.copyWith(
          color: AppStyles.greColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: .8,
        ),
      ),
    );
  }
}

/// One row in the profile/settings lists.
class ProfileTile extends StatelessWidget {
  const ProfileTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.color,
  });

  final IconData icon;
  final String title;
  final String? subtitle;

  /// Defaults to a chevron when [onTap] is set.
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Overrides the icon and title colour (e.g. for "Log out").
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(vertical: 2),
          leading: Icon(icon, color: color ?? AppStyles.primaryColor),
          title: Text(title, style: TextStyle(fontSize: 16, color: color)),
          subtitle: subtitle == null
              ? null
              : Text(subtitle!,
                  style: TextStyle(fontSize: 13, color: AppStyles.greColor)),
          trailing: trailing ??
              (onTap == null
                  ? null
                  : const Icon(Icons.arrow_forward_ios, size: 16)),
          onTap: onTap,
        ),
        Divider(
            height: 0, color: AppStyles.whiteSmokeColor.withValues(alpha: .2)),
      ],
    );
  }
}
