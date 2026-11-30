import 'dart:math' as math;

import '../queries/nepal_address.dart';
import 'nepali_normalizer.dart';
import 'search_models.dart';

class _SearchEntry {
  final SearchLevel level;
  final Object item;
  final int itemId;
  final int provinceId;
  final int? districtId;
  final String originalText;
  final String normalizedText;
  final String? phoneticText;
  final List<String> words;
  final List<String> phoneticWords;
  final String fullPathEn;
  final String fullPathNp;
  final bool isAlias;

  _SearchEntry({
    required this.level,
    required this.item,
    required this.itemId,
    required this.provinceId,
    required this.districtId,
    required this.originalText,
    required this.normalizedText,
    required this.phoneticText,
    required this.words,
    required this.phoneticWords,
    required this.fullPathEn,
    required this.fullPathNp,
    required this.isAlias,
  });
}

/// Query and indexing engine powering [NepalAddress.search].
abstract final class SearchEngine {
  SearchEngine._();

  static List<_SearchEntry>? _index;

  /// Performs an indexed search across Nepal's administrative divisions.
  static List<SearchResult> search(
    String query, {
    SearchScope? scope,
    Set<SearchLevel>? levels,
    int limit = 20,
  }) {
    final trimmed = query.trim();
    if (trimmed.isEmpty || limit <= 0) {
      return const [];
    }

    _ensureIndexInitialized();

    final qNorm = _normalize(trimmed);
    final isDev = _containsDevanagari(trimmed);
    final qPhone = isDev ? null : _toPhoneticKey(qNorm);
    final maxDist = qNorm.length <= 6 ? 1 : 2;

    final bestPerItem = <String, SearchResult>{};

    for (final entry in _index!) {
      // 1. Filter by level
      if (levels != null && !levels.contains(entry.level)) {
        continue;
      }

      // 2. Filter by scope
      if (scope != null) {
        if (scope.districtId != null) {
          // A province cannot belong to a district
          if (entry.level == SearchLevel.province) {
            continue;
          }
          if (entry.districtId != scope.districtId) {
            continue;
          }
        }
        if (scope.provinceId != null && entry.provinceId != scope.provinceId) {
          continue;
        }
      }

      // 3. Match evaluation
      final match = _evaluateMatch(
        entry: entry,
        qNorm: qNorm,
        qPhone: qPhone,
        maxDist: maxDist,
      );

      if (match == null) continue;

      final itemKey = '${entry.level.name}_${entry.itemId}';
      final existing = bestPerItem[itemKey];
      if (existing == null || _compareResults(match, existing) < 0) {
        bestPerItem[itemKey] = match;
      }
    }

    final sorted = bestPerItem.values.toList()..sort(_compareResults);
    return sorted.take(limit).toList();
  }

  static SearchResult? _evaluateMatch({
    required _SearchEntry entry,
    required String qNorm,
    required String? qPhone,
    required int maxDist,
  }) {
    final tNorm = entry.normalizedText;
    final tPhone = entry.phoneticText;

    // A. EXACT MATCH
    if (qNorm == tNorm ||
        (qPhone != null && tPhone != null && qPhone == tPhone)) {
      return SearchResult(
        level: entry.level,
        item: entry.item,
        score: 1.0,
        matchedText: entry.originalText,
        matchType: MatchType.exact,
        fullPathEn: entry.fullPathEn,
        fullPathNp: entry.fullPathNp,
        isAlias: entry.isAlias,
      );
    }

    // B. PREFIX MATCH
    if (tNorm.startsWith(qNorm) ||
        (qPhone != null && tPhone != null && tPhone.startsWith(qPhone))) {
      final ratio = (qNorm.length / math.max(1, tNorm.length)).clamp(0.0, 1.0);
      return SearchResult(
        level: entry.level,
        item: entry.item,
        score: 0.85 + 0.14 * ratio,
        matchedText: entry.originalText,
        matchType: MatchType.prefix,
        fullPathEn: entry.fullPathEn,
        fullPathNp: entry.fullPathNp,
        isAlias: entry.isAlias,
      );
    }

    // C. WORD PREFIX MATCH
    var wordPrefixMatched = false;
    for (final word in entry.words) {
      if (word.startsWith(qNorm)) {
        wordPrefixMatched = true;
        break;
      }
    }
    if (!wordPrefixMatched && qPhone != null) {
      for (final pWord in entry.phoneticWords) {
        if (pWord.startsWith(qPhone)) {
          wordPrefixMatched = true;
          break;
        }
      }
    }
    if (wordPrefixMatched) {
      final ratio = (qNorm.length / math.max(1, tNorm.length)).clamp(0.0, 1.0);
      return SearchResult(
        level: entry.level,
        item: entry.item,
        score: 0.70 + 0.14 * ratio,
        matchedText: entry.originalText,
        matchType: MatchType.wordPrefix,
        fullPathEn: entry.fullPathEn,
        fullPathNp: entry.fullPathNp,
        isAlias: entry.isAlias,
      );
    }

    // D. CONTAINS MATCH
    if (tNorm.contains(qNorm) ||
        (qPhone != null && tPhone != null && tPhone.contains(qPhone))) {
      final ratio = (qNorm.length / math.max(1, tNorm.length)).clamp(0.0, 1.0);
      return SearchResult(
        level: entry.level,
        item: entry.item,
        score: 0.50 + 0.14 * ratio,
        matchedText: entry.originalText,
        matchType: MatchType.contains,
        fullPathEn: entry.fullPathEn,
        fullPathNp: entry.fullPathNp,
        isAlias: entry.isAlias,
      );
    }

    // E. FUZZY MATCH
    int? bestDist;
    if ((qNorm.length - tNorm.length).abs() <= maxDist) {
      final d = _editDistance(qNorm, tNorm);
      if (d <= maxDist) {
        bestDist = d;
      }
    }
    if (qPhone != null &&
        tPhone != null &&
        (qPhone.length - tPhone.length).abs() <= maxDist) {
      final dPhone = _editDistance(qPhone, tPhone);
      if (dPhone <= maxDist) {
        bestDist = bestDist == null ? dPhone : math.min(bestDist, dPhone);
      }
    }

    if (bestDist != null) {
      final quality = 1.0 - (bestDist / maxDist);
      return SearchResult(
        level: entry.level,
        item: entry.item,
        score: 0.30 + 0.15 * quality,
        matchedText: entry.originalText,
        matchType: MatchType.fuzzy,
        fullPathEn: entry.fullPathEn,
        fullPathNp: entry.fullPathNp,
        isAlias: entry.isAlias,
      );
    }

    return null;
  }

  static int _compareResults(SearchResult a, SearchResult b) {
    // 1. Match type priority: exact > prefix > wordPrefix > contains > fuzzy
    final typeCmp = a.matchType.index.compareTo(b.matchType.index);
    if (typeCmp != 0) return typeCmp;

    // 2. Score priority: higher score first
    final scoreCmp = b.score.compareTo(a.score);
    if (scoreCmp != 0) return scoreCmp;

    // Within the same matchType and score:
    // 3. Primary name match (nameEn or nameNp) before alias match
    final aliasCmp = (a.isAlias ? 1 : 0).compareTo(b.isAlias ? 1 : 0);
    if (aliasCmp != 0) return aliasCmp;

    // 4. Shorter matched text first
    final lenCmp = a.matchedText.length.compareTo(b.matchedText.length);
    if (lenCmp != 0) return lenCmp;

    // 5. Higher administrative level first (province > district > localLevel)
    final levelCmp = a.level.index.compareTo(b.level.index);
    if (levelCmp != 0) return levelCmp;

    // 6. Deterministic tie-breaker: fullPathEn alphabetical
    return a.fullPathEn.compareTo(b.fullPathEn);
  }

  static void _ensureIndexInitialized() {
    if (_index != null) return;
    final entries = <_SearchEntry>[];

    // Provinces
    for (final p in NepalAddress.provinces) {
      final fullEn = p.nameEn;
      final fullNp = p.nameNp;

      void addEntry(String text, {required bool isAlias}) {
        final norm = _normalize(text);
        final isDev = _containsDevanagari(text);
        final phone = isDev ? null : _toPhoneticKey(norm);
        entries.add(
          _SearchEntry(
            level: SearchLevel.province,
            item: p,
            itemId: p.id,
            provinceId: p.id,
            districtId: null,
            originalText: text,
            normalizedText: norm,
            phoneticText: phone,
            words: norm.split(' ').where((w) => w.isNotEmpty).toList(),
            phoneticWords: phone != null
                ? phone.split(' ').where((w) => w.isNotEmpty).toList()
                : const [],
            fullPathEn: fullEn,
            fullPathNp: fullNp,
            isAlias: isAlias,
          ),
        );
      }

      addEntry(p.nameEn, isAlias: false);
      addEntry(p.nameNp, isAlias: false);
      for (final alias in p.aliases) {
        if (alias.toLowerCase() == p.nameEn.toLowerCase() ||
            alias == p.nameNp) {
          continue;
        }
        addEntry(alias, isAlias: true);
      }
    }

    // Districts
    for (final d in NepalAddress.districts) {
      final parentProvince = NepalAddress.getProvinceById(d.provinceId);
      final fullEn = '${d.nameEn}, ${parentProvince?.nameEn ?? ''}';
      final fullNp = '${d.nameNp}, ${parentProvince?.nameNp ?? ''}';

      void addEntry(String text, {required bool isAlias}) {
        final norm = _normalize(text);
        final isDev = _containsDevanagari(text);
        final phone = isDev ? null : _toPhoneticKey(norm);
        entries.add(
          _SearchEntry(
            level: SearchLevel.district,
            item: d,
            itemId: d.id,
            provinceId: d.provinceId,
            districtId: d.id,
            originalText: text,
            normalizedText: norm,
            phoneticText: phone,
            words: norm.split(' ').where((w) => w.isNotEmpty).toList(),
            phoneticWords: phone != null
                ? phone.split(' ').where((w) => w.isNotEmpty).toList()
                : const [],
            fullPathEn: fullEn,
            fullPathNp: fullNp,
            isAlias: isAlias,
          ),
        );
      }

      addEntry(d.nameEn, isAlias: false);
      addEntry(d.nameNp, isAlias: false);
      for (final alias in d.aliases) {
        if (alias.toLowerCase() == d.nameEn.toLowerCase() ||
            alias == d.nameNp) {
          continue;
        }
        addEntry(alias, isAlias: true);
      }
    }

    // Local Levels
    for (final l in NepalAddress.localLevels) {
      final parentDistrict = NepalAddress.getDistrictById(l.districtId);
      final parentProvince = NepalAddress.getProvinceById(l.provinceId);
      final fullEn =
          '${l.nameEn}, ${parentDistrict?.nameEn ?? ''}, ${parentProvince?.nameEn ?? ''}';
      final fullNp =
          '${l.nameNp}, ${parentDistrict?.nameNp ?? ''}, ${parentProvince?.nameNp ?? ''}';

      void addEntry(String text, {required bool isAlias}) {
        final norm = _normalize(text);
        final isDev = _containsDevanagari(text);
        final phone = isDev ? null : _toPhoneticKey(norm);
        entries.add(
          _SearchEntry(
            level: SearchLevel.localLevel,
            item: l,
            itemId: l.id,
            provinceId: l.provinceId,
            districtId: l.districtId,
            originalText: text,
            normalizedText: norm,
            phoneticText: phone,
            words: norm.split(' ').where((w) => w.isNotEmpty).toList(),
            phoneticWords: phone != null
                ? phone.split(' ').where((w) => w.isNotEmpty).toList()
                : const [],
            fullPathEn: fullEn,
            fullPathNp: fullNp,
            isAlias: isAlias,
          ),
        );
      }

      addEntry(l.nameEn, isAlias: false);
      addEntry(l.nameNp, isAlias: false);
      for (final alias in l.aliases) {
        if (alias.toLowerCase() == l.nameEn.toLowerCase() ||
            alias == l.nameNp) {
          continue;
        }
        addEntry(alias, isAlias: true);
      }
    }

    _index = entries;
  }

  static bool _containsDevanagari(String s) {
    return RegExp(r'[\u0900-\u097F]').hasMatch(s);
  }

  static String _normalize(String s) {
    var text = s.trim().toLowerCase();
    text = text.replaceAll(RegExp(r'[\s\-]+'), ' ');

    // Strip English administrative type phrases (longer matches first)
    final enPatterns = [
      RegExp(
        r'\b(sub[\s\-]metropolitan\s+city|sub[\s\-]metropolitan|upamahanagarpalika)\b',
        caseSensitive: false,
      ),
      RegExp(
        r'\b(metropolitan\s+city|mahanagarpalika)\b',
        caseSensitive: false,
      ),
      RegExp(r'\b(rural\s+municipality|gaunpalika)\b', caseSensitive: false),
      RegExp(r'\b(municipality|nagarpalika)\b', caseSensitive: false),
    ];
    for (final p in enPatterns) {
      text = text.replaceAll(p, ' ');
    }

    // Strip Nepali administrative type suffixes (longer matches first)
    final npSuffixes = [
      'उपमहानगरपालिका',
      'महानगरपालिका',
      'गाउँपालिका',
      'नगरपालिका',
    ];
    for (final suffix in npSuffixes) {
      text = text.replaceAll(suffix, ' ');
    }

    text = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (text.isEmpty) {
      text = s.trim().toLowerCase();
    }

    // Apply Devanagari character normalization if applicable
    if (_containsDevanagari(text) ||
        text.contains('\u200C') ||
        text.contains('\u200D')) {
      text = normalizeNepaliForSearch(text);
      text = text.replaceAll('\u0901', '\u0902'); // chandrabindu -> anusvara
      text = text.replaceAll('ण्ड', 'न्ड');
      text = text.replaceAll('व', 'ब');
      text = text.replaceAll('श', 'स').replaceAll('ष', 'स');
      text = text.replaceAll('ौं', 'ौ');
    }

    return text;
  }

  static String _toPhoneticKey(String s) {
    var text = s.toLowerCase();

    // 1. Vowels and combinations
    text = text.replaceAll('aa', 'a');
    text = text.replaceAll('ee', 'i');
    text = text.replaceAll('oo', 'u');

    // 2. Consonant substitutions
    text = text.replaceAll('ph', 'f');
    text = text.replaceAll('w', 'b');
    text = text.replaceAll('v', 'b');
    text = text.replaceAll('sh', 's');

    // 3. Remove 'h' after consonants (e.g. th -> t, dh -> d, etc.)
    text = text.replaceAllMapped(
      RegExp(r'([bcdfghjklmnpqrstvwxyz])h+', caseSensitive: false),
      (m) => m[1]!,
    );

    // 4. Collapse any doubled letters (tt -> t, kk -> k, etc.)
    text = text.replaceAllMapped(
      RegExp(r'([a-z])\1+', caseSensitive: false),
      (m) => m[1]!,
    );

    // 5. Clean whitespace and hyphens
    text = text.replaceAll(RegExp(r'[\s\-]+'), ' ').trim();
    return text;
  }

  static int _editDistance(String s1, String s2) {
    if (s1 == s2) return 0;
    if (s1.isEmpty) return s2.length;
    if (s2.isEmpty) return s1.length;

    var v0 = List<int>.generate(s2.length + 1, (i) => i);
    var v1 = List<int>.filled(s2.length + 1, 0);

    for (var i = 0; i < s1.length; i++) {
      v1[0] = i + 1;
      for (var j = 0; j < s2.length; j++) {
        final cost = s1.codeUnitAt(i) == s2.codeUnitAt(j) ? 0 : 1;
        final deletion = v0[j + 1] + 1;
        final insertion = v1[j] + 1;
        final substitution = v0[j] + cost;
        var min = deletion < insertion ? deletion : insertion;
        if (substitution < min) min = substitution;
        v1[j + 1] = min;
      }
      final tmp = v0;
      v0 = v1;
      v1 = tmp;
    }
    return v0[s2.length];
  }
}
