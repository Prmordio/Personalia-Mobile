import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personalia_app/features/feature_tour/domain/tour_steps.dart';
import 'package:personalia_app/features/feature_tour/presentation/feature_tour_overlay.dart';
import 'package:personalia_app/l10n/app_localizations.dart';

void main() {
  testWidgets('visual tour', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const bar = Rect.fromLTWH(0, 744, 360, 56);
    const button = Rect.fromLTWH(60, 280, 240, 48);
    final steps = [
      TourStepView(rect: button, title: 'Gerar treino', body: 'Toque aqui para ver o treino do dia e começar.'),
      TourStepView(rect: tabSegmentRect(bar, 1, 3), title: 'Relatórios', body: 'Acompanhe sua evolução: frequência, cargas e volume.'),
    ];
    await tester.pumpWidget(
      RepaintBoundary(
        key: const ValueKey('root'),
        child: MaterialApp(
          locale: const Locale('pt'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Stack(children: [
              Positioned(left: 60, top: 280, width: 240, height: 48, child: FilledButton(onPressed: () {}, child: const Text('Gerar treino'))),
              const Positioned(left: 0, top: 0, right: 0, child: Text('Início')),
            ]),
            bottomNavigationBar: BottomNavigationBar(
              currentIndex: 0,
              items: [
                BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Início'),
                BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Relatórios'),
                BottomNavigationBarItem(icon: Icon(Icons.menu), label: 'Menu'),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    showFeatureTour(context: tester.element(find.byType(Scaffold).first), steps: steps, onClosed: (_, _) {});
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      final boundary = tester.renderObject(find.byKey(const ValueKey('root'))) as RenderRepaintBoundary;
      final image = await boundary.toImage();
      final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
      await File('/home/ramonm/.cache/tour_step1.png').writeAsBytes(bytes.buffer.asUint8List());
    });
    await tester.tap(find.text(AppLocalizations.of(tester.element(find.byType(Scaffold).first)).tourNextButton));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      final boundary = tester.renderObject(find.byKey(const ValueKey('root'))) as RenderRepaintBoundary;
      final image = await boundary.toImage();
      final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
      await File('/home/ramonm/.cache/tour_step2.png').writeAsBytes(bytes.buffer.asUint8List());
    });
  });
}
