import 'package:anyglass/anyglass.dart';
import 'package:flutter/cupertino.dart';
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
}
