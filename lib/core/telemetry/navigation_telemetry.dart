import 'package:flutter/material.dart';

import 'app_telemetry.dart';

typedef OverlayOpenedSink = void Function(String kind, String parentScreen);

/// Registra overlays (bottom sheets, dialogs e outras rotas modais). O `screen_view` vem
/// do router e não enxerga essas telas: sem isto não dá para saber quantas vezes alguém
/// abriu, por exemplo, o vídeo de um exercício.
class TelemetryNavigatorObserver extends NavigatorObserver {
  TelemetryNavigatorObserver({OverlayOpenedSink? onOverlayOpened})
    : _sink = onOverlayOpened ?? _defaultSink;

  final OverlayOpenedSink _sink;

  static void _defaultSink(String kind, String parentScreen) {
    AppTelemetry.instance.event('overlay_opened', {
      'kind': kind,
      'parent_screen': parentScreen,
    });
  }

  /// Rotas de página (telas do router) não são overlays e ficam de fora.
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is! PopupRoute) return;
    _sink(overlayKind(route), AppTelemetry.instance.currentScreen ?? 'other');
  }

  static String overlayKind(Route<dynamic> route) => switch (route) {
    ModalBottomSheetRoute() => 'sheet',
    DialogRoute() => 'dialog',
    _ => 'other',
  };
}
