import 'package:nepal_address/nepal_address.dart';
import 'package:test/test.dart';

void main() {
  group('Province model', () {
    test('serialization roundtrip & equality', () {
      const province = Province(
        id: 1,
        nameEn: 'Koshi Province',
        nameNp: 'काेशी प्रदेश',
        aliases: ['Province No. 1', 'Province 1'],
      );

      final json = province.toJson();
      final parsed = Province.fromJson(json);

      expect(parsed, equals(province));
      expect(parsed.hashCode, equals(province.hashCode));
      expect(parsed.toString(), contains('Koshi Province'));
    });
  });

  group('District model', () {
    test('serialization roundtrip & equality', () {
      const district = District(
        id: 1,
        nameEn: 'Bhojpur',
        nameNp: 'भोजपुर',
        provinceId: 1,
        aliases: ['Bhojpur District'],
      );

      final json = district.toJson();
      final parsed = District.fromJson(json);

      expect(parsed, equals(district));
      expect(parsed.hashCode, equals(district.hashCode));
      expect(parsed.toString(), contains('Bhojpur'));
    });
  });

  group('LocalLevelType enum', () {
    test('parses and serializes all values', () {
      for (final type in LocalLevelType.values) {
        expect(LocalLevelType.fromJson(type.value), equals(type));
        expect(type.toJson(), equals(type.value));
        expect(type.nameEn.isNotEmpty, isTrue);
        expect(type.nameNp.isNotEmpty, isTrue);
      }
    });

    test('throws ArgumentError on invalid value', () {
      expect(() => LocalLevelType.fromJson('invalidType'), throwsArgumentError);
    });
  });

  group('LocalLevel model', () {
    test('serialization roundtrip & equality', () {
      const localLevel = LocalLevel(
        id: 1,
        nameEn: 'Shadanand',
        nameNp: 'षडानन्द',
        districtId: 1,
        provinceId: 1,
        type: LocalLevelType.municipality,
        wardCount: 14,
        aliases: ['Shadananda'],
      );

      final json = localLevel.toJson();
      final parsed = LocalLevel.fromJson(json);

      expect(parsed, equals(localLevel));
      expect(parsed.hashCode, equals(localLevel.hashCode));
      expect(parsed.toString(), contains('Shadanand'));
    });
  });

  group('Ward model', () {
    test('serialization roundtrip & equality', () {
      const ward = Ward(id: 101, number: 1, localLevelId: 1);

      final json = ward.toJson();
      final parsed = Ward.fromJson(json);

      expect(parsed, equals(ward));
      expect(parsed.hashCode, equals(ward.hashCode));
      expect(parsed.toString(), contains('101'));
    });
  });

  group('DataInfo model', () {
    test('serialization roundtrip & equality', () {
      const info = DataInfo(
        sources: [
          DataSource(
            name: 'sagautam5/local-states-nepal',
            url: 'https://github.com/sagautam5/local-states-nepal',
            downloadDate: '2026-11-30',
            license: 'MIT, Copyright (c) 2020 Sagar Gautam',
            contents: 'Structured dataset about local states in Nepal',
          ),
        ],
        releaseDate: '2026-11-30',
        lastReviewed: '2026-11-30',
        generatedAt: '2026-11-30T06:32:49.915500Z',
        verification: VerificationCounts(
          totalLocalLevels: 753,
          unverifiedConflicts: 12,
          pendingMatches: 10,
          holdItems: 5,
        ),
      );

      final json = info.toJson();
      final parsed = DataInfo.fromJson(json);

      expect(parsed, equals(info));
      expect(parsed.hashCode, equals(info.hashCode));
      expect(parsed.sources.first.name, equals('sagautam5/local-states-nepal'));
      expect(parsed.verification.totalLocalLevels, equals(753));
    });
  });

  group('SelectedAddress model', () {
    test('formatting and getters in English, Nepali, and bilingual', () {
      const address = SelectedAddress(
        provinceId: 1,
        districtId: 1,
        localLevelId: 1,
        wardNumber: 3,
        provinceEn: 'Koshi Province',
        provinceNp: 'काेशी प्रदेश',
        districtEn: 'Bhojpur',
        districtNp: 'भोजपुर',
        localLevelEn: 'Shadanand',
        localLevelNp: 'षडानन्द',
      );

      expect(address.en, equals('Ward 3, Shadanand, Bhojpur, Koshi Province'));
      expect(address.np, equals('वडा नं. ३, षडानन्द, भोजपुर, काेशी प्रदेश'));
      expect(
        address.bilingual,
        equals(
          'Ward 3 (वडा नं. ३), Shadanand (षडानन्द), Bhojpur (भोजपुर), Koshi Province (काेशी प्रदेश)',
        ),
      );

      // Descending order test
      expect(
        address.formatted(order: AddressOrder.descending),
        equals('Koshi Province, Bhojpur, Shadanand, Ward 3'),
      );

      // Custom separator test
      expect(
        address.formatted(separator: ' - '),
        equals('Ward 3 - Shadanand - Bhojpur - Koshi Province'),
      );

      // Explicit language formatting tests
      expect(
        address.formatted(language: NepalAddressLanguage.english),
        equals('Ward 3, Shadanand, Bhojpur, Koshi Province'),
      );
      expect(
        address.formatted(language: NepalAddressLanguage.nepali),
        equals('वडा नं. ३, षडानन्द, भोजपुर, काेशी प्रदेश'),
      );
      expect(
        address.formatted(language: NepalAddressLanguage.bilingual),
        equals(
          'Ward 3 (वडा नं. ३), Shadanand (षडानन्द), Bhojpur (भोजपुर), Koshi Province (काेशी प्रदेश)',
        ),
      );
    });

    test('copyWith and fromEntities', () {
      const province = Province(id: 1, nameEn: 'Koshi', nameNp: 'काेशी');
      const district = District(
        id: 2,
        nameEn: 'Dhankuta',
        nameNp: 'धनकुटा',
        provinceId: 1,
      );

      final address = SelectedAddress.fromEntities(
        province: province,
        district: district,
      );

      expect(address.provinceId, equals(1));
      expect(address.districtId, equals(2));
      expect(address.provinceEn, equals('Koshi'));
      expect(address.districtEn, equals('Dhankuta'));

      final modified = address.copyWith(wardNumber: 5);
      expect(modified.wardNumber, equals(5));
      expect(modified.provinceId, equals(1));
    });

    test('serialization roundtrip', () {
      const address = SelectedAddress(
        provinceId: 1,
        districtId: 1,
        localLevelId: 1,
        wardNumber: 3,
        provinceEn: 'Koshi Province',
      );

      final json = address.toJson();
      final parsed = SelectedAddress.fromJson(json);

      expect(parsed, equals(address));
      expect(parsed.hashCode, equals(address.hashCode));
    });

    test('fallback when only IDs are provided', () {
      const address = SelectedAddress(provinceId: 1, wardNumber: 2);

      expect(address.en, equals('Ward 2, Province 1'));
      expect(address.np, equals('वडा नं. २, प्रदेश १'));
    });
  });

  group('Generated synchronous data', () {
    test('contains verified counts for all tiers', () {
      expect(provinces.length, equals(7));
      expect(districts.length, equals(77));
      expect(localLevels.length, equals(753));
      expect(wards.length, equals(6743));

      final totalWardsFromPalikas = localLevels.fold<int>(
        0,
        (sum, p) => sum + p.wardCount,
      );
      expect(totalWardsFromPalikas, equals(6743));

      expect(dataInfo.sources.length, equals(3));
      expect(dataInfo.verification.totalLocalLevels, equals(753));
      expect(dataInfo.verification.unverifiedConflicts, equals(12));
      expect(dataInfo.verification.pendingMatches, equals(10));
      expect(dataInfo.verification.holdItems, equals(5));
    });

    test('wardsOf generates correct wards and caches per local level id', () {
      final firstPalika = localLevels.first;
      final palikaWards = wardsOf(firstPalika);

      expect(palikaWards.length, equals(firstPalika.wardCount));
      expect(palikaWards.first.id, equals(firstPalika.id * 100 + 1));
      expect(palikaWards.first.number, equals(1));
      expect(palikaWards.first.localLevelId, equals(firstPalika.id));
      expect(
        palikaWards.last.id,
        equals(firstPalika.id * 100 + firstPalika.wardCount),
      );
      expect(palikaWards.last.number, equals(firstPalika.wardCount));

      // Test caching identity
      final cachedWards = wardsOf(firstPalika);
      expect(identical(palikaWards, cachedWards), isTrue);
    });
  });
}
