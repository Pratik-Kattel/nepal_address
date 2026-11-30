/// Represents an administrative district (जिल्ला) in Nepal.
class District {
  /// Unique 1-based identifier for the district (1 to 77).
  final int id;

  /// Official English name of the district.
  final String nameEn;

  /// Official Nepali (Devanagari) name of the district.
  final String nameNp;

  /// Identifier of the province this district belongs to (1 to 7).
  final int provinceId;

  /// Alternative names and spelling variants.
  final List<String> aliases;

  /// Creates an immutable [District] instance.
  const District({
    required this.id,
    required this.nameEn,
    required this.nameNp,
    required this.provinceId,
    this.aliases = const [],
  });

  /// Deserializes a [District] from a JSON map matching `districts.json`.
  factory District.fromJson(Map<String, dynamic> json) {
    return District(
      id: json['id'] as int,
      nameEn: json['nameEn'] as String,
      nameNp: json['nameNp'] as String,
      provinceId: json['provinceId'] as int,
      aliases:
          (json['aliases'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList(growable: false) ??
          const [],
    );
  }

  /// Serializes this [District] to a JSON map.
  Map<String, dynamic> toJson() => {
    'id': id,
    'nameEn': nameEn,
    'nameNp': nameNp,
    'provinceId': provinceId,
    'aliases': aliases,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is District &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          nameEn == other.nameEn &&
          nameNp == other.nameNp &&
          provinceId == other.provinceId &&
          _listEquals(aliases, other.aliases);

  @override
  int get hashCode =>
      Object.hash(id, nameEn, nameNp, provinceId, Object.hashAll(aliases));

  @override
  String toString() =>
      'District(id: $id, nameEn: $nameEn, nameNp: $nameNp, provinceId: $provinceId, aliases: $aliases)';

  static bool _listEquals(List<String> a, List<String> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
