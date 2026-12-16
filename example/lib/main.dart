import 'package:anyglass/anyglass.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AnyGlass.initialize(); // optional: preloads the liquid shader
  runApp(const DemoApp());
}

class DemoApp extends StatefulWidget {
  const DemoApp({super.key});

  @override
  State<DemoApp> createState() => _DemoAppState();
}

class _DemoAppState extends State<DemoApp> {
  bool _dark = false;
  AnyGlassQuality _quality = AnyGlassQuality.frosted;
  bool _liquidPress = true;
  bool _liquidControls = true;

  @override
  Widget build(BuildContext context) {
    final base = ThemeData(
      colorSchemeSeed: Colors.indigo,
      brightness: _dark ? Brightness.dark : Brightness.light,
    );
    final glass = AnyGlassThemeData.fallback(base.brightness).copyWith(
      quality: _quality,
      liquidPress: _liquidPress,
      liquidControls: _liquidControls,
    );
    return MaterialApp(
      title: 'anyglass',
      debugShowCheckedModeBanner: false,
      // Keeps glass blurred at the ends of lists (no Android stretch).
      scrollBehavior: const AnyGlassScrollBehavior(),
      // One line: makes bars, cards, buttons and inputs transparent.
      theme: AnyGlass.materialTheme(base),
      builder: (context, child) => AnyGlassTheme(data: glass, child: child!),
      home: HomePage(
        dark: _dark,
        quality: _quality,
        liquidPress: _liquidPress,
        liquidControls: _liquidControls,
        onDark: (v) => setState(() => _dark = v),
        onQuality: (q) => setState(() => _quality = q),
        onLiquidPress: (v) => setState(() => _liquidPress = v),
        onLiquidControls: (v) => setState(() => _liquidControls = v),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.dark,
    required this.quality,
    required this.liquidPress,
    required this.onDark,
    required this.onQuality,
    required this.liquidControls,
    required this.onLiquidPress,
    required this.onLiquidControls,
  });

  final bool dark;
  final AnyGlassQuality quality;
  final bool liquidPress;
  final ValueChanged<bool> onDark;
  final bool liquidControls;
  final ValueChanged<bool> onLiquidPress;
  final ValueChanged<bool> onLiquidControls;
  final ValueChanged<AnyGlassQuality> onQuality;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;
  double _volume = 0.4;
  bool _wifi = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('anyglass'),
        actions: [
          IconButton(
            tooltip: 'Dark mode',
            icon: Icon(widget.dark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => widget.onDark(!widget.dark),
          ),
        ],
      ).glass(),
      bottomNavigationBar: AnyGlassNavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          AnyGlassNavigationDestination(
            icon: Icon(Icons.layers_outlined),
            selectedIcon: Icon(Icons.layers),
            label: 'Widgets',
          ),
          AnyGlassNavigationDestination(
            icon: Icon(Icons.photo_outlined),
            selectedIcon: Icon(Icons.photo),
            label: 'Photo',
          ),
          AnyGlassNavigationDestination(
            icon: Icon(Icons.phone_iphone),
            label: 'Cupertino',
          ),
          AnyGlassNavigationDestination(
            icon: Icon(Icons.search),
            label: 'Search',
          ),
        ],
      ),
      body: Backdrop(
        child: switch (_tab) {
          0 => _widgetsTab(context),
          1 => const _PhotoTab(),
          2 => const _CupertinoTab(),
          _ => const SizedBox.expand(),
        },
      ),
    );
  }

  Widget _widgetsTab(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    // Glass in a scroll view is solid by default (cheaper on the GPU), so
    // each demo below asks for a quality explicitly.
    final q = widget.quality;
    return ListView(
      padding: EdgeInsets.fromLTRB(
        20,
        padding.top + kToolbarHeight + 16,
        20,
        padding.bottom + 96,
      ),
      children: [
        _Section('Quality', [
          AnyGlassSegmented<AnyGlassQuality>(
            quality: q,
            segments: const {
              AnyGlassQuality.solid: Text('Solid'),
              AnyGlassQuality.frosted: Text('Frosted'),
              AnyGlassQuality.liquid: Text('Liquid'),
            },
            selected: q,
            onChanged: widget.onQuality,
          ),
        ]),
        _Section('Surfaces', [
          const Card(
            child: ListTile(
              leading: Icon(Icons.wb_sunny_outlined),
              title: Text('Card.glass()'),
              subtitle: Text('An ordinary Material Card'),
            ),
          ).glass(quality: q),
        ]),
        _Section('Buttons', [
          Row(
            children: [
              const Expanded(child: Text('Liquid press effect')),
              AnyGlassSwitch(
                value: widget.liquidPress,
                quality: q,
                semanticLabel: 'Liquid press effect',
                onChanged: widget.onLiquidPress,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ElevatedButton(
                onPressed: () {},
                child: const Text('Elevated'),
              ).glass(shape: const StadiumBorder(), quality: q),
              OutlinedButton(
                onPressed: () {},
                child: const Text('Outlined'),
              ).glass(shape: const StadiumBorder(), quality: q),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.favorite_border),
              ).glass(shape: const CircleBorder(), quality: q),
              CupertinoButton(
                onPressed: () {},
                child: const Text('Cupertino'),
              ).glass(shape: const StadiumBorder(), quality: q),
            ],
          ),
        ]),
        _Section('Input', [
          TextField(
            decoration: AnyGlass.inputDecoration(
              hintText: 'Search photos',
              prefixIcon: const Icon(Icons.search),
            ),
          ).glass(shape: const StadiumBorder(), quality: q),
        ]),
        _Section('Controls', [
          Row(
            children: [
              const Expanded(child: Text('Liquid controls (iOS style)')),
              AnyGlassSwitch(
                value: widget.liquidControls,
                quality: q,
                semanticLabel: 'Liquid controls',
                onChanged: widget.onLiquidControls,
              ),
            ],
          ),
          Row(
            children: [
              const Expanded(child: Text('Wi-Fi')),
              AnyGlassSwitch(
                value: _wifi,
                quality: q,
                semanticLabel: 'Wi-Fi',
                onChanged: (v) => setState(() => _wifi = v),
              ),
            ],
          ),
          AnyGlassSlider(
            value: _volume,
            semanticLabel: 'Volume',
            onChanged: (v) => setState(() => _volume = v),
          ),
        ]),
        _Section('Overlays', [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton.tonal(
                onPressed: () => showAnyGlassDialog<void>(
                  context: context,
                  builder: (context) => AnyGlassAlertDialog(
                    title: const Text('Delete photo?'),
                    content: const Text(
                      'The photo is removed from all your devices.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                ),
                child: const Text('Dialog'),
              ),
              FilledButton.tonal(
                onPressed: () => showAnyGlassBottomSheet<void>(
                  context: context,
                  builder: (context) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final (icon, label) in const [
                        (Icons.share, 'Share'),
                        (Icons.copy, 'Copy link'),
                        (Icons.delete_outline, 'Delete'),
                      ])
                        ListTile(
                          leading: Icon(icon),
                          title: Text(label),
                          onTap: () => Navigator.pop(context),
                        ),
                    ],
                  ),
                ),
                child: const Text('Bottom sheet'),
              ),
              FilledButton.tonal(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  anyGlassSnackBar(content: const Text('Saved to album')),
                ),
                child: const Text('SnackBar'),
              ),
            ],
          ),
        ]),
        _Section('Placeholder', [
          const SizedBox(
            height: 120,
            child: AnyGlassPlaceholder(
              quality: AnyGlassQuality.frosted,
              child: Icon(Icons.image_outlined, size: 32),
            ),
          ),
        ]),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.children);

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          for (final child in children)
            Padding(padding: const EdgeInsets.only(bottom: 8), child: child),
        ],
      ),
    );
  }
}

/// Floating glass over a "photo" (a painted gradient scene, so the demo
/// works offline).
class _PhotoTab extends StatelessWidget {
  const _PhotoTab();

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    return Stack(
      children: [
        Positioned(
          left: 20,
          right: 20,
          bottom: padding.bottom + 100,
          child: const Text(
            'Golden hour, Bromo',
            style: TextStyle(color: Colors.white, fontSize: 18),
          ).glass(padding: const EdgeInsets.all(16)),
        ),
        Positioned(
          top: padding.top + kToolbarHeight + 16,
          right: 20,
          // One backdrop read for both buttons.
          child: AnyGlassScope(
            child: Column(
              children: [
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.share, color: Colors.white),
                ).glass(shape: const CircleBorder()),
                const SizedBox(height: 12),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.edit, color: Colors.white),
                ).glass(
                  shape: const CircleBorder(),
                  quality: AnyGlassQuality.liquid,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CupertinoTab extends StatelessWidget {
  const _CupertinoTab();

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        padding.top + kToolbarHeight + 16,
        20,
        padding.bottom + 96,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Inside the page the bar should not add status-bar padding.
          MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: const CupertinoNavigationBar(
              middle: Text('CupertinoNavigationBar'),
              backgroundColor: Color(0x00000000),
              enableBackgroundFilterBlur: false,
              border: null,
            ).glass(borderRadius: BorderRadius.circular(16)),
          ),
          const SizedBox(height: 16),
          const CupertinoSearchTextField(
            backgroundColor: Color(0x00000000),
          ).glass(shape: const StadiumBorder()),
          const SizedBox(height: 16),
          CupertinoButton(
            onPressed: () => showCupertinoDialog<void>(
              context: context,
              builder: (context) => AnyGlassAlertDialog(
                title: const Text('Glass on iOS'),
                content: const Text('Same glass, Cupertino layout.'),
                actions: [
                  CupertinoDialogAction(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('OK'),
                  ),
                ],
              ),
            ),
            child: const Text('Show dialog'),
          ).glass(shape: const StadiumBorder()),
        ],
      ),
    );
  }
}

/// A colorful background so the glass has something to blur.
class Backdrop extends StatelessWidget {
  const Backdrop({super.key, required this.child});

  final Widget child;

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
        const _Blob(
          alignment: Alignment(-0.9, -0.6),
          color: Color(0xFF00C9FF),
          size: 260,
        ),
        const _Blob(
          alignment: Alignment(0.9, 0.1),
          color: Color(0xFF92FE9D),
          size: 220,
        ),
        const _Blob(
          alignment: Alignment(-0.4, 0.9),
          color: Color(0xFFFFE259),
          size: 240,
        ),
        child,
      ],
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({
    required this.alignment,
    required this.color,
    required this.size,
  });

  final Alignment alignment;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
    );
  }
}
