import '../../../core/l10n/l10n.dart';
import '../domain/tour_steps.dart';

/// Título do balão de [target], no idioma do app.
String tourTitle(AppLocalizations l, TourTarget target) => switch (target) {
  TourTarget.home => l.tourHomeTitle,
  TourTarget.reports => l.tourReportsTitle,
  TourTarget.menu => l.tourMenuTitle,
  TourTarget.assistant => l.tourAssistantTitle,
};

/// Texto explicativo do balão de [target], no idioma do app.
String tourBody(AppLocalizations l, TourTarget target) => switch (target) {
  TourTarget.home => l.tourHomeBody,
  TourTarget.reports => l.tourReportsBody,
  TourTarget.menu => l.tourMenuBody,
  TourTarget.assistant => l.tourAssistantBody,
};
