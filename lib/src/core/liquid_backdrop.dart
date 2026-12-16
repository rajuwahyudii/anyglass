import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A backdrop filter that blurs, then bends the backdrop at the rim with the
/// refraction shader.
///
/// The shader needs the glass rect in the backdrop's pixel space, which is
/// only known at paint time, so this is a render object rather than a
/// [BackdropFilter] built from widgets.
class LiquidBackdrop extends SingleChildRenderObjectWidget {
  /// Creates the backdrop.
  const LiquidBackdrop({
    super.key,
    required this.shader,
    required this.blur,
    required this.refraction,
    required this.cornerRadius,
    required this.devicePixelRatio,
    this.backdropKey,
    super.child,
  });

  /// A shader instance owned by the caller.
  final ui.FragmentShader shader;

  /// Blur sigma in logical pixels.
  final double blur;

  /// Refraction offset in logical pixels.
  final double refraction;

  /// Corner radius in logical pixels; null means half the shortest side.
  final double? cornerRadius;

  /// Converts logical to physical pixels.
  final double devicePixelRatio;

  /// Shares one backdrop read with siblings, see [BackdropGroup].
  final BackdropKey? backdropKey;

  @override
  RenderLiquidBackdrop createRenderObject(BuildContext context) {
    return RenderLiquidBackdrop(
      shader: shader,
      blur: blur,
      refraction: refraction,
      cornerRadius: cornerRadius,
      devicePixelRatio: devicePixelRatio,
      backdropKey: backdropKey,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    RenderLiquidBackdrop renderObject,
  ) {
    renderObject
      ..shader = shader
      ..blur = blur
      ..refraction = refraction
      ..cornerRadius = cornerRadius
      ..devicePixelRatio = devicePixelRatio
      ..backdropKey = backdropKey;
  }
}

/// Render object for [LiquidBackdrop].
class RenderLiquidBackdrop extends RenderProxyBox {
  /// Creates the render object.
  RenderLiquidBackdrop({
    required ui.FragmentShader shader,
    required double blur,
    required double refraction,
    required double? cornerRadius,
    required double devicePixelRatio,
    BackdropKey? backdropKey,
  }) : _shader = shader,
       _blur = blur,
       _refraction = refraction,
       _cornerRadius = cornerRadius,
       _devicePixelRatio = devicePixelRatio,
       _backdropKey = backdropKey;

  ui.FragmentShader _shader;

  /// The shader instance.
  set shader(ui.FragmentShader value) {
    if (identical(value, _shader)) return;
    _shader = value;
    markNeedsPaint();
  }

  double _blur;

  /// Blur sigma.
  set blur(double value) {
    if (value == _blur) return;
    _blur = value;
    markNeedsPaint();
  }

  double _refraction;

  /// Refraction offset.
  set refraction(double value) {
    if (value == _refraction) return;
    _refraction = value;
    markNeedsPaint();
  }

  double? _cornerRadius;

  /// Corner radius.
  set cornerRadius(double? value) {
    if (value == _cornerRadius) return;
    _cornerRadius = value;
    markNeedsPaint();
  }

  double _devicePixelRatio;

  /// Device pixel ratio.
  set devicePixelRatio(double value) {
    if (value == _devicePixelRatio) return;
    _devicePixelRatio = value;
    markNeedsPaint();
  }

  BackdropKey? _backdropKey;

  /// Shared backdrop key.
  set backdropKey(BackdropKey? value) {
    if (value == _backdropKey) return;
    _backdropKey = value;
    markNeedsPaint();
  }

  @override
  bool get alwaysNeedsCompositing => child != null;

  @override
  BackdropFilterLayer? get layer => super.layer as BackdropFilterLayer?;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null) {
      layer = null;
      return;
    }
    final dpr = _devicePixelRatio;
    // The glass may be scaled (a press, a lifted lens), so map the whole
    // rect, not just its origin.
    final rect = MatrixUtils.transformRect(
      getTransformTo(null),
      Offset.zero & size,
    );
    final scale = size.width == 0 ? 1.0 : rect.width / size.width;
    final radius =
        (_cornerRadius ?? math.min(size.width, size.height) / 2) * scale;

    // Floats 0 and 1 are u_size, set by the engine.
    _shader
      ..setFloat(2, rect.left * dpr)
      ..setFloat(3, rect.top * dpr)
      ..setFloat(4, rect.width * dpr)
      ..setFloat(5, rect.height * dpr)
      ..setFloat(6, radius * dpr)
      ..setFloat(7, _refraction * dpr);

    final filter = ui.ImageFilter.compose(
      outer: ui.ImageFilter.shader(_shader),
      inner: ui.ImageFilter.blur(sigmaX: _blur, sigmaY: _blur),
    );

    layer ??= BackdropFilterLayer();
    layer!
      ..filter = filter
      ..backdropKey = _backdropKey;
    context.pushLayer(layer!, super.paint, offset);
  }
}
