import 'package:flutter/material.dart';

import '../core/anyglass.dart';
import '../core/anyglass_quality.dart';
import '../theme/anyglass_theme.dart';
import 'liquid_thumb.dart';

/// A segmented control: a glass pill with a sliding indicator.
///
/// Tap a segment, or press and slide along the control: the indicator
/// follows the finger as a clear liquid lens (see [liquid]) and snaps to the
/// nearest segment on release.
///
/// Stands in for `CupertinoSlidingSegmentedControl` and `SegmentedButton`.
///
/// ```dart
/// AnyGlassSegmented<String>(
///   segments: {'day': Text('Day'), 'week': Text('Week')},
///   selected: period,
///   onChanged: (v) => setState(() => period = v),
/// )
/// ```
class AnyGlassSegmented<T> extends StatefulWidget {
  /// Creates a segmented control.
  AnyGlassSegmented({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.quality,
    this.indicatorColor,
    this.liquid,
  }) : assert(segments.length >= 2, 'Needs at least two segments.'),
       assert(segments.containsKey(selected), 'selected must be a key.');

  /// The segments, in order. Keys are the values.
  final Map<T, Widget> segments;

  /// The selected key.
  final T selected;

  /// Called with the tapped key. Null disables the control.
  final ValueChanged<T>? onChanged;

  /// Quality of the outer glass.
  final AnyGlassQuality? quality;

  /// Tint of the indicator. White by default.
  final Color? indicatorColor;

  /// Whether the indicator turns into a clear liquid lens while held. Null
  /// uses [AnyGlassThemeData.liquidControls] (on).
  final bool? liquid;

  @override
  State<AnyGlassSegmented<T>> createState() => _AnyGlassSegmentedState<T>();
}

class _AnyGlassSegmentedState<T> extends State<AnyGlassSegmented<T>> {
  static const double _inset = 4;

  /// Indicator position in segments while the finger slides.
  double? _dragPosition;
  bool _pressed = false;

  bool get _enabled => widget.onChanged != null;

  double _positionAt(double dx, double width, int count, bool rtl) {
    final itemWidth = (width - 2 * _inset) / count;
    var p = (dx - _inset) / itemWidth - 0.5;
    if (rtl) p = count - 1 - p;
    return p.clamp(0.0, count - 1.0);
  }

  void _release(List<T> keys) {
    final p = _dragPosition;
    setState(() {
      _pressed = false;
      _dragPosition = null;
    });
    if (p != null) {
      final key = keys[p.round()];
      if (key != widget.selected) widget.onChanged!(key);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final liquid = widget.liquid ?? AnyGlassTheme.of(context).liquidControls;
    final keys = widget.segments.keys.toList(growable: false);
    final count = keys.length;
    final rtl = Directionality.maybeOf(context) == TextDirection.rtl;
    final dragging = _dragPosition != null;
    final position = _dragPosition ?? keys.indexOf(widget.selected).toDouble();
    var x = -1 + 2 * position / (count - 1);
    if (rtl) x = -x;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final itemWidth = (width - 2 * _inset) / count;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onHorizontalDragStart: _enabled
              ? (d) => setState(() {
                  _pressed = true;
                  _dragPosition = _positionAt(
                    d.localPosition.dx,
                    width,
                    count,
                    rtl,
                  );
                })
              : null,
          onHorizontalDragUpdate: _enabled
              ? (d) => setState(
                  () => _dragPosition = _positionAt(
                    d.localPosition.dx,
                    width,
                    count,
                    rtl,
                  ),
                )
              : null,
          onHorizontalDragEnd: _enabled ? (_) => _release(keys) : null,
          onHorizontalDragCancel: () => setState(() {
            _pressed = false;
            _dragPosition = null;
          }),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: AnyGlass(
                  shape: const StadiumBorder(),
                  quality: widget.quality,
                  child: const SizedBox.expand(),
                ),
              ),
              // A sibling of the outer glass, not a child, so it can blur
              // and refract on its own.
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.all(_inset),
                  child: AnimatedAlign(
                    alignment: Alignment(x, 0),
                    duration: reduceMotion || dragging
                        ? Duration.zero
                        : const Duration(milliseconds: 300),
                    curve: Curves.easeOutBack,
                    child: FractionallySizedBox(
                      widthFactor: 1 / count,
                      heightFactor: 1,
                      child: LiquidThumb(
                        pressed: _pressed && _enabled,
                        liquid: liquid,
                        position: position * itemWidth,
                        color: widget.indicatorColor ?? const Color(0xFFFFFFFF),
                        restOpacity: 0.55,
                        quality: widget.quality,
                        grow: 0.15,
                        shadow: false,
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(_inset),
                child: Row(
                  children: [
                    for (final key in keys)
                      Expanded(
                        child: Semantics(
                          button: true,
                          selected: key == widget.selected,
                          inMutuallyExclusiveGroup: true,
                          enabled: _enabled,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTapDown: _enabled
                                ? (_) => setState(() => _pressed = true)
                                : null,
                            onTapUp: _enabled
                                ? (_) => setState(() => _pressed = false)
                                : null,
                            onTapCancel: () => setState(() => _pressed = false),
                            onTap: _enabled
                                ? () => widget.onChanged!(key)
                                : null,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 40),
                              child: Center(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  child: DefaultTextStyle.merge(
                                    style: TextStyle(
                                      fontWeight: key == widget.selected
                                          ? FontWeight.w600
                                          : FontWeight.w500,
                                    ),
                                    child: widget.segments[key]!,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
