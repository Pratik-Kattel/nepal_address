/// Utilities for canonicalizing and normalizing Nepali Unicode text.
library;

/// Canonicalizes Nepali Unicode text by fixing encoding errors only.
///
/// Rules:
/// - Replaces decomposed vowel sign sequences:
///   - `ा` + `े` (U+093E, U+0947) -> `ो` (U+094B)
///   - `ा` + `ै` (U+093E, U+0948) -> `ौ` (U+094C)
///   - `ा` + `ॅ` (U+093E, U+0945) -> `ॉ` (U+0949)
/// - Converts decomposed consonant + nukta sequences to composed Unicode characters (`\u0958`..`\u095F`).
/// - Removes byte order mark (`\uFEFF`).
/// - Collapses whitespace and trims edges.
///
/// Zero-width non-joiner (`\u200C`), zero-width joiner (`\u200D`), and Devanagari numerals are preserved.
String canonicalizeNepali(String input) {
  if (input.isEmpty) return input;
  var s = input;

  // 1. Remove BOM only (do NOT strip ZWNJ \u200C or ZWJ \u200D)
  s = s.replaceAll('\uFEFF', '');

  // 2. Recomposed vowel signs
  s = s.replaceAll('\u093E\u0947', '\u094B'); // ा + े -> ो
  s = s.replaceAll('\u093E\u0948', '\u094C'); // ा + ै -> ौ
  s = s.replaceAll('\u093E\u0945', '\u0949'); // ा + ॅ -> ॉ

  // 3. Composed nukta forms (U+0958..U+095F)
  s = s
      .replaceAll('\u0915\u093C', '\u0958') // क + ़ -> क़
      .replaceAll('\u0916\u093C', '\u0959') // ख + ़ -> ख़
      .replaceAll('\u0917\u093C', '\u095A') // ग + ़ -> ग़
      .replaceAll('\u091C\u093C', '\u095B') // ज + ़ -> ज़
      .replaceAll('\u0921\u093C', '\u095C') // ड + ़ -> ड़
      .replaceAll('\u0922\u093C', '\u095D') // ढ + ़ -> ढ़
      .replaceAll('\u092B\u093C', '\u095E') // फ + ़ -> फ़
      .replaceAll('\u092F\u093C', '\u095F'); // य + ़ -> य़

  // 4. Collapse whitespace and trim
  s = s.replaceAll(RegExp(r'\s+'), ' ').trim();
  return s;
}

/// Normalizes Nepali Unicode text for search and indexing.
///
/// Applies [canonicalizeNepali], maps chandrabindu (`\u0901`) to anusvara (`\u0902`),
/// removes zero-width non-joiner (`\u200C`) and zero-width joiner (`\u200D`),
/// and converts Devanagari numerals (`०`..`९`) to ASCII (`0`..`9`).
String normalizeNepaliForSearch(String input) {
  if (input.isEmpty) return input;
  var s = canonicalizeNepali(input);

  // Map chandrabindu (U+0901) to anusvara (U+0902)
  s = s.replaceAll('\u0901', '\u0902');

  // Strip ZWNJ and ZWJ
  s = s.replaceAll(RegExp('[\u200C\u200D]'), '');

  // Convert Devanagari numerals to ASCII digits
  const devanagariZero = 0x0966;
  final buffer = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    final code = s.codeUnitAt(i);
    if (code >= devanagariZero && code <= devanagariZero + 9) {
      buffer.writeCharCode(0x30 + (code - devanagariZero));
    } else {
      buffer.writeCharCode(code);
    }
  }
  s = buffer.toString();

  return s;
}

/// Backward compatibility alias for [normalizeNepaliForSearch].
@Deprecated('Use canonicalizeNepali or normalizeNepaliForSearch instead.')
String normalizeNepali(String input, {bool convertDigits = false}) {
  if (convertDigits) {
    return normalizeNepaliForSearch(input);
  }
  return canonicalizeNepali(input);
}
