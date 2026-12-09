import 'package:flutter/material.dart';

import '../core/anyglass.dart';
import '../core/anyglass_quality.dart';

/// A segmented control: a glass pill with a sliding glass indicator.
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
class AnyGlassSegmented<T> extends StatelessWidget {
  /// Creates a segmented control.
  AnyGlassSegmented({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.quality,
    this.indicatorColor,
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

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final keys = segments.keys.toList(growable: false);
    final index = keys.indexOf(selected);
    final rtl = Directionality.maybeOf(context) == TextDirection.rtl;
    var x = -1 + 2 * index / (keys.length - 1);
    if (rtl) x = -x;

    return AnyGlass(
      shape: const StadiumBorder(),
      quality: quality,
      padding: const EdgeInsets.all(4),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedAlign(
              alignment: Alignment(x, 0),
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              child: FractionallySizedBox(
                widthFactor: 1 / keys.length,
                heightFactor: 1,
                child: AnyGlass(
                  shape: const StadiumBorder(),
                  tint: indicatorColor ?? const Color(0xFFFFFFFF),
                  tintOpacity: 0.55,
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final key in keys)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: key == selected,
                    inMutuallyExclusiveGroup: true,
                    enabled: onChanged != null,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onChanged == null ? null : () => onChanged!(key),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 40),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: DefaultTextStyle.merge(
                              style: TextStyle(
                                fontWeight: key == selected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                              ),
                              child: segments[key]!,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
