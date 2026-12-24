import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personalia_app/features/home/data/app_api.dart';
import 'package:personalia_app/features/onboarding/data/age_block_store.dart';
import 'package:personalia_app/features/onboarding/data/onboarding_api.dart';
import 'package:personalia_app/features/onboarding/state/onboarding_controller.dart';

class _Api extends OnboardingApi {
  _Api() : super(Dio());
  final status = Completer<OnboardingStatus>();
  int calls = 0;

  @override
  Future<OnboardingStatus> getStatus() {
    calls++;
    return status.future;
  }
}

class _BlockStore extends AgeBlockStore {
  final blocked = Completer<bool>();

  @override
  Future<bool> isBlockedFor(String? userId) => blocked.future;
}

void main() {
  late _Api api;
  late _BlockStore store;
  late OnboardingController controller;

  setUp(() {
    api = _Api();
    store = _BlockStore();
    controller = OnboardingController(api, AppApi(Dio()), ageBlockStore: store);
  });

  test('resume ignores the age block check that ends after dispose', () async {
    final resume = controller.resume();
    controller.dispose();
    store.blocked.complete(true);

    await resume;
    expect(api.calls, 0);
  });

  // Devolve num record: um Future solto seria achatado pelo await, antes de o status chegar.
  Future<({Future<void> resume})> disposeWhileLoadingStatus() async {
    final resume = controller.resume();
    store.blocked.complete(false);
    await pumpEventQueue();
    expect(api.calls, 1);
    controller.dispose();
    return (resume: resume);
  }

  test('resume ignores a status that arrives after dispose', () async {
    final pending = await disposeWhileLoadingStatus();
    api.status.complete(
      OnboardingStatus(
        profile: OnboardingProfile(),
        disclaimerAccepted: false,
        anamnesis: null,
        trainingPreferences: null,
        nextStep: 'PROFILE',
        completed: false,
      ),
    );
    await pending.resume;
  });

  test('resume ignores a status error that arrives after dispose', () async {
    final pending = await disposeWhileLoadingStatus();
    api.status.completeError(Exception('401'));
    await pending.resume;
  });
}
