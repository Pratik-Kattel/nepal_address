import '../data/data_info.dart' as src_data;
import '../data/districts.dart' as src_data;
import '../data/local_levels.dart' as src_data;
import '../data/provinces.dart' as src_data;
import '../data/wards.dart' as src_data;
import '../models/data_info.dart';
import '../models/district.dart';
import '../models/local_level.dart';
import '../models/province.dart';
import '../models/ward.dart';
import '../search/search_engine.dart';
import '../search/search_models.dart';

/// Static query API providing high-performance, indexed lookups for Nepal's
/// administrative divisions (Provinces, Districts, Local Levels, and Wards).
///
/// All methods are static and lookups are indexed in memory lazily with O(1) efficiency.
/// All returned collections are unmodifiable and preserve official data order.
abstract final class NepalAddress {
  NepalAddress._();

  static List<Province>? _provinces;
  static List<District>? _districts;
  static List<LocalLevel>? _localLevels;

  static Map<int, Province>? _provincesById;
  static Map<int, District>? _districtsById;
  static Map<int, LocalLevel>? _localLevelsById;

  static Map<int, List<District>>? _districtsByProvinceId;
  static Map<int, List<LocalLevel>>? _localLevelsByDistrictId;
  static Map<int, List<LocalLevel>>? _localLevelsByProvinceId;
  static final Map<int, List<Ward>> _wardsByLocalLevelId = {};

  /// All 7 provinces of Nepal, as an unmodifiable list in official order.
  static List<Province> get provinces =>
      _provinces ??= List<Province>.unmodifiable(src_data.provinces);

  /// All 77 administrative districts of Nepal, as an unmodifiable list in official order.
  static List<District> get districts =>
      _districts ??= List<District>.unmodifiable(src_data.districts);

  /// All 753 local levels (palikas) of Nepal, as an unmodifiable list in official order.
  static List<LocalLevel> get localLevels =>
      _localLevels ??= List<LocalLevel>.unmodifiable(src_data.localLevels);

  /// All 6,743 administrative wards across Nepal, lazily generated in official order.
  static List<Ward> get wards => src_data.wards;

  /// Provenance, release metadata, and cross-verification counts for the dataset.
  static DataInfo get dataInfo => src_data.dataInfo;

  /// Returns the [Province] with the specified [id], or `null` if not found.
  static Province? getProvinceById(int id) {
    _provincesById ??= {for (final p in provinces) p.id: p};
    return _provincesById![id];
  }

  /// Returns the [District] with the specified [id], or `null` if not found.
  static District? getDistrictById(int id) {
    _districtsById ??= {for (final d in districts) d.id: d};
    return _districtsById![id];
  }

  /// Returns the [LocalLevel] with the specified [id], or `null` if not found.
  static LocalLevel? getLocalLevelById(int id) {
    _localLevelsById ??= {for (final l in localLevels) l.id: l};
    return _localLevelsById![id];
  }

  /// Returns all [District]s belonging to the province with [provinceId].
  ///
  /// Returns an empty unmodifiable list if [provinceId] is invalid or has no districts.
  static List<District> getDistrictsByProvinceId(int provinceId) {
    _initDistrictsByProvince();
    return _districtsByProvinceId![provinceId] ?? const [];
  }

  /// Returns all [LocalLevel]s belonging to the district with [districtId].
  ///
  /// Returns an empty unmodifiable list if [districtId] is invalid or has no local levels.
  static List<LocalLevel> getLocalLevelsByDistrictId(int districtId) {
    _initLocalLevelsByDistrict();
    return _localLevelsByDistrictId![districtId] ?? const [];
  }

  /// Returns all [LocalLevel]s belonging to the province with [provinceId].
  ///
  /// Returns an empty unmodifiable list if [provinceId] is invalid or has no local levels.
  static List<LocalLevel> getLocalLevelsByProvinceId(int provinceId) {
    _initLocalLevelsByProvince();
    return _localLevelsByProvinceId![provinceId] ?? const [];
  }

  /// Returns all [Ward]s belonging to the local level with [localLevelId].
  ///
  /// Returns an empty unmodifiable list if [localLevelId] is invalid or not found.
  static List<Ward> getWardsByLocalLevelId(int localLevelId) {
    final cached = _wardsByLocalLevelId[localLevelId];
    if (cached != null) return cached;

    final level = getLocalLevelById(localLevelId);
    if (level == null) return const [];

    final list = List<Ward>.unmodifiable(src_data.wardsOf(level));
    _wardsByLocalLevelId[localLevelId] = list;
    return list;
  }

  /// Returns the [Ward] corresponding to [localLevelId] and ward [number].
  ///
  /// Returns `null` if [localLevelId] is not found or [number] is outside `1..wardCount`.
  static Ward? getWard(int localLevelId, int number) {
    if (number < 1) return null;
    final level = getLocalLevelById(localLevelId);
    if (level == null || number > level.wardCount) return null;

    final wardList = getWardsByLocalLevelId(localLevelId);
    return wardList[number - 1];
  }

  /// Returns the parent [Province] of the given [district], or `null` if not found.
  static Province? getProvinceOf(District district) =>
      getProvinceById(district.provinceId);

  /// Returns the parent [District] of the given [localLevel], or `null` if not found.
  static District? getDistrictOf(LocalLevel localLevel) =>
      getDistrictById(localLevel.districtId);

  /// Returns the parent [LocalLevel] of the given [ward], or `null` if not found.
  static LocalLevel? getLocalLevelOf(Ward ward) =>
      getLocalLevelById(ward.localLevelId);

  /// Searches provinces, districts, and local levels matching [query].
  ///
  /// Supports English names, Nepali (Devanagari) script, Romanized phonetic spellings,
  /// and registered aliases.
  ///
  /// Results are scored and ranked according to the following order:
  /// 1. **Match Type**: `exact` > `prefix` > `wordPrefix` > `contains` > `fuzzy`.
  /// 2. **Score**: Higher match score ranks first.
  ///
  /// Within the same `matchType` and `score`, tie-breaks are resolved in order:
  /// 1. **Primary Name vs Alias**: A match on the primary name (`nameEn` or `nameNp`) ranks before a match on an alias.
  /// 2. **Matched Text Length**: Shorter names rank higher.
  /// 3. **Administrative Level**: Higher tiers rank first ([SearchLevel.province] > [SearchLevel.district] > [SearchLevel.localLevel]).
  /// 4. **Deterministic Tie-Break**: Alphabetical ordering by [SearchResult.fullPathEn].
  ///
  /// Options:
  /// - [scope]: Restricts results to a specific [SearchScope.provinceId] or [SearchScope.districtId].
  /// - [levels]: Filters by administrative tier ([SearchLevel.province], [SearchLevel.district], [SearchLevel.localLevel]).
  /// - [limit]: Maximum number of results to return (defaults to 20).
  static List<SearchResult> search(
    String query, {
    SearchScope? scope,
    Set<SearchLevel>? levels,
    int limit = 20,
  }) => SearchEngine.search(query, scope: scope, levels: levels, limit: limit);

  static void _initDistrictsByProvince() {
    if (_districtsByProvinceId != null) return;
    final map = <int, List<District>>{};
    for (final d in districts) {
      (map[d.provinceId] ??= []).add(d);
    }
    _districtsByProvinceId = {
      for (final entry in map.entries)
        entry.key: List<District>.unmodifiable(entry.value),
    };
  }

  static void _initLocalLevelsByDistrict() {
    if (_localLevelsByDistrictId != null) return;
    final map = <int, List<LocalLevel>>{};
    for (final l in localLevels) {
      (map[l.districtId] ??= []).add(l);
    }
    _localLevelsByDistrictId = {
      for (final entry in map.entries)
        entry.key: List<LocalLevel>.unmodifiable(entry.value),
    };
  }

  static void _initLocalLevelsByProvince() {
    if (_localLevelsByProvinceId != null) return;
    final map = <int, List<LocalLevel>>{};
    for (final l in localLevels) {
      (map[l.provinceId] ??= []).add(l);
    }
    _localLevelsByProvinceId = {
      for (final entry in map.entries)
        entry.key: List<LocalLevel>.unmodifiable(entry.value),
    };
  }
}
