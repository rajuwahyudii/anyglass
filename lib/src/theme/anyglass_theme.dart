import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
// Material and Cupertino stay on the framework libraries until apps move to
// material_ui / cupertino_ui; their types are not shared. See README.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../core/anyglass_quality.dart';

/// Default look of every [AnyGlass] below an [AnyGlassTheme].
///
/// [AnyGlass]: ../anyglass/AnyGlass-class.html
@immutable
class AnyGlassThemeData with Diagnosticable {
  /// Creates a glass theme. The defaults match [AnyGlassThemeData.light].
  const AnyGlassThemeData({
    this.blur = 16,
    this.tint = const Color(0xFFFFFFFF),
    this.tintOpacity = 0.16,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.rimColor = const Color(0xFFFFFFFF),
    this.rimOpacity = 0.45,
    this.rimWidth = 1,
    this.highlightOpacity = 0.20,
    this.solidColor = const Color(0xFFF2F2F7),
    this.quality = AnyGlassQuality.frosted,
    this.maxBlur = 30,
    this.refraction = 10,
    this.solidInScrollables = true,
    this.ensureContrast = false,
    this.liquidPress = false,
    this.liquidControls = true,
  }) : assert(blur >= 0),
       assert(maxBlur >= 0),
       assert(tintOpacity >= 0 && tintOpacity <= 1),
       assert(rimOpacity >= 0 && rimOpacity <= 1),
       assert(highlightOpacity >= 0 && highlightOpacity <= 1);

  /// Light glass: a thin white tint with a bright rim.
  const AnyGlassThemeData.light() : this();

  /// Dark glass: a graphite tint with a softer rim.
  const AnyGlassThemeData.dark()
    : this(
        tint: const Color(0xFF1C1C1E),
        tintOpacity: 0.30,
        rimOpacity: 0.22,
        highlightOpacity: 0.08,
        solidColor: const Color(0xFF1C1C1E),
      );

  /// [AnyGlassThemeData.light] or [AnyGlassThemeData.dark] for [brightness].
  factory AnyGlassThemeData.fallback(Brightness brightness) =>
      brightness == Brightness.dark
      ? const AnyGlassThemeData.dark()
      : const AnyGlassThemeData.light();

  /// Blur sigma, in logical pixels. Clamped to [maxBlur].
  final double blur;

  /// Color laid over the blurred backdrop.
  final Color tint;

  /// Opacity of [tint], from 0 to 1.
  final double tintOpacity;

  /// Corner radius of the glass when no explicit shape is given.
  final BorderRadiusGeometry borderRadius;

  /// Color of the thin rim around the glass.
  final Color rimColor;

  /// Opacity of the rim, from 0 to 1. Doubled while a descendant has focus.
  final double rimOpacity;

  /// Width of the rim in logical pixels. 0 hides it.
  final double rimWidth;

  /// Opacity of the soft light in the top-left corner, from 0 to 1.
  final double highlightOpacity;

  /// Fill used by [AnyGlassQuality.solid]. [tint] is blended on top of it.
  final Color solidColor;

  /// Quality used when a glass does not ask for one.
  final AnyGlassQuality quality;

  /// Upper bound for [blur]. Large blurs are slow on mid-range Android.
  final double maxBlur;

  /// Strength of the refraction at the rim for [AnyGlassQuality.liquid], in
  /// logical pixels.
  final double refraction;

  /// Whether glass inside a vertically scrolling view renders
  /// [AnyGlassQuality.solid] unless it asks for a quality itself.
  ///
  /// A blur on every list item costs a backdrop read per item per frame.
  final bool solidInScrollables;

  /// Whether to raise [tintOpacity] until the ambient text color reaches a
  /// 4.5:1 contrast against the glass, assuming the worst possible backdrop.
  ///
  /// Off by default: the worst case makes most glass look milky. Turn it on
  /// for text-heavy surfaces over busy images.
  final bool ensureContrast;

  /// Whether glass around a button reacts to touch like liquid, unless the
  /// glass says otherwise. See [AnyGlass.liquidPress].
  ///
  /// Applies to Material buttons, `IconButton`, `FloatingActionButton` and
  /// `CupertinoButton` only, so cards, dialogs and bars stay still. Off by
  /// default. Turn it on to give every glass button the effect:
  ///
  /// ```dart
  /// AnyGlassTheme(
  ///   data: AnyGlassThemeData(liquidPress: true),
  ///   child: MyApp(),
  /// )
  /// ```
  ///
  /// [AnyGlass.liquidPress]: ../anyglass/AnyGlass/liquidPress.html
  final bool liquidPress;

  /// Whether the thumbs of [AnyGlassSwitch], [AnyGlassSlider],
  /// [AnyGlassSegmented] and [AnyGlassNavigationBar] turn into a clear
  /// liquid lens while held, in the iOS style. Each control can override it
  /// with its own `liquid` argument.
  ///
  /// On by default. When off, a held thumb only lifts a little.
  ///
  /// [AnyGlassSwitch]: ../anyglass/AnyGlassSwitch-class.html
  /// [AnyGlassSlider]: ../anyglass/AnyGlassSlider-class.html
  /// [AnyGlassSegmented]: ../anyglass/AnyGlassSegmented-class.html
  /// [AnyGlassNavigationBar]: ../anyglass/AnyGlassNavigationBar-class.html
  final bool liquidControls;

  /// Returns a copy with the given fields replaced.
  AnyGlassThemeData copyWith({
    double? blur,
    Color? tint,
    double? tintOpacity,
    BorderRadiusGeometry? borderRadius,
    Color? rimColor,
    double? rimOpacity,
    double? rimWidth,
    double? highlightOpacity,
    Color? solidColor,
    AnyGlassQuality? quality,
    double? maxBlur,
    double? refraction,
    bool? solidInScrollables,
    bool? ensureContrast,
    bool? liquidPress,
    bool? liquidControls,
  }) {
    return AnyGlassThemeData(
      blur: blur ?? this.blur,
      tint: tint ?? this.tint,
      tintOpacity: tintOpacity ?? this.tintOpacity,
      borderRadius: borderRadius ?? this.borderRadius,
      rimColor: rimColor ?? this.rimColor,
      rimOpacity: rimOpacity ?? this.rimOpacity,
      rimWidth: rimWidth ?? this.rimWidth,
      highlightOpacity: highlightOpacity ?? this.highlightOpacity,
      solidColor: solidColor ?? this.solidColor,
      quality: quality ?? this.quality,
      maxBlur: maxBlur ?? this.maxBlur,
      refraction: refraction ?? this.refraction,
      solidInScrollables: solidInScrollables ?? this.solidInScrollables,
      ensureContrast: ensureContrast ?? this.ensureContrast,
      liquidPress: liquidPress ?? this.liquidPress,
      liquidControls: liquidControls ?? this.liquidControls,
    );
  }

  /// Interpolates between two themes, for animated theme changes.
  static AnyGlassThemeData lerp(
    AnyGlassThemeData a,
    AnyGlassThemeData b,
    double t,
  ) {
    if (identical(a, b)) return a;
    return AnyGlassThemeData(
      blur: lerpDouble(a.blur, b.blur, t)!,
      tint: Color.lerp(a.tint, b.tint, t)!,
      tintOpacity: lerpDouble(a.tintOpacity, b.tintOpacity, t)!,
      borderRadius: BorderRadiusGeometry.lerp(
        a.borderRadius,
        b.borderRadius,
        t,
      )!,
      rimColor: Color.lerp(a.rimColor, b.rimColor, t)!,
      rimOpacity: lerpDouble(a.rimOpacity, b.rimOpacity, t)!,
      rimWidth: lerpDouble(a.rimWidth, b.rimWidth, t)!,
      highlightOpacity: lerpDouble(a.highlightOpacity, b.highlightOpacity, t)!,
      solidColor: Color.lerp(a.solidColor, b.solidColor, t)!,
      quality: t < 0.5 ? a.quality : b.quality,
      maxBlur: lerpDouble(a.maxBlur, b.maxBlur, t)!,
      refraction: lerpDouble(a.refraction, b.refraction, t)!,
      solidInScrollables: t < 0.5 ? a.solidInScrollables : b.solidInScrollables,
      ensureContrast: t < 0.5 ? a.ensureContrast : b.ensureContrast,
      liquidPress: t < 0.5 ? a.liquidPress : b.liquidPress,
      liquidControls: t < 0.5 ? a.liquidControls : b.liquidControls,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AnyGlassThemeData &&
        other.blur == blur &&
        other.tint == tint &&
        other.tintOpacity == tintOpacity &&
        other.borderRadius == borderRadius &&
        other.rimColor == rimColor &&
        other.rimOpacity == rimOpacity &&
        other.rimWidth == rimWidth &&
        other.highlightOpacity == highlightOpacity &&
        other.solidColor == solidColor &&
        other.quality == quality &&
        other.maxBlur == maxBlur &&
        other.refraction == refraction &&
        other.solidInScrollables == solidInScrollables &&
        other.ensureContrast == ensureContrast &&
        other.liquidPress == liquidPress &&
        other.liquidControls == liquidControls;
  }

  @override
  int get hashCode => Object.hash(
    blur,
    tint,
    tintOpacity,
    borderRadius,
    rimColor,
    rimOpacity,
    rimWidth,
    highlightOpacity,
    solidColor,
    quality,
    maxBlur,
    refraction,
    solidInScrollables,
    ensureContrast,
    liquidPress,
    liquidControls,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('blur', blur))
      ..add(ColorProperty('tint', tint))
      ..add(DoubleProperty('tintOpacity', tintOpacity))
      ..add(DiagnosticsProperty('borderRadius', borderRadius))
      ..add(ColorProperty('rimColor', rimColor))
      ..add(DoubleProperty('rimOpacity', rimOpacity))
      ..add(DoubleProperty('rimWidth', rimWidth))
      ..add(DoubleProperty('highlightOpacity', highlightOpacity))
      ..add(ColorProperty('solidColor', solidColor))
      ..add(EnumProperty('quality', quality))
      ..add(DoubleProperty('maxBlur', maxBlur))
      ..add(DoubleProperty('refraction', refraction))
      ..add(FlagProperty('solidInScrollables', value: solidInScrollables))
      ..add(FlagProperty('ensureContrast', value: ensureContrast))
      ..add(FlagProperty('liquidPress', value: liquidPress))
      ..add(FlagProperty('liquidControls', value: liquidControls));
  }
}

/// Sets the [AnyGlassThemeData] for every glass below it.
///
/// Without an [AnyGlassTheme], glass follows the ambient brightness: the
/// [Theme]'s brightness in a Material app, otherwise the platform brightness.
class AnyGlassTheme extends InheritedTheme {
  /// Applies [data] to [child].
  const AnyGlassTheme({super.key, required this.data, required super.child});

  /// The theme for descendant glass.
  final AnyGlassThemeData data;

  /// The nearest theme, or a light or dark fallback.
  static AnyGlassThemeData of(BuildContext context) {
    return maybeOf(context) ??
        AnyGlassThemeData.fallback(_ambientBrightness(context));
  }

  /// The nearest theme, or null when there is none.
  static AnyGlassThemeData? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AnyGlassTheme>()?.data;
  }

  static Brightness _ambientBrightness(BuildContext context) {
    final hasMaterialTheme =
        context.findAncestorWidgetOfExactType<Theme>() != null;
    if (hasMaterialTheme) return Theme.of(context).brightness;
    return MediaQuery.maybePlatformBrightnessOf(context) ?? Brightness.light;
  }

  @override
  Widget wrap(BuildContext context, Widget child) =>
      AnyGlassTheme(data: data, child: child);

  @override
  bool updateShouldNotify(AnyGlassTheme oldWidget) => data != oldWidget.data;
}
