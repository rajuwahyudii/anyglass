// Material and Cupertino stay on the framework libraries until apps move to
// material_ui / cupertino_ui; their types are not shared. See README.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// A scroll behavior that keeps glass blurred at the ends of a list.
///
/// On Android with Impeller, Flutter draws the overscroll stretch by putting
/// the whole list into an image filter. While the list stretches, a blur
/// inside it can no longer see what is behind the list, so the glass flashes
/// unblurred at the top and bottom. This behavior replaces the stretch:
///
/// * `bounce: false` (default): the Android glow, drawn on top of the list;
/// * `bounce: true`: an iOS-style bounce on every platform.
///
/// ```dart
/// ScrollConfiguration(
///   behavior: const AnyGlassScrollBehavior(),
///   child: ListView(children: [...glass...]),
/// )
/// // or app-wide: MaterialApp(scrollBehavior: const AnyGlassScrollBehavior())
/// ```
class AnyGlassScrollBehavior extends MaterialScrollBehavior {
  /// Creates the behavior.
  const AnyGlassScrollBehavior({this.bounce = false});

  /// Whether to bounce instead of glow.
  final bool bounce;

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    if (bounce) return child;
    switch (getPlatform(context)) {
      case TargetPlatform.android:
      case TargetPlatform.fuchsia:
        return GlowingOverscrollIndicator(
          axisDirection: details.direction,
          color: Theme.of(context).colorScheme.secondary,
          child: child,
        );
      case TargetPlatform.iOS:
      case TargetPlatform.linux:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
        return super.buildOverscrollIndicator(context, child, details);
    }
  }

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    if (bounce) {
      return const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      );
    }
    return super.getScrollPhysics(context);
  }
}
