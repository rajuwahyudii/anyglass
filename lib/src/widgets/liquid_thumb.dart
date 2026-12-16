import 'dart:ui' show lerpDouble;

import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

import '../core/anyglass.dart';
import '../core/anyglass_quality.dart';
import '../theme/anyglass_theme.dart';

/// The thumb of a glass control, in the iOS style: an opaque white pill at
/// rest that, while held, swells into a clear lens refracting what is under
/// it, stretches when it moves fast and wobbles back on release.
///
/// Internal to the controls of this package.
class LiquidThumb extends StatefulWidget {
  /// Creates a thumb. Without [width] and [height] it fills its constraints.
  const LiquidThumb({
    super.key,
    required this.pressed,
    this.liquid = true,
    this.position = 0,
    this.width,
    this.height,
    this.color = const Color(0xFFFFFFFF),
    this.restOpacity = 0.95,
    this.pressedOpacity = 0.04,
    this.rimOpacity,
    this.grow = 0.45,
    this.quality,
    this.shadow = true,
  });

  /// Whether the thumb is held.
  final bool pressed;

  /// Whether to turn into a clear liquid lens while held. When false the
  /// thumb only lifts a little and keeps its color.
  final bool liquid;

  /// Where the thumb is, in logical pixels along its track. Jumps in it
  /// stretch the thumb.
  final double position;

  /// Width of the thumb.
  final double? width;

  /// Height of the thumb.
  final double? height;

  /// Tint of the thumb.
  final Color color;

  /// Tint opacity at rest.
  final double restOpacity;

  /// Tint opacity while held, as a lens.
  final double pressedOpacity;

  /// Rim opacity; null uses the theme.
  final double? rimOpacity;

  /// How much the thumb grows while held, as a fraction of its size.
  final double grow;

  /// Quality at rest. While held as a lens it is always liquid.
  final AnyGlassQuality? quality;

  /// Whether to paint a soft shadow under the thumb.
  final bool shadow;

  @override
  State<LiquidThumb> createState() => _LiquidThumbState();
}

class _LiquidThumbState extends State<LiquidThumb>
    with TickerProviderStateMixin {
  static const SpringDescription _downSpring = SpringDescription(
    mass: 1,
    stiffness: 600,
    damping: 30,
  );

  // Under-damped: the lens wobbles as it settles back into a pill.
  static const SpringDescription _upSpring = SpringDescription(
    mass: 1,
    stiffness: 380,
    damping: 14,
  );

  late final AnimationController _press = AnimationController.unbounded(
    vsync: this,
    value: widget.pressed ? 1 : 0,
  );
  late final AnimationController _stretch = AnimationController.unbounded(
    vsync: this,
  );
  late final Listenable _animation = Listenable.merge([_press, _stretch]);

  /// Whether the thumb renders as a lens: from press until the release
  /// spring settles, so the quality does not flicker during the wobble.
  late bool _lens = widget.pressed;

  bool get _reduceMotion =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  @override
  void didUpdateWidget(LiquidThumb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pressed != oldWidget.pressed) {
      widget.pressed ? _pressDown() : _release();
    }
    final moved = (widget.position - oldWidget.position).abs();
    if (moved > 0 && widget.liquid && !_reduceMotion) {
      final target = (_stretch.value + moved * 0.012).clamp(0.0, 0.3);
      _stretch.value = target;
      _stretch.animateWith(SpringSimulation(_upSpring, target, 0, 0));
    }
  }

  void _pressDown() {
    _lens = true;
    if (_reduceMotion) {
      _press.value = 1;
      return;
    }
    _press.animateWith(
      SpringSimulation(_downSpring, _press.value, 1, _press.velocity),
    );
  }

  void _release() {
    void settle() {
      if (mounted && !widget.pressed && _lens) setState(() => _lens = false);
    }

    if (_reduceMotion) {
      _press.value = 0;
      settle();
      return;
    }
    _press
        .animateWith(
          SpringSimulation(_upSpring, _press.value, 0, _press.velocity),
        )
        .whenCompleteOrCancel(settle);
  }

  @override
  void dispose() {
    _press.dispose();
    _stretch.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = _reduceMotion;
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, _) {
        final p = _press.value;
        final t = p.clamp(0.0, 1.0);
        final lens = widget.liquid && _lens;
        final grow = reduceMotion
            ? 0.0
            : widget.grow * (widget.liquid ? 1 : 0.4);
        final s = reduceMotion ? 0.0 : _stretch.value;
        final sx = 1 + grow * p + s;
        final sy = 1 + grow * p - s * 0.4;

        // A held lens is nearly clear: what is under it stays readable and
        // only bends at the rim.
        final restBlur = AnyGlassTheme.of(context).blur;
        Widget thumb = AnyGlass(
          shape: const StadiumBorder(),
          blur: lens ? lerpDouble(restBlur, 1, t) : null,
          quality: lens ? AnyGlassQuality.liquid : widget.quality,
          tint: widget.color,
          tintOpacity: widget.liquid
              ? lerpDouble(widget.restOpacity, widget.pressedOpacity, t)!
              : widget.restOpacity,
          rimOpacity: lens ? 0.9 : widget.rimOpacity,
          highlightOpacity: lens ? 0.2 : null,
          highlightOnFocus: false,
          child: widget.width == null && widget.height == null
              ? const SizedBox.expand()
              : SizedBox(width: widget.width, height: widget.height),
        );
        if (lens) thumb = AnyGlassLiquidPermit(child: thumb);
        if (widget.shadow) {
          thumb = CustomPaint(
            painter: _OutsideShadowPainter(
              color: Color.fromRGBO(0, 0, 0, 0.20 - 0.08 * t),
              blur: 4 + 6 * t,
              dy: 1 + 3 * t,
            ),
            child: thumb,
          );
        }
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.diagonal3Values(sx, sy, 1),
          child: thumb,
        );
      },
    );
  }
}

/// A shadow around a stadium, painted only outside it, so a clear lens on
/// top does not blur the shadow into itself.
class _OutsideShadowPainter extends CustomPainter {
  const _OutsideShadowPainter({
    required this.color,
    required this.blur,
    required this.dy,
  });

  final Color color;
  final double blur;
  final double dy;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final pill = Path()
      ..addRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(size.shortestSide / 2)),
      );
    final outside = Path.combine(
      PathOperation.difference,
      Path()..addRect(rect.inflate(blur * 3 + dy)),
      pill,
    );
    canvas
      ..save()
      ..clipPath(outside)
      ..drawPath(
        pill.shift(Offset(0, dy)),
        Paint()
          ..color = color
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_OutsideShadowPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.blur != blur ||
      oldDelegate.dy != dy;
}
