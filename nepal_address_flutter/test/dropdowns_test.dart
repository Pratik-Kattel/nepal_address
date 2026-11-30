import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nepal_address_flutter/nepal_address_flutter.dart';

void main() {
  Widget wrapWidget(Widget child) {
    return MaterialApp(
      home: Scaffold(
        body: Padding(padding: const EdgeInsets.all(16.0), child: child),
      ),
    );
  }

  group('Items render per language', () {
    testWidgets('ProvinceDropdown renders English, Nepali, and Bilingual', (
      tester,
    ) async {
      // 1. English
      await tester.pumpWidget(
        wrapWidget(
          const ProvinceDropdown(language: NepalAddressLanguage.english),
        ),
      );
      await tester.tap(find.byType(DropdownButtonFormField<Province>));
      await tester.pumpAndSettle();
      expect(find.text('Koshi Province').last, findsOneWidget);
      expect(find.text('Bagmati Province').last, findsOneWidget);

      // Close menu by tapping a province
      await tester.tap(find.text('Koshi Province').last);
      await tester.pumpAndSettle();

      // 2. Nepali
      await tester.pumpWidget(
        wrapWidget(
          const ProvinceDropdown(language: NepalAddressLanguage.nepali),
        ),
      );
      await tester.tap(find.byType(DropdownButtonFormField<Province>));
      await tester.pumpAndSettle();
      expect(find.text('कोशी प्रदेश').last, findsOneWidget);
      expect(find.text('बाग्मती प्रदेश').last, findsOneWidget);

      await tester.tap(find.text('कोशी प्रदेश').last);
      await tester.pumpAndSettle();

      // 3. Bilingual
      await tester.pumpWidget(
        wrapWidget(
          const ProvinceDropdown(language: NepalAddressLanguage.bilingual),
        ),
      );
      await tester.tap(find.byType(DropdownButtonFormField<Province>));
      await tester.pumpAndSettle();
      expect(find.text('Koshi Province / कोशी प्रदेश').last, findsOneWidget);
    });

    testWidgets('DistrictDropdown renders English, Nepali, and Bilingual', (
      tester,
    ) async {
      final koshi = NepalAddress.getProvinceById(1)!;

      // English
      await tester.pumpWidget(
        wrapWidget(
          DistrictDropdown(
            province: koshi,
            language: NepalAddressLanguage.english,
          ),
        ),
      );
      await tester.tap(find.byType(DropdownButtonFormField<District>));
      await tester.pumpAndSettle();
      expect(find.text('Bhojpur').last, findsOneWidget);
      await tester.tap(find.text('Bhojpur').last);
      await tester.pumpAndSettle();

      // Nepali
      await tester.pumpWidget(
        wrapWidget(
          DistrictDropdown(
            province: koshi,
            language: NepalAddressLanguage.nepali,
          ),
        ),
      );
      await tester.tap(find.byType(DropdownButtonFormField<District>));
      await tester.pumpAndSettle();
      expect(find.text('भोजपुर').last, findsOneWidget);
      await tester.tap(find.text('भोजपुर').last);
      await tester.pumpAndSettle();

      // Bilingual
      await tester.pumpWidget(
        wrapWidget(
          DistrictDropdown(
            province: koshi,
            language: NepalAddressLanguage.bilingual,
          ),
        ),
      );
      await tester.tap(find.byType(DropdownButtonFormField<District>));
      await tester.pumpAndSettle();
      expect(find.text('Bhojpur / भोजपुर').last, findsOneWidget);
    });

    testWidgets('LocalLevelDropdown renders English, Nepali, and Bilingual', (
      tester,
    ) async {
      final bhojpur = NepalAddress.getDistrictById(1)!;

      // English
      await tester.pumpWidget(
        wrapWidget(
          LocalLevelDropdown(
            district: bhojpur,
            language: NepalAddressLanguage.english,
          ),
        ),
      );
      await tester.tap(find.byType(DropdownButtonFormField<LocalLevel>));
      await tester.pumpAndSettle();
      expect(find.text('Shadanand').last, findsOneWidget);
      await tester.tap(find.text('Shadanand').last);
      await tester.pumpAndSettle();

      // Nepali
      await tester.pumpWidget(
        wrapWidget(
          LocalLevelDropdown(
            district: bhojpur,
            language: NepalAddressLanguage.nepali,
          ),
        ),
      );
      await tester.tap(find.byType(DropdownButtonFormField<LocalLevel>));
      await tester.pumpAndSettle();
      expect(find.text('षडानन्द').last, findsOneWidget);
      await tester.tap(find.text('षडानन्द').last);
      await tester.pumpAndSettle();

      // Bilingual
      await tester.pumpWidget(
        wrapWidget(
          LocalLevelDropdown(
            district: bhojpur,
            language: NepalAddressLanguage.bilingual,
          ),
        ),
      );
      await tester.tap(find.byType(DropdownButtonFormField<LocalLevel>));
      await tester.pumpAndSettle();
      expect(find.text('Shadanand / षडानन्द').last, findsOneWidget);
    });

    testWidgets('WardDropdown renders English, Nepali, and Bilingual', (
      tester,
    ) async {
      final shadanand = NepalAddress.getLocalLevelById(1)!;

      // English
      await tester.pumpWidget(
        wrapWidget(
          WardDropdown(
            localLevel: shadanand,
            language: NepalAddressLanguage.english,
          ),
        ),
      );
      await tester.tap(find.byType(DropdownButtonFormField<int>));
      await tester.pumpAndSettle();
      expect(find.text('Ward 1').last, findsOneWidget);
      await tester.tap(find.text('Ward 1').last);
      await tester.pumpAndSettle();

      // Nepali
      await tester.pumpWidget(
        wrapWidget(
          WardDropdown(
            localLevel: shadanand,
            language: NepalAddressLanguage.nepali,
          ),
        ),
      );
      await tester.tap(find.byType(DropdownButtonFormField<int>));
      await tester.pumpAndSettle();
      expect(find.text('वडा १').last, findsOneWidget);
      await tester.tap(find.text('वडा १').last);
      await tester.pumpAndSettle();

      // Bilingual
      await tester.pumpWidget(
        wrapWidget(
          WardDropdown(
            localLevel: shadanand,
            language: NepalAddressLanguage.bilingual,
          ),
        ),
      );
      await tester.tap(find.byType(DropdownButtonFormField<int>));
      await tester.pumpAndSettle();
      expect(find.text('Ward 1 / वडा १').last, findsOneWidget);
    });
  });

  group('Child is disabled without parent', () {
    testWidgets('DistrictDropdown is disabled when province is null', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapWidget(const DistrictDropdown(province: null)),
      );

      // Attempt to tap
      await tester.tap(find.byType(DropdownButtonFormField<District>));
      await tester.pumpAndSettle();

      // Menu should not open; no districts rendered
      expect(find.text('Bhojpur'), findsNothing);
      expect(find.text('Select District'), findsOneWidget);
    });

    testWidgets('LocalLevelDropdown is disabled when district is null', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapWidget(const LocalLevelDropdown(district: null)),
      );

      await tester.tap(find.byType(DropdownButtonFormField<LocalLevel>));
      await tester.pumpAndSettle();

      expect(find.text('Shadanand'), findsNothing);
      expect(find.text('Select Local Level'), findsOneWidget);
    });

    testWidgets('WardDropdown is disabled when localLevel is null', (
      tester,
    ) async {
      await tester.pumpWidget(wrapWidget(const WardDropdown(localLevel: null)));

      await tester.tap(find.byType(DropdownButtonFormField<int>));
      await tester.pumpAndSettle();

      expect(find.text('Ward 1'), findsNothing);
      expect(find.text('Select Ward'), findsOneWidget);
    });
  });

  group('Changing parent clears invalid child value', () {
    testWidgets('DistrictDropdown clears value when province changes', (
      tester,
    ) async {
      final koshi = NepalAddress.getProvinceById(1)!;
      final madhesh = NepalAddress.getProvinceById(2)!;
      final bhojpur = NepalAddress.getDistrictById(1)!; // in Koshi

      await tester.pumpWidget(
        wrapWidget(DistrictDropdown(province: koshi, value: bhojpur)),
      );

      expect(find.text('Bhojpur'), findsOneWidget);

      // Change province to Madhesh (Bhojpur is invalid for Madhesh)
      await tester.pumpWidget(
        wrapWidget(DistrictDropdown(province: madhesh, value: bhojpur)),
      );

      expect(find.text('Bhojpur'), findsNothing);
      expect(find.text('Select District'), findsOneWidget);
    });

    testWidgets('LocalLevelDropdown clears value when district changes', (
      tester,
    ) async {
      final bhojpur = NepalAddress.getDistrictById(1)!;
      final kathmandu = NepalAddress.getDistrictById(27)!;
      final shadanand = NepalAddress.getLocalLevelById(1)!; // in Bhojpur

      await tester.pumpWidget(
        wrapWidget(LocalLevelDropdown(district: bhojpur, value: shadanand)),
      );

      expect(find.text('Shadanand'), findsOneWidget);

      // Change district to Kathmandu (Shadanand is invalid for Kathmandu)
      await tester.pumpWidget(
        wrapWidget(LocalLevelDropdown(district: kathmandu, value: shadanand)),
      );

      expect(find.text('Shadanand'), findsNothing);
      expect(find.text('Select Local Level'), findsOneWidget);
    });

    testWidgets(
      'WardDropdown clears value when localLevel changes and ward is out of range',
      (tester) async {
        final shadanand = NepalAddress.getLocalLevelById(1)!; // 14 wards
        // Find a local level with fewer than 14 wards
        final smallPalika = NepalAddress.localLevels.firstWhere(
          (l) => l.wardCount < 10,
        );

        await tester.pumpWidget(
          wrapWidget(WardDropdown(localLevel: shadanand, value: 14)),
        );

        expect(find.text('Ward 14'), findsOneWidget);

        // Change to palika with fewer wards
        await tester.pumpWidget(
          wrapWidget(
            WardDropdown(
              localLevel: smallPalika,
              value: 14, // out of range for smallPalika
            ),
          ),
        );

        expect(find.text('Ward 14'), findsNothing);
        expect(find.text('Select Ward'), findsOneWidget);
      },
    );
  });

  group('onChanged is called with the right object', () {
    testWidgets('ProvinceDropdown calls onChanged with selected Province', (
      tester,
    ) async {
      Province? selected;
      await tester.pumpWidget(
        wrapWidget(ProvinceDropdown(onChanged: (p) => selected = p)),
      );

      await tester.tap(find.byType(DropdownButtonFormField<Province>));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Bagmati Province').last);
      await tester.pumpAndSettle();

      expect(selected, isNotNull);
      expect(selected!.id, equals(3));
      expect(selected!.nameEn, equals('Bagmati Province'));
    });

    testWidgets('DistrictDropdown calls onChanged with selected District', (
      tester,
    ) async {
      final bagmati = NepalAddress.getProvinceById(3)!;
      District? selected;

      await tester.pumpWidget(
        wrapWidget(
          DistrictDropdown(province: bagmati, onChanged: (d) => selected = d),
        ),
      );

      await tester.tap(find.byType(DropdownButtonFormField<District>));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Kathmandu').last);
      await tester.pumpAndSettle();

      expect(selected, isNotNull);
      expect(selected!.nameEn, equals('Kathmandu'));
      expect(selected!.provinceId, equals(3));
    });

    testWidgets('LocalLevelDropdown calls onChanged with selected LocalLevel', (
      tester,
    ) async {
      final kathmandu = NepalAddress.getDistrictById(27)!;
      LocalLevel? selected;

      await tester.pumpWidget(
        wrapWidget(
          LocalLevelDropdown(
            district: kathmandu,
            onChanged: (l) => selected = l,
          ),
        ),
      );

      await tester.tap(find.byType(DropdownButtonFormField<LocalLevel>));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Kathmandu').last);
      await tester.pumpAndSettle();

      expect(selected, isNotNull);
      expect(selected!.nameEn, equals('Kathmandu'));
      expect(selected!.districtId, equals(27));
    });

    testWidgets('WardDropdown calls onChanged with selected int ward number', (
      tester,
    ) async {
      final shadanand = NepalAddress.getLocalLevelById(1)!;
      int? selected;

      await tester.pumpWidget(
        wrapWidget(
          WardDropdown(localLevel: shadanand, onChanged: (w) => selected = w),
        ),
      );

      await tester.tap(find.byType(DropdownButtonFormField<int>));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ward 5').last);
      await tester.pumpAndSettle();

      expect(selected, equals(5));
    });
  });

  group('Validator runs', () {
    testWidgets('ProvinceDropdown runs validator and shows error', (
      tester,
    ) async {
      final formKey = GlobalKey<FormState>();

      await tester.pumpWidget(
        wrapWidget(
          Form(
            key: formKey,
            child: ProvinceDropdown(
              validator: (val) => val == null ? 'Province is required' : null,
            ),
          ),
        ),
      );

      // Initially no error
      expect(find.text('Province is required'), findsNothing);

      // Validate form
      formKey.currentState!.validate();
      await tester.pumpAndSettle();

      expect(find.text('Province is required'), findsOneWidget);

      // Select a province
      await tester.tap(find.byType(DropdownButtonFormField<Province>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Koshi Province').last);
      await tester.pumpAndSettle();

      // Revalidate
      formKey.currentState!.validate();
      await tester.pumpAndSettle();

      expect(find.text('Province is required'), findsNothing);
    });

    testWidgets('DistrictDropdown runs validator', (tester) async {
      final formKey = GlobalKey<FormState>();
      final koshi = NepalAddress.getProvinceById(1)!;

      await tester.pumpWidget(
        wrapWidget(
          Form(
            key: formKey,
            child: DistrictDropdown(
              province: koshi,
              validator: (d) => d == null ? 'District is required' : null,
            ),
          ),
        ),
      );

      formKey.currentState!.validate();
      await tester.pumpAndSettle();

      expect(find.text('District is required'), findsOneWidget);
    });
  });

  group('Customizations and accessibility', () {
    testWidgets('Custom hint, label, decoration, and semantics work', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapWidget(
          const ProvinceDropdown(
            hint: Text('Custom Province Hint'),
            label: Text('Custom Province Label'),
            decoration: InputDecoration(border: OutlineInputBorder()),
          ),
        ),
      );

      expect(find.text('Custom Province Hint'), findsOneWidget);
      expect(find.text('Custom Province Label'), findsOneWidget);
    });
  });

  group('State retention, parent change, and focus behavior', () {
    testWidgets('selecting a district keeps the same State object', (
      tester,
    ) async {
      final koshi = NepalAddress.getProvinceById(1)!;

      await tester.pumpWidget(wrapWidget(DistrictDropdown(province: koshi)));

      // Get the State instance before selection
      final stateBefore = tester.state(
        find.byType(DropdownButtonFormField<District>),
      );

      // Tap and select a district
      await tester.tap(find.byType(DropdownButtonFormField<District>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bhojpur').last);
      await tester.pumpAndSettle();

      // Get the State instance after selection
      final stateAfter = tester.state(
        find.byType(DropdownButtonFormField<District>),
      );

      // Must be the exact same State object instance (not remounted)
      expect(stateAfter, same(stateBefore));
    });

    testWidgets('changing the province clears the district', (tester) async {
      final koshi = NepalAddress.getProvinceById(1)!;
      final madhesh = NepalAddress.getProvinceById(2)!;
      final bhojpur = NepalAddress.getDistrictById(1)!; // Bhojpur in Koshi

      Province currentProvince = koshi;
      District? selectedDistrict = bhojpur;

      await tester.pumpWidget(
        wrapWidget(
          StatefulBuilder(
            builder: (context, setState) {
              return Column(
                children: [
                  DistrictDropdown(
                    province: currentProvince,
                    value: selectedDistrict,
                    onChanged: (d) => setState(() => selectedDistrict = d),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        currentProvince = madhesh;
                      });
                    },
                    child: const Text('Switch Province'),
                  ),
                ],
              );
            },
          ),
        ),
      );

      expect(find.text('Bhojpur'), findsOneWidget);

      // Change province
      await tester.tap(find.text('Switch Province'));
      await tester.pumpAndSettle();

      // District is cleared because Bhojpur belongs to Koshi, not Madhesh
      expect(find.text('Bhojpur'), findsNothing);
      expect(find.text('Select District'), findsOneWidget);
    });

    testWidgets('the dropdown keeps focus after selection', (tester) async {
      final koshi = NepalAddress.getProvinceById(1)!;
      final focusNode = FocusNode();

      await tester.pumpWidget(
        wrapWidget(DistrictDropdown(province: koshi, focusNode: focusNode)),
      );

      expect(focusNode.hasFocus, isFalse);

      // Tap to open dropdown
      await tester.tap(find.byType(DropdownButtonFormField<District>));
      await tester.pumpAndSettle();

      // Select a district
      await tester.tap(find.text('Bhojpur').last);
      await tester.pumpAndSettle();

      // The dropdown keeps focus after selection
      expect(focusNode.hasFocus, isTrue);

      focusNode.dispose();
    });
  });
}
