import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_remote_config.dart';

/// Flags remotas (Remote Config). Todo default é o comportamento atual: sem rede ou
/// sem a chave publicada, nada muda para o usuário.
class FeatureFlags {
  const FeatureFlags({
    this.assistantEnabled = true,
    this.executionAnalysisEnabled = true,
    this.loadProgressionEnabled = true,
    this.phoneOtpEnabled = false,
    this.maintenanceMessage = '',
  });

  factory FeatureFlags.from(RemoteConfigValues config) => FeatureFlags(
    assistantEnabled: parseFlag(
      config.getString(RemoteConfigKeys.assistantEnabled),
    ),
    executionAnalysisEnabled: parseFlag(
      config.getString(RemoteConfigKeys.executionAnalysisEnabled),
    ),
    loadProgressionEnabled: parseFlag(
      config.getString(RemoteConfigKeys.loadProgressionEnabled),
    ),
    phoneOtpEnabled: parseOptIn(
      config.getString(RemoteConfigKeys.phoneOtpEnabled),
    ),
    maintenanceMessage: config.getString(RemoteConfigKeys.maintenanceMessage),
  );

  final bool assistantEnabled;
  final bool executionAnalysisEnabled;

  /// ADR 0003: sugestão de carga, celebração de PR e resumo de PRs. `false` volta ao
  /// comportamento de antes da feature, mesmo que o backend já mande os campos.
  final bool loadProgressionEnabled;

  /// Telefone no cadastro e no perfil (campo + SMS). Opt-in: só liga com `true` explícito.
  final bool phoneOtpEnabled;
  final String maintenanceMessage;

  /// Texto do aviso no idioma do app, ou null quando não há aviso.
  String? maintenanceFor(String languageCode) =>
      maintenanceText(maintenanceMessage, languageCode);
}

/// Só `false` explícito desliga: valor vazio/inválido mantém a feature ligada.
bool parseFlag(String raw) => raw.trim().toLowerCase() != 'false';

/// Opt-in: só `true` explícito liga. Ausente, vazio ou inválido mantém a feature desligada.
bool parseOptIn(String raw) => raw.trim().toLowerCase() == 'true';

/// Aceita texto puro ou JSON `{"pt": "...", "en": "...", "es": "..."}` (fallback: pt).
String? maintenanceText(String raw, String languageCode) {
  final text = raw.trim();
  if (text.isEmpty) return null;
  if (!text.startsWith('{')) return text;
  try {
    final map = jsonDecode(text);
    if (map is! Map) return null;
    final value = map[languageCode] ?? map['pt'];
    return value is String && value.trim().isNotEmpty ? value.trim() : null;
  } catch (_) {
    return null;
  }
}

final featureFlagsProvider = Provider<FeatureFlags>(
  (ref) => ref
      .watch(remoteConfigProvider)
      .maybeWhen(data: FeatureFlags.from, orElse: () => const FeatureFlags()),
);
