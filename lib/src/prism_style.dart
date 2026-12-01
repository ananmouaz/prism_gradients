/// The look of a [PrismGradient].
enum PrismStyle {
  /// Soft blurred colour blobs drifting into each other (mesh gradient).
  mesh,

  /// Flowing curtains of colour over a dark sky.
  aurora,

  /// Satin folds with soft highlights, like brushed fabric.
  silk,

  /// A light source bleeding in from one edge onto a plain background.
  /// Good behind paywalls and sheets where content must stay readable.
  glow,

  /// A classic angled multi-stop gradient that slowly drifts.
  linear,
}

/// Ready-made combinations that read well out of the box.
class PrismLook {
  const PrismLook({
    required this.style,
    this.softness = 0.6,
    this.grain = 0.0,
    this.flutes = 0,
    this.angle = 0.0,
  });

  final PrismStyle style;
  final double softness;
  final double grain;
  final int flutes;
  final double angle;

  /// Mesh with a touch of film grain: the "not a template" default.
  static const editorial = PrismLook(style: PrismStyle.mesh, grain: 0.35);

  /// Ribbed glass over a mesh.
  static const fluted = PrismLook(style: PrismStyle.mesh, flutes: 18, softness: 0.7);

  /// Top glow for paywalls and onboarding.
  static const spotlight = PrismLook(style: PrismStyle.glow, softness: 0.7);

  /// Bottom glow, like a sheet lit from below.
  static const footlight =
      PrismLook(style: PrismStyle.glow, angle: 3.14159, softness: 0.55);

  /// Satin with grain.
  static const satin = PrismLook(style: PrismStyle.silk, grain: 0.25, softness: 0.4);

  /// Diagonal sweep.
  static const sweep = PrismLook(style: PrismStyle.linear, angle: 0.8);

  /// Northern lights.
  static const northern = PrismLook(style: PrismStyle.aurora, grain: 0.2);
}
