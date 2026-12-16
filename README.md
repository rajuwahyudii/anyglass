# anyglass

**Glass for any widget, Material or Cupertino, in one line. Light on Android.**

`anyglass` turns the widgets you already use into glass. No new widget set to
learn, no rewrite.

```dart
import 'package:anyglass/anyglass.dart';

Card(child: Text('Hello')).glass();        // any widget
AnyGlass(child: MyExistingAppBar());       // the same, as a wrapper
```

<p>
  <img src="https://raw.githubusercontent.com/rajuwahyudii/anyglass/main/screenshots/widgets.png" alt="Widgets turned into glass" width="240">
  <img src="https://raw.githubusercontent.com/rajuwahyudii/anyglass/main/screenshots/liquid_controls.png" alt="Liquid slider thumb, held" width="240">
  <img src="https://raw.githubusercontent.com/rajuwahyudii/anyglass/main/screenshots/dark.png" alt="Dark mode" width="240">
</p>

## Features

- **`.glass()` on any widget**, and `AnyGlass(child: ...)` as a wrapper.
- **Works with Material and Cupertino**: `AppBar(...).glass()` and
  `CupertinoNavigationBar(...).glass()` stay valid app bars.
- **Three quality tiers** with automatic fallback:
  | Tier | Technique | Used for |
  |---|---|---|
  | `solid` | Opaque fill, no blur | High contrast, scrolling content |
  | `frosted` (default) | `BackdropFilter` + blur | Every platform, Skia and Impeller |
  | `liquid` | Blur + refraction shader | Floating elements on Impeller |
- **Fast by default**: glass inside a vertical scroll view renders solid,
  glass inside glass renders a tint only, blur is capped, and
  `AnyGlassScope` lets sibling glass share one backdrop read.
- **Liquid press effect** for buttons, optional: `liquidPress: true` per
  widget or `AnyGlassThemeData(liquidPress: true)` for the whole app.
- **Accessible**: high contrast switches to solid, reduce motion stops glass
  animations, semantics of the wrapped widget are kept, controls have 48 dp
  touch targets.
- **Helpers** for the widgets that paint their own background:
  `AnyGlass.materialTheme`, `AnyGlass.buttonStyle`, `AnyGlass.inputDecoration`.
- **Glass controls and overlays**: `AnyGlassSwitch`, `AnyGlassSlider`,
  `AnyGlassSegmented`, `AnyGlassPlaceholder`, `showAnyGlassDialog`,
  `showAnyGlassBottomSheet`, `anyGlassSnackBar`.

## Getting started

```yaml
dependencies:
  anyglass: ^0.1.0
```

Glass needs something behind it. Over a plain white page the effect is barely
visible; put it over an image or a gradient.

## Usage

### Any widget

```dart
Text('Golden hour').glass(padding: EdgeInsets.all(16));

IconButton(icon: Icon(Icons.share), onPressed: share)
    .glass(shape: CircleBorder());

AnyGlass(
  blur: 20,
  tint: Colors.white,
  tintOpacity: 0.2,
  borderRadius: BorderRadius.circular(24),
  child: MyPanel(),
);
```

### Widgets with an opaque background

`Card`, `ElevatedButton`, `AppBar`, `NavigationBar` and similar widgets paint
their own background, which hides the glass. Make them transparent once for the
whole app:

```dart
MaterialApp(
  theme: AnyGlass.materialTheme(ThemeData.light()),
)
```

or per widget:

```dart
ElevatedButton(style: AnyGlass.buttonStyle(), onPressed: go, child: Text('Go'))
    .glass(shape: StadiumBorder());

TextField(decoration: AnyGlass.inputDecoration(hintText: 'Search'))
    .glass(shape: StadiumBorder()); // the rim brightens while focused
```

### Liquid press effect

Glass around a button can react to touch like liquid: it swells on a spring
while pressed, leans toward the finger, lights up under it and wobbles back
on release. While pressed it also refracts (the `liquid` tier) where Impeller
supports it. Off by default; turn it on per widget or for every button:

```dart
ElevatedButton(onPressed: go, child: Text('Go'))
    .glass(shape: StadiumBorder(), liquidPress: true);

AnyGlassTheme(
  data: AnyGlassThemeData(liquidPress: true), // every glass button
  child: MyApp(),
);

IconButton(icon: Icon(Icons.share), onPressed: share)
    .glass(shape: CircleBorder(), liquidPress: false); // opt one out
```

The theme switch only affects buttons (Material buttons, `IconButton`,
`FloatingActionButton`, `CupertinoButton`); cards, dialogs and bars stay
still unless they set `liquidPress: true` themselves. Disabled buttons never
react, and with reduce motion on only the light shows.

### Bars

```dart
Scaffold(
  extendBodyBehindAppBar: true,
  extendBody: true,
  appBar: AppBar(title: Text('Photos')).glass(),
  bottomNavigationBar: NavigationBar(destinations: ...)
      .glass(borderRadius: BorderRadius.zero),
)

CupertinoPageScaffold(
  navigationBar: CupertinoNavigationBar(
    middle: Text('Photos'),
    backgroundColor: Color(0x00000000),
    enableBackgroundFilterBlur: false, // let anyglass do the blur
  ).glass(),
  child: ...,
)
```

`SliverAppBar` is a sliver, so wrap its background instead:
`flexibleSpace: AnyGlass(quality: AnyGlassQuality.frosted, child: SizedBox.expand())`.

### Theme

```dart
AnyGlassTheme(
  data: AnyGlassThemeData.dark().copyWith(blur: 24, tintOpacity: 0.25),
  child: ...,
)
```

Without an `AnyGlassTheme`, glass follows the app's brightness
(`AnyGlassThemeData.light()` or `.dark()`).

### Quality

```dart
// Refraction on Impeller (iOS, Android), frosted elsewhere.
FloatingActionButton(onPressed: add, child: Icon(Icons.add))
    .glass(shape: CircleBorder(), quality: AnyGlassQuality.liquid);
```

Optionally load the shader before the first frame:

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AnyGlass.initialize();
  runApp(const MyApp());
}
```

### Controls

```dart
AnyGlassSwitch(value: wifi, onChanged: (v) => setState(() => wifi = v));
AnyGlassSlider(value: volume, onChanged: (v) => setState(() => volume = v));
AnyGlassSegmented<String>(
  segments: {'day': Text('Day'), 'week': Text('Week')},
  selected: period,
  onChanged: (v) => setState(() => period = v),
);
```

#### Liquid controls (iOS style)

The thumbs of `AnyGlassSwitch`, `AnyGlassSlider`, `AnyGlassSegmented` and
`AnyGlassNavigationBar` are white pills at rest. While held they swell into
a clear lens that refracts the track under it, stretch when they move fast
and wobble back on release. On by default; turn it off for the app or per
control:

```dart
AnyGlassTheme(data: AnyGlassThemeData(liquidControls: false), child: MyApp());
AnyGlassSlider(value: v, onChanged: set, liquid: false);
```

### Overlays

```dart
showAnyGlassDialog(
  context: context,
  builder: (context) => AnyGlassAlertDialog(
    title: Text('Delete photo?'),
    content: Text('The photo is removed from all your devices.'),
    actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel'))],
  ),
);

showAnyGlassBottomSheet(context: context, builder: (context) => MySheet());

ScaffoldMessenger.of(context).showSnackBar(anyGlassSnackBar(content: Text('Saved')));
```

### Image placeholder

```dart
Image.network(url, loadingBuilder: (context, child, progress) =>
    progress == null ? child : const AnyGlassPlaceholder());
```

`AnyGlassPlaceholder` only replaces the spinner; it does not load or cache
images.

## Performance

- Every backdrop read is expensive. Put sibling glass under one
  `AnyGlassScope`.
- Glass in a vertical scroll view is solid unless you pass `quality`.
  Prefer glass for floating elements (bars, buttons, sheets) and opaque
  surfaces for content that scrolls.
- Blur is capped by `AnyGlassThemeData.maxBlur` (30 by default).
- Measure with `flutter run --profile` on a real mid-range Android phone.

### Glass inside lists on Android

On Android with Impeller, Flutter draws the overscroll stretch by passing the
whole list through an image filter. While the list stretches, blur inside it
cannot see what is behind the list, so glass flashes unblurred at the top and
bottom. Replace the stretch with a glow (or a bounce):

```dart
MaterialApp(scrollBehavior: const AnyGlassScrollBehavior())
// or per list:
ScrollConfiguration(behavior: const AnyGlassScrollBehavior(bounce: true), child: list)
```

In debug mode `anyglass` prints a hint when it detects this case.

## Accessibility

- High contrast: every glass renders solid.
- Reduce motion: switch, slider, segmented and placeholder animations stop.
- `AnyGlassThemeData(ensureContrast: true)` raises the tint until the ambient
  text color reaches 4.5:1 against the worst-case backdrop. It is off by
  default because the worst case makes most glass look milky.

## Limitations

- anyglass uses `package:flutter/material.dart` and
  `package:flutter/cupertino.dart`, which Flutter 3.50 deprecates in favor of
  `material_ui` and `cupertino_ui`. Their widget and theme types are separate,
  so anyglass recognizes buttons and reads themes from the framework
  libraries. If your app has moved to `material_ui`, wrap it in
  `MaterialUiCompatibilityBridge` so anyglass reads your theme; the button
  tweaks (shape-hugging glass, the theme's `liquidPress`) then only apply to
  framework buttons. A `material_ui` version of anyglass will follow once most
  apps have moved.
- `liquid` is experimental and needs Impeller; elsewhere it falls back to
  `frosted`. Inside scroll views it is only used while a control or a
  `liquidPress` button is held, since only then is the glass repainted
  every frame.
- Popup menus, dropdown menus and tooltips are not glass yet.
- `CupertinoTabScaffold` requires a `CupertinoTabBar` and cannot take a
  wrapped bar.
- `showAnyGlassBottomSheet` and `anyGlassSnackBar` need a Material app.

## Example

See [`example/`](example/lib/main.dart) for a demo of every widget over a
colorful background.
