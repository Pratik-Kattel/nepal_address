import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nepal_address_flutter/nepal_address_flutter.dart';

void main() {
  Widget wrapWidget(Widget child) {
    return MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: child,
        ),
      ),
    );
  }

  group('NepalAddressPicker - Cascading updates', () {
    testWidgets(
      'cascading from Province down to Ward updates SelectedAddress',
      (tester) async {
        SelectedAddress? currentAddress;

        await tester.pumpWidget(
          wrapWidget(
            NepalAddressPicker(
              showWard: true,
              onChanged: (addr) => currentAddress = addr,
            ),
          ),
        );

        // Initially empty
        expect(currentAddress, isNull);

        // 1. Select Koshi Province
        await tester.tap(find.byType(DropdownButtonFormField<Province>));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Koshi Province').last);
        await tester.pumpAndSettle();

        expect(currentAddress, isNotNull);
        expect(currentAddress!.provinceId, equals(1));
        expect(currentAddress!.provinceEn, equals('Koshi Province'));
        expect(currentAddress!.districtId, isNull);

        // 2. Select Bhojpur District
        await tester.tap(find.byType(DropdownButtonFormField<District>));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Bhojpur').last);
        await tester.pumpAndSettle();

        expect(currentAddress!.districtId, equals(1));
        expect(currentAddress!.districtEn, equals('Bhojpur'));
        expect(currentAddress!.localLevelId, isNull);

        // 3. Select Shadanand Local Level
        await tester.tap(find.byType(DropdownButtonFormField<LocalLevel>));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Shadanand').last);
        await tester.pumpAndSettle();

        expect(currentAddress!.localLevelId, equals(1));
        expect(currentAddress!.localLevelEn, equals('Shadanand'));
        expect(currentAddress!.wardNumber, isNull);

        // 4. Select Ward 3
        await tester.tap(find.byType(DropdownButtonFormField<int>));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Ward 3').last);
        await tester.pumpAndSettle();

        expect(currentAddress!.wardNumber, equals(3));
        expect(currentAddress!.provinceId, equals(1));
        expect(currentAddress!.districtId, equals(1));
        expect(currentAddress!.localLevelId, equals(1));
      },
    );
  });

  group('NepalAddressPicker - Reset behavior when changing parent', () {
    testWidgets('changing Province clears District, Local Level, and Ward', (
      tester,
    ) async {
      SelectedAddress? currentAddress;

      await tester.pumpWidget(
        wrapWidget(
          NepalAddressPicker(
            showWard: true,
            initialValue: const SelectedAddress(
              provinceId: 1,
              districtId: 1,
              localLevelId: 1,
              wardNumber: 3,
            ),
            onChanged: (addr) => currentAddress = addr,
          ),
        ),
      );

      expect(find.text('Koshi Province'), findsOneWidget);
      expect(find.text('Bhojpur'), findsOneWidget);
      expect(find.text('Shadanand'), findsOneWidget);
      expect(find.text('Ward 3'), findsOneWidget);

      // Change Province to Madhesh Province (id 2)
      await tester.tap(find.byType(DropdownButtonFormField<Province>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Madhesh Province').last);
      await tester.pumpAndSettle();

      // All downstream fields are cleared
      expect(find.text('Bhojpur'), findsNothing);
      expect(find.text('Shadanand'), findsNothing);
      expect(find.text('Ward 3'), findsNothing);

      expect(currentAddress, isNotNull);
      expect(currentAddress!.provinceId, equals(2));
      expect(currentAddress!.districtId, isNull);
      expect(currentAddress!.localLevelId, isNull);
      expect(currentAddress!.wardNumber, isNull);
    });

    testWidgets('changing District clears Local Level and Ward', (
      tester,
    ) async {
      SelectedAddress? currentAddress;

      await tester.pumpWidget(
        wrapWidget(
          NepalAddressPicker(
            showWard: true,
            initialValue: const SelectedAddress(
              provinceId: 3,
              districtId: 27, // Kathmandu
              localLevelId: 307, // Kathmandu Metropolitan City
              wardNumber: 1,
            ),
            onChanged: (addr) => currentAddress = addr,
          ),
        ),
      );

      expect(find.text('Kathmandu'), findsNWidgets(2)); // District + LocalLevel
      expect(find.text('Ward 1'), findsOneWidget);

      // Change District to Lalitpur (id 28)
      await tester.tap(find.byType(DropdownButtonFormField<District>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lalitpur').last);
      await tester.pumpAndSettle();

      // Local Level and Ward should be cleared
      expect(find.text('Ward 1'), findsNothing);

      expect(currentAddress, isNotNull);
      expect(currentAddress!.provinceId, equals(3));
      expect(currentAddress!.districtId, equals(29));
      expect(currentAddress!.localLevelId, isNull);
      expect(currentAddress!.wardNumber, isNull);
    });
  });

  group('NepalAddressPicker - Optional and hidden levels', () {
    testWidgets('ward dropdown is hidden by default', (tester) async {
      await tester.pumpWidget(wrapWidget(NepalAddressPicker()));

      expect(find.byType(ProvinceDropdown), findsOneWidget);
      expect(find.byType(DistrictDropdown), findsOneWidget);
      expect(find.byType(LocalLevelDropdown), findsOneWidget);
      expect(find.byType(WardDropdown), findsNothing);
    });

    testWidgets(
      'showDistrict without showProvince shows all 77 districts when no initial province is provided, and derives province from chosen district',
      (tester) async {
        SelectedAddress? result;

        await tester.pumpWidget(
          wrapWidget(
            NepalAddressPicker(
              showProvince: false,
              onChanged: (addr) => result = addr,
            ),
          ),
        );

        expect(find.byType(ProvinceDropdown), findsNothing);
        expect(find.byType(DistrictDropdown), findsOneWidget);

        // Verify all 77 districts are provided to the dropdown
        final dropdown = tester.widget<DropdownButton<District>>(
          find.byType(DropdownButton<District>),
        );
        expect(dropdown.items?.length, equals(77));

        // Open District dropdown
        await tester.tap(find.byType(DropdownButtonFormField<District>));
        await tester.pumpAndSettle();

        expect(
          find.text('Bhojpur').last,
          findsOneWidget,
        ); // First district in NepalAddress.districts

        // Select Bhojpur (Koshi Province, districtId: 1, provinceId: 1)
        await tester.tap(find.text('Bhojpur').last);
        await tester.pumpAndSettle();

        // SelectedAddress should derive Province 1 (Koshi Province)
        expect(result, isNotNull);
        expect(result!.districtEn, equals('Bhojpur'));
        expect(result!.districtId, equals(1));
        expect(result!.provinceId, equals(1));
        expect(result!.provinceEn, equals('Koshi Province'));
      },
    );

    testWidgets(
      'showDistrict without showProvince uses initial province when provided to filter districts',
      (tester) async {
        await tester.pumpWidget(
          wrapWidget(
            NepalAddressPicker(
              showProvince: false,
              initialValue: const SelectedAddress(provinceId: 1), // Koshi
            ),
          ),
        );

        expect(find.byType(ProvinceDropdown), findsNothing);
        expect(find.byType(DistrictDropdown), findsOneWidget);

        // Open District dropdown
        await tester.tap(find.byType(DropdownButtonFormField<District>));
        await tester.pumpAndSettle();

        // Only Koshi districts should appear, not Kathmandu
        expect(find.text('Bhojpur').last, findsOneWidget);
        expect(find.text('Kathmandu'), findsNothing);
      },
    );

    testWidgets(
      'showLocalLevel without showDistrict uses initial districtId when provided to filter local levels',
      (tester) async {
        await tester.pumpWidget(
          wrapWidget(
            NepalAddressPicker(
              showDistrict: false,
              initialValue: const SelectedAddress(districtId: 27), // Kathmandu
            ),
          ),
        );

        expect(find.byType(DistrictDropdown), findsNothing);
        expect(find.byType(LocalLevelDropdown), findsOneWidget);

        // Open LocalLevel dropdown
        await tester.tap(find.byType(DropdownButtonFormField<LocalLevel>));
        await tester.pumpAndSettle();

        expect(find.text('Kirtipur').last, findsOneWidget);
        expect(find.text('Shadanand'), findsNothing); // in Bhojpur
      },
    );

    test(
      'showLocalLevel without showDistrict throws assertion error when no initial districtId is provided',
      () {
        expect(
          () => NepalAddressPicker(showDistrict: false, showLocalLevel: true),
          throwsA(
            isA<AssertionError>().having(
              (e) => e.message,
              'message',
              equals(
                'showLocalLevel requires showDistrict or an initial districtId',
              ),
            ),
          ),
        );
      },
    );

    testWidgets(
      'showWard without showLocalLevel uses initial localLevelId when provided to filter wards',
      (tester) async {
        SelectedAddress? result;
        await tester.pumpWidget(
          wrapWidget(
            NepalAddressPicker(
              showLocalLevel: false,
              showWard: true,
              initialValue: const SelectedAddress(
                localLevelId: 1,
              ), // Shadanand (14 wards)
              onChanged: (addr) => result = addr,
            ),
          ),
        );

        expect(find.byType(LocalLevelDropdown), findsNothing);
        expect(find.byType(WardDropdown), findsOneWidget);

        // Verify 14 wards are provided to the dropdown
        final wardDropdown = tester.widget<DropdownButton<int>>(
          find.byType(DropdownButton<int>),
        );
        expect(wardDropdown.items?.length, equals(14));

        // Open Ward dropdown
        await tester.tap(find.byType(DropdownButtonFormField<int>));
        await tester.pumpAndSettle();

        expect(find.text('Ward 1').last, findsOneWidget);

        await tester.tap(find.text('Ward 1').last);
        await tester.pumpAndSettle();

        expect(result, isNotNull);
        expect(result!.wardNumber, equals(1));
        expect(result!.localLevelId, equals(1));
      },
    );

    test(
      'showWard without showLocalLevel throws assertion error when no initial localLevelId is provided',
      () {
        expect(
          () => NepalAddressPicker(showLocalLevel: false, showWard: true),
          throwsA(
            isA<AssertionError>().having(
              (e) => e.message,
              'message',
              equals(
                'showWard requires showLocalLevel or an initial localLevelId',
              ),
            ),
          ),
        );
      },
    );
  });

  group('NepalAddressPicker - Controlled and Uncontrolled mode', () {
    testWidgets('uncontrolled mode initializes from initialValue', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapWidget(
          NepalAddressPicker(
            initialValue: const SelectedAddress(provinceId: 1, districtId: 1),
          ),
        ),
      );

      expect(find.text('Koshi Province'), findsOneWidget);
      expect(find.text('Bhojpur'), findsOneWidget);
    });

    testWidgets('controlled mode reflects external value changes', (
      tester,
    ) async {
      SelectedAddress address = const SelectedAddress(
        provinceId: 1,
        districtId: 1,
      );

      await tester.pumpWidget(
        wrapWidget(
          StatefulBuilder(
            builder: (context, setState) {
              return Column(
                children: [
                  NepalAddressPicker(
                    value: address,
                    onChanged: (newAddr) => setState(() => address = newAddr),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        address = const SelectedAddress(
                          provinceId: 3,
                          districtId: 27,
                        );
                      });
                    },
                    child: const Text('Update External'),
                  ),
                ],
              );
            },
          ),
        ),
      );

      expect(find.text('Koshi Province'), findsOneWidget);
      expect(find.text('Bhojpur'), findsOneWidget);

      await tester.tap(find.text('Update External'));
      await tester.pumpAndSettle();

      expect(find.text('Bagmati Province'), findsOneWidget);
      expect(find.text('Kathmandu'), findsOneWidget);
    });
  });

  group('NepalAddressPicker - onChanged fires once per user change', () {
    testWidgets('onChanged fires exactly once per selection', (tester) async {
      var changeCount = 0;

      await tester.pumpWidget(
        wrapWidget(
          NepalAddressPicker(showWard: true, onChanged: (_) => changeCount++),
        ),
      );

      expect(changeCount, equals(0));

      // 1. Select Province -> fires once
      await tester.tap(find.byType(DropdownButtonFormField<Province>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Koshi Province').last);
      await tester.pumpAndSettle();
      expect(changeCount, equals(1));

      // 2. Select District -> fires once
      await tester.tap(find.byType(DropdownButtonFormField<District>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bhojpur').last);
      await tester.pumpAndSettle();
      expect(changeCount, equals(2));

      // 3. Select Local Level -> fires once
      await tester.tap(find.byType(DropdownButtonFormField<LocalLevel>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Shadanand').last);
      await tester.pumpAndSettle();
      expect(changeCount, equals(3));

      // 4. Select Ward -> fires once
      await tester.tap(find.byType(DropdownButtonFormField<int>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ward 1').last);
      await tester.pumpAndSettle();
      expect(changeCount, equals(4));

      // 5. Change Province -> fires once
      await tester.tap(find.byType(DropdownButtonFormField<Province>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Madhesh Province').last);
      await tester.pumpAndSettle();
      expect(changeCount, equals(5));
    });
  });

  group('NepalAddressFormField - Validation per language', () {
    testWidgets('English default validation shows required error messages', (
      tester,
    ) async {
      final formKey = GlobalKey<FormState>();

      await tester.pumpWidget(
        wrapWidget(
          Form(
            key: formKey,
            child: NepalAddressFormField(
              language: NepalAddressLanguage.english,
              requiredLevels: const {
                NepalAddressLevel.province,
                NepalAddressLevel.district,
              },
            ),
          ),
        ),
      );

      formKey.currentState!.validate();
      await tester.pumpAndSettle();

      expect(find.text('Province is required'), findsOneWidget);

      // Select Province
      await tester.tap(find.byType(DropdownButtonFormField<Province>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Koshi Province').last);
      await tester.pumpAndSettle();

      formKey.currentState!.validate();
      await tester.pumpAndSettle();

      // Now district is required
      expect(find.text('Province is required'), findsNothing);
      expect(find.text('District is required'), findsOneWidget);
    });

    testWidgets('Nepali default validation shows Devanagari error messages', (
      tester,
    ) async {
      final formKey = GlobalKey<FormState>();

      await tester.pumpWidget(
        wrapWidget(
          Form(
            key: formKey,
            child: NepalAddressFormField(
              language: NepalAddressLanguage.nepali,
              requiredLevels: const {NepalAddressLevel.province},
            ),
          ),
        ),
      );

      formKey.currentState!.validate();
      await tester.pumpAndSettle();

      expect(find.text('प्रदेश आवश्यक छ'), findsOneWidget);
    });

    testWidgets('Bilingual default validation shows bilingual error messages', (
      tester,
    ) async {
      final formKey = GlobalKey<FormState>();

      await tester.pumpWidget(
        wrapWidget(
          Form(
            key: formKey,
            child: NepalAddressFormField(
              language: NepalAddressLanguage.bilingual,
              requiredLevels: const {NepalAddressLevel.province},
            ),
          ),
        ),
      );

      formKey.currentState!.validate();
      await tester.pumpAndSettle();

      expect(
        find.text('Province is required / प्रदेश आवश्यक छ'),
        findsOneWidget,
      );
    });

    testWidgets('Hidden levels are never required in validation', (
      tester,
    ) async {
      final formKey = GlobalKey<FormState>();

      await tester.pumpWidget(
        wrapWidget(
          Form(
            key: formKey,
            child: NepalAddressFormField(
              showWard: false,
              requiredLevels: const {
                NepalAddressLevel.province,
                NepalAddressLevel.ward,
              },
              initialValue: const SelectedAddress(provinceId: 1),
            ),
          ),
        ),
      );

      // Province is present, ward is required in requiredLevels but hidden
      final isValid = formKey.currentState!.validate();
      await tester.pumpAndSettle();

      expect(isValid, isTrue);
      expect(find.text('Ward is required'), findsNothing);
    });
  });

  group('NepalAddressFormField - Save and Reset through Form', () {
    testWidgets(
      'saving form extracts SelectedAddress and reset clears selection',
      (tester) async {
        final formKey = GlobalKey<FormState>();
        SelectedAddress? savedAddress;

        await tester.pumpWidget(
          wrapWidget(
            Form(
              key: formKey,
              child: NepalAddressFormField(
                initialValue: const SelectedAddress(
                  provinceId: 1,
                  districtId: 1,
                ),
                onSaved: (addr) => savedAddress = addr,
              ),
            ),
          ),
        );

        expect(find.text('Koshi Province'), findsOneWidget);
        expect(find.text('Bhojpur'), findsOneWidget);

        // Save form
        formKey.currentState!.save();
        expect(savedAddress, isNotNull);
        expect(savedAddress!.provinceId, equals(1));
        expect(savedAddress!.districtId, equals(1));

        // Select Local Level
        await tester.tap(find.byType(DropdownButtonFormField<LocalLevel>));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Shadanand').last);
        await tester.pumpAndSettle();

        expect(find.text('Shadanand'), findsOneWidget);

        // Reset form
        formKey.currentState!.reset();
        await tester.pumpAndSettle();

        // Should reset back to initialValue (Province: 1, District: 1, LocalLevel: null)
        expect(find.text('Koshi Province'), findsOneWidget);
        expect(find.text('Bhojpur'), findsOneWidget);
        expect(find.text('Shadanand'), findsNothing);
      },
    );
  });
}
