import 'dart:convert';
import 'package:nepal_address/nepal_address.dart';

void main() {
  print('=====================================================');
  print('          NEPAL ADDRESS - DART CLI EXAMPLE           ');
  print('=====================================================\n');

  // 1. Dataset Counts
  print('--- 1. Dataset Counts ---');
  print('Provinces:    ${NepalAddress.provinces.length}');
  print('Districts:    ${NepalAddress.districts.length}');
  print('Local Levels: ${NepalAddress.localLevels.length}');
  print('Total Wards:  ${NepalAddress.wards.length}\n');

  // 2. Hierarchical Queries
  print('--- 2. Hierarchical Queries ---');
  final province1 = NepalAddress.getProvinceById(1)!;
  print('Provinces: ${province1.nameEn} (${province1.nameNp})');

  final districtsInP1 = NepalAddress.getDistrictsByProvinceId(1);
  print('Districts in ${province1.nameEn} (${districtsInP1.length}):');
  print('  ${districtsInP1.map((d) => d.nameEn).take(5).join(', ')}...');

  final district1 = districtsInP1.first;
  final localLevelsInD1 = NepalAddress.getLocalLevelsByDistrictId(district1.id);
  print(
    'Local levels in ${district1.nameEn} (${district1.nameNp}) (${localLevelsInD1.length}):',
  );
  for (final ll in localLevelsInD1.take(3)) {
    print('  - ${ll.nameEn} (${ll.nameNp}) [${ll.type.nameEn}]');
  }

  final localLevel1 = localLevelsInD1.first;
  final wardsInLL1 = NepalAddress.getWardsByLocalLevelId(localLevel1.id);
  print(
    'Wards in ${localLevel1.nameEn} (${localLevel1.nameNp}) (${wardsInLL1.length} wards):',
  );
  print('  Wards: ${wardsInLL1.map((w) => 'Ward ${w.number}').join(', ')}\n');

  // 3. Search Examples
  print('--- 3. Search Examples ---');

  // English search
  print('A. English search: "Kathmandu"');
  final enResults = NepalAddress.search('Kathmandu', limit: 2);
  for (final res in enResults) {
    print(
      '  - [${res.level.name}] ${res.fullPathEn} (score: ${res.score.toStringAsFixed(2)}, match: ${res.matchType.name})',
    );
  }

  // Nepali search
  print('\nB. Nepali search: "काठमाडौँ"');
  final npResults = NepalAddress.search('काठमाडौँ', limit: 2);
  for (final res in npResults) {
    print(
      '  - [${res.level.name}] ${res.fullPathNp} (score: ${res.score.toStringAsFixed(2)}, match: ${res.matchType.name})',
    );
  }

  // Romanized phonetic search (e.g., "Katmandu" matches "Kathmandu")
  print('\nC. Romanized variant / phonetic search: "Katmandu"');
  final romanizedResults = NepalAddress.search('Katmandu', limit: 2);
  for (final res in romanizedResults) {
    print(
      '  - [${res.level.name}] ${res.fullPathEn} (score: ${res.score.toStringAsFixed(2)}, match: ${res.matchType.name})',
    );
  }

  // Scoped search (filtered by province or district)
  print('\nD. Scoped search: "Patan" inside Bagmati Province (provinceId: 3)');
  final scopedResults = NepalAddress.search(
    'Patan',
    scope: const SearchScope(provinceId: 3),
    limit: 2,
  );
  for (final res in scopedResults) {
    print(
      '  - [${res.level.name}] ${res.fullPathEn} (score: ${res.score.toStringAsFixed(2)}, match: ${res.matchType.name})',
    );
  }
  print('');

  // 4. SelectedAddress Formatting and Serialization
  print('--- 4. SelectedAddress Formatting & Serialization ---');
  final selected = SelectedAddress.fromEntities(
    province: province1,
    district: district1,
    localLevel: localLevel1,
    wardNumber: 3,
  );

  print('Formatted English:   ${selected.en}');
  print('Formatted Nepali:    ${selected.np}');
  print('Formatted Bilingual: ${selected.bilingual}');
  print(
    'Custom Formatted:    ${selected.formatted(separator: " | ", language: NepalAddressLanguage.bilingual)}',
  );

  final jsonMap = selected.toJson();
  final jsonString = jsonEncode(jsonMap);
  print('Serialized to JSON:  $jsonString');

  final restored = SelectedAddress.fromJson(
    jsonDecode(jsonString) as Map<String, dynamic>,
  );
  print('Restored from JSON matches original: ${restored == selected}\n');

  // 5. DataInfo and Verification Metrics
  print('--- 5. DataInfo & Verification Metadata ---');
  final dataInfo = NepalAddress.dataInfo;
  print('Release Date:  ${dataInfo.releaseDate}');
  print('Last Reviewed: ${dataInfo.lastReviewed}');
  print('Generated At:  ${dataInfo.generatedAt}');
  print('Upstream Sources (${dataInfo.sources.length}):');
  for (final src in dataInfo.sources) {
    print('  - ${src.name} (${src.license})');
    print('    URL: ${src.url}');
    print('    Retrieved: ${src.downloadDate}');
  }
  print('Verification Counts:');
  print('  - Total Local Levels:   ${dataInfo.verification.totalLocalLevels}');
  print(
    '  - Unverified Conflicts: ${dataInfo.verification.unverifiedConflicts}',
  );
  print('  - Pending Matches:      ${dataInfo.verification.pendingMatches}');
  print('  - Held Items:           ${dataInfo.verification.holdItems}');
  print('=====================================================');
}
