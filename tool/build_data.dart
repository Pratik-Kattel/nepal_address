import 'dart:convert';
import 'dart:io';

import '../nepal_address/lib/src/search/nepali_normalizer.dart';

const Map<int, String> _categoryIdToType = {
  1: 'metropolitanCity',
  2: 'subMetropolitanCity',
  3: 'municipality',
  4: 'ruralMunicipality',
};

const Map<String, String> _yiTypeToType = {
  'Mahanagarpalika': 'metropolitanCity',
  'Upamahanagarpalika': 'subMetropolitanCity',
  'Nagarpalika': 'municipality',
  'Gaunpalika': 'ruralMunicipality',
};

const Set<String> _palikaTypes = {
  'Mahanagarpalika',
  'Upamahanagarpalika',
  'Nagarpalika',
  'Gaunpalika',
};

class _CanonicalDistrict {
  _CanonicalDistrict({
    required this.id,
    required this.canonicalNameEn,
    required this.nameNp,
    required this.provinceId,
    required this.variants,
  });

  final int id;
  final String canonicalNameEn;
  final String nameNp;
  final int provinceId;
  final Set<String> variants;
}

const Map<String, List<String>> _districtVariantsByCanonical = {
  'Panchthar': ['Pachthar', 'Panchthar'],
  'Terhathum': ['Terhathum', 'Tehrathum'],
  'Dhanusha': ['Dhanusha', 'Dhanusa'],
  'Chitwan': ['Chitwan', 'Chitawan'],
  'Kavrepalanchok': ['Kavrepalanchok', 'Kabhrepalanchok', 'Kavrepalanchowk'],
  'Makwanpur': ['Makwanpur', 'Makawanpur'],
  'Ramechap': ['Ramechap', 'Ramechhap'],
  'Nawalpur': ['Nawalpur', 'Nawalparasi_E'],
  'Parwat': ['Parwat', 'Parbat'],
  'Tanahun': ['Tanahun', 'Tanahu'],
  'Kapilvastu': ['Kapilvastu', 'Kapilbastu'],
  'Parasi': ['Parasi', 'Nawalparasi_W'],
  'Eastern Rukum': ['Eastern Rukum', 'Rukum_E'],
  'Western Rukum': ['Western Rukum', 'Rukum_W'],
  'Acham': ['Acham', 'Achham'],
};

const Set<String> _yiDefectiveNepaliCodes = {'10515', '10516'};

void main() {
  final rootDir = _resolveWorkspaceRoot();
  final dataDir = Directory('${rootDir.path}${Platform.pathSeparator}data');
  final rawDir = Directory('${dataDir.path}${Platform.pathSeparator}raw');
  final buildDir = Directory('${dataDir.path}${Platform.pathSeparator}build');

  if (!rawDir.existsSync()) {
    stderr.writeln('Error: data/raw directory not found at ${rawDir.path}');
    exit(1);
  }
  if (!buildDir.existsSync()) {
    buildDir.createSync(recursive: true);
  }

  // Load config files
  final overridesDoc = _readJsonObject('${dataDir.path}/overrides.json');
  final manualMatchesList = _readJsonList(
    '${dataDir.path}/manual_matches.json',
  );
  final pendingDoc = _readJsonObject('${dataDir.path}/pending_matches.json');

  final provinceOverrides = <int, Map<String, dynamic>>{
    for (final o in (overridesDoc['provinces'] as List<dynamic>? ?? const []))
      (o['id'] as int): o as Map<String, dynamic>,
  };
  final districtOverrides = <int, Map<String, dynamic>>{
    for (final o in (overridesDoc['districts'] as List<dynamic>? ?? const []))
      (o['id'] as int): o as Map<String, dynamic>,
  };

  // 1. Load primary source: sagautam5
  final sgProvincesEn = _readJsonList(
    '${rawDir.path}/sagautam5/dataset/provinces/en.json',
  );
  final sgProvincesNp = _readJsonList(
    '${rawDir.path}/sagautam5/dataset/provinces/np.json',
  );
  final sgDistrictsEn = _readJsonList(
    '${rawDir.path}/sagautam5/dataset/districts/en.json',
  );
  final sgDistrictsNp = _readJsonList(
    '${rawDir.path}/sagautam5/dataset/districts/np.json',
  );
  final sgMunisEn = _readJsonList(
    '${rawDir.path}/sagautam5/dataset/municipalities/en.json',
  );
  final sgMunisNp = _readJsonList(
    '${rawDir.path}/sagautam5/dataset/municipalities/np.json',
  );

  final sgProvNpById = {
    for (final p in sgProvincesNp) p['id'] as int: p['name'] as String,
  };
  final sgDistNpById = {
    for (final d in sgDistrictsNp) d['id'] as int: d['name'] as String,
  };
  final sgMuniNpById = {
    for (final m in sgMunisNp) m['id'] as int: m['name'] as String,
  };

  // Build provinces with overrides & aliases
  final provinces = <Map<String, dynamic>>[];
  for (final p in sgProvincesEn) {
    final id = p['id'] as int;
    final ov = provinceOverrides[id];
    final nameEn = (ov?['nameEn'] as String?) ?? (p['name'] as String);
    final nameNp = sgProvNpById[id] ?? '';
    final aliases = <String>[];
    for (final a in (ov?['aliases'] as List<dynamic>? ?? const [])) {
      _addAlias(aliases, a as String, nameEn, nameNp);
    }
    provinces.add({
      'id': id,
      'nameEn': nameEn,
      'nameNp': nameNp,
      'aliases': aliases,
    });
  }
  provinces.sort((a, b) => (a['id'] as int).compareTo(b['id'] as int));

  // Build canonical district map & apply overrides
  final canonicalDistricts = <int, _CanonicalDistrict>{};
  final variantToDistrictId = <String, int>{};
  final districts = <Map<String, dynamic>>[];

  for (final d in sgDistrictsEn) {
    final id = d['id'] as int;
    final rawNameEn = d['name'] as String;
    final ov = districtOverrides[id];
    final canonicalNameEn = (ov?['nameEn'] as String?) ?? rawNameEn;
    final provinceId = d['province_id'] as int;
    final nameNp = sgDistNpById[id] ?? '';

    final variants = <String>{
      rawNameEn,
      canonicalNameEn,
      ...?_districtVariantsByCanonical[canonicalNameEn],
    };

    final cd = _CanonicalDistrict(
      id: id,
      canonicalNameEn: canonicalNameEn,
      nameNp: nameNp,
      provinceId: provinceId,
      variants: variants,
    );
    canonicalDistricts[id] = cd;
    for (final v in variants) {
      variantToDistrictId[_normAlphaNum(v)] = id;
    }

    final aliases = <String>[];
    for (final a in (ov?['aliases'] as List<dynamic>? ?? const [])) {
      _addAlias(aliases, a as String, canonicalNameEn, nameNp);
    }
    districts.add({
      'id': id,
      'nameEn': canonicalNameEn,
      'nameNp': nameNp,
      'provinceId': provinceId,
      'aliases': aliases,
    });
  }
  districts.sort((a, b) => (a['id'] as int).compareTo(b['id'] as int));
  final districtById = {for (final d in districts) d['id'] as int: d};

  int resolveDistrictId(String source, String rawDistrict) {
    final id = variantToDistrictId[_normAlphaNum(rawDistrict)];
    if (id == null) {
      stderr.writeln(
        'ERROR: Unmapped district "$rawDistrict" in source "$source"',
      );
      exit(1);
    }
    return id;
  }

  final localLevels = <Map<String, dynamic>>[];
  final wards = <Map<String, dynamic>>[];
  final discrepancies = <Map<String, dynamic>>[];
  final sourceDefects = <Map<String, dynamic>>[];
  final fuzzyMatches = <Map<String, dynamic>>[];
  final unmatched = <Map<String, dynamic>>[];
  final exclusions = <String>[];

  for (final m in sgMunisEn) {
    final id = m['id'] as int;
    final districtId = m['district_id'] as int;
    final cd = canonicalDistricts[districtId];
    if (cd == null) {
      stderr.writeln(
        'ERROR: LocalLevel id=$id references unknown districtId=$districtId',
      );
      exit(1);
    }
    final categoryId = m['category_id'] as int;
    final type = _categoryIdToType[categoryId] ?? 'unknown';
    final wardCount = int.parse(m['wards'].toString());
    final nameEn = m['name'] as String;
    final nameNp = sgMuniNpById[id] ?? '';

    localLevels.add({
      'id': id,
      'nameEn': nameEn,
      'nameNp': nameNp,
      'districtId': districtId,
      'provinceId': cd.provinceId,
      'type': type,
      'wardCount': wardCount,
      'aliases': <String>[],
    });

    for (var w = 1; w <= wardCount; w++) {
      wards.add({'id': id * 100 + w, 'number': w, 'localLevelId': id});
    }
  }
  localLevels.sort((a, b) => (a['id'] as int).compareTo(b['id'] as int));
  final localLevelById = {for (final l in localLevels) l['id'] as int: l};

  // 2. Load cross-check sources
  final yiRows = _readCsv(
    '${rawDir.path}/younginnovations/out/municapalities.csv',
  );
  final bbProvFeatures = _readGeoJsonFeatures(
    '${rawDir.path}/bedbyaspokhrel/nepal_geo_data/data/provinces.geojson',
  );
  final bbDistFeatures = _readGeoJsonFeatures(
    '${rawDir.path}/bedbyaspokhrel/nepal_geo_data/data/districts.geojson',
  );
  final bbMuniFeatures = _readGeoJsonFeatures(
    '${rawDir.path}/bedbyaspokhrel/nepal_geo_data/data/municipalities.geojson',
  );

  // Cross-check Provinces (bedbyaspokhrel)
  final bbProvById = <int, Map<String, dynamic>>{
    for (final f in bbProvFeatures)
      (f['properties']['id'] as num).toInt():
          f['properties'] as Map<String, dynamic>,
  };
  for (final p in provinces) {
    final id = p['id'] as int;
    final bbP = bbProvById[id];
    if (bbP != null) {
      final bbName = (bbP['name'] as String?) ?? '';
      if (bbName.isNotEmpty) {
        _addAlias(
          p['aliases'] as List<String>,
          bbName,
          p['nameEn'] as String,
          p['nameNp'] as String,
        );
        if (bbName != p['nameEn']) {
          discrepancies.add({
            'entity': 'province',
            'id': id,
            'field': 'nameEn',
            'sagautam5Value': p['nameEn'],
            'otherSource': 'bedbyaspokhrel',
            'otherValue': bbName,
          });
        }
      }
    }
  }

  // Map younginnovations & bedbyaspokhrel districts -> canonical districtId
  final yiDistById = <int, Map<String, String>>{};
  for (final r in yiRows) {
    final dId = resolveDistrictId('younginnovations', r['district'] ?? '');
    yiDistById.putIfAbsent(dId, () => r);
  }
  final bbDistById = <int, Map<String, dynamic>>{};
  for (final f in bbDistFeatures) {
    final props = f['properties'] as Map<String, dynamic>;
    final dId = resolveDistrictId(
      'bedbyaspokhrel/districts.geojson',
      (props['DISTRICT'] as String?) ?? '',
    );
    bbDistById[dId] = props;
  }

  // Cross-check Districts & collect district aliases
  for (final d in districts) {
    final id = d['id'] as int;
    final nameEn = d['nameEn'] as String;
    final nameNp = d['nameNp'] as String;
    final provId = d['provinceId'] as int;
    final aliases = d['aliases'] as List<String>;

    final yiD = yiDistById[id];
    if (yiD != null) {
      final yiName = yiD['district'] ?? '';
      if (yiName.isNotEmpty) {
        _addAlias(aliases, yiName, nameEn, nameNp);
        if (yiName != nameEn) {
          discrepancies.add({
            'entity': 'district',
            'id': id,
            'field': 'nameEn',
            'sagautam5Value': nameEn,
            'otherSource': 'younginnovations',
            'otherValue': yiName,
          });
        }
      }
      final yiProv = int.tryParse(yiD['province'] ?? '');
      if (yiProv != null && yiProv != provId) {
        discrepancies.add({
          'entity': 'district',
          'id': id,
          'field': 'provinceId',
          'sagautam5Value': provId,
          'otherSource': 'younginnovations',
          'otherValue': yiProv,
        });
      }
    }

    final bbD = bbDistById[id];
    if (bbD != null) {
      final bbName = (bbD['DISTRICT'] as String?) ?? '';
      if (bbName.isNotEmpty) {
        _addAlias(aliases, bbName, nameEn, nameNp);
        if (bbName.toLowerCase() != nameEn.toLowerCase()) {
          discrepancies.add({
            'entity': 'district',
            'id': id,
            'field': 'nameEn',
            'sagautam5Value': nameEn,
            'otherSource': 'bedbyaspokhrel',
            'otherValue': bbName,
          });
        }
      }
      final bbProv = (bbD['PROVINCE'] as num?)?.toInt();
      if (bbProv != null && bbProv != provId) {
        discrepancies.add({
          'entity': 'district',
          'id': id,
          'field': 'provinceId',
          'sagautam5Value': provId,
          'otherSource': 'bedbyaspokhrel',
          'otherValue': bbProv,
        });
      }
    }
  }

  // Filter & log exclusions in younginnovations
  final yiPalikas = <Map<String, String>>[];
  final seenYiCodes = <String>{};
  final yiDefectiveRows = <Map<String, String>>[];
  for (final r in yiRows) {
    final lType = r['locallevel_type'] ?? '';
    final fullCode = r['locallevel_fullcode'] ?? '';
    final lName = r['locallevel_name'] ?? '';
    final dist = r['district'] ?? '';

    if (!_palikaTypes.contains(lType)) {
      exclusions.add(
        '[younginnovations] Non-local-level excluded: "$lName" ($lType, district: $dist, code: $fullCode)',
      );
      continue;
    }
    if (!seenYiCodes.add(fullCode)) {
      exclusions.add(
        '[younginnovations] Duplicate polygon row excluded: "$lName" ($lType, district: $dist, code: $fullCode)',
      );
      continue;
    }
    if (_yiDefectiveNepaliCodes.contains(fullCode)) {
      yiDefectiveRows.add(r);
    }
    yiPalikas.add(r);
  }

  if (yiDefectiveRows.isNotEmpty) {
    sourceDefects.add({
      'source': 'younginnovations',
      'district': 'Morang',
      'description': 'Swaps locallevel_name_nepali between Sundarharaicha (10515) and Sunwarshi (10516); Nepali-name join skipped for these rows.',
      'affectedRows': yiDefectiveRows,
    });
  }

  // Filter & log exclusions in bedbyaspokhrel
  final bbPalikaFeatures = <Map<String, dynamic>>[];
  final seenBbCodes = <String>{};
  for (final f in bbMuniFeatures) {
    final props = f['properties'] as Map<String, dynamic>;
    final lType = props['type'] as String?;
    final muniCode = props['municipality_code'] as String?;

    if (lType == null || !_palikaTypes.contains(lType) || muniCode == null) {
      final altName = props['GaPa_NaPa'] ?? props['gapa_napa'] ?? 'unknown';
      final altType = props['Type_GN'] ?? lType ?? 'unknown';
      final altDist = props['DISTRICT'] ?? props['district_code'] ?? 'unknown';
      exclusions.add(
        '[bedbyaspokhrel] Non-local-level excluded: "$altName" ($altType, district: $altDist)',
      );
      continue;
    }
    if (!seenBbCodes.add(muniCode)) {
      final lName = props['gapa_napa'] ?? 'unknown';
      exclusions.add(
        '[bedbyaspokhrel] Duplicate polygon feature excluded: "$lName" ($lType, municipality_code: $muniCode)',
      );
      continue;
    }
    bbPalikaFeatures.add(f);
  }

  // Derive bedbyaspokhrel 3-digit district_code -> canonical districtId
  final bbDistrictCodeToId = _deriveBbDistrictCodes(
    bbDistFeatures,
    bbPalikaFeatures,
    resolveDistrictId,
  );

  // Build manual match lookup per source: key = "districtId|normEn(sourceName)" -> sagautam5Id
  final manualBySource = <String, Map<String, int>>{};
  for (final m in manualMatchesList) {
    final src = m['source'] as String;
    final srcName = m['sourceName'] as String;
    final srcDist = m['sourceDistrict'] as String;
    final sgId = m['sagautam5Id'] as int;
    final dId = resolveDistrictId('manual_matches:$src', srcDist);
    final ll = localLevelById[sgId];
    if (ll == null || ll['districtId'] != dId) {
      stderr.writeln(
        'ERROR: Manual match $src "$srcName" ($srcDist) -> id=$sgId crosses or misses district',
      );
      exit(1);
    }
    manualBySource.putIfAbsent(
      src,
      () => {},
    )['$dId|${_normAlphaNum(srcName)}'] = sgId;
  }

  // Build pending/hold lookup so we verify they are never matched if needed (they won't be)
  final pendingList = (pendingDoc['pending'] as List<dynamic>? ?? const [])
      .cast<Map<String, dynamic>>();
  final holdList = (pendingDoc['hold'] as List<dynamic>? ?? const [])
      .cast<Map<String, dynamic>>();
  final pendingKeys = <String>{};
  for (final p in [...pendingList, ...holdList]) {
    final src = p['source'] as String;
    final dId = resolveDistrictId(
      'pending_matches:$src',
      p['sourceDistrict'] as String,
    );
    pendingKeys.add('$src|$dId|${_normAlphaNum(p['sourceName'] as String)}');
  }

  // Wrap source rows into uniform _SourceRow objects
  final yiSourceRows = yiPalikas.map((r) {
    final dId = resolveDistrictId('younginnovations', r['district'] ?? '');
    final code = r['locallevel_fullcode'] ?? '';
    final np = _yiDefectiveNepaliCodes.contains(code)
        ? ''
        : _normNepaliBase(r['locallevel_name_nepali'] ?? '');
    final en = r['locallevel_name'] ?? '';
    final typeRaw = r['locallevel_type'] ?? '';
    final type = _yiTypeToType[typeRaw] ?? typeRaw;
    final wardCount = num.tryParse(r['wards'] ?? '')?.toInt();
    return _SourceRow(
      source: 'younginnovations',
      districtId: dId,
      nameEn: en,
      nameNpStripped: _yiDefectiveNepaliCodes.contains(code)
          ? ''
          : _stripNepaliSuffix(r['locallevel_name_nepali'] ?? ''),
      npNorm: np,
      enNorm: _normAlphaNum(en),
      fuzzyNorm: _normFuzzy(en),
      type: type,
      wardCount: wardCount,
      raw: r,
    );
  }).toList();

  final bbSourceRows = bbPalikaFeatures.map((f) {
    final props = f['properties'] as Map<String, dynamic>;
    final dc = (props['district_code'] as String?) ?? '';
    final dId = bbDistrictCodeToId[dc];
    if (dId == null) {
      stderr.writeln('ERROR: Unmapped bedbyaspokhrel district_code "$dc"');
      exit(1);
    }
    final en = (props['key'] as String?) ?? '';
    final npRaw = (props['gapa_napa_np'] as String?) ?? '';
    final typeRaw = (props['type'] as String?) ?? '';
    final type = _yiTypeToType[typeRaw] ?? typeRaw;
    return _SourceRow(
      source: 'bedbyaspokhrel',
      districtId: dId,
      nameEn: en,
      nameNpStripped: _stripNepaliSuffix(npRaw),
      npNorm: _normNepaliBase(npRaw),
      enNorm: _normAlphaNum(en),
      fuzzyNorm: _normFuzzy(en),
      type: type,
      wardCount: null,
      raw: props,
    );
  }).toList();

  // Execute 5-stage 1-to-1 join per source
  final yiResult = _joinSourceToLocalLevels(
    source: 'younginnovations',
    sourceRows: yiSourceRows,
    localLevels: localLevels,
    manualMap: manualBySource['younginnovations'] ?? const {},
    pendingKeys: pendingKeys,
    fuzzyMatchesOut: fuzzyMatches,
    unmatchedOut: unmatched,
  );

  final bbResult = _joinSourceToLocalLevels(
    source: 'bedbyaspokhrel',
    sourceRows: bbSourceRows,
    localLevels: localLevels,
    manualMap: manualBySource['bedbyaspokhrel'] ?? const {},
    pendingKeys: pendingKeys,
    fuzzyMatchesOut: fuzzyMatches,
    unmatchedOut: unmatched,
  );

  // Compare matched rows, record aliases & discrepancies
  for (final pair in [...yiResult.matchedPairs, ...bbResult.matchedPairs]) {
    final ll = pair.localLevel;
    final sr = pair.sourceRow;
    final id = ll['id'] as int;
    final nameEn = ll['nameEn'] as String;
    final nameNp = ll['nameNp'] as String;
    final type = ll['type'] as String;
    final wardCount = ll['wardCount'] as int;
    final aliases = ll['aliases'] as List<String>;

    if (sr.nameEn.isNotEmpty) {
      _addAlias(aliases, sr.nameEn, nameEn, nameNp);
      if (sr.nameEn != nameEn) {
        discrepancies.add({
          'entity': 'localLevel',
          'id': id,
          'field': 'nameEn',
          'sagautam5Value': nameEn,
          'otherSource': sr.source,
          'otherValue': sr.nameEn,
        });
      }
    }

    // Only bedbyaspokhrel Nepali name comparisons were logged previously;
    // log any Nepali name discrepancy if non-empty and different
    if (sr.source == 'bedbyaspokhrel' && sr.nameNpStripped.isNotEmpty) {
      _addAlias(aliases, sr.nameNpStripped, nameEn, nameNp);
      if (sr.nameNpStripped != nameNp) {
        discrepancies.add({
          'entity': 'localLevel',
          'id': id,
          'field': 'nameNp',
          'sagautam5Value': nameNp,
          'otherSource': sr.source,
          'otherValue': sr.nameNpStripped,
        });
      }
    } else if (sr.source == 'younginnovations' &&
        sr.nameNpStripped.isNotEmpty) {
      _addAlias(aliases, sr.nameNpStripped, nameEn, nameNp);
    }

    if (sr.type.isNotEmpty && sr.type != type) {
      discrepancies.add({
        'entity': 'localLevel',
        'id': id,
        'field': 'type',
        'sagautam5Value': type,
        'otherSource': sr.source,
        'otherValue': sr.type,
      });
    }

    if (sr.wardCount != null && sr.wardCount != wardCount) {
      discrepancies.add({
        'entity': 'localLevel',
        'id': id,
        'field': 'wardCount',
        'sagautam5Value': wardCount,
        'otherSource': sr.source,
        'otherValue': sr.wardCount,
      });
    }
  }

  // Verification file (conflicts + pendingMatches + hold, never applied)
  final conflicts = discrepancies
      .where((d) => d['field'] != 'nameEn' && d['field'] != 'nameNp')
      .map((d) {
        final ll = localLevelById[d['id'] as int]!;
        final dist = districtById[ll['districtId'] as int]!;
        return {
          'id': d['id'],
          'nameEn': ll['nameEn'],
          'district': dist['nameEn'],
          'field': d['field'],
          'sagautam5Value': d['sagautam5Value'],
          'otherSource': d['otherSource'],
          'otherValue': d['otherValue'],
          'status': 'unverified',
          'verifiedAgainst': null,
        };
      })
      .toList();

  final verificationDoc = {
    'conflicts': conflicts,
    'pendingMatches': pendingList,
    'hold': holdList,
  };

  final meta = _buildMeta('${rawDir.path}/SOURCES.md');
  meta['verification'] = {
    'totalLocalLevels': localLevels.length,
    'unverifiedConflicts': conflicts.length,
    'pendingMatches': pendingList.length,
    'holdItems': holdList.length,
  };

  // Normalize nameNp and Nepali aliases
  final normalizedNepaliLog = <Map<String, dynamic>>[];
  bool hasDevanagari(String s) => RegExp(r'[\u0900-\u097F]').hasMatch(s);

  void normalizeEntity(Map<String, dynamic> entity, String level) {
    final before = entity['nameNp'] as String;
    final after = canonicalizeNepali(before);
    entity['nameNp'] = after;

    final hasJoiner = after.contains('\u200C') || after.contains('\u200D');
    final isSpecialJoiner =
        entity['id'] == 243 ||
        entity['id'] == 248 ||
        entity['id'] == 693 ||
        hasJoiner;

    if (before != after) {
      String changeDesc = 'canonicalized';
      if (before.contains('\u093E\u0947') ||
          before.contains('\u093E\u0948') ||
          before.contains('\u093E\u0945')) {
        changeDesc = 'vowel-sign fix';
      }
      normalizedNepaliLog.add({
        'id': entity['id'],
        'level': level,
        'before': before,
        'after': after,
        'change': changeDesc,
      });
    } else if (isSpecialJoiner) {
      normalizedNepaliLog.add({
        'id': entity['id'],
        'level': level,
        'before': before,
        'after': after,
        'change': 'joiner kept',
      });
    }

    final aliases = (entity['aliases'] as List<dynamic>).cast<String>();
    final newAliases = <String>[];
    for (final a in aliases) {
      if (hasDevanagari(a)) {
        newAliases.add(canonicalizeNepali(a));
      } else {
        newAliases.add(a);
      }
    }

    if (isSpecialJoiner) {
      final joinerFree = after.replaceAll(RegExp(r'[\u200C\u200D]'), '');
      if (joinerFree != after && !newAliases.contains(joinerFree)) {
        newAliases.add(joinerFree);
      }
    }

    entity['aliases'] = newAliases.toSet().toList();
  }

  for (final p in provinces) {
    normalizeEntity(p, 'province');
  }
  for (final d in districts) {
    normalizeEntity(d, 'district');
  }
  for (final l in localLevels) {
    normalizeEntity(l, 'localLevel');
  }

  // Drop truncated type suffix aliases (" उप" or " उपमहा")
  final removedAliases = <Map<String, dynamic>>[];

  void cleanTruncatedAliases(Map<String, dynamic> entity) {
    final aliases = (entity['aliases'] as List<dynamic>? ?? const [])
        .cast<String>();
    final nameNp = (entity['nameNp'] as String?)?.trim() ?? '';
    final keptAliases = <String>[];

    for (final a in aliases) {
      if (a.endsWith(' उप') || a.endsWith(' उपमहा')) {
        final base = a.endsWith(' उप')
            ? a.substring(0, a.length - 3).trim()
            : a.substring(0, a.length - 6).trim();

        final matchesOwnName =
            base == nameNp || base == nameNp.replaceAll(' ', '');
        final matchesAnotherAlias = aliases.any(
          (other) =>
              other != a &&
              (base == other.trim() || base == other.replaceAll(' ', '')),
        );

        if (matchesOwnName || matchesAnotherAlias || base.isNotEmpty) {
          removedAliases.add({
            'id': entity['id'],
            'alias': a,
            'reason': 'truncated type suffix (" उप" or " उपमहा")',
          });
          continue;
        }
      }
      keptAliases.add(a);
    }

    entity['aliases'] = keptAliases;
  }

  for (final p in provinces) {
    cleanTruncatedAliases(p);
  }
  for (final d in districts) {
    cleanTruncatedAliases(d);
  }
  for (final l in localLevels) {
    cleanTruncatedAliases(l);
  }

  final provMap = {for (final p in provinces) p['id'] as int: p};
  final distMap = {for (final d in districts) d['id'] as int: d};
  final llMap = {for (final l in localLevels) l['id'] as int: l};

  // Apply field-level overrides from overrides.json (keeping old values as aliases)
  final fieldOverrides =
      (overridesDoc['overrides'] as List<dynamic>? ?? const []);
  final appliedOverrides = <Map<String, dynamic>>[];

  for (final rawOv in fieldOverrides) {
    final ov = rawOv as Map<String, dynamic>;
    final entityType = ov['entity'] as String;
    final id = ov['id'] as int;
    final field = ov['field'] as String;
    final rawValue = (ov['value'] as String).trim();
    final reason = ov['reason'] as String? ?? '';
    final verifiedAgainst = ov['verifiedAgainst'] as String? ?? '';

    Map<String, dynamic>? target;
    if (entityType == 'province') {
      target = provMap[id];
    } else if (entityType == 'district') {
      target = distMap[id];
    } else if (entityType == 'localLevel') {
      target = llMap[id];
    } else {
      stderr.writeln('Error: Unknown entity "$entityType" in overrides.json');
      exit(1);
    }

    if (target == null) {
      stderr.writeln(
        'Error: $entityType with id $id does not exist in overrides.json',
      );
      exit(1);
    }

    final oldValue = (target[field] as String?) ?? '';
    final newValue = (field == 'nameNp' || hasDevanagari(rawValue))
        ? canonicalizeNepali(rawValue)
        : rawValue;

    target[field] = newValue;

    if (oldValue.isNotEmpty && oldValue != newValue) {
      final oldAlias = (field == 'nameNp' || hasDevanagari(oldValue))
          ? canonicalizeNepali(oldValue)
          : oldValue;
      final currentAliases = (target['aliases'] as List<dynamic>)
          .cast<String>()
          .toList();
      final lower = oldAlias.toLowerCase();
      if (!currentAliases.any((a) => a.toLowerCase() == lower)) {
        currentAliases.add(oldAlias);
        target['aliases'] = currentAliases;
      }
    }

    appliedOverrides.add({
      'entity': entityType,
      'id': id,
      'name': target['nameEn'] ?? '',
      'field': field,
      'oldValue': oldValue,
      'newValue': newValue,
      'reason': reason,
      'verifiedAgainst': verifiedAgainst,
    });
  }

  // Apply manual aliases (after all other alias steps)
  final manualAliasesFile = File('${dataDir.path}/manual_aliases.json');
  final manualAliases = manualAliasesFile.existsSync()
      ? _readJsonList(manualAliasesFile.path)
      : <Map<String, dynamic>>[];

  final appliedManualAliases = <Map<String, dynamic>>[];

  for (final entry in manualAliases) {
    final entityType = entry['entity'] as String;
    final id = entry['id'] as int;
    final field = entry['field'] as String;
    final rawAlias = (entry['alias'] as String).trim();
    final reason = entry['reason'] as String? ?? '';
    final status = entry['status'] as String?;

    Map<String, dynamic>? target;
    if (entityType == 'province') {
      target = provMap[id];
    } else if (entityType == 'district') {
      target = distMap[id];
    } else if (entityType == 'localLevel') {
      target = llMap[id];
    } else {
      stderr.writeln(
        'Error: Unknown entity "$entityType" in manual_aliases.json',
      );
      exit(1);
    }

    if (target == null) {
      stderr.writeln(
        'Error: $entityType with id $id does not exist in manual_aliases.json',
      );
      exit(1);
    }

    // Canonicalize Nepali on Nepali aliases
    var processedAlias = rawAlias;
    if (field == 'nameNp' || hasDevanagari(processedAlias)) {
      processedAlias = canonicalizeNepali(processedAlias);
    }

    // De-duplicate case-insensitively
    final currentAliases = (target['aliases'] as List<dynamic>)
        .cast<String>()
        .toList();
    final lower = processedAlias.toLowerCase();
    if (!currentAliases.any((a) => a.toLowerCase() == lower)) {
      currentAliases.add(processedAlias);
      target['aliases'] = currentAliases;
    }

    // Never change the stored name (nameEn and nameNp remain untouched)
    appliedManualAliases.add({
      'entity': entityType,
      'id': id,
      'field': field,
      'storedName': target[field] ?? '',
      'alias': processedAlias,
      if (status != null) 'status': status,
      'reason': reason,
    });
  }

  _writeJson('${buildDir.path}/provinces.json', provinces);
  _writeJson('${buildDir.path}/districts.json', districts);
  _writeJson('${buildDir.path}/local_levels.json', localLevels);
  _writeJson('${buildDir.path}/wards.json', wards);
  _writeJson('${buildDir.path}/meta.json', meta);
  _writeJson('${buildDir.path}/normalized_nepali.json', normalizedNepaliLog);
  _writeJson(
    '${buildDir.path}/applied_manual_aliases.json',
    appliedManualAliases,
  );
  _writeJson('${buildDir.path}/removed_aliases.json', removedAliases);
  _writeJson('${buildDir.path}/discrepancies.json', {
    'sourceDefects': sourceDefects,
    'discrepancies': discrepancies,
  });
  _writeJson('${buildDir.path}/fuzzy_matches.json', fuzzyMatches);
  _writeJson('${buildDir.path}/applied_overrides.json', appliedOverrides);
  _writeJson('${buildDir.path}/verification.json', verificationDoc);
  _generateVerificationMarkdown(
    rootDir,
    verificationDoc,
    appliedOverrides,
    appliedManualAliases,
  );
  _writeJson('${buildDir.path}/unmatched.json', unmatched);

  // Alias counts per level
  final provAliases = provinces.fold<int>(
    0,
    (s, p) => s + (p['aliases'] as List).length,
  );
  final distAliases = districts.fold<int>(
    0,
    (s, d) => s + (d['aliases'] as List).length,
  );
  final llAliases = localLevels.fold<int>(
    0,
    (s, l) => s + (l['aliases'] as List).length,
  );

  final manualCount = fuzzyMatches.where((m) => m['method'] == 'manual').length;
  final fuzzyCount = fuzzyMatches.where((m) => m['method'] != 'manual').length;

  if (exclusions.isNotEmpty) {
    stdout.writeln('=== Exclusions (${exclusions.length}) ===');
    for (final e in exclusions) {
      stdout.writeln('  - $e');
    }
    stdout.writeln('');
  }

  stdout.writeln('=== Build Summary ===');
  stdout.writeln('Provinces:      ${provinces.length} (aliases: $provAliases)');
  stdout.writeln('Districts:      ${districts.length} (aliases: $distAliases)');
  stdout.writeln('Local levels:   ${localLevels.length} (aliases: $llAliases)');
  stdout.writeln('Total wards:    ${wards.length}');
  stdout.writeln('Manual matches: $manualCount');
  stdout.writeln('Fuzzy matches:  $fuzzyCount');
  stdout.writeln('Discrepancies:  ${discrepancies.length}');
  stdout.writeln('Source defects: ${sourceDefects.length}');
  stdout.writeln(
    'Unmatched:      younginnovations=${yiResult.unmatchedSourceCount}, bedbyaspokhrel=${bbResult.unmatchedSourceCount}',
  );
  stdout.writeln('Exclusions:     ${exclusions.length}');

  // Keep reference to districtById used for sanity
  if (districtById.isEmpty) exit(1);
}

class _SourceRow {
  _SourceRow({
    required this.source,
    required this.districtId,
    required this.nameEn,
    required this.nameNpStripped,
    required this.npNorm,
    required this.enNorm,
    required this.fuzzyNorm,
    required this.type,
    required this.wardCount,
    required this.raw,
  });

  final String source;
  final int districtId;
  final String nameEn;
  final String nameNpStripped;
  final String npNorm;
  final String enNorm;
  final String fuzzyNorm;
  final String type;
  final int? wardCount;
  final Map<String, dynamic> raw;
}

class _MatchedPair {
  _MatchedPair(this.localLevel, this.sourceRow);
  final Map<String, dynamic> localLevel;
  final _SourceRow sourceRow;
}

class _JoinSummary {
  _JoinSummary(this.matchedPairs, this.unmatchedSourceCount);
  final List<_MatchedPair> matchedPairs;
  final int unmatchedSourceCount;
}

_JoinSummary _joinSourceToLocalLevels({
  required String source,
  required List<_SourceRow> sourceRows,
  required List<Map<String, dynamic>> localLevels,
  required Map<String, int> manualMap,
  required Set<String> pendingKeys,
  required List<Map<String, dynamic>> fuzzyMatchesOut,
  required List<Map<String, dynamic>> unmatchedOut,
}) {
  final llById = {for (final l in localLevels) l['id'] as int: l};
  final claimedLlIds = <int>{};
  final claimedRowIdx = <int>{};
  final matchedPairs = <_MatchedPair>[];
  final tieNotes = <int, String>{};

  // Stage 1: manual_matches.json
  for (var i = 0; i < sourceRows.length; i++) {
    final sr = sourceRows[i];
    final key = '${sr.districtId}|${sr.enNorm}';
    final sgId = manualMap[key];
    if (sgId != null) {
      if (claimedLlIds.contains(sgId)) {
        stderr.writeln(
          'ERROR: Duplicate manual claim on sagautam5 id=$sgId for $source',
        );
        exit(1);
      }
      claimedLlIds.add(sgId);
      claimedRowIdx.add(i);
      matchedPairs.add(_MatchedPair(llById[sgId]!, sr));
      fuzzyMatchesOut.add({
        'source': source,
        'sourceName': sr.nameEn,
        'matchedId': sgId,
        'distance': null,
        'method': 'manual',
      });
    }
  }

  // Group remaining localLevels & sourceRows by districtId
  final sgByDist = <int, List<Map<String, dynamic>>>{};
  for (final ll in localLevels) {
    if (!claimedLlIds.contains(ll['id'] as int)) {
      sgByDist.putIfAbsent(ll['districtId'] as int, () => []).add(ll);
    }
  }

  final rowsByDist = <int, List<int>>{};
  for (var i = 0; i < sourceRows.length; i++) {
    if (claimedRowIdx.contains(i)) continue;
    final sr = sourceRows[i];
    // Skip pending/hold records from automatic matching
    if (pendingKeys.contains('$source|${sr.districtId}|${sr.enNorm}')) {
      continue;
    }
    rowsByDist.putIfAbsent(sr.districtId, () => []).add(i);
  }

  // Stages 2 & 3: Exact normalized Nepali name, then Exact normalized English name
  for (final distEntry in rowsByDist.entries) {
    final dId = distEntry.key;
    final rowIndices = distEntry.value;
    final sgCands = sgByDist[dId] ?? const [];

    // Stage 2: Nepali name
    _matchExactStage(
      rowIndices: rowIndices,
      sourceRows: sourceRows,
      sgCands: sgCands,
      claimedRowIdx: claimedRowIdx,
      claimedLlIds: claimedLlIds,
      matchedPairs: matchedPairs,
      tieNotes: tieNotes,
      getRowKey: (sr) => sr.npNorm,
      getSgKey: (ll) => _normNepaliBase(ll['nameNp'] as String),
      stageLabel: 'Nepali name',
    );

    // Stage 3: English name
    _matchExactStage(
      rowIndices: rowIndices,
      sourceRows: sourceRows,
      sgCands: sgCands,
      claimedRowIdx: claimedRowIdx,
      claimedLlIds: claimedLlIds,
      matchedPairs: matchedPairs,
      tieNotes: tieNotes,
      getRowKey: (sr) => sr.enNorm,
      getSgKey: (ll) => _normAlphaNum(ll['nameEn'] as String),
      stageLabel: 'English name',
    );

    // Stage 4: Fuzzy edit distance <= 2
    _matchFuzzyStage(
      maxDist: 2,
      requireTypeOrWard: false,
      methodLabel: 'fuzzy',
      rowIndices: rowIndices,
      sourceRows: sourceRows,
      sgCands: sgCands,
      claimedRowIdx: claimedRowIdx,
      claimedLlIds: claimedLlIds,
      matchedPairs: matchedPairs,
      tieNotes: tieNotes,
      fuzzyMatchesOut: fuzzyMatchesOut,
    );

    // Stage 5: Fuzzy edit distance == 3 only if type or wardCount agrees
    _matchFuzzyStage(
      maxDist: 3,
      requireTypeOrWard: true,
      methodLabel: 'fuzzy_ed3',
      rowIndices: rowIndices,
      sourceRows: sourceRows,
      sgCands: sgCands,
      claimedRowIdx: claimedRowIdx,
      claimedLlIds: claimedLlIds,
      matchedPairs: matchedPairs,
      tieNotes: tieNotes,
      fuzzyMatchesOut: fuzzyMatchesOut,
    );
  }

  // Record unmatched source rows
  var unmatchedSourceCount = 0;
  for (var i = 0; i < sourceRows.length; i++) {
    if (claimedRowIdx.contains(i)) continue;
    unmatchedSourceCount++;
    final sr = sourceRows[i];
    final isPending = pendingKeys.contains(
      '$source|${sr.districtId}|${sr.enNorm}',
    );
    final reason = isPending
        ? 'Pending/hold verification (excluded from auto-matching)'
        : (tieNotes[i] ??
              'No matching sagautam5 local level in same canonical district');
    unmatchedOut.add({'source': source, 'row': sr.raw, 'reason': reason});
  }

  return _JoinSummary(matchedPairs, unmatchedSourceCount);
}

void _matchExactStage({
  required List<int> rowIndices,
  required List<_SourceRow> sourceRows,
  required List<Map<String, dynamic>> sgCands,
  required Set<int> claimedRowIdx,
  required Set<int> claimedLlIds,
  required List<_MatchedPair> matchedPairs,
  required Map<int, String> tieNotes,
  required String Function(_SourceRow) getRowKey,
  required String Function(Map<String, dynamic>) getSgKey,
  required String stageLabel,
}) {
  final rowsByKey = <String, List<int>>{};
  for (final idx in rowIndices) {
    if (claimedRowIdx.contains(idx)) continue;
    final k = getRowKey(sourceRows[idx]);
    if (k.isNotEmpty) rowsByKey.putIfAbsent(k, () => []).add(idx);
  }

  final sgByKey = <String, List<Map<String, dynamic>>>{};
  for (final ll in sgCands) {
    if (claimedLlIds.contains(ll['id'] as int)) continue;
    final k = getSgKey(ll);
    if (k.isNotEmpty) sgByKey.putIfAbsent(k, () => []).add(ll);
  }

  for (final entry in rowsByKey.entries) {
    final k = entry.key;
    final rIdxs = entry.value;
    final sgs = sgByKey[k] ?? const [];
    if (sgs.isEmpty) continue;

    if (rIdxs.length == 1 && sgs.length == 1) {
      final idx = rIdxs.first;
      final ll = sgs.first;
      claimedRowIdx.add(idx);
      claimedLlIds.add(ll['id'] as int);
      matchedPairs.add(_MatchedPair(ll, sourceRows[idx]));
    } else {
      for (final idx in rIdxs) {
        tieNotes[idx] =
            'Tie on $stageLabel "$k" (${rIdxs.length} source rows vs ${sgs.length} sagautam5 candidates)';
      }
    }
  }
}

class _FuzzyCandidate {
  _FuzzyCandidate(this.rowIdx, this.ll, this.dist);
  final int rowIdx;
  final Map<String, dynamic> ll;
  final int dist;
}

void _matchFuzzyStage({
  required int maxDist,
  required bool requireTypeOrWard,
  required String methodLabel,
  required List<int> rowIndices,
  required List<_SourceRow> sourceRows,
  required List<Map<String, dynamic>> sgCands,
  required Set<int> claimedRowIdx,
  required Set<int> claimedLlIds,
  required List<_MatchedPair> matchedPairs,
  required Map<int, String> tieNotes,
  required List<Map<String, dynamic>> fuzzyMatchesOut,
}) {
  final pairs = <_FuzzyCandidate>[];
  for (final idx in rowIndices) {
    if (claimedRowIdx.contains(idx)) continue;
    final sr = sourceRows[idx];
    for (final ll in sgCands) {
      if (claimedLlIds.contains(ll['id'] as int)) continue;
      final d = _levenshtein(sr.fuzzyNorm, _normFuzzy(ll['nameEn'] as String));
      if (d <= maxDist) {
        if (requireTypeOrWard) {
          final typeOk = sr.type == ll['type'];
          final wardOk =
              sr.wardCount != null && sr.wardCount == ll['wardCount'];
          if (!typeOk && !wardOk) continue;
        }
        pairs.add(_FuzzyCandidate(idx, ll, d));
      }
    }
  }

  pairs.sort((a, b) => a.dist.compareTo(b.dist));

  // Process distance by distance so ties at the same best distance are detected
  for (var dist = 0; dist <= maxDist; dist++) {
    final atDist = pairs
        .where(
          (p) =>
              p.dist == dist &&
              !claimedRowIdx.contains(p.rowIdx) &&
              !claimedLlIds.contains(p.ll['id'] as int),
        )
        .toList();
    if (atDist.isEmpty) continue;

    final byRow = <int, List<_FuzzyCandidate>>{};
    final bySg = <int, List<_FuzzyCandidate>>{};
    for (final p in atDist) {
      byRow.putIfAbsent(p.rowIdx, () => []).add(p);
      bySg.putIfAbsent(p.ll['id'] as int, () => []).add(p);
    }

    for (final p in atDist) {
      if (claimedRowIdx.contains(p.rowIdx) ||
          claimedLlIds.contains(p.ll['id'] as int))
        continue;
      final rowHits = byRow[p.rowIdx]!;
      final sgHits = bySg[p.ll['id'] as int]!;
      if (rowHits.length > 1 || sgHits.length > 1) {
        tieNotes[p.rowIdx] =
            'Tie at fuzzy edit distance $dist (${rowHits.length} sg hits, ${sgHits.length} source hits)';
        continue;
      }
      claimedRowIdx.add(p.rowIdx);
      claimedLlIds.add(p.ll['id'] as int);
      final sr = sourceRows[p.rowIdx];
      matchedPairs.add(_MatchedPair(p.ll, sr));
      fuzzyMatchesOut.add({
        'source': sr.source,
        'sourceName': sr.nameEn,
        'matchedId': p.ll['id'] as int,
        'distance': dist,
        'method': methodLabel,
      });
    }
  }
}

void _addAlias(
  List<String> aliases,
  String candidate,
  String primaryEn,
  String primaryNp,
) {
  final trimmed = candidate.trim();
  if (trimmed.isEmpty) return;
  final lower = trimmed.toLowerCase();
  if (lower == primaryEn.trim().toLowerCase() ||
      lower == primaryNp.trim().toLowerCase()) {
    return;
  }
  for (final existing in aliases) {
    if (existing.toLowerCase() == lower) return;
  }
  aliases.add(trimmed);
}

String _normFuzzy(String input) {
  var s = input.toLowerCase().replaceAll(RegExp(r'[\s\-]+'), '');
  s = s
      .replaceAll('ph', 'f')
      .replaceAll('w', 'v')
      .replaceAll('v', 'b')
      .replaceAll('aa', 'a')
      .replaceAll('ee', 'i')
      .replaceAll('sh', 's');

  final buffer = StringBuffer();
  String? prev;
  for (var i = 0; i < s.length; i++) {
    final code = s.codeUnitAt(i);
    if ((code >= 97 && code <= 122) || (code >= 48 && code <= 57)) {
      final ch = s[i];
      if (ch != prev) {
        buffer.write(ch);
        prev = ch;
      }
    }
  }
  return buffer.toString();
}

int _levenshtein(String a, String b) {
  if (a.length < b.length) return _levenshtein(b, a);
  if (b.isEmpty) return a.length;
  var prev = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 0; i < a.length; i++) {
    final curr = List<int>.filled(b.length + 1, 0);
    curr[0] = i + 1;
    for (var j = 0; j < b.length; j++) {
      final cost = a[i] == b[j] ? 0 : 1;
      var m = prev[j + 1] + 1;
      if (curr[j] + 1 < m) m = curr[j] + 1;
      if (prev[j] + cost < m) m = prev[j] + cost;
      curr[j + 1] = m;
    }
    prev = curr;
  }
  return prev[b.length];
}

Map<String, int> _deriveBbDistrictCodes(
  List<Map<String, dynamic>> distFeatures,
  List<Map<String, dynamic>> muniFeatures,
  int Function(String source, String rawDistrict) resolveDistrictId,
) {
  final votesByCode = <String, Map<int, int>>{};

  for (final m in muniFeatures) {
    final props = m['properties'] as Map<String, dynamic>;
    final dc = (props['district_code'] as String?) ?? '';
    final provCode = int.tryParse((props['province_code'] ?? '').toString());
    if (dc.isEmpty) continue;

    final centroid = _geometryCentroid(m['geometry'] as Map<String, dynamic>);
    for (final d in distFeatures) {
      final dProps = d['properties'] as Map<String, dynamic>;
      final dProv = (dProps['PROVINCE'] as num?)?.toInt();
      if (provCode != null && dProv != null && provCode != dProv) continue;

      if (_pointInGeometry(
        centroid[0],
        centroid[1],
        d['geometry'] as Map<String, dynamic>,
      )) {
        final dName = (dProps['DISTRICT'] as String?) ?? '';
        final dId = resolveDistrictId(
          'bedbyaspokhrel/districts.geojson',
          dName,
        );
        final counts = votesByCode.putIfAbsent(dc, () => {});
        counts[dId] = (counts[dId] ?? 0) + 1;
        break;
      }
    }
  }

  final result = <String, int>{};
  for (final entry in votesByCode.entries) {
    final sorted = entry.value.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    result[entry.key] = sorted.first.key;
  }
  return result;
}

List<double> _geometryCentroid(Map<String, dynamic> geom) {
  final type = geom['type'] as String;
  final coords = geom['coordinates'] as List<dynamic>;
  final ring = type == 'Polygon'
      ? (coords[0] as List<dynamic>)
      : ((coords[0] as List<dynamic>)[0] as List<dynamic>);
  var sumX = 0.0;
  var sumY = 0.0;
  for (final pt in ring) {
    final p = pt as List<dynamic>;
    sumX += (p[0] as num).toDouble();
    sumY += (p[1] as num).toDouble();
  }
  return [sumX / ring.length, sumY / ring.length];
}

bool _pointInGeometry(double x, double y, Map<String, dynamic> geom) {
  final type = geom['type'] as String;
  final coords = geom['coordinates'] as List<dynamic>;
  if (type == 'Polygon') {
    return _pointInRing(x, y, coords[0] as List<dynamic>);
  }
  if (type == 'MultiPolygon') {
    for (final poly in coords) {
      if (_pointInRing(x, y, (poly as List<dynamic>)[0] as List<dynamic>)) {
        return true;
      }
    }
  }
  return false;
}

bool _pointInRing(double x, double y, List<dynamic> ring) {
  var inside = false;
  var j = ring.length - 1;
  for (var i = 0; i < ring.length; i++) {
    final pi = ring[i] as List<dynamic>;
    final pj = ring[j] as List<dynamic>;
    final xi = (pi[0] as num).toDouble();
    final yi = (pi[1] as num).toDouble();
    final xj = (pj[0] as num).toDouble();
    final yj = (pj[1] as num).toDouble();
    if (((yi > y) != (yj > y)) && (x < (xj - xi) * (y - yi) / (yj - yi) + xi)) {
      inside = !inside;
    }
    j = i;
  }
  return inside;
}

Directory _resolveWorkspaceRoot() {
  final scriptDir = File.fromUri(Platform.script).parent;
  if (Directory(
    '${scriptDir.parent.path}${Platform.pathSeparator}data${Platform.pathSeparator}raw',
  ).existsSync()) {
    return scriptDir.parent;
  }
  return Directory.current;
}

List<Map<String, dynamic>> _readJsonList(String path) {
  final content = File(path).readAsStringSync(encoding: utf8);
  return (jsonDecode(content) as List<dynamic>).cast<Map<String, dynamic>>();
}

Map<String, dynamic> _readJsonObject(String path) {
  final content = File(path).readAsStringSync(encoding: utf8);
  return jsonDecode(content) as Map<String, dynamic>;
}

List<Map<String, dynamic>> _readGeoJsonFeatures(String path) {
  final content = File(path).readAsStringSync(encoding: utf8);
  final decoded = jsonDecode(content) as Map<String, dynamic>;
  return (decoded['features'] as List<dynamic>).cast<Map<String, dynamic>>();
}

List<Map<String, String>> _readCsv(String path) {
  final lines = File(path).readAsLinesSync(encoding: utf8);
  if (lines.isEmpty) return [];
  final headers = _parseCsvLine(lines.first);
  final rows = <Map<String, String>>[];
  for (var i = 1; i < lines.length; i++) {
    final line = lines[i].trim();
    if (line.isEmpty) continue;
    final values = _parseCsvLine(line);
    final row = <String, String>{};
    for (var c = 0; c < headers.length && c < values.length; c++) {
      row[headers[c]] = values[c];
    }
    rows.add(row);
  }
  return rows;
}

List<String> _parseCsvLine(String line) {
  final result = <String>[];
  final buffer = StringBuffer();
  var inQuotes = false;
  for (var i = 0; i < line.length; i++) {
    final ch = line[i];
    if (ch == '"') {
      if (inQuotes && i + 1 < line.length && line[i + 1] == '"') {
        buffer.write('"');
        i++;
      } else {
        inQuotes = !inQuotes;
      }
    } else if (ch == ',' && !inQuotes) {
      result.add(buffer.toString());
      buffer.clear();
    } else {
      buffer.write(ch);
    }
  }
  result.add(buffer.toString());
  return result;
}

String _normAlphaNum(String input) {
  final lower = input.toLowerCase();
  final buffer = StringBuffer();
  for (var i = 0; i < lower.length; i++) {
    final code = lower.codeUnitAt(i);
    if ((code >= 97 && code <= 122) || (code >= 48 && code <= 57)) {
      buffer.writeCharCode(code);
    }
  }
  return buffer.toString();
}

String _stripNepaliSuffix(String input) {
  var s = input.trim();
  const suffixes = [
    'महानगरपालिका',
    'उपमहानगरपालिका',
    'नगरपालिका',
    'गाउँपालिका',
  ];
  for (final suffix in suffixes) {
    if (s.endsWith(suffix)) {
      s = s.substring(0, s.length - suffix.length).trim();
      break;
    }
  }
  return s;
}

String _normNepaliBase(String input) {
  return _stripNepaliSuffix(input).replaceAll(RegExp(r'\s+'), '');
}

Map<String, dynamic> _buildMeta(String sourcesPath) {
  final lines = File(sourcesPath).readAsLinesSync(encoding: utf8);
  var releaseDate = '';
  var lastReviewed = '';
  final sources = <Map<String, String>>[];

  for (final line in lines) {
    final trimmed = line.trim();
    if (trimmed.startsWith('Release date:')) {
      releaseDate = trimmed.substring('Release date:'.length).trim();
    } else if (trimmed.startsWith('Last reviewed:')) {
      lastReviewed = trimmed.substring('Last reviewed:'.length).trim();
    } else if (trimmed.startsWith('|') &&
        !trimmed.startsWith('| Source Name') &&
        !trimmed.startsWith('| :---')) {
      final parts = trimmed.split('|').map((s) => s.trim()).toList();
      if (parts.length >= 6) {
        final url = parts[2].replaceAll('`', '').trim();
        var name = url.replaceAll('https://github.com/', '');
        if (name.isEmpty) {
          name = parts[1].replaceAll('`', '').trim();
        }

        var license = parts[4].replaceAll('`', '').trim();
        if (license.startsWith('MIT License (') && license.endsWith(')')) {
          final inner = license.substring(
            'MIT License ('.length,
            license.length - 1,
          );
          license = 'MIT, $inner';
        }

        final contents = parts[5].replaceAll('`', '').trim();

        sources.add({
          'name': name,
          'url': url,
          'downloadDate': parts[3].replaceAll('`', '').trim(),
          'license': license,
          'contents': contents,
        });
      }
    }
  }

  return {
    'sources': sources,
    'releaseDate': releaseDate,
    'lastReviewed': lastReviewed,
    'generatedAt': DateTime.now().toUtc().toIso8601String(),
  };
}

void _writeJson(String path, Object data) {
  const encoder = JsonEncoder.withIndent('  ');
  File(path).writeAsStringSync('${encoder.convert(data)}\n', encoding: utf8);
}

void _generateVerificationMarkdown(
  Directory rootDir,
  Map<String, dynamic> verificationDoc,
  List<Map<String, dynamic>> appliedOverrides,
  List<Map<String, dynamic>> appliedManualAliases,
) {
  final buffer = StringBuffer();
  buffer.writeln('# Dataset Verification & Cross-Referencing Report');
  buffer.writeln();
  buffer.writeln(
    'This document catalogs cross-source discrepancies and verification status among the three upstream open datasets used in this project:',
  );
  buffer.writeln('- `sagautam5/local-states-nepal` (primary source)');
  buffer.writeln(
    '- `younginnovations/nepal-locallevel-map` (secondary source)',
  );
  buffer.writeln('- `bedbyaspokhrel/nepal-geo-data` (tertiary source)');
  buffer.writeln();

  // 0. Corrections applied
  buffer.writeln('## Corrections applied (${appliedOverrides.length})');
  buffer.writeln();
  buffer.writeln(
    'Verified field-level corrections applied via `data/overrides.json` (previous values are retained as search aliases):',
  );
  buffer.writeln();
  buffer.writeln(
    '| ID | Name | Field | Old Value | New Value | Reason | Verified Against |',
  );
  buffer.writeln('| :---: | :--- | :--- | :---: | :---: | :--- | :--- |');
  for (final o in appliedOverrides) {
    buffer.writeln(
      '| ${o['id']} | ${o['name']} | `${o['field']}` | ${o['oldValue']} | ${o['newValue']} | ${o['reason']} | ${o['verifiedAgainst']} |',
    );
  }
  buffer.writeln();

  // 1. Known spelling differences (unverified)
  final unverifiedSpellings = appliedManualAliases
      .where((a) => a['status'] == 'unverified-spelling')
      .toList();
  buffer.writeln(
    '## Known spelling differences (unverified) (${unverifiedSpellings.length})',
  );
  buffer.writeln();
  buffer.writeln(
    'Spelling variants between district and local level names in the upstream sources; stored names are unchanged and the alternate forms are added as search aliases:',
  );
  buffer.writeln();
  buffer.writeln('| Entity | ID | Stored Name | Alias |');
  buffer.writeln('| :--- | :---: | :---: | :---: |');
  for (final s in unverifiedSpellings) {
    buffer.writeln(
      '| ${s['entity']} | ${s['id']} | ${s['storedName']} | ${s['alias']} |',
    );
  }
  buffer.writeln();

  // 1. Unverified Conflicts
  final conflicts =
      (verificationDoc['conflicts'] as List<dynamic>? ?? const []);
  buffer.writeln('## Unverified Conflicts (${conflicts.length})');
  buffer.writeln();
  buffer.writeln(
    'The following records exhibit conflicts between sources that could not be reconciled automatically and are marked as unverified:',
  );
  buffer.writeln();
  buffer.writeln(
    '| ID | Local Level | District | Field | Primary (`sagautam5`) | Alternative (`younginnovations`) | Status |',
  );
  buffer.writeln('| :---: | :--- | :--- | :--- | :---: | :---: | :---: |');
  for (final c in conflicts) {
    final m = c as Map<String, dynamic>;
    buffer.writeln(
      '| ${m['id']} | ${m['nameEn']} | ${m['district']} | `${m['field']}` | ${m['sagautam5Value']} | ${m['otherValue']} | `${m['status']}` |',
    );
  }
  buffer.writeln();

  // 2. Pending Matches
  final pending =
      (verificationDoc['pendingMatches'] as List<dynamic>? ?? const []);
  buffer.writeln('## Pending Matches (${pending.length})');
  buffer.writeln();
  buffer.writeln(
    'Records matched by elimination (e.g. type and ward count) rather than name, pending manual field verification:',
  );
  buffer.writeln();
  buffer.writeln(
    '| Source | Source Name | District | Candidate ID | Match Basis | Status |',
  );
  buffer.writeln('| :--- | :--- | :--- | :---: | :--- | :---: |');
  for (final p in pending) {
    final m = p as Map<String, dynamic>;
    buffer.writeln(
      '| ${m['source']} | ${m['sourceName']} | ${m['sourceDistrict']} | ${m['candidateId']} | ${m['basis']} | `${m['status']}` |',
    );
  }
  buffer.writeln();

  // 3. Hold Items
  final hold = (verificationDoc['hold'] as List<dynamic>? ?? const []);
  buffer.writeln('## Hold Items (${hold.length})');
  buffer.writeln();
  buffer.writeln(
    'Entries in secondary datasets that do not map to official 753 local level definitions or require manual investigation:',
  );
  buffer.writeln();
  buffer.writeln('| Source | Source Name | District | Status |');
  buffer.writeln('| :--- | :--- | :--- | :---: |');
  for (final h in hold) {
    final m = h as Map<String, dynamic>;
    buffer.writeln(
      '| ${m['source']} | ${m['sourceName']} | ${m['sourceDistrict']} | `${m['status']}` |',
    );
  }

  final mdContent = buffer.toString();
  final outPaths = [
    '${rootDir.path}${Platform.pathSeparator}VERIFICATION.md',
    '${rootDir.path}${Platform.pathSeparator}nepal_address${Platform.pathSeparator}VERIFICATION.md',
    '${rootDir.path}${Platform.pathSeparator}nepal_address_flutter${Platform.pathSeparator}VERIFICATION.md',
  ];
  for (final path in outPaths) {
    final outFile = File(path);
    outFile.writeAsStringSync(mdContent);
    stdout.writeln('Generated ${outFile.path}');
  }
}
