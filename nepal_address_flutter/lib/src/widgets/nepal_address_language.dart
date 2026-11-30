/// Text formatting utilities for Nepal Address widgets.
library;

import 'package:nepal_address/nepal_address.dart';

/// Converts ASCII digits to Devanagari numerals.
String toNepaliDigits(int number) {
  const nepaliDigits = ['०', '१', '२', '३', '४', '५', '६', '७', '८', '९'];
  return number.toString().split('').map((char) {
    final digit = int.tryParse(char);
    return digit != null ? nepaliDigits[digit] : char;
  }).join();
}

/// Formats entity display text based on [language].
String formatDisplayText({
  required String nameEn,
  required String nameNp,
  required NepalAddressLanguage language,
}) {
  switch (language) {
    case NepalAddressLanguage.english:
      return nameEn;
    case NepalAddressLanguage.nepali:
      return nameNp;
    case NepalAddressLanguage.bilingual:
      return '$nameEn / $nameNp';
  }
}

/// Formats ward display text based on [language].
String formatWardDisplayText({
  required int wardNumber,
  required NepalAddressLanguage language,
}) {
  final npDigits = toNepaliDigits(wardNumber);
  switch (language) {
    case NepalAddressLanguage.english:
      return 'Ward $wardNumber';
    case NepalAddressLanguage.nepali:
      return 'वडा $npDigits';
    case NepalAddressLanguage.bilingual:
      return 'Ward $wardNumber / वडा $npDigits';
  }
}
