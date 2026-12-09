/// Glass for any widget, Material or Cupertino, in one line.
///
/// ```dart
/// import 'package:anyglass/anyglass.dart';
///
/// Card(child: Text('Hello')).glass();
/// AnyGlass(child: MyExistingAppBar());
/// ```
library;

export 'src/core/anyglass.dart' show AnyGlass, AnyGlassScope;
export 'src/core/anyglass_quality.dart';
export 'src/core/contrast.dart';
export 'src/core/scroll_behavior.dart';
export 'src/extensions/glass_extension.dart';
export 'src/overlays/overlays.dart';
export 'src/theme/anyglass_theme.dart';
export 'src/widgets/anyglass_navigation_bar.dart';
export 'src/widgets/anyglass_placeholder.dart';
export 'src/widgets/anyglass_segmented.dart';
export 'src/widgets/anyglass_slider.dart';
export 'src/widgets/anyglass_switch.dart';
