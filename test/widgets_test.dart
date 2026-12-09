import 'dart:ui' show Tristate;

import 'package:anyglass/anyglass.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

Widget app(Widget child, {bool reduceMotion = false}) {
  return MaterialApp(
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: Scaffold(
          body: Center(child: SizedBox(width: 300, child: child)),
        ),
      ),
    ),
  );
}

void main() {
  group('AnyGlassSwitch', () {
    testWidgets('tap toggles', (tester) async {
      var value = false;
      await tester.pumpWidget(
        app(
          StatefulBuilder(
            builder: (context, setState) => AnyGlassSwitch(
              value: value,
              onChanged: (v) => setState(() => value = v),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(AnyGlassSwitch));
      await tester.pumpAndSettle();
      expect(value, true);
      await tester.tap(find.byType(AnyGlassSwitch));
      await tester.pumpAndSettle();
      expect(value, false);
    });

    testWidgets('meets the 48 dp touch target and exposes toggled state', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        app(
          AnyGlassSwitch(
            value: true,
            onChanged: (_) {},
            semanticLabel: 'Wi-Fi',
          ),
        ),
      );
      final size = tester.getSize(find.byType(AnyGlassSwitch));
      expect(size.height, greaterThanOrEqualTo(48));
      expect(size.width, greaterThanOrEqualTo(48));
      final node = tester.getSemantics(find.byType(AnyGlassSwitch));
      final data = node.getSemanticsData();
      expect(data.label, 'Wi-Fi');
      expect(data.flagsCollection.isToggled, Tristate.isTrue);
      expect(data.hasAction(SemanticsAction.tap), true);
      handle.dispose();
    });

    testWidgets('disabled when onChanged is null', (tester) async {
      await tester.pumpWidget(
        app(const AnyGlassSwitch(value: false, onChanged: null)),
      );
      await tester.tap(find.byType(AnyGlassSwitch));
      await tester.pumpAndSettle();
    });
  });

  group('AnyGlassSlider', () {
    testWidgets('drag changes the value within bounds', (tester) async {
      var value = 0.0;
      await tester.pumpWidget(
        app(
          StatefulBuilder(
            builder: (context, setState) => AnyGlassSlider(
              value: value,
              onChanged: (v) => setState(() => value = v),
            ),
          ),
        ),
      );
      await tester.drag(find.byType(AnyGlassSlider), const Offset(200, 0));
      await tester.pumpAndSettle();
      expect(value, greaterThan(0.5));
      expect(value, lessThanOrEqualTo(1));
    });

    testWidgets('divisions snap', (tester) async {
      var value = 0.0;
      await tester.pumpWidget(
        app(
          StatefulBuilder(
            builder: (context, setState) => AnyGlassSlider(
              value: value,
              max: 10,
              divisions: 10,
              onChanged: (v) => setState(() => value = v),
            ),
          ),
        ),
      );
      await tester.tapAt(tester.getCenter(find.byType(AnyGlassSlider)));
      await tester.pumpAndSettle();
      expect(value, 5);
    });

    testWidgets('semantics increase', (tester) async {
      final handle = tester.ensureSemantics();
      var value = 0.5;
      await tester.pumpWidget(
        app(
          StatefulBuilder(
            builder: (context, setState) => AnyGlassSlider(
              value: value,
              onChanged: (v) => setState(() => value = v),
            ),
          ),
        ),
      );
      final node = tester.getSemantics(find.byType(AnyGlassSlider));
      expect(node.getSemanticsData().value, '50%');
      node.owner!.performAction(node.id, SemanticsAction.increase);
      await tester.pumpAndSettle();
      expect(value, closeTo(0.55, 1e-9));
      handle.dispose();
    });
  });

  group('AnyGlassSegmented', () {
    testWidgets('tap selects a segment', (tester) async {
      var selected = 'day';
      await tester.pumpWidget(
        app(
          StatefulBuilder(
            builder: (context, setState) => AnyGlassSegmented<String>(
              segments: const {
                'day': Text('Day'),
                'week': Text('Week'),
                'month': Text('Month'),
              },
              selected: selected,
              onChanged: (v) => setState(() => selected = v),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Month'));
      await tester.pumpAndSettle();
      expect(selected, 'month');
    });
  });

  group('AnyGlassNavigationBar', () {
    Widget bar(ValueChanged<int> onSelect, int selected) => MaterialApp(
      home: Scaffold(
        extendBody: true,
        bottomNavigationBar: AnyGlassNavigationBar(
          selectedIndex: selected,
          onDestinationSelected: onSelect,
          destinations: const [
            AnyGlassNavigationDestination(
              icon: Icon(Icons.today),
              label: 'Today',
            ),
            AnyGlassNavigationDestination(
              icon: Icon(Icons.games),
              label: 'Games',
            ),
            AnyGlassNavigationDestination(
              icon: Icon(Icons.apps),
              label: 'Apps',
            ),
            AnyGlassNavigationDestination(
              icon: Icon(Icons.search),
              label: 'Search',
            ),
          ],
        ),
      ),
    );

    testWidgets('tap selects a tab', (tester) async {
      var selected = 0;
      await tester.pumpWidget(bar((i) => selected = i, 0));
      await tester.tap(find.text('Apps'));
      await tester.pumpAndSettle();
      expect(selected, 2);
    });

    testWidgets('sliding the lens selects the tab it is released on', (
      tester,
    ) async {
      var selected = 0;
      await tester.pumpWidget(bar((i) => selected = i, 0));
      final from = tester.getCenter(find.text('Today'));
      final to = tester.getCenter(find.text('Search'));
      final gesture = await tester.startGesture(from);
      await gesture.moveTo(Offset((from.dx + to.dx) / 2, from.dy));
      await tester.pump();
      expect(selected, 0, reason: 'nothing is selected while sliding');
      await gesture.moveTo(to);
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(selected, 3);
    });

    testWidgets('semantics: one selected button per tab, 48 dp tall', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(bar((_) {}, 1));
      expect(
        tester.getSemantics(find.text('Games')),
        matchesSemantics(
          label: 'Games',
          isButton: true,
          isSelected: true,
          hasSelectedState: true,
          isInMutuallyExclusiveGroup: true,
          isEnabled: true,
          hasEnabledState: true,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSize(find.byType(AnyGlassNavigationBar)).height,
        greaterThanOrEqualTo(48),
      );
      handle.dispose();
    });
  });

  group('AnyGlassPlaceholder', () {
    testWidgets('animates, and stops when motion is reduced', (tester) async {
      await tester.pumpWidget(
        app(const AnyGlassPlaceholder(height: 100), reduceMotion: true),
      );
      // Would time out if the sweep kept running.
      await tester.pumpAndSettle();

      await tester.pumpWidget(app(const AnyGlassPlaceholder(height: 100)));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.hasRunningAnimations, true);
    });
  });

  group('overlays', () {
    testWidgets('showAnyGlassDialog shows and closes', (tester) async {
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => showAnyGlassDialog<void>(
                context: context,
                builder: (context) => AnyGlassAlertDialog(
                  title: const Text('Delete?'),
                  content: const Text('This cannot be undone.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                  ],
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Delete?'), findsOneWidget);
      expect(
        find.ancestor(
          of: find.text('Delete?'),
          matching: find.byType(AnyGlass),
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Delete?'), findsNothing);
    });

    testWidgets('showAnyGlassBottomSheet shows content on glass', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => showAnyGlassBottomSheet<void>(
                context: context,
                builder: (_) => const Text('Sheet'),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Sheet'), findsOneWidget);
      expect(
        find.ancestor(of: find.text('Sheet'), matching: find.byType(AnyGlass)),
        findsOneWidget,
      );
    });

    testWidgets('anyGlassSnackBar shows its content', (tester) async {
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => ScaffoldMessenger.of(
                context,
              ).showSnackBar(anyGlassSnackBar(content: const Text('Saved'))),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Saved'), findsOneWidget);
    });
  });
}
