import 'package:flutter/material.dart';
import 'package:omnifetch/ui/theme/app_tokens.dart';

/// Soft atmospheric misty-wash backdrop behind the entire application.
/// Uses subtle dual-corner radial washes derived from the active [GuiStyle]
/// so light and dark modes both feel airy, refined, and cohesive.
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
        // Base velvet / porcelain canvas
        ColoredBox(color: semantic.ambientBase),

        // Top-left soft primary ambient wash
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(-0.85, -0.85),
                radius: 1.15,
                colors: [
                  semantic.ambientGlowPrimary
                      .withValues(alpha: isDark ? 0.14 : 0.09),
                  semantic.ambientGlowPrimary.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ),

        // Bottom-right soft champagne / secondary misty wash
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0.9, 0.9),
                radius: 1.1,
                colors: [
                  semantic.ambientGlowSecondary
                      .withValues(alpha: isDark ? 0.11 : 0.08),
                  semantic.ambientGlowSecondary.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ),

        child,
      ],
    );
  }
}
