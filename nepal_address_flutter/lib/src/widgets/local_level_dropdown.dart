import 'package:flutter/material.dart';
import 'package:nepal_address/nepal_address.dart';

import 'nepal_address_language.dart';

/// A dropdown form field for selecting a Local Level (Palika) of Nepal based on a parent [District].
class LocalLevelDropdown extends StatefulWidget {
  /// The parent [District] whose local levels should be displayed.
  ///
  /// The dropdown is disabled until [district] is provided.
  final District? district;

  /// The currently selected [LocalLevel], or null if unselected.
  final LocalLevel? value;

  /// Called when the user selects a local level.
  final ValueChanged<LocalLevel?>? onChanged;

  /// The display language for the dropdown items and default labels.
  final NepalAddressLanguage language;

  /// Custom [InputDecoration] for the form field.
  final InputDecoration? decoration;

  /// A placeholder widget shown when no local level is selected.
  final Widget? hint;

  /// A label widget for the dropdown form field.
  final Widget? label;

  /// The text style for the dropdown items and selected value.
  final TextStyle? style;

  /// Whether the dropdown is interactive (also requires [district] to be non-null).
  final bool enabled;

  /// Whether the dropdown should expand to fill the available width.
  final bool isExpanded;

  /// An optional validator function for form validation.
  final FormFieldValidator<LocalLevel>? validator;

  /// Used to configure the auto validation mode of the form field.
  final AutovalidateMode? autovalidateMode;

  /// The maximum height of the dropdown menu.
  final double? menuMaxHeight;

  /// An optional focus node for keyboard and accessibility focus.
  final FocusNode? focusNode;

  /// Creates a dropdown form field for selecting a Nepal [LocalLevel].
  const LocalLevelDropdown({
    super.key,
    this.district,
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
  State<LocalLevelDropdown> createState() => _LocalLevelDropdownState();
}

class _LocalLevelDropdownState extends State<LocalLevelDropdown> {
  LocalLevel? _currentValue;

  @override
  void initState() {
    super.initState();
    _syncValue();
  }

  @override
  void didUpdateWidget(LocalLevelDropdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.district != oldWidget.district ||
        widget.value != oldWidget.value) {
      _syncValue();
    }
  }

  void _syncValue() {
    if (widget.district == null) {
      _currentValue = null;
    } else {
      _currentValue = widget.value;
      if (_currentValue != null &&
          _currentValue!.districtId != widget.district!.id) {
        _currentValue = null;
      }
    }
  }

  String get _defaultLabelText {
    switch (widget.language) {
      case NepalAddressLanguage.english:
        return 'Local Level';
      case NepalAddressLanguage.nepali:
        return 'स्थानीय तह';
      case NepalAddressLanguage.bilingual:
        return 'Local Level / स्थानीय तह';
    }
  }

  String get _defaultHintText {
    switch (widget.language) {
      case NepalAddressLanguage.english:
        return 'Select Local Level';
      case NepalAddressLanguage.nepali:
        return 'स्थानीय तह छान्नुहोस्';
      case NepalAddressLanguage.bilingual:
        return 'Select Local Level / स्थानीय तह छान्नुहोस्';
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isEffectiveEnabled = widget.enabled && widget.district != null;
    final localLevels = widget.district != null
        ? NepalAddress.getLocalLevelsByDistrictId(widget.district!.id)
        : const <LocalLevel>[];

    final effectiveValue =
        isEffectiveEnabled &&
            _currentValue != null &&
            localLevels.any((l) => l.id == _currentValue!.id)
        ? localLevels.firstWhere((l) => l.id == _currentValue!.id)
        : null;

    final items = isEffectiveEnabled
        ? localLevels.map((l) {
            final displayText = formatDisplayText(
              nameEn: l.nameEn,
              nameNp: l.nameNp,
              language: widget.language,
            );
            return DropdownMenuItem<LocalLevel>(
              key: ValueKey(l.id),
              value: l,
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
      child: DropdownButtonFormField<LocalLevel>(
        key: ValueKey('local_level_${widget.district?.id}'),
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
