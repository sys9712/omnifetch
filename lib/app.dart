import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omnifetch/l10n/app_localizations.dart';
import 'package:omnifetch/state/providers.dart';
import 'package:omnifetch/state/settings_controller.dart';
import 'package:omnifetch/ui/screens/home_shell.dart';
import 'package:omnifetch/ui/theme/app_tokens.dart';

class OmniFetchApp extends ConsumerWidget {
  const OmniFetchApp({super.key});

  static Color seedColorFor(GuiStyle style) {
    switch (style) {
      case GuiStyle.proBlue:
        return const Color(0xFF2563EB);
      case GuiStyle.emerald:
        return const Color(0xFF059669);
      case GuiStyle.amberStudio:
        return const Color(0xFFD97706);
      case GuiStyle.auroraViolet:
        return const Color(0xFF7C3AED);
      case GuiStyle.monochrome:
        return const Color(0xFF475569);
    }
  }

  static Color _secondaryWashFor(GuiStyle style) {
    switch (style) {
      case GuiStyle.proBlue:
        return const Color(0xFFD4B483); // Warm champagne gold accent
      case GuiStyle.emerald:
        return const Color(0xFF38BDF8); // Soft ice-cyan mist
      case GuiStyle.amberStudio:
        return const Color(0xFFF472B6); // Warm rose-amber glow
      case GuiStyle.auroraViolet:
        return const Color(0xFF2DD4BF); // Aurora teal mist
      case GuiStyle.monochrome:
        return const Color(0xFF94A3B8); // Cool silver mist
    }
  }

  static ThemeData buildTheme(GuiStyle style, Brightness brightness) {
    final seed = seedColorFor(style);
    final secondaryWash = _secondaryWashFor(style);
    final isDark = brightness == Brightness.dark;
    final ColorScheme scheme;
    if (style == GuiStyle.monochrome) {
      scheme = isDark
          ? const ColorScheme.dark(
              primary: Color(0xFFE2E8F0),
              onPrimary: Color(0xFF0F172A),
              secondary: Color(0xFF94A3B8),
              surface: Color(0xFF0B0F14),
            )
          : const ColorScheme.light(
              primary: Color(0xFF1E293B),
              onPrimary: Colors.white,
              secondary: Color(0xFF475569),
              surface: Color(0xFFF8FAFC),
            );
    } else {
      scheme = ColorScheme.fromSeed(
        seedColor: seed,
        brightness: brightness,
      );
    }

    final radius = switch (style) {
      GuiStyle.proBlue => 12.0,
      GuiStyle.emerald => 16.0,
      GuiStyle.amberStudio => 12.0,
      GuiStyle.auroraViolet => 14.0,
      GuiStyle.monochrome => 8.0,
    };

    final density = style == GuiStyle.proBlue || style == GuiStyle.monochrome
        ? VisualDensity.compact
        : VisualDensity.standard;

    final ambientBase = isDark
        ? Color.alphaBlend(seed.withValues(alpha: 0.04), const Color(0xFF0B0F18))
        : Color.alphaBlend(seed.withValues(alpha: 0.025), const Color(0xFFF7F9FC));

    final cardSurface = isDark
        ? Color.alphaBlend(
            scheme.surfaceContainerLow.withValues(alpha: 0.86),
            const Color(0xFF111827).withValues(alpha: 0.82),
          )
        : Colors.white.withValues(alpha: 0.86);

    final ambientShadowColor = isDark
        ? Colors.black
        : Color.alphaBlend(seed.withValues(alpha: 0.35), const Color(0xFF0F172A));

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      visualDensity: density,
      scaffoldBackgroundColor: ambientBase,
      extensions: [
        OmniSemanticColors(
          cardRadius: radius,
          terminalBg: const Color(0xFF0F172A),
          terminalFg: const Color(0xFF94A3B8),
          ambientBase: ambientBase,
          ambientGlowPrimary: seed,
          ambientGlowSecondary: secondaryWash,
          cardSurface: cardSurface,
          ambientShadowColor: ambientShadowColor,
          isDark: isDark,
        ),
      ],
      cardTheme: CardThemeData(
        elevation: isDark ? 8 : 5,
        shadowColor: ambientShadowColor.withValues(alpha: isDark ? 0.45 : 0.14),
        surfaceTintColor: Colors.transparent,
        color: cardSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: isDark ? 0.45 : 0.60),
          ),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: cardSurface.withValues(alpha: isDark ? 0.55 : 0.65),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardSurface.withValues(alpha: isDark ? 0.85 : 0.90),
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? Colors.white.withValues(alpha: 0.03)
            : Colors.white.withValues(alpha: 0.72),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius * 0.8),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 2,
          shadowColor: seed.withValues(alpha: isDark ? 0.40 : 0.28),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius * 0.8),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius * 0.8),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return MaterialApp(
      title: 'OmniFetch',
      onGenerateTitle: (context) =>
          AppLocalizations.of(context)?.appTitle ?? 'OmniFetch',
      debugShowCheckedModeBanner: false,
      themeMode: settings.themeMode,
      locale: settings.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildTheme(settings.guiStyle, Brightness.light),
      darkTheme: buildTheme(settings.guiStyle, Brightness.dark),
      home: const HomeShell(),
    );
  }
}
