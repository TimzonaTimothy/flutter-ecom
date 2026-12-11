import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:heroine/heroine.dart';

import '../../base/res/styles/app_styles.dart';
import '../../wishlist/controllers/wishlist_controller.dart';
import 'product_image_viewer.dart';
import 'retry_network_image.dart';
import '../utils/currency.dart';

class ProductCard extends StatelessWidget {
  final int productId;
  final String imagePath;
  final String title;

  /// The product's normal price.
  final String? regularPrice;

  /// The discounted price, when there is one.
  final String? salePrice;
  final double rating;

  /// Units in stock; drives "Only 3 left" and "Sold out". Null hides them.
  final int? stock;

  /// Units sold; shown as "1.2k sold" once it is meaningful.
  final int? soldCount;
  final VoidCallback? onTap;

  const ProductCard({
    super.key,
    required this.productId,
    required this.imagePath,
    required this.title,
    required this.regularPrice,
    this.salePrice,
    required this.rating,
    this.stock,
    this.soldCount,
    required this.onTap,
  });

  /// Below this many units, show "Only N left".
  static const int lowStockAt = 5;

  /// Don't show sold counts until they help ("3 sold" reads as unpopular).
  static const int showSoldFrom = 10;

  static String compactCount(int n) {
    if (n < 1000) return '$n';
    final k = n / 1000;
    return '${k >= 10 ? k.toStringAsFixed(0) : k.toStringAsFixed(1).replaceAll('.0', '')}k';
  }

  /// The one stock/popularity line under the price, or null for none.
  static (String, bool)? signalFor({int? stock, int? soldCount}) {
    if (stock != null && stock <= 0) return ('Sold out', true);
    if (stock != null && stock <= lowStockAt) return ('Only $stock left', true);
    if (soldCount != null && soldCount >= showSoldFrom) {
      return ('${compactCount(soldCount)} sold', false);
    }
    return null;
  }

  static const double _inset = 6;
  static const double _textPadH = 10;

  /// Grid cell height that gives a square image for a card [width] wide.
  /// Every card then shares the same image aspect ratio and crop.
  static double extentFor(double width, TextScaler scaler) {
    final title = scaler.scale(AppType.cardTitle.fontSize!) * 1.3 * 2;
    final price = scaler.scale(AppType.price.fontSize!) * 1.25;
    final signal = scaler.scale(AppType.meta.fontSize!) * 1.4 + 2;
    const fixed = _inset * 2 + 10 + 6 + 12; // frame + gaps + bottom pad
    return (width - _inset * 2) + title + price + signal + fixed;
  }

  @override
  Widget build(BuildContext context) {
    final wishlistController = Get.find<WishlistController>();
    final regular = double.tryParse(regularPrice ?? '') ?? 0;
    final sale = double.tryParse(salePrice ?? '') ?? 0;
    final hasDiscount = sale > 0 && regular > sale;
    final shownPrice = hasDiscount || regular <= 0 ? salePrice ?? '0' : regularPrice!;
    final percentOff = hasDiscount ? ((1 - sale / regular) * 100).round() : 0;
    final signal = signalFor(stock: stock, soldCount: soldCount);
    final soldOut = stock != null && stock! <= 0;

    return _Pressable(
      onTap: onTap,
      semanticLabel: [
        title,
        Money.base(shownPrice),
        if (percentOff > 0) '$percentOff% off',
        if (signal != null) signal.$1,
      ].join(', '),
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
                        child: Opacity(
                          opacity: soldOut ? 0.45 : 1,
                          child: RetryNetworkImage(
                            imagePath,
                            width: double.infinity,
                            height: double.infinity,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (percentOff >= 5)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: _DiscountBadge(percent: percentOff),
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
                  Text(Money.base(shownPrice), style: AppType.price),
                  if (hasDiscount) ...[
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        Money.base(regularPrice),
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
            // Always reserve the line so cards in a row stay aligned.
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  _textPadH - _inset, 0, _textPadH - _inset, 0),
              child: SizedBox(
                height: MediaQuery.textScalerOf(context)
                        .scale(AppType.meta.fontSize!) *
                    1.4,
                child: signal == null
                    ? null
                    : Text(
                        signal.$1,
                        maxLines: 1,
                        style: AppType.meta.copyWith(
                          color: signal.$2
                              ? AppStyles.danger
                              : AppStyles.inkSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DiscountBadge extends StatelessWidget {
  const _DiscountBadge({required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppStyles.danger,
        borderRadius: BorderRadius.circular(AppStyles.radiusPill),
      ),
      child: Text(
        '-$percent%',
        style: AppType.meta.copyWith(
            fontSize: 11, color: Colors.white, fontWeight: FontWeight.w700),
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
