import 'dart:io';
import 'package:nepal_address/nepal_address.dart';
import 'package:test/test.dart';

void main() {
  group('README synchronization tests', () {
    test(
      'nepal_address README unverified conflicts matches DataInfo.verification.unverifiedConflicts',
      () {
        final file = File('README.md');
        expect(
          file.existsSync(),
          isTrue,
          reason: 'nepal_address/README.md must exist',
        );
        final content = file.readAsStringSync();

        final regex = RegExp(r'(\d+)\s+known source conflicts');
        final match = regex.firstMatch(content);
        expect(
          match,
          isNotNull,
          reason: 'README.md must mention known source conflicts',
        );

        final countInReadme = int.parse(match!.group(1)!);
        expect(
          countInReadme,
          equals(NepalAddress.dataInfo.verification.unverifiedConflicts),
          reason:
              'Count in README.md ($countInReadme) must equal DataInfo ($NepalAddress.dataInfo.verification.unverifiedConflicts)',
        );
      },
    );

    test(
      'nepal_address_flutter README unverified conflicts matches DataInfo.verification.unverifiedConflicts',
      () {
        final file = File('../nepal_address_flutter/README.md');
        if (!file.existsSync()) {
          markTestSkipped(
            'nepal_address_flutter/README.md not found in parent directory (standalone checkout).',
          );
          return;
        }
        final content = file.readAsStringSync();

        final regex = RegExp(r'(\d+)\s+known source conflicts');
        final match = regex.firstMatch(content);
        expect(
          match,
          isNotNull,
          reason:
              'nepal_address_flutter/README.md must mention known source conflicts',
        );

        final countInReadme = int.parse(match!.group(1)!);
        expect(
          countInReadme,
          equals(NepalAddress.dataInfo.verification.unverifiedConflicts),
          reason:
              'Count in nepal_address_flutter/README.md ($countInReadme) must equal DataInfo ($NepalAddress.dataInfo.verification.unverifiedConflicts)',
        );
      },
    );
  });
}
