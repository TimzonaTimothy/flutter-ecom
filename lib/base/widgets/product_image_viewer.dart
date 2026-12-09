import 'package:flutter/material.dart';
import 'package:heroine/heroine.dart';

/// Shared heroine tag for a product's main image, so the product card,
/// the product detail page and the full-screen viewer all fly together.
Object productHeroTag(int productId) => 'product-image-$productId';

/// Spring used for all product image transitions.
const Motion productHeroMotion = CupertinoMotion.smooth();

/// Shuttle used for all product image transitions.
const HeroineShuttleBuilder productHeroShuttle = SafeFadeShuttleBuilder();

/// Cross-fades between the two heroines, like heroine's `FadeShuttleBuilder`,
/// but reads both widgets once when the flight starts.
///
/// The stock builder reads `fromHeroContext.widget` on every animation frame,
/// which throws "Null check operator used on a null value" if either screen
/// rebuilds mid-flight (e.g. a list refreshing behind a popping route).
class SafeFadeShuttleBuilder extends HeroineShuttleBuilder {
  const SafeFadeShuttleBuilder({super.curve});

  @override
  Widget call(
    BuildContext flightContext,
    Animation<double> animation,
    HeroFlightDirection flightDirection,
    BuildContext fromHeroContext,
    BuildContext toHeroContext,
  ) {
    final Widget? from = fromHeroContext.mounted ? fromHeroContext.widget : null;
    final Widget? to = toHeroContext.mounted ? toHeroContext.widget : null;
    if (from == null && to == null) return const SizedBox.shrink();
    if (from == null || to == null) return from ?? to!;

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = (flightDirection == HeroFlightDirection.push
                ? animation.value
                : 1 - animation.value)
            .clamp(0.0, 1.0);
        return Stack(
          fit: StackFit.expand,
          children: [
            if (t < 1) Opacity(opacity: 1 - t, child: from),
            if (t > 0) Opacity(opacity: t, child: to),
          ],
        );
      },
    );
  }

  @override
  List<Object?> get props => [curve];
}

/// Full-screen, swipeable, pinch-to-zoom product image gallery.
///
/// Drag an image up/down to dismiss it back into the page it came from.
class ProductImageViewer extends StatefulWidget {
  const ProductImageViewer({
    super.key,
    required this.images,
    required this.heroTag,
    this.initialIndex = 0,
    this.onIndexChanged,
  });

  final List<String> images;
  final Object heroTag;
  final int initialIndex;

  /// Called when the user swipes to another image, so the page underneath
  /// can show the same image and the heroine lands in the right place.
  final ValueChanged<int>? onIndexChanged;

  static Future<void> open(
    BuildContext context, {
    required List<String> images,
    required Object heroTag,
    int initialIndex = 0,
    ValueChanged<int>? onIndexChanged,
  }) {
    if (images.isEmpty) return Future.value();
    return Navigator.of(context).push(
      _HeroineFadeRoute<void>(
        builder: (_) => ProductImageViewer(
          images: images,
          heroTag: heroTag,
          initialIndex: initialIndex,
          onIndexChanged: onIndexChanged,
        ),
      ),
    );
  }

  @override
  State<ProductImageViewer> createState() => _ProductImageViewerState();
}

class _ProductImageViewerState extends State<ProductImageViewer> {
  late final PageController _pageController;
  late int _current;
  bool _zoomed = false;

  @override
  void initState() {
    super.initState();
    _current = widget.initialIndex.clamp(0, widget.images.length - 1);
    _pageController = PageController(initialPage: _current);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // Only the visible image carries the shared tag; the others get unique tags
  // so there is never more than one matching heroine on this route.
  Object _tagFor(int index) =>
      index == _current ? widget.heroTag : '${widget.heroTag}-viewer-$index';

  @override
  Widget build(BuildContext context) {
    return ReactToHeroineDismiss(
      builder: (context, progress, offset, child) => ColoredBox(
        color: Colors.black.withValues(alpha: (1 - progress).clamp(0, 1)),
        child: child,
      ),
      child: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            physics: _zoomed
                ? const NeverScrollableScrollPhysics()
                : const PageScrollPhysics(),
            itemCount: widget.images.length,
            onPageChanged: (index) {
              setState(() => _current = index);
              widget.onIndexChanged?.call(index);
            },
            itemBuilder: (context, index) => Center(
              child: DragDismissable.custom(
                axisAffinity: Axis.vertical,
                onDismiss: _zoomed ? null : () => Navigator.of(context).pop(),
                child: Heroine(
                  tag: _tagFor(index),
                  motion: productHeroMotion,
                  flightShuttleBuilder: productHeroShuttle,
                  child: _ZoomableImage(
                    url: widget.images[index],
                    onZoomChanged: (zoomed) {
                      if (zoomed != _zoomed) setState(() => _zoomed = zoomed);
                    },
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: ReactToHeroineDismiss(
              builder: (context, progress, offset, child) => Opacity(
                opacity: (1 - progress * 2).clamp(0, 1),
                child: child,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const Spacer(),
                    if (widget.images.length > 1)
                      Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: Text(
                          '${_current + 1} / ${widget.images.length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ZoomableImage extends StatefulWidget {
  const _ZoomableImage({required this.url, required this.onZoomChanged});

  final String url;
  final ValueChanged<bool> onZoomChanged;

  @override
  State<_ZoomableImage> createState() => _ZoomableImageState();
}

class _ZoomableImageState extends State<_ZoomableImage> {
  final _controller = TransformationController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return InteractiveViewer(
      transformationController: _controller,
      minScale: 1,
      maxScale: 4,
      onInteractionEnd: (_) =>
          widget.onZoomChanged(_controller.value.getMaxScaleOnAxis() > 1.01),
      child: Image.network(
        widget.url,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const Icon(
          Icons.broken_image_outlined,
          color: Colors.white54,
          size: 64,
        ),
      ),
    );
  }
}

/// Transparent route that lets the page below stay visible while the user
/// drags an image away, and reports the drag progress to the heroine.
class _HeroineFadeRoute<T> extends PageRoute<T> with HeroinePageRouteMixin<T> {
  _HeroineFadeRoute({required this.builder});

  final WidgetBuilder builder;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 300);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) =>
      builder(context);

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) =>
      FadeTransition(opacity: animation, child: child);
}
