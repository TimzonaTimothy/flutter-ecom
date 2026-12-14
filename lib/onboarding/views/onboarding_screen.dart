import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../auth/views/sign_in.dart';
import '../../base/res/styles/app_styles.dart';
import '../../base/utils/wrapper.dart';
import '../../base/widgets/primary_button.dart';
import '../models/onboarding_model.dart';

/// First-launch tour: three short slides that say what's specific about the
/// store, then straight into shopping as a guest. Skippable at any point;
/// returning shoppers can go to sign-in from the last slide.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  static const seenKey = 'has_seen_onboarding';

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  late final List<OnboardingSlide> _slides = onboardingSlides();
  int _index = 0;
  bool _finishing = false;

  bool get _isLast => _index == _slides.length - 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final slide in _slides) {
      precacheImage(AssetImage(slide.image), context);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish({bool signIn = false}) async {
    if (_finishing) return;
    _finishing = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(OnboardingScreen.seenKey, true);
    Get.offAll(
      () => const AppWrapper(),
      transition: Transition.fadeIn,
      duration: const Duration(milliseconds: 350),
    );
    if (signIn) {
      Get.to(
        () => const SignInScreen(),
        transition: Transition.rightToLeftWithFade,
        duration: const Duration(milliseconds: 400),
      );
    }
  }

  void _goTo(int page) {
    if (MediaQuery.of(context).disableAnimations) {
      _controller.jumpToPage(page);
    } else {
      _controller.animateToPage(page,
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeOutCubic);
    }
  }

  void _next() => _isLast ? _finish() : _goTo(_index + 1);

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Light clock and icons over the photos.
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            PageView.builder(
              controller: _controller,
              itemCount: _slides.length,
              onPageChanged: (i) {
                HapticFeedback.selectionClick();
                setState(() => _index = i);
              },
              itemBuilder: (_, i) => _SlidePage(
                slide: _slides[i],
                index: i,
                count: _slides.length,
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: AnimatedOpacity(
                      opacity: _isLast ? 0 : 1,
                      duration: const Duration(milliseconds: 200),
                      child: IgnorePointer(
                        ignoring: _isLast,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(0, 4, 8, 0),
                          child: TextButton(
                            onPressed: _finish,
                            style: TextButton.styleFrom(
                                foregroundColor: Colors.white),
                            child: const Text('Skip'),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                    child: Column(
                      children: [
                        _Dots(
                          count: _slides.length,
                          index: _index,
                          onTap: _goTo,
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: PrimaryButton(
                            text: _isLast ? 'Start shopping' : 'Next',
                            onTap: _next,
                          ),
                        ),
                        // Same height on every slide so nothing jumps.
                        SizedBox(
                          height: 48,
                          child: AnimatedOpacity(
                            opacity: _isLast ? 1 : 0,
                            duration: const Duration(milliseconds: 200),
                            child: IgnorePointer(
                              ignoring: !_isLast,
                              child: TextButton(
                                onPressed: () => _finish(signIn: true),
                                style: TextButton.styleFrom(
                                    foregroundColor: Colors.white),
                                child: const Text(
                                    'I already have an account'),
                              ),
                            ),
                          ),
                        ),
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

/// Photo, readable gradient and copy. The text sits above the shared
/// controls and swipes with its photo.
class _SlidePage extends StatelessWidget {
  const _SlidePage({
    required this.slide,
    required this.index,
    required this.count,
  });

  final OnboardingSlide slide;
  final int index;
  final int count;

  // Dots (28) + gap (24) + button (~56) + sign-in link (48) + padding,
  // plus breathing room between the text and the dots.
  static const double _controlsHeight = 196;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Semantics(
      label: 'Page ${index + 1} of $count',
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            slide.image,
            fit: BoxFit.cover,
            alignment: slide.alignment,
            excludeFromSemantics: true,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0, 0.18, 0.42, 0.72, 1],
                colors: [
                  Color(0x66000000), // keeps the clock and Skip readable
                  Color(0x00000000),
                  Color(0x00000000),
                  Color(0xCC000000),
                  Color(0xF2000000),
                ],
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: _controlsHeight + bottomInset + 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  slide.title,
                  style: AppType.display.copyWith(
                    color: Colors.white,
                    fontSize: 30,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  slide.body,
                  style: AppType.label.copyWith(
                    color: Colors.white.withValues(alpha: 0.82),
                    fontWeight: FontWeight.w400,
                    fontSize: 16,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index, required this.onTap});

  final int count;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Page ${index + 1} of $count',
      excludeSemantics: true,
      child: Row(
        children: [
          for (var i = 0; i < count; i++)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onTap(i),
              child: Padding(
                // Bigger touch area than the dot itself.
                padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 10),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutCubic,
                  height: 8,
                  width: i == index ? 24 : 8,
                  decoration: BoxDecoration(
                    color: i == index
                        ? AppStyles.primaryColor
                        : Colors.white.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(AppStyles.radiusPill),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
