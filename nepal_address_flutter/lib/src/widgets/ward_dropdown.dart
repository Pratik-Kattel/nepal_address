import 'package:flutter/material.dart';
import 'package:nepal_address/nepal_address.dart';

import 'nepal_address_language.dart';

/// A dropdown form field for selecting a Ward number based on a parent [LocalLevel].
class WardDropdown extends StatefulWidget {
  /// The parent [LocalLevel] whose wards should be displayed.
  ///
  /// The dropdown is disabled until [localLevel] is provided.
  final LocalLevel? localLevel;

  /// The currently selected ward number (1-based), or null if unselected.
  final int? value;

  /// Called when the user selects a ward number.
  final ValueChanged<int?>? onChanged;

  /// The display language for the dropdown items and default labels.
  final NepalAddressLanguage language;

  /// Custom [InputDecoration] for the form field.
  final InputDecoration? decoration;

  /// A placeholder widget shown when no ward is selected.
  final Widget? hint;

  /// A label widget for the dropdown form field.
  final Widget? label;

  /// The text style for the dropdown items and selected value.
  final TextStyle? style;

  /// Whether the dropdown is interactive (also requires [localLevel] to be non-null).
  final bool enabled;

  /// Whether the dropdown should expand to fill the available width.
  final bool isExpanded;

  /// An optional validator function for form validation.
  final FormFieldValidator<int>? validator;

  /// Used to configure the auto validation mode of the form field.
  final AutovalidateMode? autovalidateMode;

  /// The maximum height of the dropdown menu.
  final double? menuMaxHeight;

  /// An optional focus node for keyboard and accessibility focus.
  final FocusNode? focusNode;

  /// Creates a dropdown form field for selecting a Nepal ward number.
  const WardDropdown({
    super.key,
    this.localLevel,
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
  State<WardDropdown> createState() => _WardDropdownState();
}

class _WardDropdownState extends State<WardDropdown> {
  int? _currentValue;

  @override
  void initState() {
    super.initState();
    _syncValue();
  }

  @override
  void didUpdateWidget(WardDropdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.localLevel != oldWidget.localLevel ||
        widget.value != oldWidget.value) {
      _syncValue();
    }
  }

  void _syncValue() {
    if (widget.localLevel == null) {
      _currentValue = null;
    } else {
      _currentValue = widget.value;
      if (_currentValue != null &&
          (_currentValue! < 1 ||
              _currentValue! > widget.localLevel!.wardCount)) {
        _currentValue = null;
      }
    }
  }

  String get _defaultLabelText {
    switch (widget.language) {
      case NepalAddressLanguage.english:
        return 'Ward';
      case NepalAddressLanguage.nepali:
        return 'वडा';
      case NepalAddressLanguage.bilingual:
        return 'Ward / वडा';
    }
  }

  String get _defaultHintText {
    switch (widget.language) {
      case NepalAddressLanguage.english:
        return 'Select Ward';
      case NepalAddressLanguage.nepali:
        return 'वडा छान्नुहोस्';
      case NepalAddressLanguage.bilingual:
        return 'Select Ward / वडा छान्नुहोस्';
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isEffectiveEnabled = widget.enabled && widget.localLevel != null;
    final wardCount = widget.localLevel?.wardCount ?? 0;
    final wardNumbers = isEffectiveEnabled
        ? List.generate(wardCount, (index) => index + 1)
        : const <int>[];

    final effectiveValue =
        isEffectiveEnabled &&
            _currentValue != null &&
            wardNumbers.contains(_currentValue!)
        ? _currentValue
        : null;

    final items = isEffectiveEnabled
        ? wardNumbers.map((w) {
            final displayText = formatWardDisplayText(
              wardNumber: w,
              language: widget.language,
            );
            return DropdownMenuItem<int>(
              key: ValueKey(w),
              value: w,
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
      child: DropdownButtonFormField<int>(
        key: ValueKey('ward_${widget.localLevel?.id}'),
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
