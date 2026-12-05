import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../state/age_block_exit.dart';
import '../state/onboarding_controller.dart';

/// Bloqueio por idade em tela cheia (design W3). Sem voltar, sem "Corrigir data" e sem
/// citar o limite: a única saída é "Sair", que apaga a conta recém-criada.
class AgeBlockedScreen extends ConsumerStatefulWidget {
  const AgeBlockedScreen({super.key});

  @override
  ConsumerState<AgeBlockedScreen> createState() => _AgeBlockedScreenState();
}

class _AgeBlockedScreenState extends ConsumerState<AgeBlockedScreen> {
  bool _exiting = false;

  Future<void> _exit() async {
    if (_exiting) return;
    setState(() => _exiting = true);
    final messenger = ScaffoldMessenger.of(context);
    final done = context.l10n.onboardingAgeBlockedDone;
    final deleted = await ref.read(ageBlockExitProvider).exit();
    if (deleted) messenger.showSnackBar(SnackBar(content: Text(done)));
    if (mounted) ref.invalidate(onboardingControllerProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 48),
                        ExcludeSemantics(
                          child: Icon(
                            Icons.lock_outline,
                            size: 48,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Semantics(
                          header: true,
                          child: Text(
                            l.onboardingAgeBlockedTitle,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l.onboardingAgeBlockedBody,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
                ElevatedButton(
                  key: const Key('age-blocked-exit'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: _exiting ? null : _exit,
                  child: _exiting
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(l.onboardingAgeBlockedExiting),
                          ],
                        )
                      : Text(l.onboardingAgeBlockedExit),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
