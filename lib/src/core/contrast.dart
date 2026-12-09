import 'package:flutter/painting.dart';

/// WCAG contrast ratio between two opaque colors, from 1 to 21.
double anyGlassContrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

/// The smallest tint opacity, at least [opacity], at which [text] reaches
/// [target] contrast against [tint] laid over the worst backdrop.
///
/// The worst backdrop is one the same color as the text. If even a fully
/// opaque tint cannot reach [target], [opacity] is returned unchanged: more
/// tint would not help.
double anyGlassContrastOpacity({
  required Color tint,
  required double opacity,
  required Color text,
  double target = 4.5,
}) {
  final textColor = text.withValues(alpha: 1);
  final opaqueTint = tint.withValues(alpha: 1);
  if (anyGlassContrastRatio(opaqueTint, textColor) < target) return opacity;
  for (var a = opacity; a < 1; a += 0.02) {
    final surface = Color.alphaBlend(tint.withValues(alpha: a), textColor);
    if (anyGlassContrastRatio(surface, textColor) >= target) return a;
  }
  return 1;
}
