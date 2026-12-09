import 'package:flutter/material.dart';

import '../res/styles/app_styles.dart';

/// A label with an optional trailing link.
///
/// Used both as a form-field label (default, compact) and as a section
/// header with "See all" (`section: true`), matching the home screen.
class AppDoubleText extends StatelessWidget {
  const AppDoubleText({
    super.key,
    required this.bigText,
    this.smallText,
    this.func,
    this.section = false,
  });

  final String bigText;
  final String? smallText;
  final VoidCallback? func;
  final bool section;

  @override
  Widget build(BuildContext context) {
    final label = Text(
      bigText,
      style: section ? AppType.section : AppType.label.copyWith(fontSize: 14),
      overflow: TextOverflow.ellipsis,
    );
    // Some call sites put this inside a Row with unbounded width; only
    // stretch when there is a finite width to fill.
    return LayoutBuilder(builder: (context, constraints) {
      final bounded = constraints.hasBoundedWidth;
      return _row(bounded ? Expanded(child: label) : label, bounded);
    });
  }

  Widget _row(Widget label, bool bounded) {
    return Row(
      mainAxisSize: bounded ? MainAxisSize.max : MainAxisSize.min,
      children: [
        label,
        if (!bounded && smallText != null && smallText!.isNotEmpty)
          const SizedBox(width: 12),
        if (smallText != null && smallText!.isNotEmpty)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: func,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    smallText!,
                    style: AppType.label.copyWith(color: AppStyles.inkSecondary),
                  ),
                  if (section)
                    const Icon(Icons.chevron_right_rounded,
                        size: 18, color: AppStyles.inkSecondary),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
