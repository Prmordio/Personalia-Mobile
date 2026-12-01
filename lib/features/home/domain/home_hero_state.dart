/// Estado do card "Treino de hoje" (prop `state` dos eventos da Home).
enum HomeHeroState {
  todo('todo'),
  inProgress('in_progress'),
  done('done'),
  rest('rest'),
  locked('locked'),
  error('error');

  const HomeHeroState(this.analyticsName);
  final String analyticsName;
}

/// Ordem de precedência: sessão em andamento e treino concluído valem mesmo sem assinatura
/// (a lógica de sessão não muda); sem assinatura o restante fica bloqueado.
HomeHeroState resolveHomeHeroState({
  required bool inProgress,
  required bool doneToday,
  required bool isRest,
  required bool isActive,
}) {
  if (inProgress) return HomeHeroState.inProgress;
  if (doneToday) return HomeHeroState.done;
  if (!isActive) return HomeHeroState.locked;
  if (isRest) return HomeHeroState.rest;
  return HomeHeroState.todo;
}
