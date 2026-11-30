import 'dart:convert';
import 'dart:io';

final RegExp _devanagariRegex = RegExp(r'[\u0900-\u097F]');

const Set<String> _validLocalLevelTypes = {
  'metropolitanCity',
  'subMetropolitanCity',
  'municipality',
  'ruralMunicipality',
};

void main() {
  final rootDir = _resolveWorkspaceRoot();
  final buildDir = Directory(
    '${rootDir.path}${Platform.pathSeparator}data${Platform.pathSeparator}build',
  );

  if (!buildDir.existsSync()) {
    stderr.writeln('Error: data/build directory not found at ${buildDir.path}');
    exit(1);
  }

  final provinces = _readJsonList('${buildDir.path}/provinces.json');
  final districts = _readJsonList('${buildDir.path}/districts.json');
  final localLevels = _readJsonList('${buildDir.path}/local_levels.json');
  final wards = _readJsonList('${buildDir.path}/wards.json');
  final discrepanciesDoc = _readJsonObject(
    '${buildDir.path}/discrepancies.json',
  );
  final discrepancies =
      (discrepanciesDoc['discrepancies'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>();
  final sourceDefects =
      (discrepanciesDoc['sourceDefects'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>();

  final errors = <String>[];

  // 1. Unique IDs & names on Provinces
  final provinceIds = <int>{};
  for (final p in provinces) {
    final id = p['id'] as int?;
    if (id == null) {
      errors.add('Province missing integer id: $p');
      continue;
    }
    if (!provinceIds.add(id)) {
      errors.add('Duplicate province id: $id');
    }
    _checkNames('Province', id, p, errors);
  }

  // 2. Unique IDs, parent links, & names on Districts
  final districtIds = <int>{};
  final districtProvinceById = <int, int>{};
  for (final d in districts) {
    final id = d['id'] as int?;
    final provinceId = d['provinceId'] as int?;
    if (id == null) {
      errors.add('District missing integer id: $d');
      continue;
    }
    if (!districtIds.add(id)) {
      errors.add('Duplicate district id: $id');
    }
    if (provinceId == null || !provinceIds.contains(provinceId)) {
      errors.add('Orphan district id=$id has invalid provinceId=$provinceId');
    } else {
      districtProvinceById[id] = provinceId;
    }
    _checkNames('District', id, d, errors);
  }

  // 3. Unique IDs, parent links, types, & names on LocalLevels
  final localLevelIds = <int>{};
  final expectedWardCountByLl = <int, int>{};
  final typeCounts = <String, int>{};
  var expectedTotalWards = 0;

  for (final ll in localLevels) {
    final id = ll['id'] as int?;
    final districtId = ll['districtId'] as int?;
    final provinceId = ll['provinceId'] as int?;
    final type = ll['type'] as String?;
    final wardCount = ll['wardCount'] as int?;

    if (id == null) {
      errors.add('LocalLevel missing integer id: $ll');
      continue;
    }
    if (!localLevelIds.add(id)) {
      errors.add('Duplicate localLevel id: $id');
    }
    if (districtId == null || !districtIds.contains(districtId)) {
      errors.add('Orphan localLevel id=$id has invalid districtId=$districtId');
    }
    if (provinceId == null || !provinceIds.contains(provinceId)) {
      errors.add('Orphan localLevel id=$id has invalid provinceId=$provinceId');
    } else if (districtId != null &&
        districtProvinceById.containsKey(districtId) &&
        districtProvinceById[districtId] != provinceId) {
      errors.add(
        'LocalLevel id=$id provinceId=$provinceId does not match district $districtId provinceId=${districtProvinceById[districtId]}',
      );
    }

    if (type == null || !_validLocalLevelTypes.contains(type)) {
      errors.add('LocalLevel id=$id has invalid type="$type"');
    } else {
      typeCounts[type] = (typeCounts[type] ?? 0) + 1;
    }

    if (wardCount == null || wardCount <= 0) {
      errors.add('LocalLevel id=$id has invalid wardCount=$wardCount');
    } else {
      expectedWardCountByLl[id] = wardCount;
      expectedTotalWards += wardCount;
    }

    _checkNames('LocalLevel', id, ll, errors);
  }

  // 4. Unique IDs, parent links, & ward number sequences on Wards
  final wardIds = <int>{};
  final wardNumbersByLl = <int, List<int>>{};

  for (final w in wards) {
    final id = w['id'] as int?;
    final number = w['number'] as int?;
    final localLevelId = w['localLevelId'] as int?;

    if (id == null) {
      errors.add('Ward missing integer id: $w');
      continue;
    }
    if (!wardIds.add(id)) {
      errors.add('Duplicate ward id: $id');
    }
    if (localLevelId == null || !localLevelIds.contains(localLevelId)) {
      errors.add('Orphan ward id=$id has invalid localLevelId=$localLevelId');
      continue;
    }
    if (number == null) {
      errors.add('Ward id=$id missing integer number');
      continue;
    }
    wardNumbersByLl.putIfAbsent(localLevelId, () => []).add(number);
  }

  if (wards.length != expectedTotalWards) {
    errors.add(
      'wards.json record count (${wards.length}) does not equal sum(wardCount) ($expectedTotalWards)',
    );
  }

  for (final entry in expectedWardCountByLl.entries) {
    final llId = entry.key;
    final expectedCount = entry.value;
    final actualNumbers = List<int>.from(wardNumbersByLl[llId] ?? const [])
      ..sort();
    if (actualNumbers.length != expectedCount) {
      errors.add(
        'LocalLevel id=$llId expected $expectedCount wards, found ${actualNumbers.length}',
      );
      continue;
    }
    for (var i = 0; i < expectedCount; i++) {
      if (actualNumbers[i] != i + 1) {
        errors.add(
          'LocalLevel id=$llId ward sequence mismatch: expected ${i + 1}, found ${actualNumbers[i]}',
        );
        break;
      }
    }
  }

  // 5. Report
  stdout.writeln('=== Data Validation Report ===');
  stdout.writeln('Provinces:     ${provinces.length}');
  stdout.writeln('Districts:     ${districts.length}');
  stdout.writeln('Local levels:  ${localLevels.length}');
  stdout.writeln(
    'Wards:         ${wards.length} (expected sum(wardCount): $expectedTotalWards)',
  );
  stdout.writeln('Discrepancies:  ${discrepancies.length}');
  stdout.writeln('Source defects: ${sourceDefects.length}');
  stdout.writeln('Local level types:');
  for (final type in _validLocalLevelTypes) {
    stdout.writeln('  - $type: ${typeCounts[type] ?? 0}');
  }

  if (errors.isEmpty) {
    stdout.writeln('Integrity check: PASSED (0 errors)');
  } else {
    stderr.writeln('Integrity check: FAILED (${errors.length} errors)');
    for (final err in errors) {
      stderr.writeln('  ERROR: $err');
    }
    exit(1);
  }
}

void _checkNames(
  String entity,
  int id,
  Map<String, dynamic> record,
  List<String> errors,
) {
  final nameEn = (record['nameEn'] as String?)?.trim() ?? '';
  final nameNp = (record['nameNp'] as String?)?.trim() ?? '';
  if (nameEn.isEmpty) {
    errors.add('$entity id=$id has empty nameEn');
  }
  if (nameNp.isEmpty) {
    errors.add('$entity id=$id has empty nameNp');
  } else if (!_devanagariRegex.hasMatch(nameNp)) {
    errors.add(
      '$entity id=$id nameNp="$nameNp" does not contain Devanagari characters',
    );
  }
}

Directory _resolveWorkspaceRoot() {
  final scriptDir = File.fromUri(Platform.script).parent;
  if (Directory(
    '${scriptDir.parent.path}${Platform.pathSeparator}data${Platform.pathSeparator}build',
  ).existsSync()) {
    return scriptDir.parent;
  }
  return Directory.current;
}

List<Map<String, dynamic>> _readJsonList(String path) {
  final file = File(path);
  if (!file.existsSync()) {
    stderr.writeln('Error: Required file not found at $path');
    exit(1);
  }
  final content = file.readAsStringSync(encoding: utf8);
  return (jsonDecode(content) as List<dynamic>).cast<Map<String, dynamic>>();
}

Map<String, dynamic> _readJsonObject(String path) {
  final file = File(path);
  if (!file.existsSync()) {
    stderr.writeln('Error: Required file not found at $path');
    exit(1);
  }
  final content = file.readAsStringSync(encoding: utf8);
  return jsonDecode(content) as Map<String, dynamic>;
}
