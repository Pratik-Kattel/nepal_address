/// Represents the administrative classification of a local level (Palika) in Nepal.
enum LocalLevelType {
  /// Metropolitan City (महानगरपालिका).
  metropolitanCity('metropolitanCity', 'Metropolitan City', 'महानगरपालिका'),

  /// Sub-Metropolitan City (उपमहानगरपालिका).
  subMetropolitanCity(
    'subMetropolitanCity',
    'Sub-Metropolitan City',
    'उपमहानगरपालिका',
  ),

  /// Municipality (नगरपालिका).
  municipality('municipality', 'Municipality', 'नगरपालिका'),

  /// Rural Municipality (गाउँपालिका).
  ruralMunicipality('ruralMunicipality', 'Rural Municipality', 'गाउँपालिका');

  /// The JSON string representation of this type.
  final String value;

  /// English human-readable label for this local level type.
  final String nameEn;

  /// Nepali human-readable label for this local level type.
  final String nameNp;

  /// Creates a constant [LocalLevelType].
  const LocalLevelType(this.value, this.nameEn, this.nameNp);

  /// Converts a JSON string value to [LocalLevelType].
  ///
  /// Throws [ArgumentError] if [value] is not a recognized local level type.
  factory LocalLevelType.fromJson(String value) {
    for (final type in LocalLevelType.values) {
      if (type.value == value || type.name == value) {
        return type;
      }
    }
    throw ArgumentError.value(value, 'value', 'Unknown local level type');
  }

  /// Converts this [LocalLevelType] to its JSON string representation.
  String toJson() => value;

  @override
  String toString() => value;
}
