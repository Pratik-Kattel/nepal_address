import 'package:flutter/material.dart';
import 'package:nepal_address/nepal_address.dart';

import 'nepal_address_language.dart';

/// A dropdown form field for selecting a Province of Nepal.
class ProvinceDropdown extends StatefulWidget {
  /// The currently selected [Province], or null if unselected.
  final Province? value;

  /// Called when the user selects a province.
  final ValueChanged<Province?>? onChanged;

  /// The display language for the dropdown items and default labels.
  final NepalAddressLanguage language;

  /// Custom [InputDecoration] for the form field.
  final InputDecoration? decoration;

  /// A placeholder widget shown when no province is selected.
  final Widget? hint;

  /// A label widget for the dropdown form field.
  final Widget? label;

  /// The text style for the dropdown items and selected value.
  final TextStyle? style;

  /// Whether the dropdown is interactive.
  final bool enabled;

  /// Whether the dropdown should expand to fill the available width.
  final bool isExpanded;

  /// An optional validator function for form validation.
  final FormFieldValidator<Province>? validator;

  /// Used to configure the auto validation mode of the form field.
  final AutovalidateMode? autovalidateMode;

  /// The maximum height of the dropdown menu.
  final double? menuMaxHeight;

  /// An optional focus node for keyboard and accessibility focus.
  final FocusNode? focusNode;

  /// Creates a dropdown form field for selecting a Nepal [Province].
  const ProvinceDropdown({
    super.key,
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
  });

  @override
  State<ProvinceDropdown> createState() => _ProvinceDropdownState();
}

class _ProvinceDropdownState extends State<ProvinceDropdown> {
  Province? _currentValue;

  @override
  void initState() {
    super.initState();
    _currentValue = widget.value;
  }

  @override
  void didUpdateWidget(ProvinceDropdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      _currentValue = widget.value;
    }
  }

  String get _defaultLabelText {
    switch (widget.language) {
      case NepalAddressLanguage.english:
        return 'Province';
      case NepalAddressLanguage.nepali:
        return 'प्रदेश';
      case NepalAddressLanguage.bilingual:
        return 'Province / प्रदेश';
    }
  }

  String get _defaultHintText {
    switch (widget.language) {
      case NepalAddressLanguage.english:
        return 'Select Province';
      case NepalAddressLanguage.nepali:
        return 'प्रदेश छान्नुहोस्';
      case NepalAddressLanguage.bilingual:
        return 'Select Province / प्रदेश छान्नुहोस्';
    }
  }

  @override
  Widget build(BuildContext context) {
    final provinces = NepalAddress.provinces;

    final effectiveValue = provinces.any((p) => p.id == _currentValue?.id)
        ? provinces.firstWhere((p) => p.id == _currentValue!.id)
        : null;

    final items = provinces.map((p) {
      final displayText = formatDisplayText(
        nameEn: p.nameEn,
        nameNp: p.nameNp,
        language: widget.language,
      );
      return DropdownMenuItem<Province>(
        key: ValueKey(p.id),
        value: p,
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
    }).toList();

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
      child: DropdownButtonFormField<Province>(
        key: const ValueKey('province_dropdown'),
        initialValue: effectiveValue,
        items: items,
        focusNode: widget.focusNode,
        onChanged: widget.enabled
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
