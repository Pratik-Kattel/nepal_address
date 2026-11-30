/// Information about an upstream data source used to compile this package.
class DataSource {
  /// Name or identifier of the data source.
  final String name;

  /// Web URL of the repository or source dataset.
  final String url;

  /// Date when the raw data was retrieved (YYYY-MM-DD).
  final String downloadDate;

  /// License governing the source dataset.
  final String license;

  /// Summary description of the dataset contents.
  final String contents;

  /// Creates an immutable [DataSource] record.
  const DataSource({
    required this.name,
    required this.url,
    required this.downloadDate,
    required this.license,
    required this.contents,
  });

  /// Deserializes a [DataSource] from a JSON map.
  factory DataSource.fromJson(Map<String, dynamic> json) {
    return DataSource(
      name: json['name'] as String,
      url: json['url'] as String,
      downloadDate: json['downloadDate'] as String,
      license: json['license'] as String,
      contents: json['contents'] as String,
    );
  }

  /// Serializes this [DataSource] to a JSON map.
  Map<String, dynamic> toJson() => {
    'name': name,
    'url': url,
    'downloadDate': downloadDate,
    'license': license,
    'contents': contents,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DataSource &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          url == other.url &&
          downloadDate == other.downloadDate &&
          license == other.license &&
          contents == other.contents;

  @override
  int get hashCode => Object.hash(name, url, downloadDate, license, contents);

  @override
  String toString() =>
      'DataSource(name: $name, url: $url, downloadDate: $downloadDate, license: $license)';
}

/// Verification metrics and cross-referencing counts from dataset compilation.
class VerificationCounts {
  /// Total number of official local levels verified (753).
  final int totalLocalLevels;

  /// Number of cross-source field conflicts remaining unverified.
  final int unverifiedConflicts;

  /// Number of unmatched records pending manual verification.
  final int pendingMatches;

  /// Number of non-local-level or ambiguous entries held from automatic matching.
  final int holdItems;

  /// Creates an immutable [VerificationCounts] record.
  const VerificationCounts({
    required this.totalLocalLevels,
    required this.unverifiedConflicts,
    required this.pendingMatches,
    required this.holdItems,
  });

  /// Deserializes [VerificationCounts] from a JSON map matching `meta.json`.
  factory VerificationCounts.fromJson(Map<String, dynamic> json) {
    return VerificationCounts(
      totalLocalLevels: json['totalLocalLevels'] as int,
      unverifiedConflicts: json['unverifiedConflicts'] as int,
      pendingMatches: json['pendingMatches'] as int,
      holdItems: json['holdItems'] as int,
    );
  }

  /// Serializes this [VerificationCounts] to a JSON map.
  Map<String, dynamic> toJson() => {
    'totalLocalLevels': totalLocalLevels,
    'unverifiedConflicts': unverifiedConflicts,
    'pendingMatches': pendingMatches,
    'holdItems': holdItems,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VerificationCounts &&
          runtimeType == other.runtimeType &&
          totalLocalLevels == other.totalLocalLevels &&
          unverifiedConflicts == other.unverifiedConflicts &&
          pendingMatches == other.pendingMatches &&
          holdItems == other.holdItems;

  @override
  int get hashCode => Object.hash(
    totalLocalLevels,
    unverifiedConflicts,
    pendingMatches,
    holdItems,
  );

  @override
  String toString() =>
      'VerificationCounts(totalLocalLevels: $totalLocalLevels, unverifiedConflicts: $unverifiedConflicts, pendingMatches: $pendingMatches, holdItems: $holdItems)';
}

/// Metadata and provenance information about the compiled dataset.
class DataInfo {
  /// List of third-party datasets used to construct the data.
  final List<DataSource> sources;

  /// Publication/release date of the dataset (YYYY-MM-DD).
  final String releaseDate;

  /// Date when cross-source data was last reviewed (YYYY-MM-DD).
  final String lastReviewed;

  /// ISO 8601 UTC timestamp when data was built.
  final String generatedAt;

  /// Verification status and anomaly counts.
  final VerificationCounts verification;

  /// Creates an immutable [DataInfo] instance.
  const DataInfo({
    required this.sources,
    required this.releaseDate,
    required this.lastReviewed,
    required this.generatedAt,
    required this.verification,
  });

  /// Deserializes [DataInfo] from a JSON map matching `meta.json`.
  factory DataInfo.fromJson(Map<String, dynamic> json) {
    return DataInfo(
      sources: (json['sources'] as List<dynamic>)
          .map((e) => DataSource.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
      releaseDate: json['releaseDate'] as String,
      lastReviewed: json['lastReviewed'] as String,
      generatedAt: json['generatedAt'] as String,
      verification: VerificationCounts.fromJson(
        json['verification'] as Map<String, dynamic>,
      ),
    );
  }

  /// Serializes this [DataInfo] to a JSON map.
  Map<String, dynamic> toJson() => {
    'sources': sources.map((s) => s.toJson()).toList(),
    'releaseDate': releaseDate,
    'lastReviewed': lastReviewed,
    'generatedAt': generatedAt,
    'verification': verification.toJson(),
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DataInfo &&
          runtimeType == other.runtimeType &&
          releaseDate == other.releaseDate &&
          lastReviewed == other.lastReviewed &&
          generatedAt == other.generatedAt &&
          verification == other.verification &&
          _listEquals(sources, other.sources);

  @override
  int get hashCode => Object.hash(
    releaseDate,
    lastReviewed,
    generatedAt,
    verification,
    Object.hashAll(sources),
  );

  @override
  String toString() =>
      'DataInfo(releaseDate: $releaseDate, lastReviewed: $lastReviewed, generatedAt: $generatedAt, verification: $verification)';

  static bool _listEquals(List<DataSource> a, List<DataSource> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
