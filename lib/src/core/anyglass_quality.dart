/// How an [AnyGlass] surface is rendered.
///
/// The requested quality is a ceiling: `anyglass` may render with a cheaper
/// tier when the platform cannot do more, when the user asked for high
/// contrast, or when the glass sits inside another glass.
///
/// [AnyGlass]: ../anyglass/AnyGlass-class.html
enum AnyGlassQuality {
  /// An opaque surface with no blur.
  ///
  /// Used for high contrast, weak devices and content that scrolls.
  solid,

  /// A blurred backdrop (`BackdropFilter` with `ImageFilter.blur`).
  ///
  /// Works on every platform, with Skia and with Impeller. This is the
  /// default.
  frosted,

  /// A blurred backdrop bent at the rim by a fragment shader.
  ///
  /// Needs Impeller. Falls back to [frosted] when Impeller is not available,
  /// while the shader is still loading, and inside scroll views. Meant for
  /// floating elements that do not scroll.
  liquid,
}

/// The tier a glass actually renders with, after every fallback.
enum AnyGlassRenderMode {
  /// Opaque fill, no backdrop.
  solid,

  /// Translucent tint only, no backdrop. Used for glass inside glass.
  tint,

  /// Blurred backdrop.
  frosted,

  /// Blurred and refracted backdrop.
  liquid;

  /// Whether this mode samples the backdrop.
  bool get readsBackdrop => this == frosted || this == liquid;
}
