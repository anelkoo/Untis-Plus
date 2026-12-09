import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../settings.dart';

// Slate blue: calm enough for a screen you look at many times a day, distinct from Untis' own colours.
const _seed = Color(0xFF2F5D8A);

const defaultAccent = _seed;

ThemeData appTheme(Brightness brightness, [Color seed = _seed]) => ThemeData(
  colorScheme: .fromSeed(seedColor: seed, brightness: brightness),
  inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
);

/// Glass design: black and white, see-through surfaces with a thin light edge. Dark unless the
/// user picks the light variant.
ThemeData glassTheme(Brightness brightness) {
  final dark = brightness == .dark;
  final ink = dark ? Colors.white : Colors.black;
  final page = dark ? Colors.black : const Color(0xFFFAFAFA);
  // Panes are the page colour at 60 %, so the blurred grid and lights behind them show through.
  final glass = (dark ? const Color(0xFF0A0A0A) : Colors.white).withValues(alpha: 0.6);
  final edge = BorderSide(color: ink.withValues(alpha: dark ? 0.14 : 0.10));
  final scheme = ColorScheme.fromSeed(seedColor: ink, brightness: brightness, dynamicSchemeVariant: .monochrome)
      .copyWith(
        primary: ink,
        onPrimary: page,
        surface: page,
        onSurface: ink,
        surfaceContainerHigh: glass,
        outlineVariant: edge.color,
    // Holidays and other tinted blocks: grey with text in the ink colour, never black on dark.
    tertiaryContainer: dark ? const Color(0xFF262626) : const Color(0xFFE5E5E5),
    onTertiaryContainer: ink,
    secondaryContainer: dark ? const Color(0xFF262626) : const Color(0xFFE5E5E5),
    onSecondaryContainer: ink,
    primaryContainer: dark ? const Color(0xFF262626) : const Color(0xFFE5E5E5),
    onPrimaryContainer: ink,
      );
  return ThemeData(
    colorScheme: scheme,
    // Pages are see-through; GlassBackground behind the whole app gives them their backdrop.
    scaffoldBackgroundColor: Colors.transparent,
    canvasColor: page,
    // Fades the old page out, so two see-through pages never sit on top of each other for long.
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {for (final p in TargetPlatform.values) p: ZoomPageTransitionsBuilder()},
    ),
    dividerColor: edge.color,
    inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shape: Border(bottom: edge),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: glass,
      surfaceTintColor: Colors.transparent,
      indicatorColor: ink.withValues(alpha: 0.12),
    ),
    drawerTheme: DrawerThemeData(
      backgroundColor: page.withValues(alpha: 0.55),
      surfaceTintColor: Colors.transparent,
      shape: Border(right: edge),
    ),
    cardTheme: CardThemeData(
      color: glass,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: edge),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: page.withValues(alpha: 0.8),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: edge),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: page.withValues(alpha: 0.8),
      surfaceTintColor: Colors.transparent,
    ),
  );
}

/// Frosts what lies behind [child] in the glass design; elsewhere returns [child] unchanged.
Widget glassBlur(Widget child, {BorderRadius radius = BorderRadius.zero}) => look.value.contains(Look.glass)
    ? ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18), child: child),
      )
    : child;

/// The backdrop of the glass design: two soft white lights, so the
/// see-through panes have something to blur.
class GlassBackground extends StatelessWidget {
  const GlassBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == .dark;
    Widget light(Alignment at, Color color) => Positioned.fill(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: at,
            radius: 0.9,
            colors: [
              color.withValues(alpha: dark ? 0.16 : 0.08),
              color.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
    return Stack(
      children: [
        Positioned.fill(child: ColoredBox(color: dark ? Colors.black : const Color(0xFFFAFAFA))),
        light(const Alignment(-0.9, -0.8), dark ? Colors.white : Colors.black),
        light(const Alignment(1, 0.9), dark ? Colors.white : Colors.black),
      ],
    );
  }
}
