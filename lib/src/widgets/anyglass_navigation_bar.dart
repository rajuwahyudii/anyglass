// Material and Cupertino stay on the framework libraries until apps move to
// material_ui / cupertino_ui; their types are not shared. See README.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../core/anyglass.dart';
import '../core/anyglass_quality.dart';
import '../theme/anyglass_theme.dart';
import 'liquid_thumb.dart';

/// One destination of an [AnyGlassNavigationBar].
@immutable
class AnyGlassNavigationDestination {
  /// Creates a destination.
  const AnyGlassNavigationDestination({
    required this.icon,
    required this.label,
    this.selectedIcon,
  });

  /// Icon shown when not selected.
  final Widget icon;

  /// Icon shown when selected. Defaults to [icon].
  final Widget? selectedIcon;

  /// Text under the icon, also read by screen readers.
  final String label;
}

/// A floating glass tab bar: a glass pill with a glass lens on the selected
/// tab.
///
/// Tap a tab to select it, or press and slide along the bar: the lens follows
/// the finger, lifts while held and snaps to the nearest tab on release.
///
/// Use it as `Scaffold.bottomNavigationBar` with `extendBody: true`, so the
/// page runs behind the bar:
///
/// ```dart
/// Scaffold(
///   extendBody: true,
///   bottomNavigationBar: AnyGlassNavigationBar(
///     selectedIndex: tab,
///     onDestinationSelected: (i) => setState(() => tab = i),
///     destinations: const [
///       AnyGlassNavigationDestination(icon: Icon(Icons.today), label: 'Today'),
///       AnyGlassNavigationDestination(icon: Icon(Icons.search), label: 'Search'),
///     ],
///   ),
/// )
/// ```
class AnyGlassNavigationBar extends StatefulWidget {
  /// Creates the bar.
  const AnyGlassNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.selectedColor,
    this.unselectedColor,
    this.indicatorColor,
    this.indicatorOpacity = 0.55,
    this.quality,
    this.margin = const EdgeInsets.fromLTRB(16, 0, 16, 8),
    this.maxWidth = 520,
    this.height = 62,
    this.liquid,
  }) : assert(destinations.length >= 2, 'Needs at least two destinations.'),
       assert(selectedIndex >= 0 && selectedIndex < destinations.length);

  /// The tabs, in order.
  final List<AnyGlassNavigationDestination> destinations;

  /// Index of the selected tab.
  final int selectedIndex;

  /// Called with the tapped or released-on tab. Null disables the bar.
  final ValueChanged<int>? onDestinationSelected;

  /// Icon and label color of the selected tab. Defaults to the primary color.
  final Color? selectedColor;

  /// Icon and label color of the other tabs. Defaults to `onSurface`.
  final Color? unselectedColor;

  /// Tint of the lens. Defaults to white in light mode, a light gray in dark
  /// mode.
  final Color? indicatorColor;

  /// Opacity of the lens tint while resting.
  final double indicatorOpacity;

  /// Quality of the bar glass.
  final AnyGlassQuality? quality;

  /// Space around the bar, above the bottom safe area.
  final EdgeInsetsGeometry margin;

  /// Widest the bar gets, for tablets.
  final double maxWidth;

  /// Height of the bar.
  final double height;

  /// Whether the lens turns clear and refracts while held, wobbling back on
  /// release, in the iOS style. Null uses [AnyGlassThemeData.liquidControls]
  /// (on).
  final bool? liquid;

  @override
  State<AnyGlassNavigationBar> createState() => _AnyGlassNavigationBarState();
}

class _AnyGlassNavigationBarState extends State<AnyGlassNavigationBar> {
  static const double _inset = 4;

  /// Lens position in tabs (0 = first tab) while the finger is down.
  double? _dragPosition;
  bool _pressed = false;

  int get _count => widget.destinations.length;
  bool get _enabled => widget.onDestinationSelected != null;

  double _positionAt(double dx, double width, bool rtl) {
    final itemWidth = (width - 2 * _inset) / _count;
    var p = (dx - _inset) / itemWidth - 0.5;
    if (rtl) p = _count - 1 - p;
    return p.clamp(0.0, _count - 1.0);
  }

  void _select(int index) {
    if (_enabled && index != widget.selectedIndex) {
      widget.onDestinationSelected!(index);
    }
  }

  void _release() {
    final p = _dragPosition;
    setState(() {
      _pressed = false;
      _dragPosition = null;
    });
    if (p != null) _select(p.round());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final rtl = Directionality.maybeOf(context) == TextDirection.rtl;
    final selectedColor = widget.selectedColor ?? scheme.primary;
    final unselectedColor = widget.unselectedColor ?? scheme.onSurface;
    final lensColor =
        widget.indicatorColor ??
        (dark ? const Color(0xFF8E8E93) : const Color(0xFFFFFFFF));

    final liquid = widget.liquid ?? AnyGlassTheme.of(context).liquidControls;
    final dragging = _dragPosition != null;
    final position = _dragPosition ?? widget.selectedIndex.toDouble();
    var x = -1 + 2 * position / (_count - 1);
    if (rtl) x = -x;
    final lifted = _pressed && !reduceMotion;
    final duration = reduceMotion || dragging
        ? Duration.zero
        : const Duration(milliseconds: 320);

    return SafeArea(
      top: false,
      child: Padding(
        padding: widget.margin,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: widget.maxWidth),
            child: SizedBox(
              height: widget.height,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    excludeFromSemantics: true,
                    onHorizontalDragStart: _enabled
                        ? (d) => setState(() {
                            _pressed = true;
                            _dragPosition = _positionAt(
                              d.localPosition.dx,
                              width,
                              rtl,
                            );
                          })
                        : null,
                    onHorizontalDragUpdate: _enabled
                        ? (d) => setState(
                            () => _dragPosition = _positionAt(
                              d.localPosition.dx,
                              width,
                              rtl,
                            ),
                          )
                        : null,
                    onHorizontalDragEnd: _enabled ? (_) => _release() : null,
                    onHorizontalDragCancel: () => setState(() {
                      _pressed = false;
                      _dragPosition = null;
                    }),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _OuterShadowPainter(
                              color: Color.fromRGBO(
                                0,
                                0,
                                0,
                                dark ? 0.35 : 0.10,
                              ),
                            ),
                          ),
                        ),
                        Positioned.fill(
                          child: AnyGlass(
                            shape: const StadiumBorder(),
                            quality: widget.quality,
                            child: const SizedBox.expand(),
                          ),
                        ),
                        // The lens is a sibling of the bar glass, not a child,
                        // so it blurs on its own (glass inside glass would be
                        // tint only).
                        Positioned.fill(
                          child: Padding(
                            padding: const EdgeInsets.all(_inset),
                            child: AnimatedAlign(
                              alignment: Alignment(x, 0),
                              duration: duration,
                              curve: Curves.easeOutBack,
                              child: FractionallySizedBox(
                                widthFactor: 1 / _count,
                                heightFactor: 1,
                                child: LiquidThumb(
                                  pressed: lifted,
                                  liquid: liquid,
                                  position:
                                      position * (width - 2 * _inset) / _count,
                                  color: lensColor,
                                  restOpacity: widget.indicatorOpacity,
                                  pressedOpacity: widget.indicatorOpacity * 0.1,
                                  rimOpacity: dark ? 0.35 : 0.9,
                                  quality: widget.quality,
                                  grow: 0.16,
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
                              for (var i = 0; i < _count; i++)
                                Expanded(
                                  child: _Item(
                                    destination: widget.destinations[i],
                                    selected: i == widget.selectedIndex,
                                    highlighted:
                                        (dragging ? position.round() : -1) == i,
                                    color: i == widget.selectedIndex
                                        ? selectedColor
                                        : unselectedColor,
                                    enabled: _enabled,
                                    onTap: () => _select(i),
                                    onPressed: (down) =>
                                        setState(() => _pressed = down),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.destination,
    required this.selected,
    required this.highlighted,
    required this.color,
    required this.enabled,
    required this.onTap,
    required this.onPressed,
  });

  final AnyGlassNavigationDestination destination;
  final bool selected;
  final bool highlighted;
  final Color color;
  final bool enabled;
  final VoidCallback onTap;
  final ValueChanged<bool> onPressed;

  @override
  Widget build(BuildContext context) {
    final icon = selected
        ? destination.selectedIcon ?? destination.icon
        : destination.icon;
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      enabled: enabled,
      label: destination.label,
      excludeSemantics: true,
      onTap: enabled ? onTap : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => onPressed(true) : null,
        onTapUp: enabled ? (_) => onPressed(false) : null,
        onTapCancel: () => onPressed(false),
        onTap: enabled ? onTap : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: AnimatedScale(
            scale: highlighted ? 1.08 : 1,
            duration: const Duration(milliseconds: 150),
            child: IconTheme.merge(
              data: IconThemeData(color: color, size: 24),
              child: DefaultTextStyle.merge(
                style: TextStyle(
                  color: color,
                  fontSize: 10.5,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  height: 1.1,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    icon,
                    const SizedBox(height: 3),
                    Text(
                      destination.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A soft shadow around a stadium, painted only outside it, so the blur
/// under the glass does not pick it up.
class _OuterShadowPainter extends CustomPainter {
  const _OuterShadowPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final pill = Path()
      ..addRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(size.height / 2)),
      );
    final outside = Path.combine(
      PathOperation.difference,
      Path()..addRect(rect.inflate(40)),
      pill,
    );
    canvas
      ..save()
      ..clipPath(outside)
      ..drawPath(
        pill.shift(const Offset(0, 4)),
        Paint()
          ..color = color
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_OuterShadowPainter oldDelegate) =>
      oldDelegate.color != color;
}
