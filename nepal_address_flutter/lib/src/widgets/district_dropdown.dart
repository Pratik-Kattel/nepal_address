import 'package:flutter/material.dart';
import 'package:nepal_address/nepal_address.dart';

import 'nepal_address_language.dart';

/// A dropdown form field for selecting a District of Nepal based on a parent [Province].
class DistrictDropdown extends StatefulWidget {
  /// The parent [Province] whose districts should be displayed.
  ///
  /// The dropdown is disabled until [province] is provided.
  final Province? province;

  /// The currently selected [District], or null if unselected.
  final District? value;

  /// Called when the user selects a district.
  final ValueChanged<District?>? onChanged;

  /// The display language for the dropdown items and default labels.
  final NepalAddressLanguage language;

  /// Custom [InputDecoration] for the form field.
  final InputDecoration? decoration;

  /// A placeholder widget shown when no district is selected.
  final Widget? hint;

  /// A label widget for the dropdown form field.
  final Widget? label;

  /// The text style for the dropdown items and selected value.
  final TextStyle? style;

  /// Whether the dropdown is interactive (also requires [province] to be non-null).
  final bool enabled;

  /// Whether the dropdown should expand to fill the available width.
  final bool isExpanded;

  /// An optional validator function for form validation.
  final FormFieldValidator<District>? validator;

  /// Used to configure the auto validation mode of the form field.
  final AutovalidateMode? autovalidateMode;

  /// The maximum height of the dropdown menu.
  final double? menuMaxHeight;

  /// An optional focus node for keyboard and accessibility focus.
  final FocusNode? focusNode;

  /// Whether to show all 77 districts when [province] is null.
  ///
  /// Defaults to `false`, which disables the dropdown when [province] is null.
  final bool allowAllIfNoProvince;

  /// Creates a dropdown form field for selecting a Nepal [District].
  const DistrictDropdown({
    super.key,
    this.province,
    this.value,
    this.onChanged,
    this.language = NepalAddressLanguage.english,
    this.decoration,
    this.hint,
    this.label,
    this.style,
    this.enabled = true,
    this.isExpanded = true,
    this.validator,
    this.autovalidateMode,
    this.menuMaxHeight,
    this.focusNode,
    this.allowAllIfNoProvince = false,
  });

  @override
  State<DistrictDropdown> createState() => _DistrictDropdownState();
}

class _DistrictDropdownState extends State<DistrictDropdown> {
  District? _currentValue;

  @override
  void initState() {
    super.initState();
    _syncValue();
  }

  @override
  void didUpdateWidget(DistrictDropdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.province != oldWidget.province ||
        widget.value != oldWidget.value) {
      _syncValue();
    }
  }

  void _syncValue() {
    if (widget.province == null && !widget.allowAllIfNoProvince) {
      _currentValue = null;
    } else {
      _currentValue = widget.value;
      if (_currentValue != null &&
          widget.province != null &&
          _currentValue!.provinceId != widget.province!.id) {
        _currentValue = null;
      }
    }
  }

  String get _defaultLabelText {
    switch (widget.language) {
      case NepalAddressLanguage.english:
        return 'District';
      case NepalAddressLanguage.nepali:
        return 'जिल्ला';
      case NepalAddressLanguage.bilingual:
        return 'District / जिल्ला';
    }
  }

  String get _defaultHintText {
    switch (widget.language) {
      case NepalAddressLanguage.english:
        return 'Select District';
      case NepalAddressLanguage.nepali:
        return 'जिल्ला छान्नुहोस्';
      case NepalAddressLanguage.bilingual:
        return 'Select District / जिल्ला छान्नुहोस्';
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isEffectiveEnabled =
        widget.enabled &&
        (widget.province != null || widget.allowAllIfNoProvince);
    final districts = widget.province != null
        ? NepalAddress.getDistrictsByProvinceId(widget.province!.id)
        : (widget.allowAllIfNoProvince
              ? NepalAddress.districts
              : const <District>[]);

    final effectiveValue =
        isEffectiveEnabled &&
            _currentValue != null &&
            districts.any((d) => d.id == _currentValue!.id)
        ? districts.firstWhere((d) => d.id == _currentValue!.id)
        : null;

    final items = isEffectiveEnabled
        ? districts.map((d) {
            final displayText = formatDisplayText(
              nameEn: d.nameEn,
              nameNp: d.nameNp,
              language: widget.language,
            );
            return DropdownMenuItem<District>(
              key: ValueKey(d.id),
              value: d,
              child: Semantics(
                label: displayText,
                child: Text(
                  displayText,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: widget.style,
                ),
              ),
            );
          }).toList()
        : null;

    final baseDecoration = widget.decoration ?? const InputDecoration();
    final effectiveDecoration = baseDecoration.copyWith(
      labelText:
          baseDecoration.labelText ??
          (widget.label == null && baseDecoration.label == null
              ? _defaultLabelText
              : null),
      label: widget.label ?? baseDecoration.label,
    );

    final effectiveHint = widget.hint ?? Text(_defaultHintText);

    return Semantics(
      label: _defaultLabelText,
      child: DropdownButtonFormField<District>(
        key: ValueKey(
          'district_${widget.province?.id ?? (widget.allowAllIfNoProvince ? "all" : "none")}',
        ),
        initialValue: effectiveValue,
        items: items,
        focusNode: widget.focusNode,
        onChanged: isEffectiveEnabled
            ? (val) {
                setState(() => _currentValue = val);
                widget.onChanged?.call(val);
              }
            : null,
        decoration: effectiveDecoration,
        hint: effectiveHint,
        disabledHint: effectiveHint,
        style: widget.style,
        isExpanded: widget.isExpanded,
        validator: widget.validator,
        autovalidateMode: widget.autovalidateMode,
        menuMaxHeight: widget.menuMaxHeight,
      ),
    );
  }
}
