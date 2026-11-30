import '../models/local_level.dart';
import '../models/ward.dart';
import 'local_levels.dart';

final Map<int, List<Ward>> _wardsCache = {};
List<Ward>? _allWardsCache;

/// Returns the list of administrative [Ward] records for the given local [level].
///
/// Wards are numbered `1` through `level.wardCount`, with identifier computed as
/// `level.id * 100 + wardNumber`. Results are lazily generated and cached per
/// local level identifier.
List<Ward> wardsOf(LocalLevel level) {
  return _wardsCache.putIfAbsent(level.id, () {
    return List<Ward>.generate(level.wardCount, (index) {
      final wardNumber = index + 1;
      return Ward(
        id: level.id * 100 + wardNumber,
        number: wardNumber,
        localLevelId: level.id,
      );
    }, growable: false);
  });
}

/// All 6,743 administrative wards across Nepal, lazily built from [localLevels].
List<Ward> get wards {
  return _allWardsCache ??= List<Ward>.unmodifiable(
    localLevels.expand((level) => wardsOf(level)),
  );
}
