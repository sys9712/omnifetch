import 'package:flutter/material.dart';

/// 4px-base spacing scale used across all OmniFetch screens.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
}

/// Centralized responsive breakpoints for Desktop, Tablet, and Mobile.
abstract final class AppBreakpoints {
  /// Minimum panel width to show desktop aligned StreamTable columns.
  static const double streamTable = 500;

  /// Below this width, SettingsScreen stacks labels above controls.
  static const double compactSettings = 560;

  /// At or above this width, HomeShell uses NavigationRail instead of NavigationBar.
  static const double navigationRail = 720;

  /// At or above this width, DiscoverScreen uses a 2-column Pro workspace.
  static const double twoColumnWorkspace = 900;
}

/// Maximum readable content widths for centered desktop views.
abstract final class AppMaxWidths {
  static const double gateCard = 440;
  static const double settings = 760;
  static const double workspace = 1120;
}

/// Semantic color and geometry tokens attached via [ThemeExtension].
class OmniSemanticColors extends ThemeExtension<OmniSemanticColors> {
  const OmniSemanticColors({
    required this.cardRadius,
    required this.terminalBg,
    required this.terminalFg,
    required this.isDark,
  });

  final double cardRadius;
  final Color terminalBg;
  final Color terminalFg;
  final bool isDark;

  static OmniSemanticColors of(BuildContext context) {
    final ext = Theme.of(context).extension<OmniSemanticColors>();
    if (ext != null) return ext;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return OmniSemanticColors(
      cardRadius: 10,
      terminalBg: const Color(0xFF0F172A),
      terminalFg: const Color(0xFF94A3B8),
      isDark: dark,
    );
  }

  /// Returns WCAG-AA paired `(background, foreground)` colors for a codec badge.
  (Color, Color) codecColors(String codec, ColorScheme scheme) {
    switch (codec.toUpperCase()) {
      case 'H.264':
        return isDark
            ? (const Color(0xFF1E3A5F), const Color(0xFF93C5FD))
            : (const Color(0xFFDBEAFE), const Color(0xFF1D4ED8));
      case 'VP9':
        return isDark
            ? (const Color(0xFF3B1F5E), const Color(0xFFC4B5FD))
            : (const Color(0xFFEDE9FE), const Color(0xFF6D28D9));
      case 'AV1':
        return isDark
            ? (const Color(0xFF14422B), const Color(0xFF86EFAC))
            : (const Color(0xFFDCFCE7), const Color(0xFF15803D));
      case 'HEVC':
        return isDark
            ? (const Color(0xFF4A2511), const Color(0xFFFDBA74))
            : (const Color(0xFFFFEDD5), const Color(0xFFC2410C));
      case 'OPUS':
        return isDark
            ? (const Color(0xFF134E4A), const Color(0xFF5EEAD4))
            : (const Color(0xFFCCFBF1), const Color(0xFF0F766E));
      case 'AAC':
        return isDark
            ? (const Color(0xFF4C2B08), const Color(0xFFFCD34D))
            : (const Color(0xFFFEF3C7), const Color(0xFFB45309));
      default:
        return (scheme.surfaceContainerHighest, scheme.onSurfaceVariant);
    }
  }

  @override
  OmniSemanticColors copyWith({
    double? cardRadius,
    Color? terminalBg,
    Color? terminalFg,
    bool? isDark,
  }) {
    return OmniSemanticColors(
      cardRadius: cardRadius ?? this.cardRadius,
      terminalBg: terminalBg ?? this.terminalBg,
      terminalFg: terminalFg ?? this.terminalFg,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  OmniSemanticColors lerp(ThemeExtension<OmniSemanticColors>? other, double t) {
    if (other is! OmniSemanticColors) return this;
    return OmniSemanticColors(
      cardRadius: cardRadius + (other.cardRadius - cardRadius) * t,
      terminalBg: Color.lerp(terminalBg, other.terminalBg, t) ?? terminalBg,
      terminalFg: Color.lerp(terminalFg, other.terminalFg, t) ?? terminalFg,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}
