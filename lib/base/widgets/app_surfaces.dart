import 'package:flutter/material.dart';

import '../res/styles/app_styles.dart';

/// Floating surface used for list items and panels: white, large radius,
/// soft diffused shadow (same as product cards on the home screen).
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.margin,
    this.onTap,
    this.color = AppStyles.surface,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppStyles.radiusLg);
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: color,
        borderRadius: radius,
        boxShadow: AppStyles.elevation1,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Icon tile + title + message (+ optional action), centred.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppStyles.surface,
                borderRadius: BorderRadius.circular(AppStyles.radiusMd),
                boxShadow: AppStyles.elevation1,
              ),
              child: Icon(icon, size: 30, color: AppStyles.inkSecondary),
            ),
            const SizedBox(height: 18),
            Text(title, style: AppType.section, textAlign: TextAlign.center),
            if (message != null) ...[
              const SizedBox(height: 6),
              Text(message!,
                  style: AppType.label.copyWith(
                      color: AppStyles.inkTertiary, fontWeight: FontWeight.w500),
                  textAlign: TextAlign.center),
            ],
            if (action != null) ...[
              const SizedBox(height: 22),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Small round icon button on a sunken surface (quantity steppers etc.).
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.filled = false,
    this.size = 32,
    this.semanticLabel,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final bool filled;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: filled ? AppStyles.ink : AppStyles.surfaceSunken,
            shape: BoxShape.circle,
          ),
          child: Icon(icon,
              size: size * .5,
              color: filled
                  ? AppStyles.surface
                  : (onTap == null ? AppStyles.inkTertiary : AppStyles.ink)),
        ),
      ),
    );
  }
}
