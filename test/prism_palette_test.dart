import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_gradients/prism_gradients.dart';

const red = Color(0xFFFF0000);
const blue = Color(0xFF0000FF);

void main() {
  test('expanded always gives 5 colors', () {
    const p = PrismPalette(colors: [red, blue]);
    expect(p.expanded, [red, blue, red, blue, red]);
  });

  test('fromSeed builds 5 distinct colors', () {
    final p = PrismPalette.fromSeed(const Color(0xFF6C5CE7));
    expect(p.colors.toSet().length, 5);
  });

  test('lerp hits both ends', () {
    expect(PrismPalette.lerp(PrismPalette.candy, PrismPalette.lagoon, 0).expanded,
        PrismPalette.candy.expanded);
    expect(PrismPalette.lerp(PrismPalette.candy, PrismPalette.lagoon, 1).background,
        PrismPalette.lagoon.background);
  });

  testWidgets('renders every style without throwing', (tester) async {
    for (final style in PrismStyle.values) {
      await tester.pumpWidget(Directionality(
        textDirection: TextDirection.ltr,
        child: PrismGradient(style: style, grain: 0.3, flutes: 12, child: const Text('hi')),
      ));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('hi'), findsOneWidget);
    }
  });

  testWidgets('stops ticking when reduced motion is on', (tester) async {
    await tester.pumpWidget(const MediaQuery(
      data: MediaQueryData(disableAnimations: true),
      child: PrismGradient(),
    ));
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
