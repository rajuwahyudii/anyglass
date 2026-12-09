import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

/// Loads and holds the refraction shader for [AnyGlassQuality.liquid].
///
/// [AnyGlassQuality.liquid]: ../anyglass/AnyGlassQuality.html
abstract final class AnyGlassShaders {
  /// Asset key of the refraction shader, as seen from an app.
  static const String refractionAsset =
      'packages/anyglass/shaders/anyglass_refraction.frag';

  static ui.FragmentProgram? _program;
  static Future<void>? _loading;

  /// True once the shader is loaded. Liquid glass rebuilds when it flips.
  static final ValueNotifier<bool> ready = ValueNotifier<bool>(false);

  /// The loaded program, or null while it loads or if loading failed.
  static ui.FragmentProgram? get program => _program;

  /// Whether this platform can run shader image filters at all.
  static bool get supported {
    try {
      return ui.ImageFilter.isShaderFilterSupported;
    } catch (_) {
      return false;
    }
  }

  /// Starts loading the shader once. Safe to call many times.
  static Future<void> load() {
    if (!supported) return Future<void>.value();
    return _loading ??= ui.FragmentProgram.fromAsset(refractionAsset)
        .then((program) {
          _program = program;
          ready.value = true;
        })
        .catchError((Object error, StackTrace stack) {
          FlutterError.reportError(
            FlutterErrorDetails(
              exception: error,
              stack: stack,
              library: 'anyglass',
              context: ErrorDescription(
                'while loading the liquid glass shader; '
                'liquid glass falls back to frosted',
              ),
            ),
          );
        });
  }
}
