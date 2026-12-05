import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Marca local de "cadastro bloqueado por idade" até o usuário tocar em Sair. Se o app for
/// fechado na tela de bloqueio, ao reabrir ele volta ao bloqueio em vez do formulário (sem
/// retentativa imediata com outra data).
///
/// A marca é **da conta** que recebeu `AGE_BELOW_MINIMUM`: guarda só o `sub` do JWT (UUID
/// interno, pseudônimo), nunca data ou idade. Outra conta no mesmo aparelho nunca é presa
/// no bloqueio (nem tem a conta excluída pelo "Sair"): a marca alheia é descartada.
class AgeBlockStore {
  AgeBlockStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  static const _key = 'onboarding_age_blocked_user';

  /// Marca de versões de desenvolvimento sem dono: ignorada e apagada.
  static const _legacyKey = 'onboarding_age_blocked';

  /// `true` só quando a marca é de [userId]. Marca de outra conta (ou sem dono) é apagada.
  Future<bool> isBlockedFor(String? userId) async {
    try {
      await _storage.delete(key: _legacyKey);
      final owner = await _storage.read(key: _key);
      if (owner == null) return false;
      if (userId != null && owner == userId) return true;
      await _storage.delete(key: _key);
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<void> markBlocked(String userId) async {
    try {
      await _storage.write(key: _key, value: userId);
    } catch (_) {
      // Sem a marca o bloqueio só não sobrevive a um app fechado; o backend segue recusando.
    }
  }

  Future<void> clear() async {
    try {
      await _storage.delete(key: _key);
    } catch (_) {}
  }
}
