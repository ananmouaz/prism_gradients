import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'prism_palette.dart';
import 'prism_style.dart';

const _shaderAsset = 'packages/prism_gradients/shaders/prism.frag';

/// An animated, GPU-rendered gradient background.
///
/// ```dart
/// PrismGradient(
///   style: PrismStyle.mesh,
///   palette: PrismPalette.lagoon,
///   grain: 0.3,
///   child: Center(child: Text('Hello')),
/// )
/// ```
class PrismGradient extends StatefulWidget {
  const PrismGradient({
    super.key,
    this.style = PrismStyle.mesh,
    this.palette = PrismPalette.dusk,
    this.speed = 1.0,
    this.softness = 0.6,
    this.grain = 0.0,
    this.flutes = 0,
    this.angle = 0.0,
    this.seed = 0.0,
    this.animate = true,
    this.borderRadius,
    this.child,
  });

  /// Builds from a [PrismLook] preset. Any argument given overrides it.
  factory PrismGradient.look(
    PrismLook look, {
    Key? key,
    PrismPalette palette = PrismPalette.dusk,
    double speed = 1.0,
    double? grain,
    int? flutes,
    double seed = 0.0,
    bool animate = true,
    BorderRadius? borderRadius,
    Widget? child,
  }) =>
      PrismGradient(
        key: key,
        style: look.style,
        palette: palette,
        speed: speed,
        softness: look.softness,
        grain: grain ?? look.grain,
        flutes: flutes ?? look.flutes,
        angle: look.angle,
        seed: seed,
        animate: animate,
        borderRadius: borderRadius,
        child: child,
      );

  final PrismStyle style;
  final PrismPalette palette;

  /// 1.0 is a calm default. 0 freezes the frame.
  final double speed;

  /// 0 = tight, punchy shapes. 1 = very diffuse.
  final double softness;

  /// Film grain, 0..1. Around 0.2-0.4 removes banding and looks printed.
  final double grain;

  /// Number of fluted-glass ribs across the width. 0 turns it off.
  final int flutes;

  /// Radians. For [PrismStyle.linear] the sweep direction; for
  /// [PrismStyle.glow] which edge the light comes from (0 = top).
  final double angle;

  /// Shifts the motion so several gradients on one screen don't move in sync.
  final double seed;

  /// When false the gradient is drawn once and never ticks.
  /// It also stops when the OS asks for reduced motion.
  final bool animate;

  final BorderRadius? borderRadius;
  final Widget? child;

  static Future<ui.FragmentProgram>? _program;

  /// Loads the shader ahead of time so the first frame isn't a fallback.
  /// Call in `main()` before `runApp`, optional.
  static Future<ui.FragmentProgram> precache() => _program ??= _load();

  static Future<ui.FragmentProgram> _load() async {
    try {
      return await ui.FragmentProgram.fromAsset(_shaderAsset);
    } catch (_) {
      // Inside this package's own tests the asset has no `packages/` prefix.
      return ui.FragmentProgram.fromAsset('shaders/prism.frag');
    }
  }

  @override
  State<PrismGradient> createState() => _PrismGradientState();
}

class _PrismGradientState extends State<PrismGradient>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_onTick);
  final ValueNotifier<double> _time = ValueNotifier<double>(0);
  ui.FragmentShader? _shader;
  Duration _last = Duration.zero;

  @override
  void initState() {
    super.initState();
    PrismGradient.precache().then((program) {
      if (!mounted) return;
      setState(() => _shader = program.fragmentShader());
    }, onError: (Object e, StackTrace s) {
      // Keep the static fallback gradient; report once for debugging.
      FlutterError.reportError(FlutterErrorDetails(
        exception: e,
        stack: s,
        library: 'prism_gradients',
        context: ErrorDescription('loading the gradient shader'),
      ));
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTicker();
  }

  @override
  void didUpdateWidget(PrismGradient oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTicker();
  }

  void _syncTicker() {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final shouldRun = widget.animate && widget.speed != 0 && !reduceMotion;
    if (shouldRun && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    } else if (!shouldRun && _ticker.isActive) {
      _ticker.stop();
    }
  }

  void _onTick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    _time.value += dt * widget.speed;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shader = _shader;
    final Widget inner = shader == null
        ? DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: widget.palette.expanded.take(3).toList(),
              ),
            ),
            child: widget.child ?? const SizedBox.expand(),
          )
        : CustomPaint(
            painter: _PrismPainter(
              shader: shader,
              time: _time,
              widget: widget,
            ),
            child: widget.child ?? const SizedBox.expand(),
          );

    Widget content;
    // A background should fill its slot: expand whenever the parent is bounded,
    // even inside a Stack that hands down loose constraints.
    content = LayoutBuilder(
      builder: (context, c) => c.hasBoundedWidth && c.hasBoundedHeight
          ? SizedBox(width: c.maxWidth, height: c.maxHeight, child: inner)
          : inner,
    );
    content = RepaintBoundary(child: content);
    final radius = widget.borderRadius;
    return radius == null
        ? content
        : ClipRRect(borderRadius: radius, child: content);
  }
}

class _PrismPainter extends CustomPainter {
  _PrismPainter({required this.shader, required this.time, required this.widget})
      : super(repaint: time);

  final ui.FragmentShader shader;
  final ValueNotifier<double> time;
  final PrismGradient widget;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    var i = 0;
    void f(double v) => shader.setFloat(i++, v);
    void c(Color col) {
      f(col.r);
      f(col.g);
      f(col.b);
    }

    f(size.width);
    f(size.height);
    f(time.value + widget.seed * 37.0);
    f(widget.style.index.toDouble());
    for (final col in widget.palette.expanded) {
      c(col);
    }
    c(widget.palette.background);
    f(widget.grain.clamp(0.0, 1.0));
    f(widget.flutes.toDouble());
    f(widget.seed);
    f(widget.angle);
    f(widget.softness.clamp(0.0, 1.0));

    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_PrismPainter old) =>
      old.widget != widget || old.shader != shader;
}
