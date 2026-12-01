#version 460 core
#include <flutter/runtime_effect.glsl>

precision highp float;

// Uniform order must match PrismPainter._setUniforms.
uniform vec2 uSize;      // 0,1
uniform float uTime;     // 2
uniform float uStyle;    // 3  0 mesh, 1 aurora, 2 silk, 3 glow, 4 linear
uniform vec3 uC0;        // 4..6
uniform vec3 uC1;        // 7..9
uniform vec3 uC2;        // 10..12
uniform vec3 uC3;        // 13..15
uniform vec3 uC4;        // 16..18
uniform vec3 uBg;        // 19..21
uniform float uGrain;    // 22  0..1
uniform float uFlutes;   // 23  rib count, 0 = off
uniform float uSeed;     // 24
uniform float uAngle;    // 25  radians, used by linear + glow
uniform float uSoftness; // 26  0..1

out vec4 fragColor;

// ---------- colour: mix in Oklab so blends never go muddy ----------
vec3 toLinear(vec3 c) { return pow(c, vec3(2.2)); }
vec3 toSrgb(vec3 c) { return pow(max(c, 0.0), vec3(1.0 / 2.2)); }

vec3 toOklab(vec3 c) {
  c = toLinear(c);
  float l = 0.4122214708 * c.r + 0.5363325363 * c.g + 0.0514459929 * c.b;
  float m = 0.2119034982 * c.r + 0.6806995451 * c.g + 0.1073969566 * c.b;
  float s = 0.0883024619 * c.r + 0.2817188376 * c.g + 0.6299787005 * c.b;
  l = pow(l, 1.0 / 3.0); m = pow(m, 1.0 / 3.0); s = pow(s, 1.0 / 3.0);
  return vec3(
    0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
    1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
    0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s);
}

vec3 fromOklab(vec3 c) {
  float l = c.x + 0.3963377774 * c.y + 0.2158037573 * c.z;
  float m = c.x - 0.1055613458 * c.y - 0.0638541728 * c.z;
  float s = c.x - 0.0894841775 * c.y - 1.2914855480 * c.z;
  l = l * l * l; m = m * m * m; s = s * s * s;
  vec3 lin = vec3(
     4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
    -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
    -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s);
  return toSrgb(lin);
}

vec3 mixOk(vec3 a, vec3 b, float t) {
  return fromOklab(mix(toOklab(a), toOklab(b), t));
}

// Smooth walk through the 5 palette colours, t in 0..1 (wraps).
vec3 palette(float t) {
  t = fract(t) * 5.0;
  float f = smoothstep(0.0, 1.0, fract(t));
  if (t < 1.0) return mixOk(uC0, uC1, f);
  if (t < 2.0) return mixOk(uC1, uC2, f);
  if (t < 3.0) return mixOk(uC2, uC3, f);
  if (t < 4.0) return mixOk(uC3, uC4, f);
  return mixOk(uC4, uC0, f);
}

// ---------- noise ----------
float hash(vec2 p) {
  p = fract(p * vec2(123.34, 456.21));
  p += dot(p, p + 45.32);
  return fract(p.x * p.y);
}

float noise(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  vec2 u = f * f * (3.0 - 2.0 * f);
  return mix(mix(hash(i), hash(i + vec2(1, 0)), u.x),
             mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
}

float fbm(vec2 p) {
  float v = 0.0;
  float a = 0.5;
  for (int i = 0; i < 4; i++) {
    v += a * noise(p);
    p = p * 2.03 + vec2(17.1, 9.2);
    a *= 0.5;
  }
  return v;
}

// ---------- styles (uv: 0..1, aspect-corrected p) ----------
vec3 meshStyle(vec2 p, float t) {
  // Organic warp so blobs feel liquid, not geometric.
  vec2 w = p + 0.35 * vec2(fbm(p * 1.4 + t * 0.15), fbm(p * 1.4 - t * 0.12 + 5.0)) - 0.17;
  vec3 cols[5];
  cols[0] = uC0; cols[1] = uC1; cols[2] = uC2; cols[3] = uC3; cols[4] = uC4;
  // Inverse-distance weighting: each blob owns its region, edges stay silky.
  float power = mix(5.0, 2.2, uSoftness);
  vec3 acc = vec3(0.0);
  float total = 0.0;
  float aspect = uSize.x / max(uSize.y, 1.0);
  for (int i = 0; i < 5; i++) {
    float fi = float(i) + uSeed * 1.7;
    // Each blob orbits its own home spot so colours never all pile up.
    vec2 home = vec2(0.5) + 0.32 * vec2(cos(fi * 1.2566), sin(fi * 1.2566));
    vec2 c = home + 0.22 * vec2(sin(t * (0.21 + 0.05 * float(i)) + fi * 2.1),
                                cos(t * (0.17 + 0.04 * float(i)) + fi * 1.3));
    c.x *= aspect;
    float d = distance(w, c) + 1e-3;
    float k = 1.0 / pow(d, power);
    acc += toOklab(cols[i]) * k;
    total += k;
  }
  return fromOklab(acc / max(total, 1e-4));
}

vec3 auroraStyle(vec2 uv, vec2 p, float t) {
  vec3 col = uBg;
  for (int i = 0; i < 3; i++) {
    float fi = float(i);
    float wave = fbm(vec2(p.x * 1.2 + t * (0.08 + fi * 0.03) + fi * 3.0 + uSeed, fi));
    float centre = 0.25 + 0.18 * fi + 0.25 * (wave - 0.5);
    float band = exp(-pow((uv.y - centre) / mix(0.06, 0.16, uSoftness), 2.0));
    // vertical streaks give the curtain look
    float streak = 0.65 + 0.35 * fbm(vec2(p.x * 9.0 + t * 0.2, fi * 4.0));
    vec3 c = palette(p.x * 0.25 + fi * 0.22 + t * 0.02);
    col = mixOk(col, c, clamp(band * streak, 0.0, 1.0) * 0.9);
  }
  return col;
}

vec3 silkStyle(vec2 p, float t) {
  vec2 q = p * 1.6;
  float fold = sin(q.x * 2.2 + sin(q.y * 1.8 + t * 0.35) * 1.6 + fbm(q + t * 0.05 + uSeed) * 2.4);
  float sheen = pow(0.5 + 0.5 * fold, mix(6.0, 2.0, uSoftness));
  vec3 base = palette(0.15 * q.y + 0.1 * fold + t * 0.015);
  vec3 lift = mixOk(base, vec3(1.0), 0.55);
  vec3 shade = mixOk(base, uBg, 0.35);
  return mixOk(shade, lift, sheen);
}

vec3 glowStyle(vec2 uv, vec2 p, float t) {
  float aspect = uSize.x / max(uSize.y, 1.0);
  // Light source sits on the edge pointed at by uAngle (0 = top).
  vec2 dir = vec2(sin(uAngle), -cos(uAngle));
  vec2 src = vec2(0.5 * aspect, 0.5) + dir * vec2(0.5 * aspect, 0.55);
  vec3 col = uBg;
  vec3 cols[4];
  cols[0] = uC0; cols[1] = uC1; cols[2] = uC2; cols[3] = uC3;
  float reach = mix(0.35, 0.75, uSoftness);
  for (int i = 0; i < 4; i++) {
    float fi = float(i) + uSeed;
    vec2 c = src + vec2(0.35 * aspect * sin(t * 0.23 + fi * 1.9), 0.08 * cos(t * 0.31 + fi * 2.4));
    float d = distance(p, c);
    float k = exp(-d * d / (reach * reach * 0.35));
    col = mixOk(col, cols[i], clamp(k * 0.85, 0.0, 1.0));
  }
  return col;
}

vec3 linearStyle(vec2 uv, vec2 p, float t) {
  vec2 dir = vec2(cos(uAngle), sin(uAngle));
  float s = dot(uv - 0.5, dir) + 0.5;
  s += 0.12 * (fbm(p * 1.5 + t * 0.1 + uSeed) - 0.5) * (0.5 + uSoftness);
  // Map across 4 colours so the sweep reads like a designed gradient, slowly drifting.
  return palette(s * 0.8 + t * 0.02);
}

vec3 styleColor(vec2 uv, float t) {
  vec2 p = vec2(uv.x * uSize.x / max(uSize.y, 1.0), uv.y);
  if (uStyle < 0.5) return meshStyle(p, t);
  if (uStyle < 1.5) return auroraStyle(uv, p, t);
  if (uStyle < 2.5) return silkStyle(p, t);
  if (uStyle < 3.5) return glowStyle(uv, p, t);
  return linearStyle(uv, p, t);
}

void main() {
  vec2 frag = FlutterFragCoord().xy;
  vec2 uv = frag / uSize;
  float t = uTime;

  vec3 col;
  if (uFlutes > 0.5) {
    // Fluted / ribbed glass: each rib refracts a shifted slice and gets a soft highlight.
    float x = uv.x * uFlutes;
    float r = fract(x) - 0.5;
    vec2 refracted = uv + vec2(r * 0.9 / uFlutes * 3.0, 0.0);
    col = styleColor(refracted, t);
    float ridge = 1.0 - pow(abs(r) * 2.0, 2.0);
    col = mix(col, vec3(1.0), 0.10 * ridge);
    col *= 0.92 + 0.08 * ridge;
  } else {
    col = styleColor(uv, t);
  }

  if (uGrain > 0.0) {
    float n = hash(frag + fract(t * 7.0) * 113.0) - 0.5;
    col += n * uGrain * 0.18;
  }

  fragColor = vec4(clamp(col, 0.0, 1.0), 1.0);
}
