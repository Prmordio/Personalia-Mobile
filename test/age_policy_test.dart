import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personalia_app/features/onboarding/data/age_block_store.dart';
import 'package:personalia_app/features/onboarding/domain/age_policy.dart';
import 'package:personalia_app/features/onboarding/state/age_block_exit.dart';

void main() {
  group('ageOn', () {
    final today = DateTime(2026, 12, 2);
    test('birthday today already counts the new age', () {
      expect(ageOn(DateTime(2010, 12, 2), today), 16);
    });
    test('birthday tomorrow still has the previous age', () {
      expect(ageOn(DateTime(2010, 12, 3), today), 15);
      expect(ageOn(DateTime(2008, 12, 3), today), 17);
    });
    test('29 Feb turns a year older on 1 Mar of a non-leap year', () {
      final born = DateTime(2008, 2, 29);
      expect(ageOn(born, DateTime(2026, 2, 28)), 17);
      expect(ageOn(born, DateTime(2026, 3, 1)), 18);
    });
  });

  group('ageBandOf', () {
    test('splits below minimum / minor / adult around minAge and 18', () {
      expect(ageBandOf(15, minAge: 16), AgeBand.belowMinimum);
      expect(ageBandOf(16, minAge: 16), AgeBand.minor);
      expect(ageBandOf(17, minAge: 16), AgeBand.minor);
      expect(ageBandOf(18, minAge: 16), AgeBand.adult);
      expect(ageBandOf(13, minAge: 13), AgeBand.minor);
    });
  });

  test('parseMinUserAge falls back to 16 for empty or out-of-range values', () {
    expect(parseMinUserAge('16'), 16);
    expect(parseMinUserAge(' 18 '), 18);
    expect(parseMinUserAge('21'), 21);
    expect(parseMinUserAge(''), defaultMinUserAge);
    expect(parseMinUserAge('abc'), defaultMinUserAge);
    expect(parseMinUserAge('5'), defaultMinUserAge);
    expect(parseMinUserAge('13'), defaultMinUserAge);
    expect(parseMinUserAge('15'), defaultMinUserAge);
    expect(parseMinUserAge('22'), defaultMinUserAge);
  });

  test('parseMinUserAge never allows a minimum below 16', () {
    for (final raw in ['0', '1', '12', '13', '14', '15']) {
      expect(parseMinUserAge(raw), greaterThanOrEqualTo(minUserAgeFloor), reason: raw);
    }
  });

  test('parseBrDate rejects malformed and nonexistent dates', () {
    expect(parseBrDate('15/03/1990'), DateTime(1990, 3, 15));
    expect(parseBrDate('31/02/2000'), isNull);
    expect(parseBrDate('1990-03-15'), isNull);
    expect(parseBrDate(null), isNull);
  });

  test('deletes only on AGE_BELOW_MINIMUM with incomplete onboarding', () {
    expect(
      shouldDeleteAccountOnAgeBlock(
        rejectedByBackend: true,
        onboardingCompleted: false,
      ),
      isTrue,
    );
    expect(
      shouldDeleteAccountOnAgeBlock(
        rejectedByBackend: true,
        onboardingCompleted: true,
      ),
      isFalse,
    );
    expect(
      shouldDeleteAccountOnAgeBlock(
        rejectedByBackend: false,
        onboardingCompleted: false,
      ),
      isFalse,
    );
  });

  group('AgeBlockExit', () {
    late List<String> calls;
    AgeBlockExit exit({
      Future<bool> Function()? completed,
      Future<void> Function()? delete,
    }) => AgeBlockExit(
      onboardingCompleted: completed ?? () async => false,
      deleteAccount: delete ?? () async => calls.add('delete'),
      logout: () async => calls.add('logout'),
      clearBlock: () async => calls.add('clear'),
    );
    setUp(() => calls = []);

    // A marca só é apagada depois da exclusão/logout: app fechado no meio volta ao bloqueio.
    test(
      'incomplete onboarding: deletes the account, then clears the flag',
      () async {
        expect(await exit().exit(), isTrue);
        expect(calls, ['delete', 'clear']);
      },
    );

    test(
      'completed onboarding: never deletes, logs out, then clears',
      () async {
        expect(await exit(completed: () async => true).exit(), isFalse);
        expect(calls, ['logout', 'clear']);
      },
    );

    test('status check failure: does not delete, only logs out', () async {
      expect(
        await exit(completed: () async => throw Exception('offline')).exit(),
        isFalse,
      );
      expect(calls, ['logout', 'clear']);
    });

    test(
      'delete failure: falls back to logout without surfacing errors',
      () async {
        expect(
          await exit(delete: () async => throw Exception('500')).exit(),
          isFalse,
        );
        expect(calls, ['logout', 'clear']);
      },
    );
  });

  group('AgeBlockStore (FlutterSecureStorage)', () {
    test('purges legacy ownerless key and never blocks any user with it', () async {
      FlutterSecureStorage.setMockInitialValues({
        'onboarding_age_blocked': 'true',
      });
      const storage = FlutterSecureStorage();
      final store = AgeBlockStore(storage);

      expect(await store.isBlockedFor('user-1'), isFalse);
      expect(await storage.read(key: 'onboarding_age_blocked'), isNull);
    });

    test('binds block to owner UUID and purges foreign or anonymous reads', () async {
      FlutterSecureStorage.setMockInitialValues({});
      const storage = FlutterSecureStorage();
      final store = AgeBlockStore(storage);

      await store.markBlocked('user-1');
      expect(await store.isBlockedFor('user-1'), isTrue);

      // Different user is not blocked and clears the foreign flag.
      expect(await store.isBlockedFor('user-2'), isFalse);
      expect(await store.isBlockedFor('user-1'), isFalse);

      // Anonymous session is not blocked and clears any stored flag.
      await store.markBlocked('user-1');
      expect(await store.isBlockedFor(null), isFalse);
      expect(await store.isBlockedFor('user-1'), isFalse);
    });
  });
}
