// Material and Cupertino stay on the framework libraries until apps move to
// material_ui / cupertino_ui; their types are not shared. See README.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../core/anyglass.dart';
import '../core/anyglass_quality.dart';
import '../theme/anyglass_theme.dart';
import 'liquid_thumb.dart';

/// An on/off switch with a glass track and a white thumb that, while
/// pressed, swells into a clear liquid lens (see [liquid]).
///
/// Works the same in Material and Cupertino apps. The touch target is
/// 64 × 48.
class AnyGlassSwitch extends StatefulWidget {
  /// Creates a switch.
  const AnyGlassSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.activeColor,
    this.quality,
    this.semanticLabel,
    this.liquid,
  });

  /// Whether the switch is on.
  final bool value;

  /// Called with the new value. Null disables the switch.
  final ValueChanged<bool>? onChanged;

  /// Track tint while on. Defaults to the theme's primary color.
  final Color? activeColor;

  /// Quality of the track glass.
  final AnyGlassQuality? quality;

  /// Label read by screen readers.
  final String? semanticLabel;

  /// Whether the thumb turns into a clear liquid lens while pressed, in the
  /// iOS style. Null uses [AnyGlassThemeData.liquidControls] (on).
  final bool? liquid;

  @override
  State<AnyGlassSwitch> createState() => _AnyGlassSwitchState();
}

class _AnyGlassSwitchState extends State<AnyGlassSwitch> {
  bool _pressed = false;

  bool get _enabled => widget.onChanged != null;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  void _toggle() {
    if (_enabled) widget.onChanged!(!widget.value);
  }

  void _dragEnd(DragEndDetails details) {
    _setPressed(false);
    final v = details.primaryVelocity ?? 0;
    if (!_enabled || v == 0) return;
    final wantsOn = v > 0;
    if (wantsOn != widget.value) widget.onChanged!(wantsOn);
  }

  static const double _trackWidth = 60;
  static const double _trackHeight = 28;
  static const double _thumbWidth = 36;
  static const double _thumbHeight = 24;
  static const double _inset = 2;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 260);
    final active = widget.activeColor ?? Theme.of(context).colorScheme.primary;
    final liquid = widget.liquid ?? AnyGlassTheme.of(context).liquidControls;
    final rtl = Directionality.maybeOf(context) == TextDirection.rtl;
    final onSide = rtl ? Alignment.centerLeft : Alignment.centerRight;
    final offSide = rtl ? Alignment.centerRight : Alignment.centerLeft;

    // The thumb is a sibling of the track glass, not a child, so it can
    // blur and refract on its own (glass inside glass is tint only).
    final track = SizedBox(
      width: _trackWidth,
      height: _trackHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: AnyGlass(
              shape: const StadiumBorder(),
              quality: widget.quality,
              tint: widget.value ? active : null,
              tintOpacity: widget.value ? 0.85 : null,
              child: const SizedBox.expand(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(_inset),
            child: AnimatedAlign(
              alignment: widget.value ? onSide : offSide,
              duration: duration,
              curve: Curves.easeOutBack,
              child: LiquidThumb(
                pressed: _pressed,
                liquid: liquid,
                position: widget.value
                    ? _trackWidth - _thumbWidth - 2 * _inset
                    : 0,
                width: _thumbWidth,
                height: _thumbHeight,
                grow: 0.4,
              ),
            ),
          ),
        ],
      ),
    );

    return Semantics(
      toggled: widget.value,
      enabled: _enabled,
      label: widget.semanticLabel,
      onTap: _enabled ? _toggle : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapDown: _enabled ? (_) => _setPressed(true) : null,
        onTapUp: _enabled ? (_) => _setPressed(false) : null,
        onTapCancel: () => _setPressed(false),
        onTap: _enabled ? _toggle : null,
        onHorizontalDragStart: _enabled ? (_) => _setPressed(true) : null,
        onHorizontalDragEnd: _enabled ? _dragEnd : null,
        onHorizontalDragCancel: () => _setPressed(false),
        child: Opacity(
          opacity: _enabled ? 1 : 0.5,
          child: SizedBox(width: 64, height: 48, child: Center(child: track)),
        ),
      ),
    );
  }
}
