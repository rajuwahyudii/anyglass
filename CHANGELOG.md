## 0.1.1

* Clean static analysis on Flutter 3.50, which deprecates
  `package:flutter/material.dart` and `package:flutter/cupertino.dart` in
  favor of `material_ui` and `cupertino_ui`. anyglass keeps using the
  framework libraries for now, because their types are not shared with the
  new packages: moving would break apps that still import
  `package:flutter/material.dart`. Nothing changes for users.

## 0.1.0

First release.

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
* Optional liquid press effect: `AnyGlass.liquidPress` / `.glass(liquidPress:)`
  and `AnyGlassThemeData.liquidPress` (buttons only). The glass swells, leans
  toward the finger, lights up under it and refracts while pressed.
* iOS-style liquid controls: the thumbs of `AnyGlassSwitch`, `AnyGlassSlider`,
  `AnyGlassSegmented` and `AnyGlassNavigationBar` turn into a clear,
  refracting lens while held, with spring and stretch. `liquid` on each
  control, `AnyGlassThemeData.liquidControls` for the app (on by default).
* `AnyGlassSegmented` can be dragged to pick a segment.
