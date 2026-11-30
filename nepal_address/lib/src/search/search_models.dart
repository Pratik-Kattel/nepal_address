import '../models/district.dart';
import '../models/local_level.dart';
import '../models/province.dart';

/// Administrative level targeted in search.
enum SearchLevel {
  /// Province tier (प्रदेश).
  province,

  /// District tier (जिल्ला).
  district,

  /// Local level tier (पालिका).
  localLevel,
}

/// The classification of match found during search.
enum MatchType {
  /// Exact string or normalized phonetic match.
  exact,

  /// Prefix match at the beginning of the name.
  prefix,

  /// Prefix match on an individual word within the name.
  wordPrefix,

  /// Substring match anywhere within the name.
  contains,

  /// Approximate match based on edit distance.
  fuzzy,
}

/// Scope constraints for filtering address search results.
class SearchScope {
  /// Filter results to a specific province by its identifier (1 to 7).
  final int? provinceId;

  /// Filter results to a specific district by its identifier (1 to 77).
  final int? districtId;

  /// Creates a constant [SearchScope].
  const SearchScope({this.provinceId, this.districtId});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SearchScope &&
          runtimeType == other.runtimeType &&
          provinceId == other.provinceId &&
          districtId == other.districtId;

  @override
  int get hashCode => Object.hash(provinceId, districtId);

  @override
  String toString() =>
      'SearchScope(provinceId: $provinceId, districtId: $districtId)';
}

/// Represents an individual match from an address search query.
class SearchResult {
  /// Administrative tier of the matched item.
  final SearchLevel level;

  /// The underlying matched entity ([Province], [District], or [LocalLevel]).
  final Object item;

  /// Relevance score from 0.0 (lowest) to 1.0 (exact match).
  final double score;

  /// The original name or alias text that matched the query.
  final String matchedText;

  /// The category of string match found.
  final MatchType matchType;

  /// Full hierarchical path in English (e.g. "Shadanand, Bhojpur, Koshi Province").
  final String fullPathEn;

  /// Full hierarchical path in Nepali (e.g. "षडानन्द, भोजपुर, काेशी प्रदेश").
  final String fullPathNp;

  /// Whether the match was found on an alias rather than a primary name ([nameEn] or [nameNp]).
  ///
  /// In search ranking tie-breaks, a match on an entity's primary name (`isAlias == false`)
  /// outranks an alias match (`isAlias == true`) when their match types and scores are equal.
  final bool isAlias;

  /// Creates an immutable [SearchResult].
  const SearchResult({
    required this.level,
    required this.item,
    required this.score,
    required this.matchedText,
    required this.matchType,
    required this.fullPathEn,
    required this.fullPathNp,
    this.isAlias = false,
  });

  /// Whether the match was found on the entity's primary name ([nameEn] or [nameNp]).
  bool get isPrimaryName => !isAlias;

  /// The matched item cast to [Province], or `null` if not a province.
  Province? get asProvince => item is Province ? item as Province : null;

  /// The matched item cast to [District], or `null` if not a district.
  District? get asDistrict => item is District ? item as District : null;

  /// The matched item cast to [LocalLevel], or `null` if not a local level.
  LocalLevel? get asLocalLevel =>
      item is LocalLevel ? item as LocalLevel : null;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SearchResult &&
          runtimeType == other.runtimeType &&
          level == other.level &&
          item == other.item &&
          score == other.score &&
          matchedText == other.matchedText &&
          matchType == other.matchType &&
          fullPathEn == other.fullPathEn &&
          fullPathNp == other.fullPathNp &&
          isAlias == other.isAlias;

  @override
  int get hashCode => Object.hash(
    level,
    item,
    score,
    matchedText,
    matchType,
    fullPathEn,
    fullPathNp,
    isAlias,
  );

  @override
  String toString() =>
      'SearchResult(level: $level, matchType: $matchType, score: $score, matchedText: "$matchedText", isAlias: $isAlias, path: "$fullPathEn")';
}
