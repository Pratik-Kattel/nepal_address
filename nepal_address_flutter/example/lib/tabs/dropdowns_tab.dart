import 'package:flutter/material.dart';
import 'package:nepal_address_flutter/nepal_address_flutter.dart';

/// Tab 2: Standalone Dropdowns showcasing [ProvinceDropdown], [DistrictDropdown],
/// [LocalLevelDropdown], and [WardDropdown] used individually with explicit state handling.
class DropdownsTab extends StatefulWidget {
  const DropdownsTab({super.key});

  @override
  State<DropdownsTab> createState() => _DropdownsTabState();
}

class _DropdownsTabState extends State<DropdownsTab> {
  NepalAddressLanguage _language = NepalAddressLanguage.english;

  Province? _selectedProvince;
  District? _selectedDistrict;
  LocalLevel? _selectedLocalLevel;
  int? _selectedWard;

  void _onProvinceChanged(Province? province) {
    setState(() {
      _selectedProvince = province;
      _selectedDistrict = null;
      _selectedLocalLevel = null;
      _selectedWard = null;
    });
  }

  void _onDistrictChanged(District? district) {
    setState(() {
      _selectedDistrict = district;
      _selectedLocalLevel = null;
      _selectedWard = null;
    });
  }

  void _onLocalLevelChanged(LocalLevel? localLevel) {
    setState(() {
      _selectedLocalLevel = localLevel;
      _selectedWard = null;
    });
  }

  void _onWardChanged(int? ward) {
    setState(() {
      _selectedWard = ward;
    });
  }

  void _clearAll() {
    setState(() {
      _selectedProvince = null;
      _selectedDistrict = null;
      _selectedLocalLevel = null;
      _selectedWard = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        // Language Selector
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Dropdown Language',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                SegmentedButton<NepalAddressLanguage>(
                  segments: const [
                    ButtonSegment(
                      value: NepalAddressLanguage.english,
                      label: Text('English'),
                    ),
                    ButtonSegment(
                      value: NepalAddressLanguage.nepali,
                      label: Text('नेपाली'),
                    ),
                    ButtonSegment(
                      value: NepalAddressLanguage.bilingual,
                      label: Text('Bilingual / दुवै'),
                    ),
                  ],
                  selected: {_language},
                  onSelectionChanged: (selected) {
                    setState(() {
                      _language = selected.first;
                    });
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Standalone Dropdowns Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Standalone Dropdowns',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _clearAll,
                      icon: const Icon(Icons.clear_all),
                      label: const Text('Clear'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 1. Province Dropdown
                ProvinceDropdown(
                  value: _selectedProvince,
                  onChanged: _onProvinceChanged,
                  language: _language,
                ),
                const SizedBox(height: 16),

                // 2. District Dropdown (disabled if province is null)
                DistrictDropdown(
                  province: _selectedProvince,
                  value: _selectedDistrict,
                  onChanged: _onDistrictChanged,
                  language: _language,
                ),
                const SizedBox(height: 16),

                // 3. Local Level Dropdown (disabled if district is null)
                LocalLevelDropdown(
                  district: _selectedDistrict,
                  value: _selectedLocalLevel,
                  onChanged: _onLocalLevelChanged,
                  language: _language,
                ),
                const SizedBox(height: 16),

                // 4. Ward Dropdown (disabled if localLevel is null)
                WardDropdown(
                  localLevel: _selectedLocalLevel,
                  value: _selectedWard,
                  onChanged: _onWardChanged,
                  language: _language,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Current Selection Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Current Selection State',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const Divider(height: 20),
                Text(
                  '• Province:    ${_selectedProvince != null ? "${_selectedProvince!.nameEn} (${_selectedProvince!.nameNp})" : "(None)"}',
                ),
                Text(
                  '• District:    ${_selectedDistrict != null ? "${_selectedDistrict!.nameEn} (${_selectedDistrict!.nameNp})" : "(None)"}',
                ),
                Text(
                  '• Local Level: ${_selectedLocalLevel != null ? "${_selectedLocalLevel!.nameEn} (${_selectedLocalLevel!.nameNp}) [${_selectedLocalLevel!.type.nameEn}]" : "(None)"}',
                ),
                Text(
                  '• Ward:        ${_selectedWard != null ? "Ward $_selectedWard" : "(None)"}',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
