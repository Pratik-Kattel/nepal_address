/// Represents a province (प्रदेश) in Nepal.
class Province {
  /// Unique 1-based identifier for the province (1 to 7).
  final int id;

  /// Official English name of the province.
  final String nameEn;

  /// Official Nepali (Devanagari) name of the province.
  final String nameNp;

  /// Alternative names and previous designations (e.g. "Province No. 1").
  final List<String> aliases;

  /// Creates an immutable [Province] instance.
  const Province({
    required this.id,
    required this.nameEn,
    required this.nameNp,
    this.aliases = const [],
  });

  /// Deserializes a [Province] from a JSON map matching `provinces.json`.
  factory Province.fromJson(Map<String, dynamic> json) {
    return Province(
      id: json['id'] as int,
      nameEn: json['nameEn'] as String,
      nameNp: json['nameNp'] as String,
      aliases:
          (json['aliases'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList(growable: false) ??
          const [],
    );
  }

  /// Serializes this [Province] to a JSON map.
  Map<String, dynamic> toJson() => {
    'id': id,
    'nameEn': nameEn,
    'nameNp': nameNp,
    'aliases': aliases,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Province &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          nameEn == other.nameEn &&
          nameNp == other.nameNp &&
          _listEquals(aliases, other.aliases);

  @override
  int get hashCode => Object.hash(id, nameEn, nameNp, Object.hashAll(aliases));

  @override
  String toString() =>
      'Province(id: $id, nameEn: $nameEn, nameNp: $nameNp, aliases: $aliases)';

  static bool _listEquals(List<String> a, List<String> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
