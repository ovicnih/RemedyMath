import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:remedy_math/core/app_sizes.dart';
import 'package:remedy_math/views/widgets/app_logo_painter.dart';
import 'package:remedy_math/views/widgets/brand.dart';

void main() {
  testWidgets(
      '8S.1 / T19 AppLogo merender vektor tajam satu outline ink tanpa shadow maupun garis ganda',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: AppLogo(size: 80))),
      ),
    );
    await tester.pump();

    const AppLogo defaultLogo = AppLogo(size: 80);
    expect(defaultLogo.shadowed, isFalse);

    final Iterable<DecoratedBox> boxes = tester.widgetList<DecoratedBox>(
      find.descendant(
        of: find.byType(AppLogo),
        matching: find.byType(DecoratedBox),
      ),
    );
    for (final DecoratedBox box in boxes) {
      final BoxDecoration deco = box.decoration as BoxDecoration;
      expect(deco.boxShadow, isNull);
      // Tidak ada border luar terpisah yang menciptakan garis ganda.
      expect(deco.border, isNull);
    }

    final CustomPaint vectorPaint = tester.widget<CustomPaint>(
      find.descendant(
        of: find.byType(AppLogo),
        matching: find.byType(CustomPaint),
      ),
    );
    expect(vectorPaint.painter, isA<RemedyLogoPainter>());
    final RemedyLogoPainter painter =
        vectorPaint.painter! as RemedyLogoPainter;
    expect(painter.bordered, isTrue);
    expect(painter.strokeWidth, greaterThanOrEqualTo(AppSizes.borderThick));

    // Glif sigma fallback tidak ditampilkan ketika logo vektor aktif.
    expect(find.text('Σ'), findsNothing);
  });

  testWidgets('8S.1 asset gagal → fallback kotak kuning glyph sigma',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: AppLogo(size: 80, logoPath: 'tidak/ada.png')),
        ),
      ),
    );
    // errorBuilder dipasang asinkron; beri frame.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Σ'), findsOneWidget);
  });
}
