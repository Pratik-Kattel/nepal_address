import 'package:nepal_address/nepal_address.dart';
import 'package:test/test.dart';

void main() {
  group('NepalAddress static API - Base Collections', () {
    test('provinces collection has 7 items and is unmodifiable', () {
      expect(NepalAddress.provinces.length, equals(7));
      expect(
        () => NepalAddress.provinces.add(
          const Province(id: 8, nameEn: 'Test', nameNp: 'परीक्षण'),
        ),
        throwsUnsupportedError,
      );
    });

    test('districts collection has 77 items and is unmodifiable', () {
      expect(NepalAddress.districts.length, equals(77));
      expect(
        () => NepalAddress.districts.add(
          const District(
            id: 78,
            nameEn: 'Test',
            nameNp: 'परीक्षण',
            provinceId: 1,
          ),
        ),
        throwsUnsupportedError,
      );
    });

    test('localLevels collection has 753 items and is unmodifiable', () {
      expect(NepalAddress.localLevels.length, equals(753));
      expect(
        () => NepalAddress.localLevels.add(
          const LocalLevel(
            id: 754,
            nameEn: 'Test',
            nameNp: 'परीक्षण',
            districtId: 1,
            provinceId: 1,
            type: LocalLevelType.municipality,
            wardCount: 5,
          ),
        ),
        throwsUnsupportedError,
      );
    });

    test('wards collection has 6743 items and is unmodifiable', () {
      expect(NepalAddress.wards.length, equals(6743));
      expect(
        () => NepalAddress.wards.add(
          const Ward(id: 99999, number: 1, localLevelId: 1),
        ),
        throwsUnsupportedError,
      );
    });

    test('dataInfo is accessible', () {
      expect(NepalAddress.dataInfo.sources.length, equals(3));
      expect(NepalAddress.dataInfo.verification.totalLocalLevels, equals(753));
    });
  });

  group('NepalAddress - Lookups by ID', () {
    test('getProvinceById returns correct province for known IDs', () {
      final koshi = NepalAddress.getProvinceById(1);
      expect(koshi, isNotNull);
      expect(koshi!.nameEn, equals('Koshi Province'));

      final sudur = NepalAddress.getProvinceById(7);
      expect(sudur, isNotNull);
      expect(sudur!.nameEn, equals('Sudurpaschim Province'));
    });

    test('getProvinceById returns null for unknown IDs', () {
      expect(NepalAddress.getProvinceById(0), isNull);
      expect(NepalAddress.getProvinceById(8), isNull);
      expect(NepalAddress.getProvinceById(-1), isNull);
      expect(NepalAddress.getProvinceById(999), isNull);
    });

    test('getDistrictById returns correct district for known IDs', () {
      final bhojpur = NepalAddress.getDistrictById(1);
      expect(bhojpur, isNotNull);
      expect(bhojpur!.nameEn, equals('Bhojpur'));
      expect(bhojpur.provinceId, equals(1));
    });

    test('getDistrictById returns null for unknown IDs', () {
      expect(NepalAddress.getDistrictById(0), isNull);
      expect(NepalAddress.getDistrictById(78), isNull);
      expect(NepalAddress.getDistrictById(-1), isNull);
      expect(NepalAddress.getDistrictById(999), isNull);
    });

    test('getLocalLevelById returns correct local level for known IDs', () {
      final shadanand = NepalAddress.getLocalLevelById(1);
      expect(shadanand, isNotNull);
      expect(shadanand!.nameEn, equals('Shadanand'));
      expect(shadanand.type, equals(LocalLevelType.municipality));
      expect(shadanand.wardCount, equals(14));
    });

    test('getLocalLevelById returns null for unknown IDs', () {
      expect(NepalAddress.getLocalLevelById(0), isNull);
      expect(NepalAddress.getLocalLevelById(754), isNull);
      expect(NepalAddress.getLocalLevelById(-1), isNull);
      expect(NepalAddress.getLocalLevelById(999), isNull);
    });
  });

  group('NepalAddress - Relational Queries', () {
    test('getDistrictsByProvinceId returns districts for known province', () {
      final districts = NepalAddress.getDistrictsByProvinceId(1);
      expect(districts.length, equals(14));
      for (final d in districts) {
        expect(d.provinceId, equals(1));
      }

      // Check unmodifiable
      expect(
        () => districts.add(
          const District(
            id: 99,
            nameEn: 'Fake',
            nameNp: 'नक्कली',
            provinceId: 1,
          ),
        ),
        throwsUnsupportedError,
      );
    });

    test(
      'getDistrictsByProvinceId returns empty unmodifiable list for unknown ID',
      () {
        final empty = NepalAddress.getDistrictsByProvinceId(999);
        expect(empty, isEmpty);
        expect(
          () => empty.add(
            const District(
              id: 99,
              nameEn: 'Fake',
              nameNp: 'नक्कली',
              provinceId: 1,
            ),
          ),
          throwsUnsupportedError,
        );
      },
    );

    test('getLocalLevelsByDistrictId returns palikas for known district', () {
      final palikas = NepalAddress.getLocalLevelsByDistrictId(1);
      expect(palikas.length, equals(9));
      for (final p in palikas) {
        expect(p.districtId, equals(1));
      }

      // Check unmodifiable
      expect(
        () => palikas.add(
          const LocalLevel(
            id: 999,
            nameEn: 'Fake',
            nameNp: 'नक्कली',
            districtId: 1,
            provinceId: 1,
            type: LocalLevelType.municipality,
            wardCount: 1,
          ),
        ),
        throwsUnsupportedError,
      );
    });

    test(
      'getLocalLevelsByDistrictId returns empty unmodifiable list for unknown ID',
      () {
        final empty = NepalAddress.getLocalLevelsByDistrictId(999);
        expect(empty, isEmpty);
        expect(
          () => empty.add(
            const LocalLevel(
              id: 999,
              nameEn: 'Fake',
              nameNp: 'नक्कली',
              districtId: 1,
              provinceId: 1,
              type: LocalLevelType.municipality,
              wardCount: 1,
            ),
          ),
          throwsUnsupportedError,
        );
      },
    );

    test('getLocalLevelsByProvinceId returns palikas for known province', () {
      final palikas = NepalAddress.getLocalLevelsByProvinceId(1);
      expect(palikas.length, equals(137));
      for (final p in palikas) {
        expect(p.provinceId, equals(1));
      }

      // Check unmodifiable
      expect(
        () => palikas.add(
          const LocalLevel(
            id: 999,
            nameEn: 'Fake',
            nameNp: 'नक्कली',
            districtId: 1,
            provinceId: 1,
            type: LocalLevelType.municipality,
            wardCount: 1,
          ),
        ),
        throwsUnsupportedError,
      );
    });

    test(
      'getLocalLevelsByProvinceId returns empty unmodifiable list for unknown ID',
      () {
        final empty = NepalAddress.getLocalLevelsByProvinceId(999);
        expect(empty, isEmpty);
        expect(
          () => empty.add(
            const LocalLevel(
              id: 999,
              nameEn: 'Fake',
              nameNp: 'नक्कली',
              districtId: 1,
              provinceId: 1,
              type: LocalLevelType.municipality,
              wardCount: 1,
            ),
          ),
          throwsUnsupportedError,
        );
      },
    );

    test('getWardsByLocalLevelId returns correct wards for known palika', () {
      final wards = NepalAddress.getWardsByLocalLevelId(1);
      expect(wards.length, equals(14));
      for (var i = 0; i < 14; i++) {
        expect(wards[i].number, equals(i + 1));
        expect(wards[i].localLevelId, equals(1));
        expect(wards[i].id, equals(100 + (i + 1)));
      }

      // Check unmodifiable
      expect(
        () => wards.add(const Ward(id: 9999, number: 99, localLevelId: 1)),
        throwsUnsupportedError,
      );
    });

    test(
      'getWardsByLocalLevelId returns empty unmodifiable list for unknown ID',
      () {
        final empty = NepalAddress.getWardsByLocalLevelId(999);
        expect(empty, isEmpty);
        expect(
          () => empty.add(const Ward(id: 9999, number: 99, localLevelId: 1)),
          throwsUnsupportedError,
        );
      },
    );

    test(
      'getWard returns ward for valid number and null when out of range',
      () {
        final ward1 = NepalAddress.getWard(1, 1);
        expect(ward1, isNotNull);
        expect(ward1!.id, equals(101));
        expect(ward1.number, equals(1));
        expect(ward1.localLevelId, equals(1));

        final ward14 = NepalAddress.getWard(1, 14);
        expect(ward14, isNotNull);
        expect(ward14!.id, equals(114));

        // Out of range numbers
        expect(NepalAddress.getWard(1, 0), isNull);
        expect(NepalAddress.getWard(1, -1), isNull);
        expect(NepalAddress.getWard(1, 15), isNull);

        // Unknown local level
        expect(NepalAddress.getWard(999, 1), isNull);
      },
    );

    test(
      'parent navigation methods (getProvinceOf, getDistrictOf, getLocalLevelOf)',
      () {
        final district = NepalAddress.getDistrictById(1)!;
        final province = NepalAddress.getProvinceOf(district);
        expect(province, isNotNull);
        expect(province!.id, equals(district.provinceId));
        expect(province.nameEn, equals('Koshi Province'));

        final localLevel = NepalAddress.getLocalLevelById(1)!;
        final parentDistrict = NepalAddress.getDistrictOf(localLevel);
        expect(parentDistrict, isNotNull);
        expect(parentDistrict!.id, equals(localLevel.districtId));
        expect(parentDistrict.nameEn, equals('Bhojpur'));

        final ward = NepalAddress.getWard(1, 1)!;
        final parentLevel = NepalAddress.getLocalLevelOf(ward);
        expect(parentLevel, isNotNull);
        expect(parentLevel!.id, equals(ward.localLevelId));
        expect(parentLevel.nameEn, equals('Shadanand'));
      },
    );

    test(
      'relationship correctness across all 753 local levels and 77 districts',
      () {
        for (final p in NepalAddress.provinces) {
          final provinceDistricts = NepalAddress.getDistrictsByProvinceId(p.id);
          for (final d in provinceDistricts) {
            expect(d.provinceId, equals(p.id));
          }
        }

        for (final d in NepalAddress.districts) {
          final districtPalikas = NepalAddress.getLocalLevelsByDistrictId(d.id);
          for (final palika in districtPalikas) {
            expect(palika.districtId, equals(d.id));
          }
        }

        for (final palika in NepalAddress.localLevels) {
          final palikaWards = NepalAddress.getWardsByLocalLevelId(palika.id);
          expect(palikaWards.length, equals(palika.wardCount));
          for (var i = 0; i < palika.wardCount; i++) {
            expect(palikaWards[i].number, equals(i + 1));
            expect(palikaWards[i].localLevelId, equals(palika.id));
            expect(palikaWards[i].id, equals(palika.id * 100 + (i + 1)));
          }
        }
      },
    );
  });
}
