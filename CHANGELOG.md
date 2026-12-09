## 0.1.0

* `AnyGlass` and the `.glass()` extension for every widget.
* `AnyGlassBar`: `.glass()` on `AppBar`, `TabBar` and `CupertinoNavigationBar`
  keeps them usable as app bars.
* `AnyGlassTheme` / `AnyGlassThemeData` with `light()` and `dark()` presets.
* Quality tiers `solid`, `frosted` and `liquid` (experimental refraction
  shader, Impeller only) with automatic fallback.
* Automatic solid rendering for high contrast and inside vertical scroll
  views; tint-only rendering for glass inside glass.
* `AnyGlassScope` to share one backdrop read between siblings.
* `AnyGlassScrollBehavior`: keeps glass in lists blurred at the ends of the
  list on Android (replaces the stretch overscroll).
* `.glass()` on a `Card` or a Material button hugs its visible shape.
* `AnyGlass.materialTheme`, `AnyGlass.buttonStyle`, `AnyGlass.inputDecoration`.
* `AnyGlassSwitch`, `AnyGlassSlider`, `AnyGlassSegmented`,
  `AnyGlassPlaceholder`.
* `showAnyGlassDialog`, `AnyGlassDialog`, `AnyGlassAlertDialog`,
  `showAnyGlassBottomSheet`, `anyGlassSnackBar`.
