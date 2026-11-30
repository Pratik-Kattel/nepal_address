/// Represents an administrative ward (वडा) within a local level in Nepal.
class Ward {
  /// Unique identifier calculated as `localLevelId * 100 + number`.
  final int id;

  /// Ward number within its parent local level (1-indexed).
  final int number;

  /// Identifier of the parent local level this ward belongs to.
  final int localLevelId;

  /// Creates an immutable [Ward] instance.
  const Ward({
    required this.id,
    required this.number,
    required this.localLevelId,
  });

  /// Deserializes a [Ward] from a JSON map matching `wards.json`.
  factory Ward.fromJson(Map<String, dynamic> json) {
    return Ward(
      id: json['id'] as int,
      number: json['number'] as int,
      localLevelId: json['localLevelId'] as int,
    );
  }

  /// Serializes this [Ward] to a JSON map.
  Map<String, dynamic> toJson() => {
    'id': id,
    'number': number,
    'localLevelId': localLevelId,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Ward &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          number == other.number &&
          localLevelId == other.localLevelId;

  @override
  int get hashCode => Object.hash(id, number, localLevelId);

  @override
  String toString() =>
      'Ward(id: $id, number: $number, localLevelId: $localLevelId)';
}
