import 'district.dart';
import 'local_level.dart';
import 'nepal_address_language.dart';
import 'province.dart';
import 'ward.dart';

export 'nepal_address_language.dart';

/// The order in which address components are arranged when formatted.
enum AddressOrder {
  /// Specific to general: Ward -> Local Level -> District -> Province.
  ascending,

  /// General to specific: Province -> District -> Local Level -> Ward.
  descending,
}

/// Represents a selected or in-progress address in Nepal.
///
/// Holds identifiers and optional display names for Province, District, Local Level,
/// and Ward. Provides formatting helpers in English, Nepali, and bilingual styles.
class SelectedAddress {
  /// Unique identifier of the selected province (1 to 7), or `null`.
  final int? provinceId;

  /// Unique identifier of the selected district (1 to 77), or `null`.
  final int? districtId;

  /// Unique identifier of the selected local level (1 to 753), or `null`.
  final int? localLevelId;

  /// Selected ward number within the local level, or `null`.
  final int? wardNumber;

  /// English name of the selected province, if available.
  final String? provinceEn;

  /// Nepali name of the selected province, if available.
  final String? provinceNp;

  /// English name of the selected district, if available.
  final String? districtEn;

  /// Nepali name of the selected district, if available.
  final String? districtNp;

  /// English name of the selected local level, if available.
  final String? localLevelEn;

  /// Nepali name of the selected local level, if available.
  final String? localLevelNp;

  /// Creates an immutable [SelectedAddress].
  const SelectedAddress({
    this.provinceId,
    this.districtId,
    this.localLevelId,
    this.wardNumber,
    this.provinceEn,
    this.provinceNp,
    this.districtEn,
    this.districtNp,
    this.localLevelEn,
    this.localLevelNp,
  });

  /// Creates a [SelectedAddress] populated directly from entity models.
  factory SelectedAddress.fromEntities({
    Province? province,
    District? district,
    LocalLevel? localLevel,
    Ward? ward,
    int? wardNumber,
  }) {
    return SelectedAddress(
      provinceId:
          province?.id ?? district?.provinceId ?? localLevel?.provinceId,
      districtId: district?.id ?? localLevel?.districtId,
      localLevelId: localLevel?.id ?? ward?.localLevelId,
      wardNumber: ward?.number ?? wardNumber,
      provinceEn: province?.nameEn,
      provinceNp: province?.nameNp,
      districtEn: district?.nameEn,
      districtNp: district?.nameNp,
      localLevelEn: localLevel?.nameEn,
      localLevelNp: localLevel?.nameNp,
    );
  }

  /// Deserializes a [SelectedAddress] from a JSON map.
  factory SelectedAddress.fromJson(Map<String, dynamic> json) {
    return SelectedAddress(
      provinceId: json['provinceId'] as int?,
      districtId: json['districtId'] as int?,
      localLevelId: json['localLevelId'] as int?,
      wardNumber: json['wardNumber'] as int?,
      provinceEn: json['provinceEn'] as String?,
      provinceNp: json['provinceNp'] as String?,
      districtEn: json['districtEn'] as String?,
      districtNp: json['districtNp'] as String?,
      localLevelEn: json['localLevelEn'] as String?,
      localLevelNp: json['localLevelNp'] as String?,
    );
  }

  /// Serializes this [SelectedAddress] to a JSON map.
  Map<String, dynamic> toJson() => {
    if (provinceId != null) 'provinceId': provinceId,
    if (districtId != null) 'districtId': districtId,
    if (localLevelId != null) 'localLevelId': localLevelId,
    if (wardNumber != null) 'wardNumber': wardNumber,
    if (provinceEn != null) 'provinceEn': provinceEn,
    if (provinceNp != null) 'provinceNp': provinceNp,
    if (districtEn != null) 'districtEn': districtEn,
    if (districtNp != null) 'districtNp': districtNp,
    if (localLevelEn != null) 'localLevelEn': localLevelEn,
    if (localLevelNp != null) 'localLevelNp': localLevelNp,
  };

  /// Formatted English address in ascending order (e.g. "Ward 1, Shadanand, Bhojpur, Koshi Province").
  String get en => formatted(language: NepalAddressLanguage.english);

  /// Formatted Nepali address in ascending order (e.g. "वडा नं. १, षडानन्द, भोजपुर, काेशी प्रदेश").
  String get np => formatted(language: NepalAddressLanguage.nepali);

  /// Formatted bilingual address in ascending order.
  String get bilingual => formatted(language: NepalAddressLanguage.bilingual);

  /// Formats the selected address into a delimited string.
  ///
  /// - [separator] is placed between address components (default: `", "`).
  /// - [order] controls ascending (ward to province) or descending sequence (default: [AddressOrder.ascending]).
  /// - [language] selects the language display style (default: [NepalAddressLanguage.english]).
  String formatted({
    String separator = ', ',
    AddressOrder order = AddressOrder.ascending,
    NepalAddressLanguage language = NepalAddressLanguage.english,
  }) {
    final wardPart = _formatWard(language);
    final localLevelPart = _formatLocalLevel(language);
    final districtPart = _formatDistrict(language);
    final provincePart = _formatProvince(language);

    final parts = order == AddressOrder.ascending
        ? [wardPart, localLevelPart, districtPart, provincePart]
        : [provincePart, districtPart, localLevelPart, wardPart];

    return parts
        .where((p) => p != null && p.isNotEmpty)
        .cast<String>()
        .join(separator);
  }

  /// Creates a copy of this [SelectedAddress] with given fields replaced.
  SelectedAddress copyWith({
    int? provinceId,
    int? districtId,
    int? localLevelId,
    int? wardNumber,
    String? provinceEn,
    String? provinceNp,
    String? districtEn,
    String? districtNp,
    String? localLevelEn,
    String? localLevelNp,
  }) {
    return SelectedAddress(
      provinceId: provinceId ?? this.provinceId,
      districtId: districtId ?? this.districtId,
      localLevelId: localLevelId ?? this.localLevelId,
      wardNumber: wardNumber ?? this.wardNumber,
      provinceEn: provinceEn ?? this.provinceEn,
      provinceNp: provinceNp ?? this.provinceNp,
      districtEn: districtEn ?? this.districtEn,
      districtNp: districtNp ?? this.districtNp,
      localLevelEn: localLevelEn ?? this.localLevelEn,
      localLevelNp: localLevelNp ?? this.localLevelNp,
    );
  }

  String? _formatWard(NepalAddressLanguage language) {
    if (wardNumber == null) return null;
    final devanagariNum = _toDevanagariDigits(wardNumber!);
    switch (language) {
      case NepalAddressLanguage.english:
        return 'Ward $wardNumber';
      case NepalAddressLanguage.nepali:
        return 'वडा नं. $devanagariNum';
      case NepalAddressLanguage.bilingual:
        return 'Ward $wardNumber (वडा नं. $devanagariNum)';
    }
  }

  String? _formatLocalLevel(NepalAddressLanguage language) {
    switch (language) {
      case NepalAddressLanguage.english:
        return localLevelEn ??
            (localLevelId != null ? 'Local Level $localLevelId' : null);
      case NepalAddressLanguage.nepali:
        return localLevelNp ??
            (localLevelId != null
                ? 'स्थानीय तह ${_toDevanagariDigits(localLevelId!)}'
                : null);
      case NepalAddressLanguage.bilingual:
        if (localLevelEn != null && localLevelNp != null) {
          return '$localLevelEn ($localLevelNp)';
        }
        return localLevelEn ??
            localLevelNp ??
            (localLevelId != null
                ? 'Local Level $localLevelId (स्थानीय तह ${_toDevanagariDigits(localLevelId!)})'
                : null);
    }
  }

  String? _formatDistrict(NepalAddressLanguage language) {
    switch (language) {
      case NepalAddressLanguage.english:
        return districtEn ??
            (districtId != null ? 'District $districtId' : null);
      case NepalAddressLanguage.nepali:
        return districtNp ??
            (districtId != null
                ? 'जिल्ला ${_toDevanagariDigits(districtId!)}'
                : null);
      case NepalAddressLanguage.bilingual:
        if (districtEn != null && districtNp != null) {
          return '$districtEn ($districtNp)';
        }
        return districtEn ??
            districtNp ??
            (districtId != null
                ? 'District $districtId (जिल्ला ${_toDevanagariDigits(districtId!)})'
                : null);
    }
  }

  String? _formatProvince(NepalAddressLanguage language) {
    switch (language) {
      case NepalAddressLanguage.english:
        return provinceEn ??
            (provinceId != null ? 'Province $provinceId' : null);
      case NepalAddressLanguage.nepali:
        return provinceNp ??
            (provinceId != null
                ? 'प्रदेश ${_toDevanagariDigits(provinceId!)}'
                : null);
      case NepalAddressLanguage.bilingual:
        if (provinceEn != null && provinceNp != null) {
          return '$provinceEn ($provinceNp)';
        }
        return provinceEn ??
            provinceNp ??
            (provinceId != null
                ? 'Province $provinceId (प्रदेश ${_toDevanagariDigits(provinceId!)})'
                : null);
    }
  }

  static String _toDevanagariDigits(int number) {
    const devanagariDigits = ['०', '१', '२', '३', '४', '५', '६', '७', '८', '९'];
    final s = number.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      final code = s.codeUnitAt(i);
      if (code >= 48 && code <= 57) {
        buffer.write(devanagariDigits[code - 48]);
      } else {
        buffer.writeCharCode(code);
      }
    }
    return buffer.toString();
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SelectedAddress &&
          runtimeType == other.runtimeType &&
          provinceId == other.provinceId &&
          districtId == other.districtId &&
          localLevelId == other.localLevelId &&
          wardNumber == other.wardNumber &&
          provinceEn == other.provinceEn &&
          provinceNp == other.provinceNp &&
          districtEn == other.districtEn &&
          districtNp == other.districtNp &&
          localLevelEn == other.localLevelEn &&
          localLevelNp == other.localLevelNp;

  @override
  int get hashCode => Object.hash(
    provinceId,
    districtId,
    localLevelId,
    wardNumber,
    provinceEn,
    provinceNp,
    districtEn,
    districtNp,
    localLevelEn,
    localLevelNp,
  );

  @override
  String toString() =>
      'SelectedAddress(provinceId: $provinceId, districtId: $districtId, localLevelId: $localLevelId, wardNumber: $wardNumber, en: "$en")';
}
