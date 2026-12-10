import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Falhas de inicialização desta sessão, na ordem em que ocorreram. Exposto no menu
/// porque quando é o próprio Firebase que não sobe não há Crashlytics para reportar.
final startupFailures = <String>[];

/// Optional native services must not prevent the app from becoming usable.
Future<bool> runStartupTask(
  String name,
  Future<void> Function() initialize, {
  Duration timeout = const Duration(seconds: 15),
  Future<void>? cancelled,
}) async {
  try {
    await Future.any<void>([
      Future<void>.sync(initialize),
      if (cancelled != null)
        cancelled.then<void>((_) => throw const _StartupTaskCancelled()),
    ]).timeout(timeout);
    return true;
  } catch (error) {
    if (error is _StartupTaskCancelled) return false;
    recordStartupFailure(name, error);
    return false;
  }
}

/// Guarda uma falha para o diagnóstico do menu. Etapas internas de um serviço
/// (ex.: cada chamada nativa do FCM) reportam por aqui, porque uma etapa que
/// trava sozinha não derruba a task inteira e passaria despercebida.
void recordStartupFailure(String name, Object error) {
  final reason = error is PlatformException
      ? '${error.code} ${error.message ?? ''}'
      : error.toString();
  final detail = reason.replaceAll('\n', ' ').trim();
  startupFailures.add(
    '$name: ${detail.length > 240 ? '${detail.substring(0, 240)}…' : detail}',
  );
  debugPrint('[Startup] $name failed: $detail');
}

class _StartupTaskCancelled implements Exception {
  const _StartupTaskCancelled();
}
