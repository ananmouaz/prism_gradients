import 'dart:async';
import 'package:flutter/material.dart';
import 'package:prism_gradients/prism_gradients.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PrismGradient.precache();
  runApp(const PrismDemoApp());
}

class PrismDemoApp extends StatelessWidget {
  const PrismDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Prism Gradients',
      theme: ThemeData(useMaterial3: true, brightness: Brightness.dark),
      home: const _Home(),
    );
  }
}

class _Home extends StatefulWidget {
  const _Home();
  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  // --dart-define=SCENE=paywall opens a tab directly, for recording.
  static const _scenes = ['showreel', 'gallery', 'playground', 'onboarding', 'paywall'];
  late int _tab = () {
    final i = _scenes.indexOf(const String.fromEnvironment('SCENE'));
    return i < 0 ? 0 : i;
  }();
  bool get _hideNav => const bool.fromEnvironment('HIDE_NAV');

  @override
  Widget build(BuildContext context) {
    final pages = [
      const ShowreelPage(),
      const GalleryPage(),
      const PlaygroundPage(),
      const OnboardingDemo(),
      const PaywallDemo(),
    ];
    return Scaffold(
      body: pages[_tab],
      bottomNavigationBar: _hideNav ? null : NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.play_circle), label: 'Reel'),
          NavigationDestination(icon: Icon(Icons.grid_view), label: 'Gallery'),
          NavigationDestination(icon: Icon(Icons.tune), label: 'Playground'),
          NavigationDestination(icon: Icon(Icons.waving_hand), label: 'Onboarding'),
          NavigationDestination(icon: Icon(Icons.star), label: 'Paywall'),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- gallery

class GalleryPage extends StatelessWidget {
  const GalleryPage({super.key});

  static const _looks = <(String, PrismLook)>[
    ('Editorial mesh', PrismLook.editorial),
    ('Fluted glass', PrismLook.fluted),
    ('Satin', PrismLook.satin),
    ('Northern', PrismLook.northern),
    ('Spotlight', PrismLook.spotlight),
    ('Sweep', PrismLook.sweep),
  ];

  @override
  Widget build(BuildContext context) {
    final palettes = PrismPalette.presets;
    return CustomScrollView(slivers: [
      const SliverAppBar.large(title: Text('Prism Gradients')),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverGrid.builder(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 220,
            childAspectRatio: 0.62,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
          ),
          itemCount: palettes.length * 2,
          itemBuilder: (context, i) {
            final palette = palettes[i % palettes.length];
            final (name, look) = _looks[i % _looks.length];
            return PrismGradient.look(
              look,
              palette: palette,
              seed: i * 0.37,
              borderRadius: BorderRadius.circular(28),
              child: _CardLabel(title: palette.name, subtitle: name),
            );
          },
        ),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: 24)),
    ]);
  }
}

class _CardLabel extends StatelessWidget {
  const _CardLabel({required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            title[0].toUpperCase() + title.substring(1),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              shadows: [Shadow(blurRadius: 12, color: Colors.black38)],
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.75),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(subtitle,
                style: const TextStyle(fontSize: 11, color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- playground

class PlaygroundPage extends StatefulWidget {
  const PlaygroundPage({super.key});
  @override
  State<PlaygroundPage> createState() => _PlaygroundPageState();
}

class _PlaygroundPageState extends State<PlaygroundPage> {
  PrismStyle _style = PrismStyle.mesh;
  PrismPalette _palette = PrismPalette.dusk;
  double _speed = 1, _softness = 0.6, _grain = 0.3, _angle = 0;
  int _flutes = 0;
  Color? _seed;

  void _reset() => setState(() {
        _style = PrismStyle.mesh;
        _palette = PrismPalette.dusk;
        _speed = 1;
        _softness = 0.6;
        _grain = 0.3;
        _angle = 0;
        _flutes = 0;
        _seed = null;
      });

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      Positioned.fill(
        child: PrismGradient(
          style: _style,
          palette: _palette,
          speed: _speed,
          softness: _softness,
          grain: _grain,
          flutes: _flutes,
          angle: _angle,
        ),
      ),
      Align(
        alignment: Alignment.bottomCenter,
        child: SafeArea(
          child: Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            constraints: const BoxConstraints(maxWidth: 480),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              SegmentedButton<PrismStyle>(
                showSelectedIcon: false,
                segments: [
                  for (final s in PrismStyle.values)
                    ButtonSegment(value: s, label: Text(s.name)),
                ],
                selected: {_style},
                onSelectionChanged: (s) => setState(() => _style = s.first),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 36,
                child: ListView(scrollDirection: Axis.horizontal, children: [
                  for (final p in PrismPalette.presets)
                    _Swatch(
                      colors: p.expanded,
                      selected: p == _palette,
                      onTap: () => setState(() {
                        _palette = p;
                        _seed = null;
                      }),
                    ),
                  for (final c in const [
                    Color(0xFF6C5CE7), Color(0xFF00B894), Color(0xFFE17055),
                  ])
                    _Swatch(
                      colors: [c],
                      selected: _seed == c,
                      label: 'seed',
                      onTap: () => setState(() {
                        _seed = c;
                        _palette = PrismPalette.fromSeed(c);
                      }),
                    ),
                ]),
              ),
              _slider('Speed', _speed, 0, 3, (v) => _speed = v),
              _slider('Softness', _softness, 0, 1, (v) => _softness = v),
              _slider('Grain', _grain, 0, 1, (v) => _grain = v),
              _slider('Angle', _angle, 0, 6.28, (v) => _angle = v),
              _slider('Flutes', _flutes.toDouble(), 0, 40,
                  (v) => _flutes = v.round(), divisions: 40),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _reset,
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('Reset'),
                ),
              ),
            ]),
          ),
        ),
      ),
    ]);
  }

  Widget _slider(String label, double value, double min, double max,
      void Function(double) set,
      {int? divisions}) {
    return Row(children: [
      SizedBox(width: 72, child: Text(label)),
      Expanded(
        child: Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          label: value.toStringAsFixed(2),
          onChanged: (v) => setState(() => set(v)),
        ),
      ),
      SizedBox(width: 40, child: Text(value.toStringAsFixed(divisions == null ? 2 : 0))),
    ]);
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.colors,
    required this.selected,
    required this.onTap,
    this.label,
  });
  final List<Color> colors;
  final bool selected;
  final VoidCallback onTap;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Semantics(
        button: true,
        label: label ?? 'palette',
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                  color: selected ? Colors.white : Colors.white24,
                  width: selected ? 2.5 : 1),
              gradient: colors.length == 1
                  ? null
                  : SweepGradient(colors: [...colors, colors.first]),
              color: colors.length == 1 ? colors.first : null,
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- demos

class OnboardingDemo extends StatelessWidget {
  const OnboardingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return PrismGradient.look(
      PrismLook.editorial,
      palette: PrismPalette.dusk,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Spacer(),
            const Text('Do more,\nspend less.',
                style: TextStyle(
                    fontSize: 52,
                    height: 1.0,
                    fontWeight: FontWeight.w800,
                    color: Colors.white)),
            const SizedBox(height: 16),
            const Text(
              'One animated background and the whole screen stops looking like a template.',
              style: TextStyle(fontSize: 17, color: Colors.white70),
            ),
            const Spacer(),
            Row(children: [
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(54)),
                  onPressed: () {},
                  child: const Text('Log in'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      minimumSize: const Size.fromHeight(54)),
                  onPressed: () {},
                  child: const Text('Sign up'),
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}

class PaywallDemo extends StatelessWidget {
  const PaywallDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return PrismGradient.look(
      PrismLook.spotlight,
      palette: PrismPalette.sunrise,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            const SizedBox(height: 56),
            const Icon(Icons.auto_awesome, size: 56, color: Color(0xFFE0703A)),
            const SizedBox(height: 24),
            const Text('Try 7 days free',
                style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF2A1A12))),
            const SizedBox(height: 8),
            const Text('then \$4.99 per month. Cancel anytime.',
                style: TextStyle(fontSize: 16, color: Color(0xFF6B5A50))),
            const Spacer(),
            FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF2A1A12),
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(56)),
              onPressed: () {},
              child: const Text('Start free trial'),
            ),
          ]),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- showreel

/// Full-screen auto-play through every style, made for screen recordings.
class ShowreelPage extends StatefulWidget {
  const ShowreelPage({super.key});
  @override
  State<ShowreelPage> createState() => _ShowreelPageState();
}

class _ShowreelPageState extends State<ShowreelPage> {
  static const _scenes = <(String, PrismLook, PrismPalette)>[
    ('Mesh', PrismLook.editorial, PrismPalette.dusk),
    ('Mesh', PrismLook.editorial, PrismPalette.candy),
    ('Fluted glass', PrismLook.fluted, PrismPalette.citrus),
    ('Silk', PrismLook.satin, PrismPalette.lagoon),
    ('Aurora', PrismLook.northern, PrismPalette.orchid),
    ('Aurora', PrismLook.northern, PrismPalette.emerald),
    ('Glow', PrismLook.spotlight, PrismPalette.sunrise),
    ('Glow', PrismLook.footlight, PrismPalette.graphite),
    ('Linear sweep', PrismLook.sweep, PrismPalette.ember),
    ('Silk', PrismLook.satin, PrismPalette.pearl),
  ];

  int _i = 0;
  late final Timer _timer = Timer.periodic(
      const Duration(seconds: 4), (_) => setState(() => _i = (_i + 1) % _scenes.length));

  @override
  void initState() {
    super.initState();
    _timer;
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (name, look, palette) = _scenes[_i];
    final light = palette.background.computeLuminance() > 0.5 &&
        look.style == PrismStyle.glow;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 900),
      child: PrismGradient.look(
        look,
        key: ValueKey(_i),
        palette: palette,
        speed: 1.6,
        seed: _i * 0.6,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 24, 28, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(name,
                    style: TextStyle(
                        fontSize: 48,
                        height: 1,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.5,
                        color: light ? const Color(0xFF1A1A1A) : Colors.white)),
                const SizedBox(height: 10),
                Text(palette.name.toUpperCase(),
                    style: TextStyle(
                        fontSize: 14,
                        letterSpacing: 3,
                        color: (light ? Colors.black : Colors.white).withValues(alpha: 0.7))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
