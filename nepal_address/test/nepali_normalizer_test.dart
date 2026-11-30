import 'package:nepal_address/nepal_address.dart';
import 'package:test/test.dart';

void main() {
  group('canonicalizeNepali unit tests', () {
    test('fixes decomposed vowel sign sequences', () {
      // "ा" (U+093E) + "े" (U+0947) -> "ो" (U+094B)
      expect(canonicalizeNepali('का\u0947शी'), equals('कोशी'));
      expect(canonicalizeNepali('काेशी प्रदेश'), equals('कोशी प्रदेश'));

      // "ा" (U+093E) + "ै" (U+0948) -> "ौ" (U+094C)
      expect(canonicalizeNepali('का\u0948शल'), equals('कौशल'));

      // "ा" (U+093E) + "ॅ" (U+0945) -> "ॉ" (U+0949)
      expect(canonicalizeNepali('क\u093E\u0945लेज'), equals('क\u0949लेज'));
    });

    test('keeps zero-width joiners (ZWNJ and ZWJ) intact', () {
      // canonicalizeNepali MUST NOT strip U+200C or U+200D
      expect(
        canonicalizeNepali('हनुमाननगर कङ्\u200Cकालिनी'),
        equals('हनुमाननगर कङ्\u200Cकालिनी'),
      );
      expect(
        canonicalizeNepali('सुरुङ\u094D\u200Dगा'),
        equals('सुरुङ\u094D\u200Dगा'),
      );
      expect(canonicalizeNepali('जगन्\u200Cनाथ'), equals('जगन्\u200Cनाथ'));
    });

    test('removes BOM', () {
      expect(canonicalizeNepali('\uFEFFकोशी'), equals('कोशी'));
    });

    test('converts nukta forms to canonical composed Unicode', () {
      expect(canonicalizeNepali('\u0915\u093C'), equals('\u0958')); // क़ -> क़
      expect(canonicalizeNepali('\u0916\u093C'), equals('\u0959')); // ख़ -> ख़
      expect(canonicalizeNepali('\u0917\u093C'), equals('\u095A')); // ग़ -> ग़
      expect(canonicalizeNepali('\u091C\u093C'), equals('\u095B')); // ज़ -> ज़
      expect(canonicalizeNepali('\u0921\u093C'), equals('\u095C')); // ड़ -> ड़
      expect(canonicalizeNepali('\u0922\u093C'), equals('\u095D')); // ढ -> ढ़
      expect(canonicalizeNepali('\u092B\u093C'), equals('\u095E')); // फ़ -> फ़
      expect(canonicalizeNepali('\u092F\u093C'), equals('\u095F')); // य़ -> य़
    });

    test('preserves Devanagari digits', () {
      expect(canonicalizeNepali('प्रदेश १'), equals('प्रदेश १'));
      expect(canonicalizeNepali('०१२३४५६७८९'), equals('०१२३४५६७८९'));
    });

    test('canonicalizeNepali leaves ँ and ं unchanged', () {
      expect(canonicalizeNepali('काठमाडौँ'), equals('काठमाडौँ'));
      expect(canonicalizeNepali('काठमाडौं'), equals('काठमाडौं'));
      expect(canonicalizeNepali('माँ'), equals('माँ'));
      expect(canonicalizeNepali('सिंह'), equals('सिंह'));
    });

    test('collapses whitespace and trims', () {
      expect(
        canonicalizeNepali('   काठमाडौं   महानगरपालिका   '),
        equals('काठमाडौं महानगरपालिका'),
      );
      expect(
        canonicalizeNepali('  विराटनगर \t\n  महानगरपालिका  '),
        equals('विराटनगर महानगरपालिका'),
      );
    });
  });

  group('normalizeNepaliForSearch unit tests', () {
    test(
      'canonicalizes text, strips ZWNJ/ZWJ and converts digits to ASCII',
      () {
        // Vowel signs fixed
        expect(normalizeNepaliForSearch('काेशी प्रदेश'), equals('कोशी प्रदेश'));

        // ZWNJ and ZWJ stripped
        expect(
          normalizeNepaliForSearch('हनुमाननगर कङ्\u200Cकालिनी'),
          equals('हनुमाननगर कङ्कालिनी'),
        );
        expect(
          normalizeNepaliForSearch('सुरुङ\u094D\u200Dगा'),
          equals('सुरुङ्गा'),
        );
        expect(normalizeNepaliForSearch('जगन्\u200Cनाथ'), equals('जगन्नाथ'));

        // Devanagari numerals converted to ASCII
        expect(normalizeNepaliForSearch('प्रदेश १'), equals('प्रदेश 1'));
        expect(normalizeNepaliForSearch('०१२३४५६७८९'), equals('0123456789'));
      },
    );

    test('maps chandrabindu (U+0901) to anusvara (U+0902)', () {
      expect(normalizeNepaliForSearch('काठमाडौँ'), equals('काठमाडौं'));
      expect(
        normalizeNepaliForSearch('काठमाडौँ'),
        equals(normalizeNepaliForSearch('काठमाडौं')),
      );
    });
  });
}
