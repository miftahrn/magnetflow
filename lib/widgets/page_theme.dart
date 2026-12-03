import 'package:flutter/material.dart';

class PageTheme extends StatelessWidget {
  const PageTheme({
    required this.accentColor,
    required this.child,
    this.lightSurfaceColor = const Color(0xFFF5F8FC),
    this.darkSurfaceColor = const Color(0xFF0B1219),
    super.key,
  });

  final Color accentColor;
  final Color lightSurfaceColor;
  final Color darkSurfaceColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final dark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: accentColor,
      brightness: brightness,
      surface: dark ? darkSurfaceColor : lightSurfaceColor,
    );

    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: scheme,
        scaffoldBackgroundColor: scheme.surface,
        appBarTheme: AppBarTheme(
          backgroundColor: scheme.surface,
          foregroundColor: scheme.onSurface,
          surfaceTintColor: Colors.transparent,
        ),
        cardTheme: CardThemeData(
          color: dark ? const Color(0xFF15212C) : Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: dark ? const Color(0xFF15212C) : const Color(0xFFF0F3F8),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: scheme.surface,
          indicatorColor: scheme.primary.withValues(alpha: 0.18),
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: dark ? const Color(0xFF15212C) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
        ),
        progressIndicatorTheme: ProgressIndicatorThemeData(
          color: scheme.primary,
        ),
      ),
      child: child,
    );
  }
}
