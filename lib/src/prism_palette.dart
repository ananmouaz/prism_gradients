import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// A set of up to five colours plus a background, used by every style.
///
/// `colors` feed the moving shapes. `background` is the canvas the
/// aurora, glow and silk styles sit on.
@immutable
class PrismPalette {
  const PrismPalette({
    required this.colors,
    this.background = const Color(0xFF0B0B10),
    this.name = 'custom',
  });

  final List<Color> colors;
  final Color background;
  final String name;

  /// Five colours, repeating the given ones if fewer were supplied.
  /// Extra colours past the fifth are ignored. Needs at least one.
  List<Color> get expanded =>
      List<Color>.generate(5, (i) => colors[i % colors.length]);

  /// Builds a harmonious palette from one brand colour.
  ///
  /// Walks the hue wheel by [spread] degrees on each side and varies
  /// lightness so the result has depth instead of five equal blobs.
  factory PrismPalette.fromSeed(
    Color seed, {
    double spread = 40,
    Brightness brightness = Brightness.light,
  }) {
    final base = HSLColor.fromColor(seed);
    Color shift(double hue, double light, double sat) => base
        .withHue((base.hue + hue) % 360)
        .withLightness(light.clamp(0.0, 1.0))
        .withSaturation((base.saturation * sat).clamp(0.0, 1.0))
        .toColor();
    final dark = brightness == Brightness.dark;
    return PrismPalette(
      name: 'seed',
      colors: [
        shift(0, dark ? 0.45 : 0.60, 1.0),
        shift(spread, dark ? 0.35 : 0.70, 0.9),
        shift(-spread, dark ? 0.50 : 0.55, 1.0),
        shift(spread * 2, dark ? 0.25 : 0.80, 0.8),
        shift(-spread * 0.5, dark ? 0.60 : 0.88, 0.6),
      ],
      background: dark
          ? shift(0, 0.06, 0.6)
          : shift(0, 0.97, 0.4),
    );
  }

  PrismPalette copyWith({List<Color>? colors, Color? background}) =>
      PrismPalette(
        colors: colors ?? this.colors,
        background: background ?? this.background,
        name: name,
      );

  /// Blends two palettes, for animated theme switches.
  static PrismPalette lerp(PrismPalette a, PrismPalette b, double t) {
    final ac = a.expanded, bc = b.expanded;
    return PrismPalette(
      name: t < 0.5 ? a.name : b.name,
      colors: List<Color>.generate(5, (i) => Color.lerp(ac[i], bc[i], t)!),
      background: Color.lerp(a.background, b.background, t)!,
    );
  }

  // ----- presets -----

  static const candy = PrismPalette(name: 'candy', colors: [
    Color(0xFFF7B5E9), Color(0xFFC9B8FF), Color(0xFFFFD6E8),
    Color(0xFF9AD8FF), Color(0xFFFFF1F8),
  ], background: Color(0xFFFFF5FB));

  static const citrus = PrismPalette(name: 'citrus', colors: [
    Color(0xFFFFB000), Color(0xFFFF7A00), Color(0xFFFFE066),
    Color(0xFFFF5E3A), Color(0xFFFFF4D6),
  ], background: Color(0xFFFFF8EC));

  static const lagoon = PrismPalette(name: 'lagoon', colors: [
    Color(0xFF0B6E99), Color(0xFF23C4D9), Color(0xFFE6FAFF),
    Color(0xFF0A3D62), Color(0xFF7FE3F0),
  ], background: Color(0xFF04202E));

  static const orchid = PrismPalette(name: 'orchid', colors: [
    Color(0xFF3A0CA3), Color(0xFF7209B7), Color(0xFFF72585),
    Color(0xFF1B0638), Color(0xFFB5179E),
  ], background: Color(0xFF0D0221));

  static const graphite = PrismPalette(name: 'graphite', colors: [
    Color(0xFF1C1C1E), Color(0xFF48484A), Color(0xFFD1D1D6),
    Color(0xFF0A0A0A), Color(0xFF8E8E93),
  ], background: Color(0xFF050505));

  static const dusk = PrismPalette(name: 'dusk', colors: [
    Color(0xFFE0703A), Color(0xFF8E3FA8), Color(0xFF3A47D5),
    Color(0xFF2B86C5), Color(0xFFC2457A),
  ], background: Color(0xFF14102A));

  static const emerald = PrismPalette(name: 'emerald', colors: [
    Color(0xFF0F5132), Color(0xFF2ECC71), Color(0xFFB7F5D0),
    Color(0xFF06281A), Color(0xFF6EE7B7),
  ], background: Color(0xFF03140C));

  static const ember = PrismPalette(name: 'ember', colors: [
    Color(0xFFFF4D00), Color(0xFFB3001B), Color(0xFFFFB347),
    Color(0xFF3D0008), Color(0xFFFF7A59),
  ], background: Color(0xFF120204));

  static const pearl = PrismPalette(name: 'pearl', colors: [
    Color(0xFFDDE3EA), Color(0xFFB9C3CF), Color(0xFFF5F7FA),
    Color(0xFF9AA6B4), Color(0xFFECEFF3),
  ], background: Color(0xFFE9EDF1));

  static const sunrise = PrismPalette(name: 'sunrise', colors: [
    Color(0xFFFFC371), Color(0xFFFF9A8B), Color(0xFFFFE29F),
    Color(0xFFFF6A88), Color(0xFFFFF3E0),
  ], background: Color(0xFFFFFBF5));

  static const List<PrismPalette> presets = [
    candy, citrus, lagoon, orchid, graphite,
    dusk, emerald, ember, pearl, sunrise,
  ];

  @override
  bool operator ==(Object other) =>
      other is PrismPalette &&
      other.background == background &&
      _listEq(other.colors, colors);

  @override
  int get hashCode => Object.hash(background, Object.hashAll(colors));

  static bool _listEq(List<Color> a, List<Color> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
