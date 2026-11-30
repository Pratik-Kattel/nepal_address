import 'local_level_type.dart';

/// Represents a local level administrative unit (स्थानीय तह / पालिका) in Nepal.
class LocalLevel {
  /// Unique 1-based identifier for the local level (1 to 753).
  final int id;

  /// Official English name of the local level.
  final String nameEn;

  /// Official Nepali (Devanagari) name of the local level.
  final String nameNp;

  /// Identifier of the district this local level belongs to (1 to 77).
  final int districtId;

  /// Identifier of the province this local level belongs to (1 to 7).
  final int provinceId;

  /// Administrative classification type of this local level.
  final LocalLevelType type;

  /// Total number of administrative wards in this local level.
  final int wardCount;

  /// Alternative names, spelling variants, and historical designations.
  final List<String> aliases;

  /// Creates an immutable [LocalLevel] instance.
  const LocalLevel({
    required this.id,
    required this.nameEn,
    required this.nameNp,
    required this.districtId,
    required this.provinceId,
    required this.type,
    required this.wardCount,
    this.aliases = const [],
  });

  /// Deserializes a [LocalLevel] from a JSON map matching `local_levels.json`.
  factory LocalLevel.fromJson(Map<String, dynamic> json) {
    return LocalLevel(
      id: json['id'] as int,
      nameEn: json['nameEn'] as String,
      nameNp: json['nameNp'] as String,
      districtId: json['districtId'] as int,
      provinceId: json['provinceId'] as int,
      type: LocalLevelType.fromJson(json['type'] as String),
      wardCount: json['wardCount'] as int,
      aliases:
          (json['aliases'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList(growable: false) ??
          const [],
    );
  }

  /// Serializes this [LocalLevel] to a JSON map.
  Map<String, dynamic> toJson() => {
    'id': id,
    'nameEn': nameEn,
    'nameNp': nameNp,
    'districtId': districtId,
    'provinceId': provinceId,
    'type': type.toJson(),
    'wardCount': wardCount,
    'aliases': aliases,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocalLevel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          nameEn == other.nameEn &&
          nameNp == other.nameNp &&
          districtId == other.districtId &&
          provinceId == other.provinceId &&
          type == other.type &&
          wardCount == other.wardCount &&
          _listEquals(aliases, other.aliases);

  @override
  int get hashCode => Object.hash(
    id,
    nameEn,
    nameNp,
    districtId,
    provinceId,
    type,
    wardCount,
    Object.hashAll(aliases),
  );

  @override
  String toString() =>
      'LocalLevel(id: $id, nameEn: $nameEn, nameNp: $nameNp, districtId: $districtId, provinceId: $provinceId, type: $type, wardCount: $wardCount, aliases: $aliases)';

  static bool _listEquals(List<String> a, List<String> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
