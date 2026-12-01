import 'package:nepal_address/nepal_address.dart';
import 'package:test/test.dart';

void main() {
  group('NepalAddress.search - English exact and partial', () {
    test('exact match on English names', () {
      final results = NepalAddress.search('Koshi Province');
      expect(results, isNotEmpty);
      expect(results.first.matchType, equals(MatchType.exact));
      expect(results.first.asProvince?.nameEn, equals('Koshi Province'));

      final ktm = NepalAddress.search('Kathmandu');
      expect(ktm, isNotEmpty);
      expect(ktm.first.matchType, equals(MatchType.exact));
      expect(ktm.first.asDistrict?.nameEn, equals('Kathmandu'));
      expect(ktm.any((r) => r.asLocalLevel?.nameEn == 'Kathmandu'), isTrue);
    });

    test('prefix match', () {
      final results = NepalAddress.search('Kath');
      expect(results, isNotEmpty);
      expect(results.any((r) => r.matchedText == 'Kathmandu'), isTrue);
      expect(results.first.matchType, equals(MatchType.prefix));
    });

    test('word prefix match', () {
      final results = NepalAddress.search('Thapa');
      expect(results, isNotEmpty);
      final wordPrefixMatches = results
          .where((r) => r.matchType == MatchType.wordPrefix)
          .toList();
      expect(wordPrefixMatches, isNotEmpty);
      expect(
        wordPrefixMatches.any((r) => r.asLocalLevel?.nameEn == 'Bhimsen Thapa'),
        isTrue,
      );
    });

    test('contains match', () {
      final results = NepalAddress.search('danan');
      expect(results, isNotEmpty);
      expect(results.first.asLocalLevel?.nameEn, equals('Shadanand'));
      expect(results.first.matchType, equals(MatchType.contains));
    });
  });

  group('NepalAddress.search - Nepali exact and partial', () {
    test('exact match on Nepali names', () {
      final results = NepalAddress.search('भोजपुर');
      expect(results, isNotEmpty);
      expect(results.first.matchType, equals(MatchType.exact));
      expect(results.first.asDistrict?.nameNp, equals('भोजपुर'));
    });

    test('partial match on Nepali names', () {
      final results = NepalAddress.search('भोज');
      expect(results, isNotEmpty);
      expect(results.first.matchType, equals(MatchType.prefix));
      expect(results.any((r) => r.asDistrict?.nameNp == 'भोजपुर'), isTrue);
    });

    test('searching "कङ्कालिनी" finds local level 243', () {
      final results = NepalAddress.search('कङ्कालिनी');
      expect(results, isNotEmpty);
      expect(results.any((r) => r.asLocalLevel?.id == 243), isTrue);

      final withJoiner = NepalAddress.search('कङ्\u200Cकालिनी');
      expect(withJoiner, isNotEmpty);
      expect(withJoiner.any((r) => r.asLocalLevel?.id == 243), isTrue);
    });

    test('querying "कोशी" and old "काेशी" form both find Koshi Province', () {
      final resComposed = NepalAddress.search('कोशी');
      expect(resComposed, isNotEmpty);
      expect(
        resComposed.any((r) => r.asProvince?.nameEn == 'Koshi Province'),
        isTrue,
      );

      // Old decomposed form with "ा" + "े"
      final resDecomposed = NepalAddress.search('काेशी');
      expect(resDecomposed, isNotEmpty);
      expect(
        resDecomposed.any((r) => r.asProvince?.nameEn == 'Koshi Province'),
        isTrue,
      );

      // Full province name search matches exact on both spellings
      final fullComposed = NepalAddress.search('कोशी प्रदेश');
      final fullDecomposed = NepalAddress.search('काेशी प्रदेश');
      expect(fullComposed.first.asProvince?.nameEn, equals('Koshi Province'));
      expect(fullComposed.first.matchType, equals(MatchType.exact));
      expect(fullDecomposed.first.asProvince?.nameEn, equals('Koshi Province'));
      expect(fullDecomposed.first.matchType, equals(MatchType.exact));
    });

    test(
      'searching "काठमाडौँ" and "काठमाडौं" both return Kathmandu Metropolitan City as the first local level result',
      () {
        final resChandrabindu = NepalAddress.search('काठमाडौँ');
        final resAnusvara = NepalAddress.search('काठमाडौं');

        final localChandrabindu = resChandrabindu
            .where((r) => r.level == SearchLevel.localLevel)
            .firstOrNull;
        final localAnusvara = resAnusvara
            .where((r) => r.level == SearchLevel.localLevel)
            .firstOrNull;

        expect(localChandrabindu, isNotNull);
        expect(localChandrabindu!.asLocalLevel?.nameEn, equals('Kathmandu'));
        expect(
          localChandrabindu.asLocalLevel?.type,
          equals(LocalLevelType.metropolitanCity),
        );

        expect(localAnusvara, isNotNull);
        expect(localAnusvara!.asLocalLevel?.nameEn, equals('Kathmandu'));
        expect(
          localAnusvara.asLocalLevel?.type,
          equals(LocalLevelType.metropolitanCity),
        );

        // Also when filtered by SearchLevel.localLevel
        final resLevelChandrabindu = NepalAddress.search(
          'काठमाडौँ',
          levels: {SearchLevel.localLevel},
        );
        final resLevelAnusvara = NepalAddress.search(
          'काठमाडौं',
          levels: {SearchLevel.localLevel},
        );
        expect(
          resLevelChandrabindu.first.asLocalLevel?.nameEn,
          equals('Kathmandu'),
        );
        expect(
          resLevelChandrabindu.first.asLocalLevel?.type,
          equals(LocalLevelType.metropolitanCity),
        );
        expect(
          resLevelAnusvara.first.asLocalLevel?.nameEn,
          equals('Kathmandu'),
        );
        expect(
          resLevelAnusvara.first.asLocalLevel?.type,
          equals(LocalLevelType.metropolitanCity),
        );
      },
    );

    test(
      'searching "काठमाण्डौं", "काठमाडौं" and "काठमाडौँ" returns local level 307 with matchType exact, and stored nameNp of 307 is काठमाडौँ',
      () {
        final ll307 = NepalAddress.getLocalLevelById(307);
        expect(ll307, isNotNull);
        expect(ll307!.nameNp, equals('काठमाडौँ'));
        expect(ll307.nameEn, equals('Kathmandu'));
        expect(ll307.type, equals(LocalLevelType.metropolitanCity));
        expect(ll307.aliases, contains('काठमाण्डौं'));
        expect(ll307.aliases, contains('काठमाडौं'));
        expect(ll307.aliases, contains('Kathmandu'));

        for (final query in ['काठमाण्डौं', 'काठमाडौं', 'काठमाडौँ']) {
          final results = NepalAddress.search(query);
          final match307 = results
              .where(
                (r) =>
                    r.level == SearchLevel.localLevel &&
                    r.asLocalLevel?.id == 307,
              )
              .firstOrNull;
          expect(match307, isNotNull, reason: 'Query "$query" should find 307');
          expect(match307!.matchType, equals(MatchType.exact));
          expect(match307.score, greaterThan(0.9));
        }

        // Searching "Kathmandu" returns it as an exact match too
        final resEn = NepalAddress.search('Kathmandu');
        final match307En = resEn
            .where(
              (r) =>
                  r.level == SearchLevel.localLevel &&
                  r.asLocalLevel?.id == 307,
            )
            .firstOrNull;
        expect(match307En, isNotNull);
        expect(match307En!.matchType, equals(MatchType.exact));
        expect(match307En.score, equals(1.0));
      },
    );
  });

  group('NepalAddress.search - Aliases', () {
    test('Province No. 1 finds Koshi Province', () {
      final results = NepalAddress.search('Province No. 1');
      expect(results, isNotEmpty);
      expect(results.first.asProvince?.id, equals(1));
      expect(results.first.asProvince?.nameEn, equals('Koshi Province'));
      expect(results.first.matchedText, equals('Province No. 1'));
    });

    test('Pokhara Lekhnath finds Pokhara', () {
      final results = NepalAddress.search('Pokhara Lekhnath');
      expect(results, isNotEmpty);
      expect(results.first.asLocalLevel?.nameEn, equals('Pokhara'));
    });

    test('Pachthar (old typo alias) finds Panchthar', () {
      final results = NepalAddress.search('Pachthar');
      expect(results, isNotEmpty);
      final district = results.first.asDistrict;
      expect(district, isNotNull);
      expect(district!.nameEn, equals('Panchthar'));
      expect(results.first.matchedText, equals('Pachthar'));
      expect(results.first.fullPathEn, equals('Panchthar, Koshi Province'));
    });

    test('each manual alias returns its local level with matchType exact', () {
      const aliasChecks = [
        {'alias': 'Patan', 'id': 331},
        {'alias': 'पाटन', 'id': 331},
        {'alias': 'Birganj', 'id': 138},
        {'alias': 'वीरगंज', 'id': 138},
        {'alias': 'वीरगञ्ज', 'id': 138},
        {'alias': 'Nepalganj', 'id': 571},
        {'alias': 'Hetaunda', 'id': 337},
        {'alias': 'Jitpur Simra', 'id': 153},
        {'alias': 'इटहरी', 'id': 107},
        {'alias': 'तुलसीपुर', 'id': 540},
      ];

      for (final check in aliasChecks) {
        final alias = check['alias'] as String;
        final expectedId = check['id'] as int;
        final results = NepalAddress.search(alias);
        final match = results
            .where(
              (r) =>
                  r.level == SearchLevel.localLevel &&
                  r.asLocalLevel?.id == expectedId,
            )
            .firstOrNull;

        expect(
          match,
          isNotNull,
          reason: 'Alias "$alias" should match local level $expectedId',
        );
        expect(
          match!.matchType,
          equals(MatchType.exact),
          reason: 'Alias "$alias" should match with exact',
        );
        expect(match.score, greaterThan(0.9));
      }
    });

    test(
      '"Patan" returns both Lalitpur (331) and the Baitadi Patan municipality, each with its full path, and prints their order',
      () {
        final results = NepalAddress.search('Patan');
        final localMatches = results
            .where((r) => r.level == SearchLevel.localLevel)
            .toList();

        final lalitpurMatch = localMatches
            .where((r) => r.asLocalLevel?.id == 331)
            .firstOrNull;
        final baitadiPatanMatch = localMatches
            .where((r) => r.asLocalLevel?.id == 697)
            .firstOrNull;

        expect(lalitpurMatch, isNotNull);
        expect(lalitpurMatch!.matchType, equals(MatchType.exact));
        expect(
          lalitpurMatch.fullPathEn,
          equals('Lalitpur, Lalitpur, Bagmati Province'),
        );
        expect(lalitpurMatch.isAlias, isTrue);

        expect(baitadiPatanMatch, isNotNull);
        expect(baitadiPatanMatch!.matchType, equals(MatchType.exact));
        expect(
          baitadiPatanMatch.fullPathEn,
          equals('Patan, Baitadi, Sudurpaschim Province'),
        );
        expect(baitadiPatanMatch.isAlias, isFalse);

        // Patan (Baitadi, 697) is first, Lalitpur (331) second
        expect(localMatches[0].asLocalLevel?.id, equals(697));
        expect(localMatches[1].asLocalLevel?.id, equals(331));

        print('=== Patan search results order ===');
        for (var i = 0; i < localMatches.length; i++) {
          final r = localMatches[i];
          print(
            '${i + 1}. [${r.asLocalLevel?.id}] ${r.fullPathEn} (score: ${r.score.toStringAsFixed(2)}, match: ${r.matchType.name}, isAlias: ${r.isAlias})',
          );
        }
      },
    );

    test('a primary-name exact match outranks an alias exact match', () {
      // Query "Byas" matches:
      // - Byas (470) in Tanahun via primary nameEn ("Byas")
      // - Vyans (673) in Darchula via alias ("Byas")
      final results = NepalAddress.search('Byas');
      final localMatches = results
          .where((r) => r.level == SearchLevel.localLevel)
          .toList();

      final primaryMatch = localMatches
          .where((r) => r.asLocalLevel?.id == 470)
          .firstOrNull;
      final aliasMatch = localMatches
          .where((r) => r.asLocalLevel?.id == 673)
          .firstOrNull;

      expect(primaryMatch, isNotNull);
      expect(primaryMatch!.isPrimaryName, isTrue);
      expect(primaryMatch.matchType, equals(MatchType.exact));

      expect(aliasMatch, isNotNull);
      expect(aliasMatch!.isAlias, isTrue);
      expect(aliasMatch.matchType, equals(MatchType.exact));

      // Primary name match (Byas 470) outranks alias match (Vyans 673)
      final primaryIndex = localMatches.indexOf(primaryMatch);
      final aliasIndex = localMatches.indexOf(aliasMatch);
      expect(primaryIndex, lessThan(aliasIndex));
      expect(localMatches.first.asLocalLevel?.id, equals(470));
    });

    test('stored names of manual alias local levels are unchanged', () {
      const expectedStored = [
        {'id': 307, 'nameEn': 'Kathmandu', 'nameNp': 'काठमाडौँ'},
        {'id': 331, 'nameEn': 'Lalitpur', 'nameNp': 'ललितपुर'},
        {'id': 138, 'nameEn': 'Birgunj', 'nameNp': 'बिरगंज'},
        {'id': 571, 'nameEn': 'Nepalgunj', 'nameNp': 'नेपालगंज'},
        {'id': 337, 'nameEn': 'Hetauda', 'nameNp': 'हेटौडा'},
        {'id': 153, 'nameEn': 'Jitpur Simara', 'nameNp': 'जीतपुर सिमरा'},
        {'id': 107, 'nameEn': 'Itahari', 'nameNp': 'ईटहरी'},
        {'id': 540, 'nameEn': 'Tulsipur', 'nameNp': 'तुल्सीपुर'},
      ];

      for (final check in expectedStored) {
        final id = check['id'] as int;
        final localLevel = NepalAddress.getLocalLevelById(id);
        expect(localLevel, isNotNull);
        expect(
          localLevel!.nameEn,
          equals(check['nameEn']),
          reason: 'Local level $id nameEn should remain unchanged',
        );
        expect(
          localLevel.nameNp,
          equals(check['nameNp']),
          reason: 'Local level $id nameNp should remain unchanged',
        );
      }
    });

    test(
      'unverified spelling aliases return their entities with matchType exact, and Ilam queries match both district and local level',
      () {
        final aliasChecks = <({SearchLevel level, int id, String query})>[
          (level: SearchLevel.localLevel, id: 18, query: 'इलाम'),
          (level: SearchLevel.localLevel, id: 208, query: 'सिराहा'),
          (level: SearchLevel.localLevel, id: 550, query: 'प्युठान'),
          (level: SearchLevel.district, id: 3, query: 'ईलाम'),
          (level: SearchLevel.district, id: 19, query: 'सिरहा'),
          (level: SearchLevel.district, id: 54, query: 'प्यूठान'),
        ];

        for (final c in aliasChecks) {
          final results = NepalAddress.search(c.query);
          final match = results.where((r) {
            if (r.level != c.level) return false;
            return c.level == SearchLevel.district
                ? r.asDistrict?.id == c.id
                : r.asLocalLevel?.id == c.id;
          }).firstOrNull;
          expect(
            match,
            isNotNull,
            reason: 'Query "${c.query}" should find ${c.level.name} ${c.id}',
          );
          expect(match!.matchType, equals(MatchType.exact));
        }

        for (final ilamQuery in ['इलाम', 'ईलाम']) {
          final results = NepalAddress.search(ilamQuery);
          final distMatch = results
              .where(
                (r) => r.level == SearchLevel.district && r.asDistrict?.id == 3,
              )
              .firstOrNull;
          final llMatch = results
              .where(
                (r) =>
                    r.level == SearchLevel.localLevel &&
                    r.asLocalLevel?.id == 18,
              )
              .firstOrNull;
          expect(distMatch, isNotNull);
          expect(distMatch!.matchType, equals(MatchType.exact));
          expect(llMatch, isNotNull);
          expect(llMatch!.matchType, equals(MatchType.exact));
        }
      },
    );

    test(
      'searching "उप" does not return sub-metropolitan cities as exact or prefix matches, and original nameNp values are unchanged',
      () {
        final subMetroIds = NepalAddress.localLevels
            .where((l) => l.type == LocalLevelType.subMetropolitanCity)
            .map((l) => l.id)
            .toSet();

        final results = NepalAddress.search('उप');
        for (final r in results) {
          if (r.level == SearchLevel.localLevel &&
              subMetroIds.contains(r.asLocalLevel?.id)) {
            expect(
              r.matchType != MatchType.exact && r.matchType != MatchType.prefix,
              isTrue,
              reason:
                  'Sub-metropolitan city ${r.asLocalLevel?.nameEn} (${r.asLocalLevel?.id}) matched with ${r.matchType.name}',
            );
          }
        }

        // Original nameNp values of all 11 sub-metropolitan cities are unchanged
        const expectedSubMetroNames = {
          107: 'ईटहरी',
          108: 'धरान',
          152: 'कलैया',
          153: 'जीतपुर सिमरा',
          223: 'जनकपुरधाम',
          337: 'हेटौडा',
          495: 'बुटवल',
          539: 'घोराही',
          540: 'तुल्सीपुर',
          571: 'नेपालगंज',
          753: 'धनगढी',
        };

        for (final entry in expectedSubMetroNames.entries) {
          final ll = NepalAddress.getLocalLevelById(entry.key);
          expect(ll, isNotNull);
          expect(
            ll!.nameNp,
            equals(entry.value),
            reason: 'Local level ${entry.key} nameNp should be ${entry.value}',
          );
        }
      },
    );
  });

  group('NepalAddress.search - Romanized variants & phonetic matching', () {
    test(
      'Katmandu, Kathmandu and Kathmandu Metropolitan City all match Kathmandu',
      () {
        final res1 = NepalAddress.search('Katmandu');
        final res2 = NepalAddress.search('Kathmandu');
        final res3 = NepalAddress.search('Kathmandu Metropolitan City');

        expect(res1, isNotEmpty);
        expect(res2, isNotEmpty);
        expect(res3, isNotEmpty);

        expect(res1.any((r) => r.matchedText == 'Kathmandu'), isTrue);
        expect(res2.any((r) => r.matchedText == 'Kathmandu'), isTrue);
        expect(res3.any((r) => r.matchedText == 'Kathmandu'), isTrue);

        expect(res1.first.matchType, equals(MatchType.exact));
        expect(res2.first.matchType, equals(MatchType.exact));
        expect(res3.first.matchType, equals(MatchType.exact));
      },
    );
  });

  group('NepalAddress.search - Type words and suffixes', () {
    test('strips English type words from search comparison', () {
      final results = NepalAddress.search('Bhojpur Municipality');
      expect(results, isNotEmpty);
      expect(results.any((r) => r.asLocalLevel?.nameEn == 'Bhojpur'), isTrue);

      final hatu = NepalAddress.search('Hatuwagadhi Rural Municipality');
      expect(hatu, isNotEmpty);
      expect(hatu.first.asLocalLevel?.nameEn, equals('Hatuwagadhi'));
    });

    test('strips Nepali type suffixes from search comparison', () {
      final results = NepalAddress.search('काठमाडौं महानगरपालिका');
      expect(results, isNotEmpty);
      expect(results.any((r) => r.matchedText.contains('काठ')), isTrue);
    });
  });

  group('NepalAddress.search - Scope filters', () {
    test('filters results by provinceId', () {
      // Bhojpur is in province 1
      final p1Results = NepalAddress.search(
        'Bhojpur',
        scope: const SearchScope(provinceId: 1),
      );
      expect(p1Results, isNotEmpty);
      expect(p1Results.any((r) => r.asDistrict?.nameEn == 'Bhojpur'), isTrue);

      final p2Results = NepalAddress.search(
        'Bhojpur',
        scope: const SearchScope(provinceId: 2),
      );
      expect(p2Results.any((r) => r.matchedText == 'Bhojpur'), isFalse);
    });

    test('filters results by districtId', () {
      // Shadanand is in Bhojpur (districtId: 1)
      final d1Results = NepalAddress.search(
        'Shadanand',
        scope: const SearchScope(districtId: 1),
      );
      expect(d1Results, isNotEmpty);
      expect(d1Results.first.asLocalLevel?.nameEn, equals('Shadanand'));

      final d2Results = NepalAddress.search(
        'Shadanand',
        scope: const SearchScope(districtId: 2),
      );
      expect(d2Results, isEmpty);
    });
  });

  group('NepalAddress.search - Levels filter', () {
    test('filters results by administrative level', () {
      final districtOnly = NepalAddress.search(
        'Bhojpur',
        levels: {SearchLevel.district},
      );
      expect(districtOnly, isNotEmpty);
      expect(
        districtOnly.every((r) => r.level == SearchLevel.district),
        isTrue,
      );
      expect(districtOnly.first.asDistrict?.nameEn, equals('Bhojpur'));

      final localLevelOnly = NepalAddress.search(
        'Bhojpur',
        levels: {SearchLevel.localLevel},
      );
      expect(localLevelOnly, isNotEmpty);
      expect(
        localLevelOnly.every((r) => r.level == SearchLevel.localLevel),
        isTrue,
      );
      expect(localLevelOnly.first.asLocalLevel?.nameEn, equals('Bhojpur'));

      final provinceOnly = NepalAddress.search(
        'Koshi',
        levels: {SearchLevel.province},
      );
      expect(
        provinceOnly.every((r) => r.level == SearchLevel.province),
        isTrue,
      );
    });
  });

  group('NepalAddress.search - Edge cases, limit & de-duplication', () {
    test('empty and whitespace-only queries return empty list', () {
      expect(NepalAddress.search(''), isEmpty);
      expect(NepalAddress.search('   '), isEmpty);
      expect(NepalAddress.search('\t\n  '), isEmpty);
    });

    test('respects limit', () {
      final results = NepalAddress.search('a', limit: 5);
      expect(results.length, equals(5));
    });

    test('de-duplicates items so best match per item is returned', () {
      final results = NepalAddress.search('Koshi Province');
      final seenKeys = <String>{};
      for (final r in results) {
        final key = '${r.level.name}_${r.matchedText}';
        expect(seenKeys.add(key), isTrue);
      }
    });

    test('ranking order: exact before partial, and higher level first', () {
      final results = NepalAddress.search('Bhojpur');
      expect(results.length, greaterThanOrEqualTo(2));

      // Both District Bhojpur and LocalLevel Bhojpur match exactly
      expect(results[0].matchType, equals(MatchType.exact));
      expect(results[1].matchType, equals(MatchType.exact));

      // Higher level (district) ranks before lower level (localLevel)
      expect(results[0].level, equals(SearchLevel.district));
      expect(results[1].level, equals(SearchLevel.localLevel));
    });

    test('full paths formatted for both languages', () {
      final results = NepalAddress.search('Shadanand');
      expect(results, isNotEmpty);
      final r = results.first;
      expect(r.fullPathEn, equals('Shadanand, Bhojpur, Koshi Province'));
      expect(r.fullPathNp, equals('षडानन्द, भोजपुर, कोशी प्रदेश'));
    });
  });
}
