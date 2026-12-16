import 'dart:math' as math;
import 'dart:ui' as ui;

// Material and Cupertino stay on the framework libraries until apps move to
// material_ui / cupertino_ui; their types are not shared. See README.
// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart' show CupertinoButton;
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/anyglass_theme.dart';
import '../theme/material_helpers.dart';
import 'anyglass_quality.dart';
import 'contrast.dart';
import 'glass_painter.dart';
import 'liquid_backdrop.dart';
import 'liquid_press.dart';
import 'shaders.dart';

/// Turns [child] into glass: blurs what is behind it, then adds a tint, a
/// rim and a soft highlight.
///
/// ```dart
/// AnyGlass(child: Text('Hello'))
/// Card(child: Text('Hello')).glass()   // same thing, as an extension
/// ```
///
/// Values left null come from the nearest [AnyGlassTheme].
///
/// Glass only shows when there is something behind it, such as an image or a
/// gradient. Widgets that paint their own opaque background (`Card`,
/// `ElevatedButton`, `AppBar`) need that background made transparent; see
/// [AnyGlass.materialTheme] and [AnyGlass.buttonStyle].
///
/// The rendered tier can be lower than [quality]:
/// * high contrast (accessibility) always renders [AnyGlassQuality.solid];
/// * inside a vertical scroll view, glass without an explicit [quality]
///   renders solid (see [AnyGlassThemeData.solidInScrollables]);
/// * glass inside glass renders a tint only, to avoid a double blur;
/// * [AnyGlassQuality.liquid] falls back to frosted without Impeller and
///   inside scroll views.
class AnyGlass extends StatefulWidget {
  /// Creates a glass surface around [child].
  const AnyGlass({
    super.key,
    required this.child,
    this.blur,
    this.tint,
    this.tintOpacity,
    this.borderRadius,
    this.shape,
    this.padding,
    this.quality,
    this.rimOpacity,
    this.highlightOpacity,
    this.enabled = true,
    this.highlightOnFocus = true,
    this.liquidPress,
  });

  /// The widget shown on the glass.
  final Widget child;

  /// Blur sigma in logical pixels.
  final double? blur;

  /// Tint color.
  final Color? tint;

  /// Tint opacity, from 0 to 1.
  final double? tintOpacity;

  /// Corner radius. Ignored when [shape] is given.
  final BorderRadiusGeometry? borderRadius;

  /// Outline of the glass, such as `StadiumBorder()` or `CircleBorder()`.
  ///
  /// Overrides [borderRadius].
  final ShapeBorder? shape;

  /// Space between the glass edge and [child].
  final EdgeInsetsGeometry? padding;

  /// Highest quality to render with. Null uses the theme and lets
  /// `anyglass` pick solid inside scroll views.
  final AnyGlassQuality? quality;

  /// Rim opacity, from 0 to 1.
  final double? rimOpacity;

  /// Highlight opacity, from 0 to 1.
  final double? highlightOpacity;

  /// When false, [child] is shown without glass (keeping [padding]).
  final bool enabled;

  /// Whether the rim brightens while a descendant, such as a text field, has
  /// focus.
  final bool highlightOnFocus;

  /// Whether the glass reacts to touch like liquid: it swells on a spring
  /// while pressed, leans toward the finger, lights up under it, and wobbles
  /// back on release. While pressed it also renders
  /// [AnyGlassQuality.liquid] where that is available.
  ///
  /// Null uses [AnyGlassThemeData.liquidPress] when [child] is a button
  /// (Material buttons, `IconButton`, `FloatingActionButton`,
  /// `CupertinoButton`), and off for anything else. Disabled buttons
  /// (`onPressed: null`) never react. With reduce motion on, only the light
  /// shows.
  ///
  /// ```dart
  /// ElevatedButton(onPressed: go, child: Text('Go'))
  ///     .glass(shape: StadiumBorder(), liquidPress: true)
  /// ```
  final bool? liquidPress;

  /// Returns [base] with the backgrounds of bars, cards, buttons and inputs
  /// made transparent, so glass placed around them shows through.
  ///
  /// ```dart
  /// MaterialApp(theme: AnyGlass.materialTheme(ThemeData.light()))
  /// ```
  static ThemeData materialTheme(ThemeData base) => anyGlassMaterialTheme(base);

  /// A [ButtonStyle] with no background, shadow or elevation, for
  /// `ElevatedButton`, `FilledButton` and `FloatingActionButton`-like
  /// buttons wrapped in glass.
  static ButtonStyle buttonStyle({Color? foregroundColor}) =>
      anyGlassButtonStyle(foregroundColor: foregroundColor);

  /// An [InputDecoration] with no fill and no border, for a text field
  /// wrapped in glass.
  static InputDecoration inputDecoration({
    String? hintText,
    String? labelText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    EdgeInsetsGeometry contentPadding = const EdgeInsets.symmetric(
      horizontal: 16,
      vertical: 14,
    ),
  }) => anyGlassInputDecoration(
    hintText: hintText,
    labelText: labelText,
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    contentPadding: contentPadding,
  );

  /// Loads the liquid shader ahead of time. Optional.
  ///
  /// Call before `runApp` so the first liquid glass does not show frosted
  /// for a frame. Without this call the shader loads on first use.
  ///
  /// ```dart
  /// void main() async {
  ///   WidgetsFlutterBinding.ensureInitialized();
  ///   await AnyGlass.initialize();
  ///   runApp(const MyApp());
  /// }
  /// ```
  static Future<void> initialize() => AnyGlassShaders.load();

  /// The render mode of the nearest enclosing glass, or null outside glass.
  static AnyGlassRenderMode? modeOf(BuildContext context) =>
      _AnyGlassMarker.maybeOf(context)?.mode;

  @override
  State<AnyGlass> createState() => _AnyGlassState();
}

class _AnyGlassState extends State<AnyGlass> with TickerProviderStateMixin {
  bool _focused = false;
  ui.FragmentShader? _shader;
  final GlobalKey _glassKey = GlobalKey();
  final GlobalKey _contentKey = GlobalKey();
  LiquidPressController? _press;
  bool _pressActive = false;

  LiquidPressController _pressController() {
    return _press ??= LiquidPressController(
      vsync: this,
      glassKey: _glassKey,
      onActiveChanged: (active) {
        if (mounted && active != _pressActive) {
          setState(() => _pressActive = active);
        }
      },
    );
  }

  void _releasePress() {
    _press?.dispose();
    _press = null;
    _pressActive = false;
  }

  /// The `onPressed` of [child] when it is a known button: null for other
  /// widgets, `(callback)` for buttons, where a null callback means disabled.
  static (VoidCallback?,)? _buttonCallback(Widget child) {
    return switch (child) {
      ButtonStyleButton(:final onPressed) => (onPressed,),
      IconButton(:final onPressed) => (onPressed,),
      FloatingActionButton(:final onPressed) => (onPressed,),
      CupertinoButton(:final onPressed) => (onPressed,),
      _ => null,
    };
  }

  bool _resolveLiquidPress(AnyGlassThemeData theme) {
    final button = _buttonCallback(widget.child);
    if (button != null && button.$1 == null) return false;
    // The theme switch is for buttons only; any widget can opt in itself.
    return widget.liquidPress ?? (theme.liquidPress && button != null);
  }

  @override
  void initState() {
    super.initState();
    AnyGlassShaders.ready.addListener(_onShaderReady);
  }

  @override
  void dispose() {
    AnyGlassShaders.ready.removeListener(_onShaderReady);
    _shader?.dispose();
    _press?.dispose();
    super.dispose();
  }

  void _onShaderReady() {
    if (mounted && _wantsLiquid) setState(() {});
  }

  bool _wantsLiquid = false;

  AnyGlassRenderMode _resolveMode(
    AnyGlassThemeData theme,
    double blur, {
    bool pressed = false,
  }) {
    if (MediaQuery.maybeHighContrastOf(context) ?? false) {
      return AnyGlassRenderMode.solid;
    }
    final explicit = widget.quality;
    if (explicit == null &&
        theme.solidInScrollables &&
        Scrollable.maybeOf(context, axis: Axis.vertical) != null) {
      return AnyGlassRenderMode.solid;
    }
    var quality = explicit ?? theme.quality;
    if (quality == AnyGlassQuality.solid) return AnyGlassRenderMode.solid;
    // A liquid press refracts while it lasts, then drops back.
    if (pressed) quality = AnyGlassQuality.liquid;

    final parent = _AnyGlassMarker.maybeOf(context);
    if (parent != null && parent.mode.readsBackdrop) {
      return AnyGlassRenderMode.tint;
    }
    if (blur <= 0 && quality == AnyGlassQuality.frosted) {
      return AnyGlassRenderMode.tint;
    }
    // The refraction shader needs the glass position, which is read at paint
    // time. Scrolling moves retained layers without repainting them, so the
    // position goes stale: liquid is never used inside a scroll view.
    // A pressed control is the exception: it repaints with every pointer
    // move and every animation frame, and its press is cancelled as soon as
    // the list starts to scroll.
    if (quality == AnyGlassQuality.liquid &&
        AnyGlassShaders.supported &&
        (Scrollable.maybeOf(context) == null ||
            pressed ||
            AnyGlassLiquidPermit.of(context))) {
      if (AnyGlassShaders.program != null) return AnyGlassRenderMode.liquid;
      AnyGlassShaders.load();
    }
    return AnyGlassRenderMode.frosted;
  }

  @override
  Widget build(BuildContext context) {
    Widget content = widget.child;
    EdgeInsetsGeometry? outerMargin;
    ShapeBorder? cardShape;
    final child = widget.child;
    if (child is Card && widget.enabled) {
      // A Card has its own margin and corner radius. Put the margin outside
      // the glass and follow the card's shape, so the glass hugs the card.
      final cardTheme = CardTheme.of(context);
      final material3 = Theme.of(context).useMaterial3;
      cardShape =
          child.shape ??
          cardTheme.shape ??
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(material3 ? 12 : 4),
          );
      if (child.margin == null) {
        outerMargin = cardTheme.margin ?? const EdgeInsets.all(4);
        content = Theme(
          data: Theme.of(
            context,
          ).copyWith(cardTheme: cardTheme.copyWith(margin: EdgeInsets.zero)),
          child: child,
        );
      }
    }
    VoidCallback? outerTap;
    var buttonTarget = false;
    var rimFromChild = false;
    if (child is ButtonStyleButton && widget.enabled) {
      // Material pads buttons to a 48 dp touch target around a 40 dp shape,
      // so glass around the padded box shows a second outline inside it.
      // Shrink the button to its shape, put the glass on that, and restore
      // the 48 dp target outside the glass.
      final theme = Theme.of(context);
      final targetSize =
          child.style?.tapTargetSize ?? theme.materialTapTargetSize;
      if (targetSize == MaterialTapTargetSize.padded) {
        buttonTarget = true;
        outerTap = child.onPressed;
        content = Theme(
          data: theme.copyWith(
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: child,
        );
      }
      cardShape = const StadiumBorder();
      // An outlined button already draws a rim of its own.
      rimFromChild = child is OutlinedButton;
    }
    if (widget.padding != null) {
      content = Padding(padding: widget.padding!, child: content);
    }
    if (!widget.enabled) return content;

    final theme = AnyGlassTheme.of(context);
    final textDirection = Directionality.maybeOf(context) ?? TextDirection.ltr;
    final blur = math.min(widget.blur ?? theme.blur, theme.maxBlur);
    final liquidPress = _resolveLiquidPress(theme);
    if (!liquidPress) _releasePress();
    final pressing = liquidPress && _pressActive;
    _wantsLiquid =
        pressing || (widget.quality ?? theme.quality) == AnyGlassQuality.liquid;
    final mode = _resolveMode(theme, blur, pressed: pressing);

    final tint = widget.tint ?? theme.tint;
    var tintOpacity = widget.tintOpacity ?? theme.tintOpacity;
    if (theme.ensureContrast && mode != AnyGlassRenderMode.solid) {
      final textColor = DefaultTextStyle.of(context).style.color;
      if (textColor != null) {
        tintOpacity = anyGlassContrastOpacity(
          tint: tint,
          opacity: tintOpacity,
          text: textColor,
        );
      }
    }
    final fill = mode == AnyGlassRenderMode.solid
        ? Color.alphaBlend(
            tint.withValues(alpha: tintOpacity),
            theme.solidColor.withValues(alpha: 1),
          )
        : tint.withValues(alpha: tintOpacity);

    final rimOpacity = math.min(
      1.0,
      (widget.rimOpacity ?? (rimFromChild ? 0.0 : theme.rimOpacity)) *
          (_focused ? 2 : 1),
    );
    final shape =
        widget.shape ??
        (widget.borderRadius == null ? cardShape : null) ??
        RoundedRectangleBorder(
          borderRadius: widget.borderRadius ?? theme.borderRadius,
        );

    final press = liquidPress ? _pressController() : null;
    Widget glassChild = _AnyGlassMarker(mode: mode, child: content);
    if (press != null) {
      press.reduceMotion =
          MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      // Over the tint, under the child: light under the finger.
      glassChild = CustomPaint(
        painter: LiquidPressPainter(
          controller: press,
          shape: shape,
          textDirection: textDirection,
        ),
        child: glassChild,
      );
    }
    content = CustomPaint(
      painter: GlassPainter(
        shape: shape,
        textDirection: textDirection,
        fill: fill,
        rimColor: theme.rimColor.withValues(alpha: rimOpacity),
        rimWidth: theme.rimWidth,
        highlightOpacity: mode == AnyGlassRenderMode.solid
            ? 0
            : widget.highlightOpacity ?? theme.highlightOpacity,
      ),
      child: glassChild,
    );
    if (press != null) {
      // A press swaps the frosted blur for the liquid one. Keep the child's
      // state across the swap, or the button would lose the tap in progress.
      content = KeyedSubtree(key: _contentKey, child: content);
    }

    switch (mode) {
      case AnyGlassRenderMode.solid:
      case AnyGlassRenderMode.tint:
        _releaseShader();
      case AnyGlassRenderMode.frosted:
        _releaseShader();
        // A plain blur with the engine's default tile mode, as
        // CupertinoNavigationBar uses. On Impeller (Pixel 7), a bounded blur
        // kept its bounds from the top of a list and cut the blur off after
        // scrolling, and TileMode.mirror made it flicker.
        content = BackdropFilter.grouped(
          filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: content,
        );
      case AnyGlassRenderMode.liquid:
        _shader ??= AnyGlassShaders.program!.fragmentShader();
        content = LiquidBackdrop(
          shader: _shader!,
          blur: blur,
          refraction: theme.refraction,
          cornerRadius: _cornerRadiusOf(shape, textDirection),
          devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
          backdropKey: BackdropGroup.of(context)?.backdropKey,
          child: content,
        );
    }

    assert(() {
      if (mode.readsBackdrop) _debugWarnAboutStretch(context);
      return true;
    }());

    content = _clip(shape, textDirection, content);

    if (press != null) {
      content = KeyedSubtree(key: _glassKey, child: content);
      content = AnimatedBuilder(
        animation: press.listenable,
        builder: (context, child) => Transform(
          alignment: Alignment.center,
          transform: press.transform(),
          child: child,
        ),
        child: content,
      );
    }

    if (widget.highlightOnFocus) {
      content = Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onFocusChange: (focused) {
          if (focused != _focused) setState(() => _focused = focused);
        },
        child: content,
      );
    }
    if (outerMargin != null) {
      content = Padding(padding: outerMargin, child: content);
    }
    if (buttonTarget) {
      content = GestureDetector(
        behavior: HitTestBehavior.translucent,
        excludeFromSemantics: true,
        onTap: outerTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Center(widthFactor: 1, heightFactor: 1, child: content),
        ),
      );
    }
    if (press != null) {
      content = Listener(
        onPointerDown: press.handleDown,
        onPointerMove: press.handleMove,
        onPointerUp: press.handleUp,
        onPointerCancel: press.handleUp,
        child: content,
      );
    }
    return content;
  }

  static bool _debugWarnedAboutStretch = false;

  static void _debugWarnAboutStretch(BuildContext context) {
    if (_debugWarnedAboutStretch || !AnyGlassShaders.supported) return;
    if (context
            .findAncestorWidgetOfExactType<StretchingOverscrollIndicator>() ==
        null) {
      return;
    }
    _debugWarnedAboutStretch = true;
    debugPrint(
      'anyglass: blurred glass inside a list with the Android stretch '
      'overscroll flashes unblurred at the ends of the list on Impeller. '
      'Wrap the list in ScrollConfiguration(behavior: '
      'const AnyGlassScrollBehavior()) to keep the blur.',
    );
  }

  void _releaseShader() {
    _shader?.dispose();
    _shader = null;
  }

  static double? _cornerRadiusOf(ShapeBorder shape, TextDirection direction) {
    if (shape is RoundedRectangleBorder) {
      return shape.borderRadius.resolve(direction).topLeft.x;
    }
    return null;
  }

  static Widget _clip(
    ShapeBorder shape,
    TextDirection direction,
    Widget child,
  ) {
    if (shape is RoundedRectangleBorder && shape.side == BorderSide.none) {
      return ClipRRect(borderRadius: shape.borderRadius, child: child);
    }
    return ClipPath(
      clipper: ShapeBorderClipper(shape: shape, textDirection: direction),
      child: child,
    );
  }
}

/// Lets the glass below it refract inside a scroll view.
///
/// Internal: used by controls while their thumb is held, when it repaints
/// every frame anyway. Not exported.
class AnyGlassLiquidPermit extends InheritedWidget {
  /// Allows liquid glass in [child].
  const AnyGlassLiquidPermit({super.key, required super.child});

  /// Whether a permit is above [context].
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AnyGlassLiquidPermit>() !=
      null;

  @override
  bool updateShouldNotify(AnyGlassLiquidPermit oldWidget) => false;
}

class _AnyGlassMarker extends InheritedWidget {
  const _AnyGlassMarker({required this.mode, required super.child});

  final AnyGlassRenderMode mode;

  static _AnyGlassMarker? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_AnyGlassMarker>();

  @override
  bool updateShouldNotify(_AnyGlassMarker oldWidget) => mode != oldWidget.mode;
}

/// Lets sibling glass share one backdrop read.
///
/// Each glass normally reads the backdrop on its own, which is the most
/// expensive part of glass. Put a group of glass that sits over the same
/// content (the buttons of a toolbar, the tabs of a bar) under one
/// [AnyGlassScope] so the backdrop is read once.
///
/// ```dart
/// AnyGlassScope(
///   child: Row(children: [
///     IconButton(icon: Icon(Icons.share), onPressed: share).glass(),
///     IconButton(icon: Icon(Icons.edit), onPressed: edit).glass(),
///   ]),
/// )
/// ```
class AnyGlassScope extends StatelessWidget {
  /// Groups the glass in [child].
  const AnyGlassScope({super.key, required this.child});

  /// The subtree whose glass shares a backdrop.
  final Widget child;

  @override
  Widget build(BuildContext context) => BackdropGroup(child: child);
}
