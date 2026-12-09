// Diagnostic page for blur flicker while scrolling.
//
//   flutter run -t lib/flicker_test.dart
//   flutter run -t lib/flicker_test.dart --no-enable-impeller   (Skia)
//
// Scroll the list with each combination of switches and note which ones
// flicker.
import 'dart:ui' as ui;

import 'package:anyglass/anyglass.dart';
// ignore: implementation_imports
import 'package:anyglass/src/core/glass_painter.dart';
import 'package:flutter/material.dart';

void main() => runApp(
  const MaterialApp(debugShowCheckedModeBanner: false, home: FlickerTest()),
);

enum Impl {
  plain('1 Plain'),
  grouped('2 grouped'),
  paintFill('3 painter fill'),
  paintHighlight('4 + highlight'),
  paintRim('5 + rim'),
  focus('6 Focus'),
  anyglassBare('7 anyglass bare'),
  anyglass('8 anyglass'),
  sideBySide('9 side by side');

  const Impl(this.label);
  final String label;
}

class FlickerTest extends StatefulWidget {
  const FlickerTest({super.key});

  @override
  State<FlickerTest> createState() => _FlickerTestState();
}

class _FlickerTestState extends State<FlickerTest> {
  Impl _impl = Impl.plain;
  bool _repaintBoundaries = true;
  bool _glassBars = true;
  bool _clip = true;

  static const _radius = BorderRadius.all(Radius.circular(20));

  Widget _label(String text, {Color? color}) => Container(
    height: 72,
    alignment: Alignment.centerLeft,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    color: color,
    child: Text(text),
  );

  Widget _painted(int i, {double highlight = 0, double rim = 0}) {
    return CustomPaint(
      painter: GlassPainter(
        shape: const RoundedRectangleBorder(borderRadius: _radius),
        textDirection: TextDirection.ltr,
        fill: const Color(0x29FFFFFF),
        rimColor: Color.fromRGBO(255, 255, 255, rim),
        rimWidth: rim > 0 ? 1 : 0,
        highlightOpacity: highlight,
      ),
      child: _label('${_impl.label} #$i'),
    );
  }

  Widget _card(int i) {
    final filter = ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16);
    Widget clip(Widget child) =>
        _clip ? ClipRRect(borderRadius: _radius, child: child) : child;
    final plainChild = _label(
      '${_impl.label} #$i',
      color: const Color(0x29FFFFFF),
    );

    switch (_impl) {
      case Impl.plain:
        return clip(BackdropFilter(filter: filter, child: plainChild));
      case Impl.grouped:
        return clip(BackdropFilter.grouped(filter: filter, child: plainChild));
      case Impl.paintFill:
        return clip(BackdropFilter(filter: filter, child: _painted(i)));
      case Impl.paintHighlight:
        return clip(
          BackdropFilter(filter: filter, child: _painted(i, highlight: 0.2)),
        );
      case Impl.paintRim:
        return clip(
          BackdropFilter(
            filter: filter,
            child: _painted(i, highlight: 0.2, rim: 0.45),
          ),
        );
      case Impl.focus:
        return Focus(
          canRequestFocus: false,
          skipTraversal: true,
          includeSemantics: false,
          child: clip(BackdropFilter(filter: filter, child: plainChild)),
        );
      case Impl.anyglassBare:
        return _label('${_impl.label} #$i').glass(
          quality: AnyGlassQuality.frosted,
          rimOpacity: 0,
          highlightOpacity: 0,
        );
      case Impl.sideBySide:
        return Row(
          children: [
            Expanded(
              child: clip(
                BackdropFilter(
                  filter: filter,
                  child: CustomPaint(
                    painter: const GlassPainter(
                      shape: RoundedRectangleBorder(borderRadius: _radius),
                      textDirection: TextDirection.ltr,
                      fill: Color(0x29FFFFFF),
                      rimColor: Color(0x00FFFFFF),
                      rimWidth: 0,
                      highlightOpacity: 0,
                    ),
                    child: _label('plain #$i'),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _label('anyglass #$i').glass(
                quality: AnyGlassQuality.frosted,
                rimOpacity: 0,
                highlightOpacity: 0,
              ),
            ),
          ],
        );
      case Impl.anyglass:
        return _label(
          '${_impl.label} #$i',
        ).glass(quality: AnyGlassQuality.frosted);
    }
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final bar = Container(
      height: top + 56,
      padding: EdgeInsets.only(top: top, left: 16),
      alignment: Alignment.centerLeft,
      color: const Color(0x33FFFFFF),
      child: const Text('Flicker test', style: TextStyle(fontSize: 20)),
    );

    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: _Background()),
          ListView.separated(
            addRepaintBoundaries: _repaintBoundaries,
            padding: EdgeInsets.fromLTRB(16, top + 72, 16, 260),
            itemCount: 30,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (_, i) => _card(i),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _glassBars
                ? ClipRect(
                    child: BackdropFilter(
                      filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                      child: bar,
                    ),
                  )
                : bar,
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Material(
              color: Colors.white,
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final impl in Impl.values)
                            ChoiceChip(
                              label: Text(impl.label),
                              selected: _impl == impl,
                              onSelected: (_) => setState(() => _impl = impl),
                            ),
                        ],
                      ),
                    ),
                    SwitchListTile(
                      dense: true,
                      title: const Text('Repaint boundaries per item'),
                      value: _repaintBoundaries,
                      onChanged: (v) => setState(() => _repaintBoundaries = v),
                    ),
                    SwitchListTile(
                      dense: true,
                      title: const Text('Blurred top bar (2nd backdrop)'),
                      value: _glassBars,
                      onChanged: (v) => setState(() => _glassBars = v),
                    ),
                    SwitchListTile(
                      dense: true,
                      title: const Text('Rounded clip (1-6)'),
                      value: _clip,
                      onChanged: (v) => setState(() => _clip = v),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Background extends StatelessWidget {
  const _Background();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF3A1C71), Color(0xFFD76D77), Color(0xFFFFAF7B)],
            ),
          ),
        ),
        for (final (a, c) in const [
          (Alignment(-0.9, -0.6), Color(0xFF00C9FF)),
          (Alignment(0.9, 0.1), Color(0xFF92FE9D)),
          (Alignment(-0.4, 0.7), Color(0xFFFFE259)),
        ])
          Align(
            alignment: a,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(shape: BoxShape.circle, color: c),
            ),
          ),
      ],
    );
  }
}
