import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personalia_app/core/telemetry/navigation_telemetry.dart';

/// Rota modal genérica: cai em `kind: other`.
class _CustomPopup extends PopupRoute<void> {
  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => true;

  @override
  String? get barrierLabel => null;

  @override
  Duration get transitionDuration => Duration.zero;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => const SizedBox();
}

void main() {
  testWidgets('registra sheets, dialogs e outros overlays, e ignora páginas', (
    tester,
  ) async {
    final events = <(String, String)>[];
    final observer = TelemetryNavigatorObserver(
      onOverlayOpened: (kind, parent) => events.add((kind, parent)),
    );

    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [observer],
        home: Builder(
          builder: (context) => Scaffold(
            body: Column(
              children: [
                TextButton(
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    builder: (_) => const SizedBox(),
                  ),
                  child: const Text('sheet'),
                ),
                TextButton(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => const AlertDialog(),
                  ),
                  child: const Text('dialog'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).push(
                    _CustomPopup(),
                  ),
                  child: const Text('other'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const SizedBox()),
                  ),
                  child: const Text('page'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('sheet'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    await tester.tap(find.text('dialog'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    await tester.tap(find.text('other'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    await tester.tap(find.text('page'));
    await tester.pumpAndSettle();

    expect(events, [
      ('sheet', 'other'),
      ('dialog', 'other'),
      ('other', 'other'),
    ]);
  });

  test('overlayKind classifica rotas modais conhecidas', () {
    expect(
      TelemetryNavigatorObserver.overlayKind(_CustomPopup()),
      'other',
    );
  });

  testWidgets('o sink padrão não quebra quando o Analytics está desligado', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [TelemetryNavigatorObserver()],
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              builder: (_) => const SizedBox(),
            ),
            child: const Text('abrir'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
