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

  static ThemeData buildTheme(GuiStyle style, Brightness brightness) {
    final seed = seedColorFor(style);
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
      GuiStyle.proBlue => 10.0,
      GuiStyle.emerald => 16.0,
      GuiStyle.amberStudio => 12.0,
      GuiStyle.auroraViolet => 14.0,
      GuiStyle.monochrome => 6.0,
    };

    final density = style == GuiStyle.proBlue || style == GuiStyle.monochrome
        ? VisualDensity.compact
        : VisualDensity.standard;

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      visualDensity: density,
      extensions: [
        OmniSemanticColors(
          cardRadius: radius,
          terminalBg: const Color(0xFF0F172A),
          terminalFg: const Color(0xFF94A3B8),
          isDark: isDark,
        ),
      ],
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius * 0.8),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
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
