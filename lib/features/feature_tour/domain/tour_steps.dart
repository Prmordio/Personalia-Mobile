import 'dart:ui';

/// Elementos da interface apresentados no tour, na ordem em que aparecem.
/// [tabIndex] é a posição na barra inferior (-1 quando não é uma aba).
enum TourTarget {
  home(tabIndex: 0, analyticsName: 'home'),
  reports(tabIndex: 1, analyticsName: 'reports'),
  menu(tabIndex: 2, analyticsName: 'menu'),
  assistant(tabIndex: -1, analyticsName: 'assistant');

  const TourTarget({required this.tabIndex, required this.analyticsName});

  final int tabIndex;

  /// Valor de baixa cardinalidade enviado ao Analytics.
  final String analyticsName;
}

/// Quem não assina vê só a aba Início: as demais abas e o FAB estão bloqueados para essa
/// pessoa, então o tour não as apresenta (explicaria botões que ela não consegue usar).
List<TourTarget> tourTargetsFor({
  required bool subscribed,
  required bool assistantEnabled,
}) {
  return [
    TourTarget.home,
    if (subscribed) TourTarget.reports,
    if (subscribed) TourTarget.menu,
    if (subscribed && assistantEnabled) TourTarget.assistant,
  ];
}

/// Retângulo de uma aba (de [count] iguais) dentro do retângulo da barra inferior.
Rect tabSegmentRect(Rect bar, int index, int count) {
  assert(count > 0 && index >= 0 && index < count);
  final width = bar.width / count;
  return Rect.fromLTWH(bar.left + index * width, bar.top, width, bar.height);
}
