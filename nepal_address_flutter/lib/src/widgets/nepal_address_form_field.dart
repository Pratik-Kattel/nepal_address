import 'package:flutter/material.dart';
import 'package:nepal_address/nepal_address.dart';

import 'nepal_address_picker.dart';

String _getDefaultRequiredMessage(
  NepalAddressLevel level,
  NepalAddressLanguage language,
) {
  switch (language) {
    case NepalAddressLanguage.english:
      switch (level) {
        case NepalAddressLevel.province:
          return 'Province is required';
        case NepalAddressLevel.district:
          return 'District is required';
        case NepalAddressLevel.localLevel:
          return 'Local level is required';
        case NepalAddressLevel.ward:
          return 'Ward is required';
      }
    case NepalAddressLanguage.nepali:
      switch (level) {
        case NepalAddressLevel.province:
          return 'प्रदेश आवश्यक छ';
        case NepalAddressLevel.district:
          return 'जिल्ला आवश्यक छ';
        case NepalAddressLevel.localLevel:
          return 'स्थानीय तह आवश्यक छ';
        case NepalAddressLevel.ward:
          return 'वडा आवश्यक छ';
      }
    case NepalAddressLanguage.bilingual:
      switch (level) {
        case NepalAddressLevel.province:
          return 'Province is required / प्रदेश आवश्यक छ';
        case NepalAddressLevel.district:
          return 'District is required / जिल्ला आवश्यक छ';
        case NepalAddressLevel.localLevel:
          return 'Local level is required / स्थानीय तह आवश्यक छ';
        case NepalAddressLevel.ward:
          return 'Ward is required / वडा आवश्यक छ';
      }
  }
}

FormFieldValidator<SelectedAddress> _createDefaultValidator({
  required bool showProvince,
  required bool showDistrict,
  required bool showLocalLevel,
  required bool showWard,
  required Set<NepalAddressLevel> requiredLevels,
  required NepalAddressLanguage language,
  required String? Function(
    NepalAddressLevel level,
    NepalAddressLanguage language,
  )?
  requiredMessage,
}) {
  return (SelectedAddress? value) {
    if (showProvince && requiredLevels.contains(NepalAddressLevel.province)) {
      if (value?.provinceId == null) {
        return requiredMessage?.call(NepalAddressLevel.province, language) ??
            _getDefaultRequiredMessage(NepalAddressLevel.province, language);
      }
    }
    if (showDistrict && requiredLevels.contains(NepalAddressLevel.district)) {
      if (value?.districtId == null) {
        return requiredMessage?.call(NepalAddressLevel.district, language) ??
            _getDefaultRequiredMessage(NepalAddressLevel.district, language);
      }
    }
    if (showLocalLevel &&
        requiredLevels.contains(NepalAddressLevel.localLevel)) {
      if (value?.localLevelId == null) {
        return requiredMessage?.call(NepalAddressLevel.localLevel, language) ??
            _getDefaultRequiredMessage(NepalAddressLevel.localLevel, language);
      }
    }
    if (showWard && requiredLevels.contains(NepalAddressLevel.ward)) {
      if (value?.wardNumber == null) {
        return requiredMessage?.call(NepalAddressLevel.ward, language) ??
            _getDefaultRequiredMessage(NepalAddressLevel.ward, language);
      }
    }
    return null;
  };
}

/// A [FormField] that integrates [NepalAddressPicker] into a Flutter [Form].
///
/// Supports automatic validation of required administrative levels, language-aware
/// error messages, Form reset and saving.
class NepalAddressFormField extends FormField<SelectedAddress> {
  /// Whether to display the province dropdown.
  ///
  /// Defaults to `true`. If set to `false` while [showDistrict] is `true`, all 77
  /// districts are displayed (unless an initial province is provided via [initialValue]
  /// to filter them), and the province is automatically derived from the selected district.
  final bool showProvince;

  /// Whether to display the district dropdown.
  ///
  /// Defaults to `true`. If set to `false` while [showLocalLevel] is `true`, an
  /// initial district must be provided via [initialValue] (otherwise an assertion
  /// error is thrown: `"showLocalLevel requires showDistrict or an initial districtId"`).
  final bool showDistrict;

  /// Whether to display the local level dropdown.
  ///
  /// Defaults to `true`. If set to `false` while [showWard] is `true`, an initial
  /// local level must be provided via [initialValue] (otherwise an assertion
  /// error is thrown: `"showWard requires showLocalLevel or an initial localLevelId"`).
  final bool showLocalLevel;

  /// Whether to display the ward dropdown. Defaults to `false`.
  ///
  /// Requires [showLocalLevel] to be `true` or an initial local level to be provided
  /// via [initialValue] (otherwise an assertion error is thrown:
  /// `"showWard requires showLocalLevel or an initial localLevelId"`).
  final bool showWard;

  /// Display language for dropdown labels, hints, and default error messages.
  final NepalAddressLanguage language;

  /// Set of administrative levels required for valid form submission.
  /// Hidden levels are never required even if present in [requiredLevels].
  final Set<NepalAddressLevel> requiredLevels;

  /// Optional custom message resolver for required level validation errors.
  final String? Function(
    NepalAddressLevel level,
    NepalAddressLanguage language,
  )?
  requiredMessage;

  /// Optional callback invoked whenever the selected address changes.
  final ValueChanged<SelectedAddress>? onChanged;

  /// Custom [InputDecoration] for the province dropdown.
  final InputDecoration? provinceDecoration;

  /// Custom [InputDecoration] for the district dropdown.
  final InputDecoration? districtDecoration;

  /// Custom [InputDecoration] for the local level dropdown.
  final InputDecoration? localLevelDecoration;

  /// Custom [InputDecoration] for the ward dropdown.
  final InputDecoration? wardDecoration;

  /// Spacing between dropdown fields.
  final double spacing;

  /// Layout direction for the dropdown fields ([Axis.vertical] or [Axis.horizontal]).
  final Axis direction;

  /// Creates a [NepalAddressFormField].
  NepalAddressFormField({
    super.key,
    super.initialValue,
    super.onSaved,
    FormFieldValidator<SelectedAddress>? validator,
    super.autovalidateMode,
    super.enabled = true,
    this.showProvince = true,
    this.showDistrict = true,
    this.showLocalLevel = true,
    this.showWard = false,
    this.language = NepalAddressLanguage.english,
    this.requiredLevels = const {
      NepalAddressLevel.province,
      NepalAddressLevel.district,
      NepalAddressLevel.localLevel,
    },
    this.requiredMessage,
    this.onChanged,
    this.provinceDecoration,
    this.districtDecoration,
    this.localLevelDecoration,
    this.wardDecoration,
    this.spacing = 16.0,
    this.direction = Axis.vertical,
  }) : assert(
         !showLocalLevel || showDistrict || (initialValue?.districtId != null),
         'showLocalLevel requires showDistrict or an initial districtId',
       ),
       assert(
         !showWard || showLocalLevel || (initialValue?.localLevelId != null),
         'showWard requires showLocalLevel or an initial localLevelId',
       ),
       super(
         validator:
             validator ??
             _createDefaultValidator(
               showProvince: showProvince,
               showDistrict: showDistrict,
               showLocalLevel: showLocalLevel,
               showWard: showWard,
               requiredLevels: requiredLevels,
               language: language,
               requiredMessage: requiredMessage,
             ),
         builder: (FormFieldState<SelectedAddress> field) {
           final state = field as _NepalAddressFormFieldState;
           return state._buildField();
         },
       );

  @override
  FormFieldState<SelectedAddress> createState() =>
      _NepalAddressFormFieldState();
}

class _NepalAddressFormFieldState extends FormFieldState<SelectedAddress> {
  NepalAddressFormField get _formField => widget as NepalAddressFormField;

  Widget _buildField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        NepalAddressPicker(
          value: value,
          onChanged: (address) {
            didChange(address);
            _formField.onChanged?.call(address);
          },
          showProvince: _formField.showProvince,
          showDistrict: _formField.showDistrict,
          showLocalLevel: _formField.showLocalLevel,
          showWard: _formField.showWard,
          language: _formField.language,
          provinceDecoration: _formField.provinceDecoration,
          districtDecoration: _formField.districtDecoration,
          localLevelDecoration: _formField.localLevelDecoration,
          wardDecoration: _formField.wardDecoration,
          spacing: _formField.spacing,
          direction: _formField.direction,
          enabled: _formField.enabled,
        ),
        if (hasError && errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 8.0, left: 12.0),
            child: Text(
              errorText!,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontSize: 12.0,
              ),
            ),
          ),
      ],
    );
  }
}
