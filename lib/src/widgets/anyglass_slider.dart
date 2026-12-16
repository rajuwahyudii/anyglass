// Material and Cupertino stay on the framework libraries until apps move to
// material_ui / cupertino_ui; their types are not shared. See README.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../core/anyglass.dart';
import '../core/anyglass_quality.dart';
import '../theme/anyglass_theme.dart';
import 'liquid_thumb.dart';

/// A slider with a white pill thumb that, while held, swells into a clear
/// liquid lens over the track, stretches when dragged fast and wobbles back
/// on release, in the iOS style (see [liquid]).
///
/// The held lens refracts on Impeller, also inside scroll views, and is
/// frosted elsewhere.
class AnyGlassSlider extends StatefulWidget {
  /// Creates a slider.
  const AnyGlassSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.onChangeStart,
    this.onChangeEnd,
    this.activeColor,
    this.thumbQuality = AnyGlassQuality.liquid,
    this.semanticLabel,
    this.liquid,
  }) : assert(min < max),
       assert(value >= min && value <= max),
       assert(divisions == null || divisions > 0);

  /// Current value, between [min] and [max].
  final double value;

  /// Called while dragging. Null disables the slider.
  final ValueChanged<double>? onChanged;

  /// Lowest value.
  final double min;

  /// Highest value.
  final double max;

  /// Number of discrete steps, or null for a continuous slider.
  final int? divisions;

  /// Called when a drag starts.
  final ValueChanged<double>? onChangeStart;

  /// Called when a drag ends.
  final ValueChanged<double>? onChangeEnd;

  /// Color of the filled part of the track. Defaults to the primary color.
  final Color? activeColor;

  /// Quality of the thumb glass at rest.
  final AnyGlassQuality thumbQuality;

  /// Whether the thumb turns into a clear liquid lens while held. Null uses
  /// [AnyGlassThemeData.liquidControls] (on).
  final bool? liquid;

  /// Label read by screen readers.
  final String? semanticLabel;

  @override
  State<AnyGlassSlider> createState() => _AnyGlassSliderState();
}

class _AnyGlassSliderState extends State<AnyGlassSlider> {
  static const double _thumb = 38;
  static const double _thumbHeight = 24;
  static const double _track = 6;

  bool _dragging = false;
  bool _tapping = false;

  bool get _enabled => widget.onChanged != null;

  double get _fraction =>
      (widget.value - widget.min) / (widget.max - widget.min);

  double _valueAt(double dx, double width, bool rtl) {
    final usable = (width - _thumb).clamp(1.0, double.infinity);
    var t = ((dx - _thumb / 2) / usable).clamp(0.0, 1.0);
    if (rtl) t = 1 - t;
    final divisions = widget.divisions;
    if (divisions != null) t = (t * divisions).round() / divisions;
    return widget.min + t * (widget.max - widget.min);
  }

  void _emit(double value) {
    if (value != widget.value) widget.onChanged!(value);
  }

  double get _step {
    final divisions = widget.divisions;
    return (widget.max - widget.min) / (divisions ?? 20);
  }

  @override
  Widget build(BuildContext context) {
    final liquid = widget.liquid ?? AnyGlassTheme.of(context).liquidControls;
    final active = widget.activeColor ?? Theme.of(context).colorScheme.primary;
    final rtl = Directionality.maybeOf(context) == TextDirection.rtl;
    final percent = (_fraction * 100).round();

    String label(double v) =>
        '${((v - widget.min) / (widget.max - widget.min) * 100).round()}%';

    return Semantics(
      slider: true,
      enabled: _enabled,
      label: widget.semanticLabel,
      value: '$percent%',
      increasedValue: label(
        (widget.value + _step).clamp(widget.min, widget.max),
      ),
      decreasedValue: label(
        (widget.value - _step).clamp(widget.min, widget.max),
      ),
      onIncrease: _enabled
          ? () => _emit((widget.value + _step).clamp(widget.min, widget.max))
          : null,
      onDecrease: _enabled
          ? () => _emit((widget.value - _step).clamp(widget.min, widget.max))
          : null,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.hasBoundedWidth
              ? constraints.maxWidth
              : 200.0;
          final t = rtl ? 1 - _fraction : _fraction;
          final thumbLeft = t * (width - _thumb);

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            // Tap and drag callbacks, not raw pointers: they are cancelled
            // when a surrounding list starts to scroll, which ends the lens.
            onTapDown: _enabled ? (_) => setState(() => _tapping = true) : null,
            onTapCancel: () => setState(() => _tapping = false),
            onTapUp: _enabled
                ? (d) {
                    setState(() => _tapping = false);
                    final v = _valueAt(d.localPosition.dx, width, rtl);
                    widget.onChangeStart?.call(widget.value);
                    _emit(v);
                    widget.onChangeEnd?.call(v);
                  }
                : null,
            onHorizontalDragStart: _enabled
                ? (d) {
                    setState(() {
                      _dragging = true;
                      _tapping = false;
                    });
                    widget.onChangeStart?.call(widget.value);
                    _emit(_valueAt(d.localPosition.dx, width, rtl));
                  }
                : null,
            onHorizontalDragUpdate: _enabled
                ? (d) => _emit(_valueAt(d.localPosition.dx, width, rtl))
                : null,
            onHorizontalDragEnd: _enabled
                ? (_) {
                    setState(() => _dragging = false);
                    widget.onChangeEnd?.call(widget.value);
                  }
                : null,
            onHorizontalDragCancel: () => setState(() => _dragging = false),
            child: Opacity(
              opacity: _enabled ? 1 : 0.5,
              child: SizedBox(
                width: width,
                height: 48,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.centerLeft,
                  children: [
                    const Positioned(
                      left: _thumb / 2,
                      right: _thumb / 2,
                      child: AnyGlass(
                        shape: StadiumBorder(),
                        highlightOpacity: 0,
                        child: SizedBox(height: _track),
                      ),
                    ),
                    Positioned(
                      left: rtl ? thumbLeft + _thumb / 2 : _thumb / 2,
                      width: rtl ? (width - _thumb) - thumbLeft : thumbLeft,
                      child: Container(
                        height: _track,
                        decoration: ShapeDecoration(
                          color: active,
                          shape: const StadiumBorder(),
                        ),
                      ),
                    ),
                    Positioned(
                      left: thumbLeft,
                      child: LiquidThumb(
                        pressed: _dragging || _tapping,
                        liquid: liquid,
                        position: thumbLeft,
                        width: _thumb,
                        height: _thumbHeight,
                        quality: widget.thumbQuality,
                        grow: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
