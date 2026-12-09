import 'package:flutter/material.dart';

import '../res/styles/app_styles.dart';

/// Count badge used everywhere (bell, wishlist, cart) so they share one size,
/// color and position. Hidden when [count] is 0.
class AppBadge extends StatelessWidget {
  const AppBadge({
    super.key,
    required this.count,
    required this.child,
    this.onAccent = false,
  });

  final int count;
  final Widget child;

  /// Inverts to ink when the badge sits on an accent surface (active tab),
  /// where an accent badge would disappear.
  final bool onAccent;

  @override
  Widget build(BuildContext context) {
    return Badge(
      isLabelVisible: count > 0,
      backgroundColor: onAccent ? AppStyles.ink : AppStyles.primaryColor,
      textColor: onAccent ? AppStyles.surface : AppStyles.ink,
      smallSize: 8,
      largeSize: 17,
      padding: const EdgeInsets.symmetric(horizontal: 5),
      offset: const Offset(7, -6),
      textStyle: const TextStyle(
          fontSize: 10, fontWeight: FontWeight.w700, height: 1.0),
      label: Text(count > 99 ? '99+' : '$count'),
      child: child,
    );
  }
}
