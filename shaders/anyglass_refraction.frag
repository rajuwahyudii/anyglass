// anyglass liquid tier: edge refraction for a rounded rectangle.
//
// Used through ImageFilter.shader on a BackdropFilter (Impeller only).
// The engine sets u_size and u_texture. Everything else is set by
// AnyGlass in physical pixels.
#include <flutter/runtime_effect.glsl>

uniform vec2 u_size;      // set by the engine: size of the input texture
uniform vec4 u_rect;      // glass rect: left, top, width, height
uniform float u_radius;   // corner radius
uniform float u_strength; // maximum refraction offset

uniform sampler2D u_texture;

out vec4 frag_color;

float sdRoundRect(vec2 p, vec2 b, float r) {
  vec2 q = abs(p) - b + r;
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

void main() {
  vec2 frag = FlutterFragCoord().xy;
  vec2 hs = u_rect.zw * 0.5;
  vec2 p = frag - (u_rect.xy + hs);
  float r = min(u_radius, min(hs.x, hs.y));

  float d = sdRoundRect(p, hs, r);
  float band = max(u_strength * 2.5, 1.0);
  // 1.0 at the rim, falling to 0.0 deeper inside the glass.
  float edge = clamp(1.0 + d / band, 0.0, 1.0);

  vec2 e = vec2(1.0, 0.0);
  vec2 grad = vec2(
    sdRoundRect(p + e.xy, hs, r) - sdRoundRect(p - e.xy, hs, r),
    sdRoundRect(p + e.yx, hs, r) - sdRoundRect(p - e.yx, hs, r));
  vec2 n = grad / max(length(grad), 1e-4);

  // Bend the backdrop inward near the rim, like a thick lens.
  vec2 offset = -n * edge * edge * u_strength;
  vec2 uv = (frag + offset) / u_size;
#ifdef IMPELLER_TARGET_OPENGLES
  uv.y = 1.0 - uv.y;
#endif
  vec4 color = texture(u_texture, uv);

  // A little extra light right at the rim.
  color.rgb += vec3(edge * edge * edge * 0.06);
  frag_color = color;
}
