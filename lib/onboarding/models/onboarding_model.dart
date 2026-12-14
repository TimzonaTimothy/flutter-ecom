import 'package:flutter/painting.dart';

import '../../base/res/app_info.dart';
import '../../base/res/media.dart';
import '../../base/utils/currency.dart';

/// One onboarding slide: a full-bleed photo with a title and one line of
/// supporting text.
class OnboardingSlide {
  const OnboardingSlide({
    required this.image,
    required this.title,
    required this.body,
    this.alignment = Alignment.center,
  });

  final String image;
  final String title;
  final String body;

  /// Which part of the photo to keep when it's cropped to the screen.
  final Alignment alignment;
}

/// Free-shipping threshold in the base currency (USD); matches the API's
/// FREE_SHIPPING_THRESHOLD default and is shown in the shopper's currency.
const double freeShippingThresholdUsd = 50;

/// The tour sells what is true and specific about this store. Built on
/// demand so amounts use the shopper's currency.
List<OnboardingSlide> onboardingSlides() => [
      OnboardingSlide(
        image: AppMedia.onborading2,
        title: "Styles you'll love",
        body:
            'Sneakers, jackets, watches and more from ${AppInfo.name}, with new drops every week.',
        alignment: const Alignment(0, -0.4),
      ),
      OnboardingSlide(
        image: AppMedia.onborading3,
        title: 'Know when it arrives',
        body:
            'See your delivery date before you pay. Free shipping on orders over ${Money.base(freeShippingThresholdUsd)}.',
      ),
      OnboardingSlide(
        image: AppMedia.onborading1,
        title: 'Shop with confidence',
        body:
            'Easy 30-day returns, secure checkout, and money off when your friends join.',
      ),
    ];
