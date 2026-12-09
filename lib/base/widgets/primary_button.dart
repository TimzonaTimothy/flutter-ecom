import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../res/styles/app_styles.dart';

/// Full-width pill button.
///
/// Filled (default) is the primary action: accent with ink text, the same
/// as the home banner CTA. `isBorder: true` or `hasBackground: false` gives
/// the secondary outline style. The padding parameters are kept for old
/// call sites; the button is always full width.
class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final double? horizontalPadding;
  final double? verticalPadding;
  final bool hasBackground;
  final bool isLoading;
  final bool isBorder;
  final Color? textColor;
  final Color? backgroundColor;

  const PrimaryButton({
    super.key,
    required this.text,
    required this.onTap,
    this.horizontalPadding,
    this.verticalPadding,
    this.hasBackground = true,
    this.isLoading = false,
    this.isBorder = false,
    this.textColor,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final secondary = isBorder || !hasBackground;
    final enabled = !isLoading && onTap != null;

    // Legacy call sites passed the accent as a text colour; on the new
    // surfaces content is ink.
    Color? fg = textColor == AppStyles.primaryColor ? null : textColor;
    final bg = secondary
        ? AppStyles.surface
        : (backgroundColor == AppStyles.bgColor ? null : backgroundColor) ??
            AppStyles.primaryColor;
    fg ??= AppStyles.ink;

    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: enabled
            ? () {
                HapticFeedback.lightImpact();
                onTap!();
              }
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          disabledBackgroundColor:
              isLoading ? bg : AppStyles.surfaceSunken,
          disabledForegroundColor: isLoading ? fg : AppStyles.inkTertiary,
          elevation: 0,
          shape: const StadiumBorder(),
          side: secondary
              ? const BorderSide(color: AppStyles.hairline)
              : BorderSide.none,
          padding: const EdgeInsets.symmetric(horizontal: 20),
        ),
        child: isLoading
            ? SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(color: fg, strokeWidth: 2),
              )
            : Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppType.label.copyWith(fontSize: 15, color: fg),
              ),
      ),
    );
  }
}
