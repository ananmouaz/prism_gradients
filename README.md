# prism_gradients

Modern animated gradient backgrounds for Flutter. One GPU shader, five styles, ten palettes. No native code.

<a href="https://github.com/ananmouaz/prism_gradients/releases/download/v0.1.1/prism-promo.mp4">
  <img src="https://raw.githubusercontent.com/ananmouaz/prism_gradients/main/doc/promo.gif" width="400" alt="Promo: change one word and the whole background changes">
</a>

**[▶ Watch the 15-second promo with sound](https://github.com/ananmouaz/prism_gradients/releases/download/v0.1.1/prism-promo.mp4)**

<img src="https://raw.githubusercontent.com/ananmouaz/prism_gradients/main/doc/preview.gif" width="260" alt="Mesh, fluted glass, silk, aurora and glow styles">

## Install

```sh
flutter pub add prism_gradients
```

## Use

```dart
PrismGradient(
  style: PrismStyle.mesh,
  palette: PrismPalette.lagoon,
  grain: 0.3,
  child: YourScreen(),
)

// Or a ready-made look:
PrismGradient.look(PrismLook.fluted, palette: PrismPalette.citrus)

// Brand colour in, full palette out:
PrismGradient(palette: PrismPalette.fromSeed(Color(0xFF6C5CE7)))
```

| Option | What it does |
|---|---|
| `style` | `mesh`, `aurora`, `silk`, `glow`, `linear` |
| `palette` | 10 presets, `PrismPalette(colors: [...])`, or `PrismPalette.fromSeed(color)` |
| `speed` | 0 freezes, 1 calm, 3 lively |
| `softness` | 0 punchy, 1 diffuse |
| `grain` | film grain 0..1, kills banding |
| `flutes` | ribbed glass, rib count (0 = off) |
| `angle` | sweep direction (linear) or light edge (glow) |
| `seed` | de-syncs several gradients on one screen |
| `borderRadius` | for cards |

Colours blend in Oklab, so mixes stay vivid instead of going grey.
Animation stops when the OS asks for reduced motion and when the widget is off-screen in a `TickerMode`.
Call `await PrismGradient.precache()` in `main()` to skip the one-frame fallback.

## Demo app

`cd example && flutter run` opens a gallery, a live playground with sliders, an onboarding screen and a paywall.

## How it works

Everything is drawn by one fragment shader (`shaders/prism.frag`) that Flutter compiles at build time. Works on iOS, Android, macOS and web with Impeller or CanvasKit.

## License

MIT
