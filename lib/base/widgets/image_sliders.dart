import 'dart:async';

import 'package:flutter/material.dart';

import '../res/styles/app_styles.dart';
import 'retry_network_image.dart';

class HeroSlide {
  const HeroSlide({
    required this.imageUrl,
    required this.eyebrow,
    required this.headline,
    required this.cta,
    this.onTap,
  });

  final String imageUrl;
  final String eyebrow;
  final String headline;
  final String cta;
  final VoidCallback? onTap;
}

/// Editorial hero: duotone photography, a type overlay and one CTA.
/// Auto-advances with a light parallax; stops when the user drags or when
/// the OS asks for reduced motion.
class ImageSliders extends StatefulWidget {
  const ImageSliders({super.key, required this.slides, this.height = 196});

  final List<HeroSlide> slides;
  final double height;

  @override
  State<ImageSliders> createState() => _ImageSlidersState();
}

class _ImageSlidersState extends State<ImageSliders> {
  static const _interval = Duration(seconds: 5);

  final _controller = PageController();
  Timer? _timer;
  int _page = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _restartTimer();
  }

  @override
  void didUpdateWidget(ImageSliders oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.slides.length != widget.slides.length) {
      _page = 0;
      _restartTimer();
    }
  }

  void _restartTimer() {
    _timer?.cancel();
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion || widget.slides.length < 2) return;
    _timer = Timer.periodic(_interval, (_) {
      if (!mounted || !_controller.hasClients) return;
      final next = (_page + 1) % widget.slides.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.slides.isEmpty) return const SizedBox.shrink();
    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        color: AppStyles.ink,
        borderRadius: BorderRadius.circular(AppStyles.radiusLg),
        boxShadow: AppStyles.elevation2,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          NotificationListener<ScrollStartNotification>(
            onNotification: (n) {
              if (n.dragDetails != null) _timer?.cancel(); // user took over
              return false;
            },
            child: PageView.builder(
              controller: _controller,
              itemCount: widget.slides.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (context, index) => AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  double offset = 0;
                  if (_controller.hasClients &&
                      _controller.position.haveDimensions) {
                    offset = (_controller.page ?? 0) - index;
                  }
                  return _SlideView(
                    slide: widget.slides[index],
                    parallax: offset.clamp(-1.0, 1.0),
                  );
                },
              ),
            ),
          ),
          Positioned(
            right: 18,
            bottom: 20,
            child: _PageDots(count: widget.slides.length, index: _page),
          ),
        ],
      ),
    );
  }
}

/// Maps image luminance onto a ramp from ink to warm sand.
ColorFilter _duotone(Color dark, Color light) {
  // out = dark + luminance(in) * (light - dark); inputs are 0-255, so the
  // per-channel coefficients use 0-1 color values and the offset uses 0-255.
  List<double> row(double d, double l) {
    final k = l - d;
    return [k * 0.2126, k * 0.7152, k * 0.0722, 0, d * 255];
  }

  return ColorFilter.matrix([
    ...row(dark.r, light.r),
    ...row(dark.g, light.g),
    ...row(dark.b, light.b),
    0, 0, 0, 1, 0,
  ]);
}

final _heroDuotone = _duotone(const Color(0xFF1B1A17), const Color(0xFFE9D8BF));

class _SlideView extends StatelessWidget {
  const _SlideView({required this.slide, required this.parallax});

  final HeroSlide slide;
  final double parallax;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: slide.onTap != null,
      label: '${slide.headline.replaceAll('\n', ' ')}. ${slide.cta}',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: slide.onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Image drifts slower than the page for depth.
            Transform.translate(
              offset: Offset(parallax * 60, 0),
              child: Transform.scale(
                scale: 1.2,
                child: ColorFiltered(
                  colorFilter: _heroDuotone,
                  child: RetryNetworkImage(slide.imageUrl,
                      width: double.infinity, height: double.infinity),
                ),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Color(0xE61B1A17), Color(0x661B1A17), Color(0x001B1A17)],
                  stops: [0, 0.55, 1],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(slide.eyebrow.toUpperCase(),
                      style: AppType.eyebrow.copyWith(
                          color: AppStyles.surface.withValues(alpha: 0.75))),
                  const SizedBox(height: 8),
                  Text(slide.headline,
                      style: AppType.display, maxLines: 2),
                  const Spacer(),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppStyles.primaryColor,
                      borderRadius: BorderRadius.circular(AppStyles.radiusPill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(slide.cta, style: AppType.label),
                        const SizedBox(width: 6),
                        const Icon(Icons.arrow_forward_rounded,
                            size: 16, color: AppStyles.ink),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (i) {
        final active = i == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          margin: const EdgeInsets.only(left: 5),
          width: active ? 18 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: AppStyles.surface.withValues(alpha: active ? 1 : 0.45),
            borderRadius: BorderRadius.circular(AppStyles.radiusPill),
          ),
        );
      }),
    );
  }
}
