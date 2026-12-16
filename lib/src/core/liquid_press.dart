import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

/// Drives the liquid press effect of an `AnyGlass`: the glass swells on a
/// spring while pressed, leans toward the finger, and wobbles back on
/// release.
///
/// Pointer events come from a [Listener], so the wrapped button still gets
/// its own taps and gestures.
class LiquidPressController {
  /// Creates the controller. [onActiveChanged] fires when the effect starts
  /// and when it has fully settled after release.
  LiquidPressController({
    required TickerProvider vsync,
    required this.glassKey,
    required this.onActiveChanged,
  }) : press = AnimationController.unbounded(vsync: vsync),
       lean = AnimationController.unbounded(vsync: vsync);

  /// 0 at rest, 1 while pressed. Overshoots on the springs.
  final AnimationController press;

  /// Multiplies [drag]: 1 while held, springs to 0 on release.
  final AnimationController lean;

  /// Key of the glass box, to read its size and map pointer positions.
  final GlobalKey glassKey;

  /// Called with true when a press starts, false once it settles.
  final ValueChanged<bool> onActiveChanged;

  static const SpringDescription _downSpring = SpringDescription(
    mass: 1,
    stiffness: 520,
    damping: 30,
  );

  // Under-damped, so the glass wobbles a little as it settles.
  static const SpringDescription _upSpring = SpringDescription(
    mass: 1,
    stiffness: 320,
    damping: 13,
  );

  /// Everything the effect repaints on.
  late final Listenable listenable = Listenable.merge([press, lean, _drag]);

  /// Touch point in the glass box, in logical pixels.
  Offset origin = Offset.zero;

  final ValueNotifier<Offset> _drag = ValueNotifier<Offset>(Offset.zero);

  /// Finger travel since the press started.
  Offset get drag => _drag.value;

  /// Size of the glass box when the press started.
  Size size = Size.zero;

  /// Whether animations are skipped (reduce motion).
  bool reduceMotion = false;

  int? _pointer;
  Offset _downGlobal = Offset.zero;
  bool _active = false;

  /// Handles a pointer going down anywhere on the glass.
  void handleDown(PointerDownEvent event) {
    if (_pointer != null) return;
    final box = glassKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    _pointer = event.pointer;
    _downGlobal = event.position;
    size = box.size;
    origin = box.globalToLocal(event.position);
    _drag.value = Offset.zero;
    if (!_active) {
      _active = true;
      onActiveChanged(true);
    }
    lean.value = 1;
    if (reduceMotion) {
      press.value = 1;
    } else {
      press.animateWith(
        SpringSimulation(_downSpring, press.value, 1, press.velocity),
      );
    }
  }

  /// Follows the finger while it is down.
  void handleMove(PointerMoveEvent event) {
    if (event.pointer != _pointer) return;
    _drag.value = event.position - _downGlobal;
  }

  /// Releases the press.
  void handleUp(PointerEvent event) {
    if (event.pointer != _pointer) return;
    _pointer = null;
    if (reduceMotion) {
      press.value = 0;
      lean.value = 0;
      _settle();
      return;
    }
    lean.animateWith(SpringSimulation(_upSpring, lean.value, 0, 0));
    press
        .animateWith(
          SpringSimulation(_upSpring, press.value, 0, press.velocity),
        )
        .whenCompleteOrCancel(_settle);
  }

  void _settle() {
    if (_pointer != null || !_active) return;
    _active = false;
    onActiveChanged(false);
  }

  /// Transform for the glass at the current animation values.
  Matrix4 transform() {
    if (reduceMotion || size.isEmpty) return Matrix4.identity();
    final p = press.value;
    final longest = math.max(size.width, size.height);
    // Grow by about 10 logical pixels on the long side, at most 12 %.
    final grow = (10 / longest).clamp(0.02, 0.12) * p;

    final d = drag * lean.value;
    final reach = math.min(8.0, longest * 0.15);
    final shift = Offset(
      (d.dx * 0.12).clamp(-reach, reach),
      (d.dy * 0.12).clamp(-reach, reach),
    );
    final kx = reach == 0 ? 0.0 : (shift.dx / reach).abs();
    final ky = reach == 0 ? 0.0 : (shift.dy / reach).abs();
    final sx = (1 + grow) * (1 + 0.06 * kx - 0.03 * ky);
    final sy = (1 + grow) * (1 + 0.06 * ky - 0.03 * kx);

    return Matrix4.identity()
      ..translateByDouble(shift.dx, shift.dy, 0, 1)
      ..scaleByDouble(sx, sy, 1, 1);
  }

  /// Releases the animation controllers.
  void dispose() {
    press.dispose();
    lean.dispose();
    _drag.dispose();
  }
}

/// Paints the light under the finger and a brighter rim while pressed.
class LiquidPressPainter extends CustomPainter {
  /// Creates the painter.
  LiquidPressPainter({
    required this.controller,
    required this.shape,
    required this.textDirection,
  }) : super(repaint: controller.listenable);

  /// Source of the press values.
  final LiquidPressController controller;

  /// Outline of the glass.
  final ShapeBorder shape;

  /// Resolves directional radii in [shape].
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final p = controller.press.value.clamp(0.0, 1.0);
    if (p <= 0.001) return;
    final rect = Offset.zero & size;
    final center =
        controller.origin + controller.drag * controller.lean.value * 0.5;
    final radius = math.max(size.width, size.height) * 0.75;

    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFFFFF).withValues(alpha: 0.32 * p),
          const Color(0x00FFFFFF),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawPath(
      shape.getOuterPath(rect, textDirection: textDirection),
      glow,
    );

    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.45 * p);
    canvas.drawPath(
      shape.getOuterPath(rect.deflate(0.75), textDirection: textDirection),
      rim,
    );
  }

  @override
  bool shouldRepaint(LiquidPressPainter oldDelegate) =>
      oldDelegate.controller != controller ||
      oldDelegate.shape != shape ||
      oldDelegate.textDirection != textDirection;
}
