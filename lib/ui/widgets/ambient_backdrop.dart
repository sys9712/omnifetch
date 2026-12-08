import 'package:flutter/material.dart';
import 'package:omnifetch/ui/theme/app_tokens.dart';

/// Atmospheric misty-wash backdrop behind the entire application.
/// Combines a gentle diagonal tint with dual-corner radial washes derived from
/// the active [GuiStyle] so both Light and Dark modes show a refined, clearly
/// perceptible watercolor / studio aura.
class OmniAmbientBackdrop extends StatelessWidget {
  const OmniAmbientBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final semantic = OmniSemanticColors.of(context);
    final isDark = semantic.isDark;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Subtle diagonal misty canvas base
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.alphaBlend(
                  semantic.ambientGlowPrimary
                      .withValues(alpha: isDark ? 0.14 : 0.08),
                  semantic.ambientBase,
                ),
                semantic.ambientBase,
                Color.alphaBlend(
                  semantic.ambientGlowSecondary
                      .withValues(alpha: isDark ? 0.12 : 0.09),
                  semantic.ambientBase,
                ),
              ],
            ),
          ),
        ),

        // Top-left luminous primary misty wash
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(-0.85, -0.80),
                radius: 1.05,
                colors: [
                  semantic.ambientGlowPrimary
                      .withValues(alpha: isDark ? 0.30 : 0.22),
                  semantic.ambientGlowPrimary
                      .withValues(alpha: isDark ? 0.10 : 0.07),
                  semantic.ambientGlowPrimary.withValues(alpha: 0.0),
                ],
                stops: const [0.0, 0.45, 1.0],
              ),
            ),
          ),
        ),

        // Bottom-right warm champagne / complementary misty wash
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0.88, 0.85),
                radius: 1.05,
                colors: [
                  semantic.ambientGlowSecondary
                      .withValues(alpha: isDark ? 0.24 : 0.20),
                  semantic.ambientGlowSecondary
                      .withValues(alpha: isDark ? 0.08 : 0.06),
                  semantic.ambientGlowSecondary.withValues(alpha: 0.0),
                ],
                stops: const [0.0, 0.45, 1.0],
              ),
            ),
          ),
        ),

        child,
      ],
    );
  }
}

/// Studio surface card with true multi-layered diffused ambient BoxShadow
/// (far more refined and visible in both Light & Dark modes than Material's
/// default elevation shadow).
class OmniCard extends StatelessWidget {
  const OmniCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.color,
    this.borderColor,
    this.clipBehavior = Clip.none,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final Color? borderColor;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final semantic = OmniSemanticColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(semantic.cardRadius);

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: color ?? semantic.cardSurface,
        borderRadius: radius,
        border: Border.all(
          color: borderColor ??
              (semantic.isDark
                  ? Colors.white.withValues(alpha: 0.11)
                  : scheme.outlineVariant.withValues(alpha: 0.55)),
        ),
        boxShadow: semantic.diffusedShadow,
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: radius,
        clipBehavior: clipBehavior == Clip.none ? Clip.antiAlias : clipBehavior,
        child: padding != null ? Padding(padding: padding!, child: child) : child,
      ),
    );
  }
}
