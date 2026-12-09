import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

Color primary = const Color(0xFFFF8901);

/// Design tokens.
///
/// Color roles:
/// - [ink] / [inkSecondary] / [inkTertiary]: text and icons, by emphasis.
/// - [surface] on [bgColor]: cards float on a warm stone background.
/// - [primaryColor] (accent) is reserved for "act here / you are here":
///   the active tab, badges, wishlisted hearts and primary CTAs. Content on
///   the accent uses [ink], which has far better contrast than white.
class AppStyles {
  // ---- Color -------------------------------------------------------------
  static Color primaryColor = primary;
  static const Color accentTint = Color(0xFFFFEBD3);

  static Color bgColor = const Color(0xFFF6F4F0); // warm stone
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSunken = Color(0xFFEFEBE5); // image frames, tiles
  static const Color hairline = Color(0xFFE7E2DA);

  static const Color ink = Color(0xFF1B1A17);
  static const Color inkSecondary = Color(0xFF5F5A53);
  static const Color inkTertiary = Color(0xFF9A948B);

  // Legacy names, still used across the app.
  static Color textColor = const Color(0xFF757575);
  static Color greColor = const Color(0xFF555555);
  static Color whiteSmokeColor = const Color(0xFFB3B3B3);
  static Color whiteColor = const Color(0xFFFFFFFF);
  static Color blackColor = const Color(0xFF000000);

  // ---- Radius (3 tokens + pill) -------------------------------------------
  /// Inner elements: product image frames, icon tiles.
  static const double radiusSm = 14;
  /// Controls: search field, chips' container, buttons.
  static const double radiusMd = 18;
  /// Containers: cards, hero banner, nav bar.
  static const double radiusLg = 22;
  static const double radiusPill = 999;

  // ---- Elevation ----------------------------------------------------------
  /// Resting cards and controls: soft, diffused, low opacity.
  static const List<BoxShadow> elevation1 = [
    BoxShadow(color: Color(0x0F1B1A17), blurRadius: 24, offset: Offset(0, 8)),
    BoxShadow(color: Color(0x081B1A17), blurRadius: 3, offset: Offset(0, 1)),
  ];

  /// Hero banner and floating bars.
  static const List<BoxShadow> elevation2 = [
    BoxShadow(color: Color(0x1F1B1A17), blurRadius: 40, offset: Offset(0, 16)),
    BoxShadow(color: Color(0x0A1B1A17), blurRadius: 6, offset: Offset(0, 2)),
  ];

  // ---- Type ---------------------------------------------------------------
  static TextStyle textStyle = GoogleFonts.poppins(
    fontSize: 12,
    color: textColor,
  );

  static TextStyle headLineStyle1 = GoogleFonts.poppins(
    fontSize: 26,
    fontWeight: FontWeight.bold,
    color: blackColor,
  );

  static TextStyle headLineStyle2 = GoogleFonts.poppins(
    fontSize: 20,
    fontWeight: FontWeight.w500,
    color: blackColor,
  );

  static TextStyle headLineStyle3 = GoogleFonts.poppins(
    fontSize: 17,
    fontWeight: FontWeight.w500,
    color: blackColor,
  );

  static TextStyle headLineStyle4 = GoogleFonts.poppins(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: whiteSmokeColor,
  );
}

/// Type scale. Headings are heavy and tight; metadata is small and muted.
class AppType {
  /// Editorial banner headline.
  static TextStyle display = GoogleFonts.poppins(
    fontSize: 26,
    height: 1.08,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.6,
    color: AppStyles.surface,
  );

  /// Section headers ("Shop by category").
  static TextStyle section = GoogleFonts.poppins(
    fontSize: 18,
    height: 1.2,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
    color: AppStyles.ink,
  );

  /// Primary values: address, price.
  static TextStyle titleStrong = GoogleFonts.poppins(
    fontSize: 15,
    height: 1.25,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.1,
    color: AppStyles.ink,
  );

  /// Product names on cards (wrap to two lines).
  static TextStyle cardTitle = GoogleFonts.poppins(
    fontSize: 13,
    height: 1.3,
    fontWeight: FontWeight.w500,
    color: AppStyles.ink,
  );

  static TextStyle price = GoogleFonts.poppins(
    fontSize: 16,
    height: 1.0,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
    color: AppStyles.ink,
  );

  /// Controls: chips, tab labels, links, CTAs.
  static TextStyle label = GoogleFonts.poppins(
    fontSize: 13,
    height: 1.2,
    fontWeight: FontWeight.w600,
    color: AppStyles.ink,
  );

  /// Metadata: ratings, old prices, captions.
  static TextStyle meta = GoogleFonts.poppins(
    fontSize: 12,
    height: 1.2,
    fontWeight: FontWeight.w500,
    color: AppStyles.inkTertiary,
  );

  /// Small uppercase kicker above a headline.
  static TextStyle eyebrow = GoogleFonts.poppins(
    fontSize: 11,
    height: 1.2,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.4,
    color: AppStyles.surface,
  );
}
