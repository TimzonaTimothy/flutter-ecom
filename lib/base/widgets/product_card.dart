import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:heroine/heroine.dart';

import '../../base/res/styles/app_styles.dart';
import '../../wishlist/controllers/wishlist_controller.dart';
import 'product_image_viewer.dart';
import 'retry_network_image.dart';

class ProductCard extends StatelessWidget {
  final int productId;
  final String imagePath;
  final String title;
  final String price;
  final double rating;
  final String oldPrice;
  final VoidCallback? onTap;

  const ProductCard({
    super.key,
    required this.productId,
    required this.imagePath,
    required this.title,
    required this.price,
    required this.rating,
    required this.oldPrice,
    required this.onTap,
  });

  static const double _inset = 6;
  static const double _textPadH = 10;

  /// Grid cell height that gives a square image for a card [width] wide.
  /// Every card then shares the same image aspect ratio and crop.
  static double extentFor(double width, TextScaler scaler) {
    final title = scaler.scale(AppType.cardTitle.fontSize!) * 1.3 * 2;
    final price = scaler.scale(AppType.price.fontSize!) * 1.25;
    const fixed = _inset * 2 + 10 + 6 + 12; // frame + gaps + bottom pad
    return (width - _inset * 2) + title + price + fixed;
  }

  @override
  Widget build(BuildContext context) {
    final wishlistController = Get.find<WishlistController>();
    final current = double.tryParse(price) ?? 0;
    final before = double.tryParse(oldPrice) ?? 0;
    // Products without a discount arrive with price '0'; show the regular
    // price instead of "$0".
    final hasDiscount = current > 0 && before > current;
    final shownPrice = current > 0 ? price : oldPrice;
    final showOldPrice = hasDiscount;

    return _Pressable(
      onTap: onTap,
      semanticLabel: '$title, \$$shownPrice',
      child: Container(
        decoration: BoxDecoration(
          color: AppStyles.surface,
          borderRadius: BorderRadius.circular(AppStyles.radiusLg),
          boxShadow: AppStyles.elevation1,
        ),
        padding: const EdgeInsets.all(_inset),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Heroine(
                    tag: productHeroTag(productId),
                    motion: productHeroMotion,
                    flightShuttleBuilder: productHeroShuttle,
                    // The same product may appear in more than one list on
                    // a screen; fly from the first one instead of throwing.
                    duplicatePolicy: DuplicateHeroinePolicy.first,
                    child: ClipRRect(
                      // Concentric with the card: outer radius minus inset.
                      borderRadius: BorderRadius.circular(
                          AppStyles.radiusLg - _inset),
                      child: ColoredBox(
                        color: AppStyles.surfaceSunken,
                        child: RetryNetworkImage(
                          imagePath,
                          width: double.infinity,
                          height: double.infinity,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Obx(() => _WishlistButton(
                          active: wishlistController.isFavorite(productId),
                          onTap: () =>
                              wishlistController.toggleWishlist(productId),
                        )),
                  ),
                  if (rating > 0)
                    Positioned(
                      left: 8,
                      bottom: 8,
                      child: _RatingChip(rating: rating),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  _textPadH - _inset, 10, _textPadH - _inset, 0),
              // Always reserve two lines so one-line titles don't make
              // their image taller than the neighbours'.
              child: SizedBox(
                height: MediaQuery.textScalerOf(context)
                        .scale(AppType.cardTitle.fontSize!) *
                    AppType.cardTitle.height! *
                    2,
                child: Text(
                  title,
                  style: AppType.cardTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  _textPadH - _inset, 0, _textPadH - _inset, 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text('\$$shownPrice', style: AppType.price),
                  if (showOldPrice) ...[
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        '\$$oldPrice',
                        style: AppType.meta.copyWith(
                          decoration: TextDecoration.lineThrough,
                          decorationColor: AppStyles.inkTertiary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.fade,
                        softWrap: false,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WishlistButton extends StatelessWidget {
  const _WishlistButton({required this.active, required this.onTap});

  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      toggled: active,
      label: active ? 'Remove from wishlist' : 'Add to wishlist',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppStyles.surface.withValues(alpha: 0.92),
            shape: BoxShape.circle,
            boxShadow: AppStyles.elevation1,
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder: (child, anim) =>
                ScaleTransition(scale: anim, child: child),
            child: Icon(
              active ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              key: ValueKey(active),
              size: 18,
              color: active ? AppStyles.primaryColor : AppStyles.ink,
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact rating: rounded star in ink on a frosted chip, matching the
/// rounded line icon set instead of a generic yellow glyph.
class _RatingChip extends StatelessWidget {
  const _RatingChip({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 4, 8, 4),
      decoration: BoxDecoration(
        color: AppStyles.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(AppStyles.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, size: 13, color: AppStyles.ink),
          const SizedBox(width: 3),
          Text(
            rating.toStringAsFixed(1),
            style: AppType.meta.copyWith(
                fontSize: 11, color: AppStyles.ink, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

/// Slight press-down scale so taps feel physical.
class _Pressable extends StatefulWidget {
  const _Pressable({required this.child, this.onTap, this.semanticLabel});

  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        child: AnimatedScale(
          scale: _down ? 0.97 : 1,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: widget.child,
        ),
      ),
    );
  }
}
