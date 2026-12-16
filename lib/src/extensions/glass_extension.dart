// Material and Cupertino stay on the framework libraries until apps move to
// material_ui / cupertino_ui; their types are not shared. See README.
// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';

import '../core/anyglass.dart';
import '../core/anyglass_quality.dart';

/// `.glass()` for every widget.
extension AnyGlassWidgetExtension on Widget {
  /// Wraps this widget in an [AnyGlass]. Same parameters, same defaults.
  ///
  /// ```dart
  /// Text('Hello').glass(padding: EdgeInsets.all(16))
  /// IconButton(icon: Icon(Icons.add), onPressed: add).glass(shape: CircleBorder())
  /// ElevatedButton(onPressed: go, child: Text('Go')).glass(liquidPress: true)
  /// ```
  Widget glass({
    Key? key,
    double? blur,
    Color? tint,
    double? tintOpacity,
    BorderRadiusGeometry? borderRadius,
    ShapeBorder? shape,
    EdgeInsetsGeometry? padding,
    AnyGlassQuality? quality,
    double? rimOpacity,
    double? highlightOpacity,
    bool enabled = true,
    bool? liquidPress,
  }) {
    return AnyGlass(
      key: key,
      blur: blur,
      tint: tint,
      tintOpacity: tintOpacity,
      borderRadius: borderRadius,
      shape: shape,
      padding: padding,
      quality: quality,
      rimOpacity: rimOpacity,
      highlightOpacity: highlightOpacity,
      enabled: enabled,
      liquidPress: liquidPress,
      child: this,
    );
  }
}

/// `.glass()` for bars, which keeps them usable as `Scaffold.appBar` and
/// `CupertinoPageScaffold.navigationBar`.
extension AnyGlassBarExtension on PreferredSizeWidget {
  /// Wraps this bar in an [AnyGlassBar]: square corners by default, and the
  /// bar's preferred size is kept.
  ///
  /// ```dart
  /// Scaffold(
  ///   extendBodyBehindAppBar: true,
  ///   appBar: AppBar(title: Text('Photos')).glass(),
  /// )
  /// ```
  AnyGlassBar glass({
    Key? key,
    double? blur,
    Color? tint,
    double? tintOpacity,
    BorderRadiusGeometry? borderRadius,
    ShapeBorder? shape,
    EdgeInsetsGeometry? padding,
    AnyGlassQuality? quality,
    double? rimOpacity,
    double? highlightOpacity,
    bool enabled = true,
  }) {
    return AnyGlassBar(
      key: key,
      blur: blur,
      tint: tint,
      tintOpacity: tintOpacity,
      borderRadius: borderRadius,
      shape: shape,
      quality: quality,
      rimOpacity: rimOpacity,
      highlightOpacity: highlightOpacity,
      enabled: enabled,
      child: this,
    );
  }
}

/// Glass around a bar, such as `AppBar`, `TabBar` or
/// `CupertinoNavigationBar`, that keeps the bar's preferred size.
///
/// Never fully obstructs: a `CupertinoPageScaffold` lets its content run
/// behind the bar, which is what makes the glass visible. With a Material
/// `Scaffold`, set `extendBodyBehindAppBar: true`.
class AnyGlassBar extends StatelessWidget
    implements ObstructingPreferredSizeWidget {
  /// Wraps [child] in glass.
  const AnyGlassBar({
    super.key,
    required this.child,
    this.blur,
    this.tint,
    this.tintOpacity,
    this.borderRadius,
    this.shape,
    this.quality,
    this.rimOpacity,
    this.highlightOpacity,
    this.enabled = true,
  });

  /// The bar.
  final PreferredSizeWidget child;

  /// See [AnyGlass.blur].
  final double? blur;

  /// See [AnyGlass.tint].
  final Color? tint;

  /// See [AnyGlass.tintOpacity].
  final double? tintOpacity;

  /// Corner radius; square when null.
  final BorderRadiusGeometry? borderRadius;

  /// See [AnyGlass.shape].
  final ShapeBorder? shape;

  /// See [AnyGlass.quality].
  final AnyGlassQuality? quality;

  /// See [AnyGlass.rimOpacity].
  final double? rimOpacity;

  /// See [AnyGlass.highlightOpacity].
  final double? highlightOpacity;

  /// See [AnyGlass.enabled].
  final bool enabled;

  @override
  Size get preferredSize => child.preferredSize;

  @override
  bool shouldFullyObstruct(BuildContext context) => false;

  @override
  Widget build(BuildContext context) {
    return AnyGlass(
      blur: blur,
      tint: tint,
      tintOpacity: tintOpacity,
      borderRadius: borderRadius ?? BorderRadius.zero,
      shape: shape,
      quality: quality,
      rimOpacity: rimOpacity ?? 0,
      highlightOpacity: highlightOpacity ?? 0,
      enabled: enabled,
      highlightOnFocus: false,
      child: child,
    );
  }
}
