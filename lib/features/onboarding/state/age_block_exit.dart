import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/security/biometric_credential_storage.dart';
import '../../account/state/account_deletion_service.dart';
import '../data/age_block_store.dart';
import '../data/onboarding_api.dart';
import '../domain/age_policy.dart';

/// "Sair" da tela de bloqueio por idade (ADR 0002, D2).
///
/// Só chega aqui depois do `400 AGE_BELOW_MINIMUM` do backend. Exclui a conta recém-criada
/// (`DELETE /app/account`) **só se o onboarding não foi concluído**: se não der para
/// confirmar isso, ou se a exclusão falhar, faz só o logout e limpa a sessão local. A pessoa
/// nunca vê erro técnico e uma conta adulta nunca é apagada por engano.
class AgeBlockExit {
  AgeBlockExit({
    required this._onboardingCompleted,
    required this._deleteAccount,
    required this._logout,
    required this._clearBlock,
  });

  final Future<bool> Function() _onboardingCompleted;
  final Future<void> Function() _deleteAccount;
  final Future<void> Function() _logout;
  final Future<void> Function() _clearBlock;

  /// `true` quando a conta foi excluída; `false` quando só houve logout. A marca local só
  /// é apagada **depois** da exclusão ou do logout: app fechado no meio volta ao bloqueio.
  Future<bool> exit() async {
    bool completed;
    try {
      completed = await _onboardingCompleted();
    } catch (_) {
      // Sem confirmar que o cadastro está incompleto, não exclui nada.
      completed = true;
    }
    if (shouldDeleteAccountOnAgeBlock(
      rejectedByBackend: true,
      onboardingCompleted: completed,
    )) {
      try {
        await _deleteAccount();
        await _clearBlock();
        return true;
      } catch (_) {
        // Rede/servidor: segue para o logout local.
      }
    }
    try {
      await _logout();
    } catch (_) {}
    await _clearBlock();
    return false;
  }
}

final ageBlockExitProvider = Provider<AgeBlockExit>((ref) {
  final tokens = ref.watch(tokenStorageProvider);
  final refresh = ref.watch(authRefreshProvider);
  return AgeBlockExit(
    onboardingCompleted: () async =>
        (await ref.read(onboardingApiProvider).getStatus()).completed,
    deleteAccount: ref.read(accountDeletionServiceProvider).deleteAccount,
    logout: () async {
      try {
        await BiometricCredentialStorage().clear();
      } finally {
        await tokens.clear();
        refresh.value++;
      }
    },
    clearBlock: AgeBlockStore().clear,
  );
});
