import 'package:flutter/material.dart';

import '../core/anyglass.dart';
import '../core/anyglass_quality.dart';

/// A glass block with a slow light sweep, shown while an image loads.
///
/// Drop it into any loading slot; it does not load or cache images itself.
///
/// ```dart
/// Image.network(
///   url,
///   loadingBuilder: (context, child, progress) =>
///       progress == null ? child : const AnyGlassPlaceholder(),
/// )
/// // or: CachedNetworkImage(placeholder: (_, _) => const AnyGlassPlaceholder())
/// ```
///
/// The sweep stops when the platform asks to reduce motion.
class AnyGlassPlaceholder extends StatefulWidget {
  /// Creates a placeholder.
  const AnyGlassPlaceholder({
    super.key,
    this.width,
    this.height,
    this.borderRadius,
    this.shape,
    this.quality,
    this.child,
    this.semanticLabel = 'Loading',
  });

  /// Width; fills the available width when null.
  final double? width;

  /// Height; fills the available height when null.
  final double? height;

  /// Corner radius.
  final BorderRadiusGeometry? borderRadius;

  /// Outline; overrides [borderRadius].
  final ShapeBorder? shape;

  /// Glass quality.
  final AnyGlassQuality? quality;

  /// Optional content in the middle, such as an icon.
  final Widget? child;

  /// Label read by screen readers.
  final String semanticLabel;

  @override
  State<AnyGlassPlaceholder> createState() => _AnyGlassPlaceholderState();
}

class _AnyGlassPlaceholderState extends State<AnyGlassPlaceholder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.semanticLabel,
      child: SizedBox(
        width: widget.width ?? double.infinity,
        height: widget.height ?? double.infinity,
        child: AnyGlass(
          borderRadius: widget.borderRadius,
          shape: widget.shape,
          quality: widget.quality,
          child: CustomPaint(
            painter: _SweepPainter(_controller),
            child: Center(child: widget.child),
          ),
        ),
      ),
    );
  }
}

class _SweepPainter extends CustomPainter {
  _SweepPainter(this.animation) : super(repaint: animation);

  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    final rect = Offset.zero & size;
    final center = -0.5 + 2 * t;
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: const [Color(0x00FFFFFF), Color(0x2EFFFFFF), Color(0x00FFFFFF)],
        stops: [
          (center - 0.25).clamp(0.0, 1.0),
          center.clamp(0.0, 1.0),
          (center + 0.25).clamp(0.0, 1.0),
        ],
      ).createShader(rect);
    canvas.drawRect(rect, paint);
  }

  @override
  bool shouldRepaint(_SweepPainter oldDelegate) =>
      oldDelegate.animation != animation;
}
