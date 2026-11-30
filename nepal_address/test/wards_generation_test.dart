import 'package:nepal_address/nepal_address.dart';
import 'package:test/test.dart';

void main() {
  group('Ward runtime generation', () {
    test('total generated wards equals 6743', () {
      expect(wards.length, equals(6743));
    });

    test(
      'every local level has exactly wardCount wards, numbered 1..wardCount',
      () {
        for (final level in localLevels) {
          final levelWards = wardsOf(level);
          expect(
            levelWards.length,
            equals(level.wardCount),
            reason:
                'Level ${level.nameEn} (id: ${level.id}) ward count mismatch',
          );
          for (var i = 0; i < level.wardCount; i++) {
            expect(
              levelWards[i].number,
              equals(i + 1),
              reason: 'Ward number mismatch in ${level.nameEn}',
            );
            expect(levelWards[i].localLevelId, equals(level.id));
          }
        }
      },
    );

    test('ward ids are unique across all local levels', () {
      final seenIds = <int>{};
      for (final ward in wards) {
        final isUnique = seenIds.add(ward.id);
        expect(isUnique, isTrue, reason: 'Duplicate ward id found: ${ward.id}');
      }
      expect(seenIds.length, equals(6743));
    });

    test('ward id equals localLevelId * 100 + number', () {
      for (final ward in wards) {
        final expectedId = ward.localLevelId * 100 + ward.number;
        expect(
          ward.id,
          equals(expectedId),
          reason:
              'Ward ${ward.number} of localLevel ${ward.localLevelId} has invalid id ${ward.id}',
        );
      }
    });

    test('wardsOf returns the same cached list on repeated calls', () {
      for (final level in localLevels.take(10)) {
        final firstCall = wardsOf(level);
        final secondCall = wardsOf(level);
        expect(
          identical(firstCall, secondCall),
          isTrue,
          reason: 'wardsOf did not return cached instance for ${level.nameEn}',
        );
      }
    });
  });
}
