import 'package:flutter/material.dart';

import '../../base/res/styles/app_styles.dart';

/// Muted label above a group of rows.
class ProfileSectionHeader extends StatelessWidget {
  const ProfileSectionHeader(this.title, {super.key});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 26, 4, 10),
      child: Text(
        title.toUpperCase(),
        style: AppType.meta.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

/// A floating card that holds [ProfileTile]s separated by hairlines,
/// the same surface and elevation as cards on the home screen.
class ProfileGroup extends StatelessWidget {
  const ProfileGroup({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppStyles.surface,
        borderRadius: BorderRadius.circular(AppStyles.radiusLg),
        boxShadow: AppStyles.elevation1,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              const Divider(height: 1, indent: 68, color: AppStyles.hairline),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// One row in profile/settings lists: tinted icon tile, title, optional
/// subtitle and a chevron when tappable.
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
    final fg = color ?? AppStyles.ink;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color?.withValues(alpha: .10) ?? AppStyles.surfaceSunken,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: fg),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: AppType.titleStrong.copyWith(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w500,
                            color: fg)),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(subtitle!, style: AppType.meta),
                    ],
                  ],
                ),
              ),
              DefaultTextStyle(
                style: AppType.meta,
                child: trailing ??
                    (onTap == null
                        ? const SizedBox.shrink()
                        : const Icon(Icons.chevron_right_rounded,
                            size: 22, color: AppStyles.inkTertiary)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
