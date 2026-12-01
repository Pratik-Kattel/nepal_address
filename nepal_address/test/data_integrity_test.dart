import 'package:nepal_address/nepal_address.dart';
import 'package:test/test.dart';

void main() {
  group('Embedded Data Integrity', () {
    test('prints summary counts without hardcoding totals', () {
      final provinceCount = NepalAddress.provinces.length;
      final districtCount = NepalAddress.districts.length;
      final localLevelCount = NepalAddress.localLevels.length;
      final wardCount = NepalAddress.wards.length;

      final palikaTypeCounts = <LocalLevelType, int>{};
      for (final palika in NepalAddress.localLevels) {
        palikaTypeCounts[palika.type] =
            (palikaTypeCounts[palika.type] ?? 0) + 1;
      }

      print('=== Nepal Address Embedded Data Summary ===');
      print('Provinces:    $provinceCount');
      print('Districts:    $districtCount');
      print('Local Levels: $localLevelCount');
      print('Wards:        $wardCount');
      print('Local Level Types:');
      for (final type in LocalLevelType.values) {
        final count = palikaTypeCounts[type] ?? 0;
        print('  - ${type.name} (${type.nameEn}): $count');
      }

      expect(provinceCount, greaterThan(0));
      expect(districtCount, greaterThan(0));
      expect(localLevelCount, greaterThan(0));
      expect(wardCount, greaterThan(0));
    });

    test('unique ids at every level', () {
      final provinceIds = <int>{};
      for (final p in NepalAddress.provinces) {
        expect(
          provinceIds.add(p.id),
          isTrue,
          reason: 'Duplicate province id: ${p.id}',
        );
      }

      final districtIds = <int>{};
      for (final d in NepalAddress.districts) {
        expect(
          districtIds.add(d.id),
          isTrue,
          reason: 'Duplicate district id: ${d.id}',
        );
      }

      final localLevelIds = <int>{};
      for (final l in NepalAddress.localLevels) {
        expect(
          localLevelIds.add(l.id),
          isTrue,
          reason: 'Duplicate local level id: ${l.id}',
        );
      }

      final wardIds = <int>{};
      for (final w in NepalAddress.wards) {
        expect(wardIds.add(w.id), isTrue, reason: 'Duplicate ward id: ${w.id}');
      }
    });

    test(
      'every district has existing province, local level has existing district/province, and provinceId matches district',
      () {
        for (final district in NepalAddress.districts) {
          final province = NepalAddress.getProvinceById(district.provinceId);
          expect(
            province,
            isNotNull,
            reason:
                'District ${district.nameEn} refers to non-existent province ${district.provinceId}',
          );
        }

        for (final level in NepalAddress.localLevels) {
          final district = NepalAddress.getDistrictById(level.districtId);
          expect(
            district,
            isNotNull,
            reason:
                'LocalLevel ${level.nameEn} refers to non-existent district ${level.districtId}',
          );

          final province = NepalAddress.getProvinceById(level.provinceId);
          expect(
            province,
            isNotNull,
            reason:
                'LocalLevel ${level.nameEn} refers to non-existent province ${level.provinceId}',
          );

          expect(
            level.provinceId,
            equals(district!.provinceId),
            reason:
                'LocalLevel ${level.nameEn} provinceId (${level.provinceId}) does not match parent district ${district.nameEn} provinceId (${district.provinceId})',
          );
        }
      },
    );

    test('no district without local levels, no province without districts', () {
      for (final province in NepalAddress.provinces) {
        final districts = NepalAddress.getDistrictsByProvinceId(province.id);
        expect(
          districts.isNotEmpty,
          isTrue,
          reason: 'Province ${province.nameEn} has no districts',
        );
      }

      for (final district in NepalAddress.districts) {
        final levels = NepalAddress.getLocalLevelsByDistrictId(district.id);
        expect(
          levels.isNotEmpty,
          isTrue,
          reason: 'District ${district.nameEn} has no local levels',
        );
      }
    });

    test('every local level has wardCount between 1 and 40', () {
      for (final level in NepalAddress.localLevels) {
        expect(
          level.wardCount,
          inInclusiveRange(1, 40),
          reason:
              'LocalLevel ${level.nameEn} (id: ${level.id}) wardCount out of range: ${level.wardCount}',
        );
      }
    });

    test(
      'non-empty nameEn and nameNp everywhere; nameNp contains Devanagari',
      () {
        final devanagariPattern = RegExp(r'[\u0900-\u097F]');

        void checkNames(
          String entityType,
          int id,
          String nameEn,
          String nameNp,
        ) {
          expect(
            nameEn.trim().isNotEmpty,
            isTrue,
            reason: '$entityType $id has empty nameEn',
          );
          expect(
            nameNp.trim().isNotEmpty,
            isTrue,
            reason: '$entityType $id has empty nameNp',
          );
          expect(
            devanagariPattern.hasMatch(nameNp),
            isTrue,
            reason:
                '$entityType $id nameNp "$nameNp" does not contain Devanagari characters',
          );
        }

        for (final p in NepalAddress.provinces) {
          checkNames('Province', p.id, p.nameEn, p.nameNp);
        }
        for (final d in NepalAddress.districts) {
          checkNames('District', d.id, d.nameEn, d.nameNp);
        }
        for (final l in NepalAddress.localLevels) {
          checkNames('LocalLevel', l.id, l.nameEn, l.nameNp);
        }
      },
    );

    test(
      'aliases contain no empty strings and no duplicates (case-insensitive) per record',
      () {
        void checkAliases(String entityType, int id, List<String> aliases) {
          final seen = <String>{};
          for (final alias in aliases) {
            expect(
              alias.trim().isNotEmpty,
              isTrue,
              reason: '$entityType $id contains an empty alias string',
            );
            final lower = alias.trim().toLowerCase();
            expect(
              seen.add(lower),
              isTrue,
              reason:
                  '$entityType $id has duplicate alias "$alias" (case-insensitive)',
            );
          }
        }

        for (final p in NepalAddress.provinces) {
          checkAliases('Province', p.id, p.aliases);
        }
        for (final d in NepalAddress.districts) {
          checkAliases('District', d.id, d.aliases);
        }
        for (final l in NepalAddress.localLevels) {
          checkAliases('LocalLevel', l.id, l.aliases);
        }
      },
    );

    test('DataInfo has sources, releaseDate and lastReviewed', () {
      final info = NepalAddress.dataInfo;
      expect(info.sources, isNotEmpty);
      for (final source in info.sources) {
        expect(source.name.trim().isNotEmpty, isTrue);
        expect(source.url.trim().isNotEmpty, isTrue);
        expect(source.license.trim().isNotEmpty, isTrue);
      }
      expect(info.releaseDate.trim().isNotEmpty, isTrue);
      expect(info.lastReviewed.trim().isNotEmpty, isTrue);
    });

    test(
      'no nameNp or Nepali alias in embedded data contains decomposed vowel signs "ा"+"े", "ा"+"ै", "ा"+"ॅ", or BOM',
      () {
        final forbiddenPattern = RegExp(
          '\u093E\u0947|\u093E\u0948|\u093E\u0945|\uFEFF',
        );

        void checkNoForbidden(
          String entityType,
          int id,
          String field,
          String text,
        ) {
          expect(
            forbiddenPattern.hasMatch(text),
            isFalse,
            reason:
                '$entityType $id $field contains forbidden sequence: "$text"',
          );
        }

        for (final p in NepalAddress.provinces) {
          checkNoForbidden('Province', p.id, 'nameNp', p.nameNp);
          for (final a in p.aliases) {
            checkNoForbidden('Province', p.id, 'alias', a);
          }
        }

        for (final d in NepalAddress.districts) {
          checkNoForbidden('District', d.id, 'nameNp', d.nameNp);
          for (final a in d.aliases) {
            checkNoForbidden('District', d.id, 'alias', a);
          }
        }

        for (final l in NepalAddress.localLevels) {
          checkNoForbidden('LocalLevel', l.id, 'nameNp', l.nameNp);
          for (final a in l.aliases) {
            checkNoForbidden('LocalLevel', l.id, 'alias', a);
          }
        }
      },
    );

    test(
      'records 243, 248, and 693 retain joiners in nameNp and have joiner-free aliases',
      () {
        final l243 = NepalAddress.getLocalLevelById(243)!;
        expect(l243.nameNp.contains('\u200C'), isTrue);
        expect(l243.aliases.contains('हनुमाननगर कङ्कालिनी'), isTrue);

        final l248 = NepalAddress.getLocalLevelById(248)!;
        expect(l248.nameNp.contains('\u200D'), isTrue);
        expect(l248.aliases.contains('सुरुङ्गा'), isTrue);

        final l693 = NepalAddress.getLocalLevelById(693)!;
        expect(l693.nameNp.contains('\u200D'), isTrue);
        expect(l693.aliases.contains('जगन्नाथ'), isTrue);
      },
    );

    test('the stored nameNp values match canonicalized/overridden values', () {
      // District 27 (Kathmandu) retains chandrabindu (\u0901) in stored nameNp
      final ktmDistrict = NepalAddress.getDistrictById(27)!;
      expect(ktmDistrict.nameNp, equals('काठमाडौँ'));
      expect(ktmDistrict.nameNp.contains('\u0901'), isTrue);

      // LocalLevel 307 (Kathmandu) uses overridden official spelling काठमाडौँ
      // and retains काठमाण्डौं as an alias
      final ktmLocalLevel = NepalAddress.getLocalLevelById(307)!;
      expect(ktmLocalLevel.nameNp, equals('काठमाडौँ'));
      expect(ktmLocalLevel.nameNp.contains('\u0901'), isTrue);
      expect(ktmLocalLevel.aliases, contains('काठमाण्डौं'));

      // Stored data matches canonicalizeNepali (not search normalized)
      for (final p in NepalAddress.provinces) {
        expect(p.nameNp, equals(canonicalizeNepali(p.nameNp)));
      }
      for (final d in NepalAddress.districts) {
        expect(d.nameNp, equals(canonicalizeNepali(d.nameNp)));
      }
      for (final l in NepalAddress.localLevels) {
        expect(l.nameNp, equals(canonicalizeNepali(l.nameNp)));
      }
    });

    test('no alias in the embedded data ends with " उप"', () {
      for (final p in NepalAddress.provinces) {
        for (final a in p.aliases) {
          expect(
            a.endsWith(' उप'),
            isFalse,
            reason: 'Province ${p.id} alias ends with " उप": $a',
          );
        }
      }
      for (final d in NepalAddress.districts) {
        for (final a in d.aliases) {
          expect(
            a.endsWith(' उप'),
            isFalse,
            reason: 'District ${d.id} alias ends with " उप": $a',
          );
        }
      }
      for (final l in NepalAddress.localLevels) {
        for (final a in l.aliases) {
          expect(
            a.endsWith(' उप'),
            isFalse,
            reason: 'Local level ${l.id} alias ends with " उप": $a',
          );
        }
      }
    });

    test(
      'local levels sharing English name with their district share normalized Nepali name',
      () {
        // unverified spelling variants; see VERIFICATION.md
        const allowList = <int>{18, 208, 550};
        final suffixPattern = RegExp(
          r'\s*(महानगरपालिका|उपमहानगरपालिका|नगरपालिका|गाउँपालिका)$',
        );

        String stripAndNormalize(String nameNp) {
          final stripped = nameNp.replaceFirst(suffixPattern, '').trim();
          return normalizeNepaliForSearch(stripped);
        }

        final mismatches = <String>[];
        for (final ll in NepalAddress.localLevels) {
          final district = NepalAddress.getDistrictById(ll.districtId)!;
          if (ll.nameEn == district.nameEn) {
            final llNorm = stripAndNormalize(ll.nameNp);
            final distNorm = stripAndNormalize(district.nameNp);
            if (llNorm != distNorm) {
              final msg =
                  'LocalLevel ${ll.id} (${ll.nameEn}) nameNp="${ll.nameNp}" '
                  'differs from District ${district.id} nameNp="${district.nameNp}"';
              print(msg);
              if (!allowList.contains(ll.id)) {
                mismatches.add(msg);
              }
            }
          }
        }

        expect(mismatches, isEmpty, reason: mismatches.join('\n'));
      },
    );
  });
}
