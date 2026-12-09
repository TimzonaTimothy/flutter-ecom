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

  // Legacy names, still used across the app. They now point at the token
  // palette so older screens match: greys become warm inks, black is ink.
  static Color textColor = inkSecondary;
  static Color greColor = inkSecondary;
  static Color whiteSmokeColor = inkTertiary;
  static Color whiteColor = const Color(0xFFFFFFFF);
  static Color blackColor = ink;
  static const Color danger = Color(0xFFD64545);
  static const Color success = Color(0xFF2E8B57);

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
  // Legacy text styles, retuned to the type scale (heavier, tighter, ink).
  static TextStyle textStyle = GoogleFonts.poppins(
    fontSize: 12,
    height: 1.4,
    color: inkSecondary,
  );

  static TextStyle headLineStyle1 = GoogleFonts.poppins(
    fontSize: 26,
    height: 1.15,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.6,
    color: ink,
  );

  static TextStyle headLineStyle2 = GoogleFonts.poppins(
    fontSize: 20,
    height: 1.2,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.4,
    color: ink,
  );

  static TextStyle headLineStyle3 = GoogleFonts.poppins(
    fontSize: 16,
    height: 1.25,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    color: ink,
  );

  static TextStyle headLineStyle4 = GoogleFonts.poppins(
    fontSize: 14,
    height: 1.3,
    fontWeight: FontWeight.w500,
    color: inkTertiary,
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


/// App-wide Material theme built from the tokens, so every screen gets the
/// same surfaces, app bars, inputs, buttons, sheets and dialogs.
class AppTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppStyles.primaryColor,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppStyles.ink,
      onPrimary: AppStyles.surface,
      secondary: AppStyles.primaryColor,
      onSecondary: AppStyles.ink,
      surface: AppStyles.surface,
      onSurface: AppStyles.ink,
      onSurfaceVariant: AppStyles.inkSecondary,
      surfaceTint: Colors.transparent,
      outline: AppStyles.hairline,
      outlineVariant: AppStyles.hairline,
      error: AppStyles.danger,
    );
    final text = GoogleFonts.poppinsTextTheme().apply(
      bodyColor: AppStyles.ink,
      displayColor: AppStyles.ink,
    );
    final mdRadius = BorderRadius.circular(AppStyles.radiusMd);
    const pill = StadiumBorder();

    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: mdRadius,
          borderSide: BorderSide(color: c, width: w),
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: text,
      scaffoldBackgroundColor: AppStyles.bgColor,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: AppStyles.bgColor,
        foregroundColor: AppStyles.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        toolbarHeight: 64,
        iconTheme: const IconThemeData(color: AppStyles.ink, size: 22),
        titleTextStyle: AppType.section.copyWith(fontSize: 17),
      ),
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) =>
            const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
      ),
      iconTheme: const IconThemeData(color: AppStyles.ink),
      dividerTheme: const DividerThemeData(
          color: AppStyles.hairline, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppStyles.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: AppType.label.copyWith(
            color: AppStyles.inkTertiary, fontWeight: FontWeight.w500),
        labelStyle: AppType.label.copyWith(color: AppStyles.inkSecondary),
        floatingLabelStyle: AppType.label,
        prefixIconColor: AppStyles.inkSecondary,
        suffixIconColor: AppStyles.inkSecondary,
        border: border(AppStyles.hairline),
        enabledBorder: border(AppStyles.hairline),
        focusedBorder: border(AppStyles.ink, 1.4),
        errorBorder: border(AppStyles.danger),
        focusedErrorBorder: border(AppStyles.danger, 1.4),
        disabledBorder: border(AppStyles.hairline),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppStyles.primaryColor,
          foregroundColor: AppStyles.ink,
          disabledBackgroundColor: AppStyles.surfaceSunken,
          disabledForegroundColor: AppStyles.inkTertiary,
          elevation: 0,
          minimumSize: const Size(64, 52),
          shape: pill,
          textStyle: AppType.label.copyWith(fontSize: 15),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppStyles.ink,
          foregroundColor: AppStyles.surface,
          minimumSize: const Size(64, 52),
          shape: pill,
          textStyle: AppType.label.copyWith(fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppStyles.ink,
          backgroundColor: AppStyles.surface,
          side: const BorderSide(color: AppStyles.hairline),
          minimumSize: const Size(64, 52),
          shape: pill,
          textStyle: AppType.label.copyWith(fontSize: 15),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppStyles.ink,
          textStyle: AppType.label,
          shape: pill,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: AppStyles.ink),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppStyles.ink,
        foregroundColor: AppStyles.surface,
        elevation: 0,
        shape: StadiumBorder(),
      ),
      cardTheme: CardThemeData(
        color: AppStyles.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppStyles.radiusLg),
          side: const BorderSide(color: AppStyles.hairline),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: AppStyles.inkSecondary,
        textColor: AppStyles.ink,
        titleTextStyle: AppType.titleStrong.copyWith(fontWeight: FontWeight.w500),
        subtitleTextStyle: AppType.meta,
        shape: RoundedRectangleBorder(borderRadius: mdRadius),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppStyles.surface,
        selectedColor: AppStyles.ink,
        secondarySelectedColor: AppStyles.ink,
        labelStyle: AppType.label.copyWith(color: AppStyles.inkSecondary),
        secondaryLabelStyle: AppType.label.copyWith(color: AppStyles.surface),
        checkmarkColor: AppStyles.surface,
        side: const BorderSide(color: AppStyles.hairline),
        shape: const StadiumBorder(),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected)
                ? AppStyles.surface
                : AppStyles.inkTertiary),
        trackColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected)
                ? AppStyles.primaryColor
                : AppStyles.surfaceSunken),
        trackOutlineColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected)
                ? AppStyles.primaryColor
                : AppStyles.hairline),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected) ? AppStyles.ink : null),
        checkColor: const WidgetStatePropertyAll(AppStyles.surface),
        side: const BorderSide(color: AppStyles.inkTertiary, width: 1.4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected)
                ? AppStyles.ink
                : AppStyles.inkTertiary),
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: AppStyles.ink,
        inactiveTrackColor: AppStyles.hairline,
        thumbColor: AppStyles.ink,
        overlayColor: Color(0x141B1A17),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppStyles.ink,
        linearTrackColor: AppStyles.hairline,
        circularTrackColor: Colors.transparent,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: AppStyles.ink,
        unselectedLabelColor: AppStyles.inkTertiary,
        labelStyle: AppType.label,
        unselectedLabelStyle: AppType.label,
        indicatorColor: AppStyles.ink,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: AppStyles.hairline,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppStyles.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppStyles.radiusLg)),
        titleTextStyle: AppType.section,
        contentTextStyle: AppType.label.copyWith(
            color: AppStyles.inkSecondary, fontWeight: FontWeight.w400),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppStyles.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: AppStyles.hairline,
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(AppStyles.radiusLg)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppStyles.ink,
        contentTextStyle: AppType.label.copyWith(color: AppStyles.surface),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: mdRadius),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: AppStyles.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: mdRadius),
        textStyle: AppType.label,
      ),
    );
  }
}
