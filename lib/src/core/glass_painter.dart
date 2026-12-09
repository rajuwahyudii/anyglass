import 'package:flutter/widgets.dart';

/// Paints the tint, the corner highlight and the rim of a glass surface.
class GlassPainter extends CustomPainter {
  /// Creates the painter.
  const GlassPainter({
    required this.shape,
    required this.textDirection,
    required this.fill,
    required this.rimColor,
    required this.rimWidth,
    required this.highlightOpacity,
  });

  /// Outline of the glass.
  final ShapeBorder shape;

  /// Resolves directional radii in [shape].
  final TextDirection textDirection;

  /// Tint, already carrying its opacity.
  final Color fill;

  /// Rim color, already carrying its opacity.
  final Color rimColor;

  /// Rim width in logical pixels.
  final double rimWidth;

  /// Opacity of the top-left highlight.
  final double highlightOpacity;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final path = shape.getOuterPath(rect, textDirection: textDirection);

    if (fill.a > 0) {
      canvas.drawPath(path, Paint()..color = fill);
    }

    if (highlightOpacity > 0) {
      final highlight = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: const Alignment(0.3, 0.6),
          colors: [
            const Color(0xFFFFFFFF).withValues(alpha: highlightOpacity),
            const Color(0x00FFFFFF),
          ],
        ).createShader(rect);
      canvas.drawPath(path, highlight);
    }

    if (rimWidth > 0 && rimColor.a > 0) {
      final rimRect = rect.deflate(rimWidth / 2);
      final rimPath = shape.getOuterPath(rimRect, textDirection: textDirection);
      final rim = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = rimWidth
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            rimColor,
            rimColor.withValues(alpha: rimColor.a * 0.25),
            rimColor.withValues(alpha: rimColor.a * 0.6),
          ],
          stops: const [0, 0.55, 1],
        ).createShader(rect);
      canvas.drawPath(rimPath, rim);
    }
  }

  @override
  bool shouldRepaint(GlassPainter oldDelegate) {
    return oldDelegate.shape != shape ||
        oldDelegate.textDirection != textDirection ||
        oldDelegate.fill != fill ||
        oldDelegate.rimColor != rimColor ||
        oldDelegate.rimWidth != rimWidth ||
        oldDelegate.highlightOpacity != highlightOpacity;
  }
}
