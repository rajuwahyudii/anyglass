import 'package:anyglass/anyglass.dart';
// Material and Cupertino stay on the framework libraries until apps move to
// material_ui / cupertino_ui; their types are not shared. See README.
// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget app(Widget child, {ThemeData? theme, bool highContrast = false}) {
  return MaterialApp(
    theme: theme,
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(highContrast: highContrast),
        child: Scaffold(body: Center(child: child)),
      ),
    ),
  );
}

Finder get backdrops => find.byType(BackdropFilter);

void main() {
  group('AnyGlass', () {
    testWidgets('frosted by default: shows the child over a blur', (
      tester,
    ) async {
      await tester.pumpWidget(app(const AnyGlass(child: Text('Hello'))));
      expect(find.text('Hello'), findsOneWidget);
      expect(backdrops, findsOneWidget);
      expect(
        AnyGlass.modeOf(tester.element(find.text('Hello'))),
        AnyGlassRenderMode.frosted,
      );
    });

    testWidgets('.glass() wraps any widget', (tester) async {
      await tester.pumpWidget(
        app(
          const Card(
            child: Text('Card'),
          ).glass(padding: const EdgeInsets.all(8)),
        ),
      );
      expect(find.byType(AnyGlass), findsOneWidget);
      expect(find.byType(Card), findsOneWidget);
      expect(backdrops, findsOneWidget);
    });

    testWidgets('Card.glass() hugs the card: margin outside, same shape', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          const Card(
            child: SizedBox(width: 100, height: 50),
          ).glass(quality: AnyGlassQuality.frosted),
        ),
      );
      final clip = tester.renderObject<RenderBox>(
        find
            .descendant(
              of: find.byType(AnyGlass),
              matching: find.byType(ClipRRect),
            )
            .first,
      );
      final card = tester.renderObject<RenderBox>(find.byType(Card));
      // Glass and card are the same size; the 4 px margin is outside.
      expect(clip.size, const Size(100, 50));
      expect(card.size, const Size(100, 50));
      expect(tester.getSize(find.byType(AnyGlass)), const Size(108, 58));
    });

    testWidgets('button glass hugs the 40 dp shape, keeps a 48 dp target', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        app(
          OutlinedButton(
            onPressed: () => taps++,
            child: const Text('Outlined'),
          ).glass(quality: AnyGlassQuality.frosted),
        ),
      );
      final glass = tester.renderObject<RenderBox>(
        find
            .descendant(
              of: find.byType(AnyGlass),
              matching: find.byType(ClipPath),
            )
            .first,
      );
      expect(glass.size.height, 40);
      expect(tester.getSize(find.byType(AnyGlass)).height, 48);

      // A tap in the 4 dp band above the glass still presses the button.
      final top = tester.getTopLeft(find.byType(AnyGlass));
      final center = tester.getCenter(find.byType(AnyGlass));
      await tester.tapAt(Offset(center.dx, top.dy + 2));
      expect(taps, 1);
      await tester.tap(find.text('Outlined'));
      expect(taps, 2);
    });

    testWidgets('high contrast renders solid, without blur', (tester) async {
      await tester.pumpWidget(
        app(const AnyGlass(child: Text('Hi')), highContrast: true),
      );
      expect(backdrops, findsNothing);
      expect(
        AnyGlass.modeOf(tester.element(find.text('Hi'))),
        AnyGlassRenderMode.solid,
      );
    });

    testWidgets('inside a vertical list: solid unless quality is explicit', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          ListView(
            children: const [
              AnyGlass(child: Text('auto')),
              AnyGlass(quality: AnyGlassQuality.frosted, child: Text('forced')),
            ],
          ),
        ),
      );
      expect(
        AnyGlass.modeOf(tester.element(find.text('auto'))),
        AnyGlassRenderMode.solid,
      );
      expect(
        AnyGlass.modeOf(tester.element(find.text('forced'))),
        AnyGlassRenderMode.frosted,
      );
      expect(backdrops, findsOneWidget);
    });

    testWidgets('a horizontal PageView does not force solid', (tester) async {
      await tester.pumpWidget(
        app(PageView(children: const [AnyGlass(child: Text('page'))])),
      );
      expect(
        AnyGlass.modeOf(tester.element(find.text('page'))),
        AnyGlassRenderMode.frosted,
      );
    });

    testWidgets('glass inside glass is tint only (no double blur)', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(const AnyGlass(child: AnyGlass(child: Text('inner')))),
      );
      expect(backdrops, findsOneWidget);
      expect(
        AnyGlass.modeOf(tester.element(find.text('inner'))),
        AnyGlassRenderMode.tint,
      );
    });

    testWidgets('liquid falls back to frosted without Impeller', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(const AnyGlass(quality: AnyGlassQuality.liquid, child: Text('l'))),
      );
      expect(
        AnyGlass.modeOf(tester.element(find.text('l'))),
        AnyGlassRenderMode.frosted,
      );
    });

    testWidgets('explicit solid quality', (tester) async {
      await tester.pumpWidget(
        app(const AnyGlass(quality: AnyGlassQuality.solid, child: Text('s'))),
      );
      expect(backdrops, findsNothing);
    });

    testWidgets('enabled: false shows the child only, keeping padding', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          const AnyGlass(
            enabled: false,
            padding: EdgeInsets.all(10),
            child: SizedBox(width: 20, height: 20),
          ),
        ),
      );
      expect(backdrops, findsNothing);
      expect(tester.getSize(find.byType(AnyGlass)), const Size(40, 40));
    });

    testWidgets('AnyGlassScope shares one backdrop group', (tester) async {
      await tester.pumpWidget(
        app(
          const AnyGlassScope(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnyGlass(child: Text('a')),
                AnyGlass(child: Text('b')),
              ],
            ),
          ),
        ),
      );
      expect(find.byType(BackdropGroup), findsOneWidget);
      expect(backdrops, findsNWidgets(2));
    });

    testWidgets('keeps the semantics of the wrapped widget', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        app(ElevatedButton(onPressed: () {}, child: const Text('Go')).glass()),
      );
      expect(
        tester.getSemantics(find.byType(ElevatedButton)),
        matchesSemantics(
          label: 'Go',
          isButton: true,
          hasTapAction: true,
          isEnabled: true,
          hasEnabledState: true,
          isFocusable: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });
  });

  group('AnyGlassScrollBehavior', () {
    Widget list(ScrollBehavior? behavior) {
      final view = ListView(
        children: const [AnyGlass(child: SizedBox(height: 100))],
      );
      return MaterialApp(
        theme: ThemeData(platform: TargetPlatform.android),
        home: Scaffold(
          body: behavior == null
              ? view
              : ScrollConfiguration(behavior: behavior, child: view),
        ),
      );
    }

    testWidgets('Android default stretches (the problem case)', (tester) async {
      await tester.pumpWidget(list(null));
      expect(find.byType(StretchingOverscrollIndicator), findsOneWidget);
    });

    testWidgets('replaces the stretch with a glow', (tester) async {
      await tester.pumpWidget(list(const AnyGlassScrollBehavior()));
      expect(find.byType(StretchingOverscrollIndicator), findsNothing);
      expect(find.byType(GlowingOverscrollIndicator), findsOneWidget);
    });

    testWidgets('bounce: no indicator, bouncing physics', (tester) async {
      await tester.pumpWidget(list(const AnyGlassScrollBehavior(bounce: true)));
      expect(find.byType(StretchingOverscrollIndicator), findsNothing);
      expect(find.byType(GlowingOverscrollIndicator), findsNothing);
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;
      var physics = position.physics as ScrollPhysics?;
      var bounces = false;
      while (physics != null) {
        if (physics is BouncingScrollPhysics) bounces = true;
        physics = physics.parent;
      }
      expect(bounces, true);
    });
  });

  group('bars', () {
    testWidgets('AppBar.glass() stays a PreferredSizeWidget', (tester) async {
      final bar = AppBar(title: const Text('Title')).glass();
      expect(bar, isA<PreferredSizeWidget>());
      expect(bar.preferredSize, AppBar(title: const Text('x')).preferredSize);
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(extendBodyBehindAppBar: true, appBar: bar)),
      );
      expect(find.text('Title'), findsOneWidget);
      expect(backdrops, findsOneWidget);
    });

    testWidgets('CupertinoNavigationBar.glass() does not fully obstruct', (
      tester,
    ) async {
      await tester.pumpWidget(
        CupertinoApp(
          home: CupertinoPageScaffold(
            navigationBar: const CupertinoNavigationBar(
              middle: Text('Nav'),
              backgroundColor: Color(0x00000000),
            ).glass(),
            child: const Text('Body'),
          ),
        ),
      );
      expect(find.text('Nav'), findsOneWidget);
      final bar = tester.widget<AnyGlassBar>(find.byType(AnyGlassBar));
      expect(bar.shouldFullyObstruct(tester.element(find.text('Body'))), false);
    });
  });

  group('theme', () {
    testWidgets('falls back to the ambient brightness', (tester) async {
      late AnyGlassThemeData data;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: Brightness.dark),
          home: Builder(
            builder: (context) {
              data = AnyGlassTheme.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(data, const AnyGlassThemeData.dark());
    });

    testWidgets('AnyGlassTheme overrides the defaults', (tester) async {
      const custom = AnyGlassThemeData(blur: 4, tintOpacity: 0.5);
      late AnyGlassThemeData data;
      await tester.pumpWidget(
        AnyGlassTheme(
          data: custom,
          child: Builder(
            builder: (context) {
              data = AnyGlassTheme.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(data, custom);
    });

    test('copyWith, lerp and equality', () {
      const a = AnyGlassThemeData.light();
      expect(a.copyWith(), a);
      expect(a.copyWith(blur: 3).blur, 3);
      final mid = AnyGlassThemeData.lerp(
        a,
        a.copyWith(blur: 20, tintOpacity: 0.36),
        0.5,
      );
      expect(mid.blur, 18);
      expect(mid.tintOpacity, closeTo(0.26, 1e-9));
      expect(a.hashCode, const AnyGlassThemeData().hashCode);
    });

    test('materialTheme clears opaque surfaces', () {
      final t = AnyGlass.materialTheme(ThemeData.light());
      expect(t.cardTheme.color, const Color(0x00000000));
      expect(t.cardTheme.elevation, 0);
      expect(t.appBarTheme.backgroundColor, const Color(0x00000000));
      expect(t.navigationBarTheme.backgroundColor, const Color(0x00000000));
      expect(
        t.elevatedButtonTheme.style!.backgroundColor!.resolve({}),
        const Color(0x00000000),
      );
      expect(t.inputDecorationTheme.filled, false);
    });
  });

  group('contrast', () {
    test('ratio of black and white is 21', () {
      expect(
        anyGlassContrastRatio(const Color(0xFF000000), const Color(0xFFFFFFFF)),
        closeTo(21, 0.01),
      );
    });

    test('raises opacity until 4.5:1 against the worst backdrop', () {
      final a = anyGlassContrastOpacity(
        tint: const Color(0xFFFFFFFF),
        opacity: 0.1,
        text: const Color(0xFF000000),
      );
      expect(a, greaterThan(0.1));
      final surface = Color.alphaBlend(
        const Color(0xFFFFFFFF).withValues(alpha: a),
        const Color(0xFF000000),
      );
      expect(
        anyGlassContrastRatio(surface, const Color(0xFF000000)),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('leaves opacity alone when no tint could help', () {
      expect(
        anyGlassContrastOpacity(
          tint: const Color(0xFFFFFFFF),
          opacity: 0.2,
          text: const Color(0xFFFAFAFA),
        ),
        0.2,
      );
    });
  });

  group('liquidPress', () {
    /// Scale on x of the press transform inside the first AnyGlass, or null
    /// when the glass has no press transform.
    double? pressScale(WidgetTester tester) {
      final transforms = find.descendant(
        of: find.byType(AnyGlass).first,
        matching: find.byWidgetPredicate(
          (w) => w is Transform && w.alignment == Alignment.center,
        ),
      );
      if (transforms.evaluate().isEmpty) return null;
      return tester.widget<Transform>(transforms.first).transform.storage[0];
    }

    Widget button({bool? liquidPress, VoidCallback? onPressed}) =>
        ElevatedButton(
          onPressed: onPressed,
          child: const Text('Go'),
        ).glass(shape: const StadiumBorder(), liquidPress: liquidPress);

    testWidgets('off by default', (tester) async {
      await tester.pumpWidget(app(button(onPressed: () {})));
      expect(pressScale(tester), isNull);
    });

    testWidgets('swells while pressed, settles back, keeps the tap', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        app(button(liquidPress: true, onPressed: () => taps++)),
      );
      expect(pressScale(tester), 1);

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Go')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(pressScale(tester), greaterThan(1));

      await gesture.up();
      await tester.pumpAndSettle();
      expect(pressScale(tester), closeTo(1, 0.001));
      expect(taps, 1);
    });

    testWidgets('leans toward the finger', (tester) async {
      await tester.pumpWidget(app(button(liquidPress: true, onPressed: () {})));
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Go')),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await gesture.moveBy(const Offset(40, 0));
      await tester.pump();
      final t = tester
          .widget<Transform>(
            find.descendant(
              of: find.byType(AnyGlass),
              matching: find.byWidgetPredicate(
                (w) => w is Transform && w.alignment == Alignment.center,
              ),
            ),
          )
          .transform;
      expect(t.getTranslation().x, greaterThan(0));
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('theme turns it on for buttons only', (tester) async {
      await tester.pumpWidget(
        app(
          AnyGlassTheme(
            data: const AnyGlassThemeData(liquidPress: true),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Panel').glass(),
                button(onPressed: () {}),
              ],
            ),
          ),
        ),
      );
      final pressTransforms = find.byWidgetPredicate(
        (w) => w is Transform && w.alignment == Alignment.center,
      );
      expect(
        find.ancestor(of: find.text('Panel'), matching: pressTransforms),
        findsNothing,
      );
      expect(
        find.ancestor(of: find.text('Go'), matching: pressTransforms),
        findsOneWidget,
      );
    });

    testWidgets('disabled buttons stay still', (tester) async {
      await tester.pumpWidget(app(button(liquidPress: true)));
      expect(pressScale(tester), isNull);
    });

    testWidgets('reduce motion: no movement', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: Center(child: button(liquidPress: true, onPressed: () {})),
            ),
          ),
        ),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Go')),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(pressScale(tester), 1);
      await gesture.up();
      await tester.pumpAndSettle();
    });
  });
}
