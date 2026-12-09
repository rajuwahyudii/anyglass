import 'package:flutter/material.dart';

import '../core/anyglass.dart';
import '../core/anyglass_quality.dart';

/// An on/off switch with a glass track and a glass thumb that lifts while
/// pressed.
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

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 220);
    final active = widget.activeColor ?? Theme.of(context).colorScheme.primary;
    final rtl = Directionality.maybeOf(context) == TextDirection.rtl;
    final onSide = rtl ? Alignment.centerLeft : Alignment.centerRight;
    final offSide = rtl ? Alignment.centerRight : Alignment.centerLeft;

    final track = AnyGlass(
      shape: const StadiumBorder(),
      quality: widget.quality,
      tint: widget.value ? active : null,
      tintOpacity: widget.value ? 0.85 : null,
      padding: const EdgeInsets.all(3),
      child: SizedBox(
        width: 46,
        height: 26,
        child: AnimatedAlign(
          alignment: widget.value ? onSide : offSide,
          duration: duration,
          curve: Curves.easeOutCubic,
          child: AnimatedScale(
            scale: _pressed && !reduceMotion ? 1.25 : 1,
            duration: duration,
            curve: Curves.easeOutBack,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0x33000000),
                    blurRadius: _pressed ? 10 : 4,
                    offset: Offset(0, _pressed ? 3 : 1),
                  ),
                ],
              ),
              child: const AnyGlass(
                shape: CircleBorder(),
                tint: Color(0xFFFFFFFF),
                tintOpacity: 0.92,
                child: SizedBox.square(dimension: 26),
              ),
            ),
          ),
        ),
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
