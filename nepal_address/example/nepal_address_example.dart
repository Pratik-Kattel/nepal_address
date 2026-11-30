/// Administrative address data, search, and formatting for Nepal.
///
/// Demonstrates dataset metadata, administrative hierarchy queries,
/// search (English, Nepali, Romanized, scoped), and address formatting.
///
/// Run this example:
///   dart run example/nepal_address_example.dart
library;

import 'package:nepal_address/nepal_address.dart';

void main() {
  // 1. Dataset info
  print('Release date: ${NepalAddress.dataInfo.releaseDate}');
  // Sample: Release date: 2026-11-30

  print(
    'Counts: ${NepalAddress.provinces.length} provinces, '
    '${NepalAddress.districts.length} districts, '
    '${NepalAddress.localLevels.length} local levels, '
    '${NepalAddress.wards.length} wards',
  );
  // Sample: Counts: 7 provinces, 77 districts, 753 local levels, 6743 wards

  // 2. Hierarchy queries
  final province = NepalAddress.getProvinceById(1)!;
  print('Province: ${province.nameEn} (${province.nameNp})');
  // Sample: Province: Koshi Province (कोशी प्रदेश)

  final districts = NepalAddress.getDistrictsByProvinceId(province.id);
  final districtNames = districts.take(3).map((d) => d.nameEn).join(', ');
  print('Districts in ${province.nameEn}: $districtNames...');
  // Sample: Districts in Koshi Province: Bhojpur, Dhankuta, Ilam...

  final district = districts.first;
  final localLevels = NepalAddress.getLocalLevelsByDistrictId(district.id);
  final localNames = localLevels
      .take(3)
      .map((l) => '${l.nameEn} (${l.nameNp})')
      .join(', ');
  print('Local levels in ${district.nameEn}: $localNames...');
  // Sample: Local levels in Bhojpur: Shadanand (षडानन्द), Bhojpur (भोजपुर), Hatuwagadhi (हतुवागढी)...

  final localLevel = localLevels.first;
  final wards = NepalAddress.getWardsByLocalLevelId(localLevel.id);
  final wardNames = wards.take(3).map((w) => 'Ward ${w.number}').join(', ');
  print('Wards in ${localLevel.nameEn}: $wardNames... (${wards.length} total)');
  // Sample: Wards in Shadanand: Ward 1, Ward 2, Ward 3... (14 total)

  // 3. Search (English, Nepali, Romanized, scoped)
  final enResults = NepalAddress.search('Kathmandu', limit: 3);
  final enPaths = enResults.take(3).map((r) => r.fullPathEn).join(' | ');
  print('English search: $enPaths');
  // Sample: English search: Kathmandu, Bagmati Province | Kathmandu, Kathmandu, Bagmati Province

  final npResults = NepalAddress.search('काठमाडौँ', limit: 3);
  final npPaths = npResults.take(3).map((r) => r.fullPathNp).join(' | ');
  print('Nepali search: $npPaths');
  // Sample: Nepali search: काठमाडौँ, बाग्मती प्रदेश | काठमाण्डौं, काठमाडौँ, बाग्मती प्रदेश

  final romResults = NepalAddress.search('Katmandu', limit: 3);
  final romPaths = romResults.take(3).map((r) => r.fullPathEn).join(' | ');
  print('Romanized search: $romPaths');
  // Sample: Romanized search: Kathmandu, Bagmati Province | Kathmandu, Kathmandu, Bagmati Province

  final scopedResults = NepalAddress.search(
    'Patan',
    scope: const SearchScope(provinceId: 3),
    limit: 3,
  );
  final scopedPaths = scopedResults
      .take(3)
      .map((r) => r.fullPathEn)
      .join(' | ');
  print('Scoped search: $scopedPaths');
  // Sample: Scoped search: Lalitpur, Lalitpur, Bagmati Province | Tinpatan, Sindhuli, Bagmati Province

  // 4. SelectedAddress formatting and JSON
  final address = SelectedAddress.fromEntities(
    province: province,
    district: district,
    localLevel: localLevel,
    wardNumber: 3,
  );

  print('English: ${address.en}');
  // Sample: English: Ward 3, Shadanand, Bhojpur, Koshi Province

  print('Nepali: ${address.np}');
  // Sample: Nepali: वडा नं. ३, षडानन्द, भोजपुर, कोशी प्रदेश

  print('Bilingual: ${address.bilingual}');
  // Sample: Bilingual: Ward 3 (वडा नं. ३), Shadanand (षडानन्द), Bhojpur (भोजपुर), Koshi Province (कोशी प्रदेश)

  final json = address.toJson();
  print('JSON map: $json');
  // Sample: JSON map: {provinceId: 1, districtId: 1, localLevelId: 1, wardNumber: 3, provinceEn: Koshi Province, provinceNp: कोशी प्रदेश, districtEn: Bhojpur, districtNp: भोजपुर, localLevelEn: Shadanand, localLevelNp: षडानन्द}

  final restored = SelectedAddress.fromJson(json);
  print('Restored: ${restored.en}');
  // Sample: Restored: Ward 3, Shadanand, Bhojpur, Koshi Province
}
