import 'package:flutter/material.dart';

import 'package:health_fitness_tracker/core/strings.dart';

/// The four line colours of the Day Line (water, food, movement, rest).
///
/// Light values are deep enough to hold 3:1 against the ground; dark values
/// are lifted for the green-black ground. Colour never carries meaning alone:
/// every stop also has a name and a value line.
@immutable
class VitalLines extends ThemeExtension<VitalLines> {
  const VitalLines({
    required this.water,
    required this.food,
    required this.move,
    required this.rest,
  });

  final Color water;
  final Color food;
  final Color move;
  final Color rest;

  static const light = VitalLines(
    water: Color(0xFF1F6FD1),
    food: Color(0xFFD06500),
    move: Color(0xFF0B7A4B),
    rest: Color(0xFF7A3FC4),
  );

  static const dark = VitalLines(
    water: Color(0xFF7DB1FF),
    food: Color(0xFFFFB347),
    move: Color(0xFF4FD08F),
    rest: Color(0xFFBFA0FF),
  );

  static VitalLines of(BuildContext context) =>
      Theme.of(context).extension<VitalLines>() ?? light;

  @override
  VitalLines copyWith({Color? water, Color? food, Color? move, Color? rest}) =>
      VitalLines(
        water: water ?? this.water,
        food: food ?? this.food,
        move: move ?? this.move,
        rest: rest ?? this.rest,
      );

  @override
  VitalLines lerp(ThemeExtension<VitalLines>? other, double t) {
    if (other is! VitalLines) return this;
    return VitalLines(
      water: Color.lerp(water, other.water, t)!,
      food: Color.lerp(food, other.food, t)!,
      move: Color.lerp(move, other.move, t)!,
      rest: Color.lerp(rest, other.rest, t)!,
    );
  }
}

/// Material 3 light and dark themes (PRD-01 §5) in the Day Line world:
/// Atkinson Hyperlegible Next, ink-outlined surfaces instead of shadows,
/// stadium controls, fat rounded route strokes.
abstract final class AppTheme {
  static const fontFamily = 'AtkinsonHyperlegibleNext';

  static const _lightGround = Color(0xFFF6F8F5);
  static const _lightInk = Color(0xFF12201A);
  static const _darkGround = Color(0xFF0E1612);
  static const _darkInk = Color(0xFFE8F0EB);

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isLight = brightness == Brightness.light;
    final ink = isLight ? _lightInk : _darkInk;
    final ground = isLight ? _lightGround : _darkGround;
    final primary = isLight ? const Color(0xFF0B7A4B) : const Color(0xFF4FD08F);
    final scheme =
        ColorScheme.fromSeed(
          seedColor: const Color(0xFF0B7A4B),
          brightness: brightness,
        ).copyWith(
          primary: primary,
          onPrimary: isLight ? Colors.white : const Color(0xFF00391F),
          primaryContainer: isLight
              ? const Color(0xFFD3EBDC)
              : const Color(0xFF1B3A2B),
          onPrimaryContainer: isLight
              ? const Color(0xFF0B3D27)
              : const Color(0xFFCFF2DE),
          surface: ground,
          onSurface: ink,
          onSurfaceVariant: isLight
              ? const Color(0xFF4A5A52)
              : const Color(0xFFA9BBB1),
          surfaceContainerLowest: isLight
              ? Colors.white
              : const Color(0xFF121C17),
          surfaceContainerLow: isLight
              ? const Color(0xFFF0F4F1)
              : const Color(0xFF16221B),
          surfaceContainer: isLight
              ? const Color(0xFFEAF0EC)
              : const Color(0xFF1A2720),
          surfaceContainerHigh: isLight
              ? const Color(0xFFE3EAE5)
              : const Color(0xFF20302A),
          surfaceContainerHighest: isLight
              ? const Color(0xFFDCE5DF)
              : const Color(0xFF283A32),
          outline: isLight ? const Color(0xFF6B7B72) : const Color(0xFF86998E),
          outlineVariant: isLight
              ? const Color(0xFFC9D4CD)
              : const Color(0xFF34473D),
          error: isLight ? const Color(0xFFB3261E) : const Color(0xFFFFB4AB),
        );

    final base = ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      brightness: brightness,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: ground,
    );
    final text = _textTheme(base.textTheme, ink);
    final stadium = const StadiumBorder();
    final outline = BorderSide(color: scheme.outlineVariant, width: 1.5);

    return base.copyWith(
      textTheme: text,
      extensions: [isLight ? VitalLines.light : VitalLines.dark],
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: ground,
        surfaceTintColor: Colors.transparent,
        foregroundColor: ink,
        titleTextStyle: text.headlineMedium,
        titleSpacing: 20,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: outline,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      listTileTheme: ListTileThemeData(
        minVerticalPadding: 10,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
        titleTextStyle: text.titleMedium,
        subtitleTextStyle: text.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 76,
        elevation: 0,
        backgroundColor: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        indicatorShape: stadium,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => text.labelMedium?.copyWith(
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w800
                : FontWeight.w600,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 26,
            color: states.contains(WidgetState.selected)
                ? scheme.onPrimaryContainer
                : scheme.onSurfaceVariant,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 0,
        highlightElevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        extendedTextStyle: text.titleMedium,
        extendedPadding: const EdgeInsets.symmetric(horizontal: 22),
        sizeConstraints: const BoxConstraints.tightFor(width: 60, height: 60),
        extendedSizeConstraints: const BoxConstraints.tightFor(height: 60),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: stadium,
          textStyle: text.titleMedium,
          padding: const EdgeInsets.symmetric(horizontal: 24),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: stadium,
          side: BorderSide(color: scheme.outline, width: 1.5),
          textStyle: text.titleMedium,
          padding: const EdgeInsets.symmetric(horizontal: 24),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: stadium,
          textStyle: text.titleSmall,
        ),
      ),
      chipTheme: ChipThemeData(
        shape: stadium,
        side: outline,
        labelStyle: text.labelLarge,
        backgroundColor: Colors.transparent,
        selectedColor: scheme.primaryContainer,
        checkmarkColor: scheme.onPrimaryContainer,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
        isDense: false,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 2.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error, width: 2.5),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          minimumSize: const Size(48, 48),
          side: BorderSide(color: scheme.outline, width: 1.5),
        ),
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 12,
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.primaryContainer,
        thumbColor: scheme.primary,
        overlayColor: scheme.primary.withValues(alpha: 0.12),
        trackShape: const RoundedRectSliderTrackShape(),
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 14),
        tickMarkShape: SliderTickMarkShape.noTickMark,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHigh,
        linearMinHeight: 10,
        borderRadius: BorderRadius.circular(6),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        titleTextStyle: text.titleLarge,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        backgroundColor: isLight ? _lightInk : const Color(0xFFDCE8E0),
        contentTextStyle: text.bodyMedium?.copyWith(
          color: isLight ? Colors.white : const Color(0xFF0E1612),
        ),
        actionTextColor: isLight
            ? const Color(0xFF7FE0B0)
            : const Color(0xFF0B7A4B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      // Every tappable target must be at least 48 dp (PRD-01 §5).
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }

  /// One family on a strict step scale; weights 400/500/600/800 only.
  static TextTheme _textTheme(TextTheme base, Color ink) {
    TextStyle s(double size, FontWeight w, {double? height, double? spacing}) =>
        TextStyle(
          fontFamily: fontFamily,
          fontSize: size,
          fontWeight: w,
          height: height,
          letterSpacing: spacing,
          color: ink,
          fontFeatures: const [FontFeature.disable('zero')],
        );
    return base.copyWith(
      displaySmall: s(36, FontWeight.w800, height: 1.1, spacing: -0.5),
      headlineLarge: s(32, FontWeight.w800, height: 1.15, spacing: -0.4),
      headlineMedium: s(28, FontWeight.w800, height: 1.15, spacing: -0.3),
      headlineSmall: s(24, FontWeight.w800, height: 1.2),
      titleLarge: s(22, FontWeight.w800, height: 1.25),
      titleMedium: s(18, FontWeight.w800, height: 1.3),
      titleSmall: s(16, FontWeight.w600, height: 1.3),
      bodyLarge: s(17, FontWeight.w400, height: 1.45),
      bodyMedium: s(15, FontWeight.w400, height: 1.45),
      bodySmall: s(13, FontWeight.w400, height: 1.4),
      labelLarge: s(15, FontWeight.w600, height: 1.2),
      labelMedium: s(13, FontWeight.w600, height: 1.2),
      labelSmall: s(12, FontWeight.w600, height: 1.2),
    );
  }

  static const title = Strings.appName;
}
