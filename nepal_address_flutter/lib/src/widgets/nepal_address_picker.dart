import 'package:flutter/material.dart';
import 'package:nepal_address/nepal_address.dart';

import 'district_dropdown.dart';
import 'local_level_dropdown.dart';
import 'province_dropdown.dart';
import 'ward_dropdown.dart';

/// Administrative levels in Nepal address selection.
enum NepalAddressLevel {
  /// Province level (1 to 7).
  province,

  /// District level (1 to 77).
  district,

  /// Local level / Palika (1 to 753).
  localLevel,

  /// Ward number.
  ward,
}

/// A cascading address picker widget for Nepal administrative divisions.
///
/// Automatically cascades selections from Province > District > Local Level > Ward.
/// Supports controlled mode (via [value]) and uncontrolled mode (via [initialValue]).
class NepalAddressPicker extends StatefulWidget {
  /// Whether to display the province dropdown.
  ///
  /// Defaults to `true`. If set to `false` while [showDistrict] is `true`, all 77
  /// districts are displayed (unless an initial province is provided via [initialValue]
  /// or [value] to filter them), and the province is automatically derived from the
  /// selected district.
  final bool showProvince;

  /// Whether to display the district dropdown.
  ///
  /// Defaults to `true`. If set to `false` while [showLocalLevel] is `true`, an
  /// initial district must be provided via [initialValue] or [value] (otherwise
  /// an assertion error is thrown: `"showLocalLevel requires showDistrict or an initial districtId"`).
  final bool showDistrict;

  /// Whether to display the local level dropdown.
  ///
  /// Defaults to `true`. If set to `false` while [showWard] is `true`, an initial
  /// local level must be provided via [initialValue] or [value] (otherwise an
  /// assertion error is thrown: `"showWard requires showLocalLevel or an initial localLevelId"`).
  final bool showLocalLevel;

  /// Whether to display the ward dropdown. Defaults to `false`.
  ///
  /// Requires [showLocalLevel] to be `true` or an initial local level to be provided
  /// via [initialValue] or [value] (otherwise an assertion error is thrown:
  /// `"showWard requires showLocalLevel or an initial localLevelId"`).
  final bool showWard;

  /// Display language for dropdown labels, hints, and item text.
  final NepalAddressLanguage language;

  /// Initial address value in uncontrolled mode.
  final SelectedAddress? initialValue;

  /// Currently selected address in controlled mode.
  final SelectedAddress? value;

  /// Callback fired once whenever an address component changes.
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

  /// Whether the picker dropdowns are enabled.
  final bool enabled;

  /// Creates a cascading [NepalAddressPicker].
  NepalAddressPicker({
    super.key,
    this.showProvince = true,
    this.showDistrict = true,
    this.showLocalLevel = true,
    this.showWard = false,
    this.language = NepalAddressLanguage.english,
    this.initialValue,
    this.value,
    this.onChanged,
    this.provinceDecoration,
    this.districtDecoration,
    this.localLevelDecoration,
    this.wardDecoration,
    this.spacing = 16.0,
    this.direction = Axis.vertical,
    this.enabled = true,
  }) : assert(
         !showLocalLevel ||
             showDistrict ||
             (initialValue?.districtId != null || value?.districtId != null),
         'showLocalLevel requires showDistrict or an initial districtId',
       ),
       assert(
         !showWard ||
             showLocalLevel ||
             (initialValue?.localLevelId != null ||
                 value?.localLevelId != null),
         'showWard requires showLocalLevel or an initial localLevelId',
       );

  @override
  State<NepalAddressPicker> createState() => _NepalAddressPickerState();
}

class _NepalAddressPickerState extends State<NepalAddressPicker> {
  Province? _province;
  District? _district;
  LocalLevel? _localLevel;
  int? _wardNumber;

  SelectedAddress get _currentAddress {
    return SelectedAddress.fromEntities(
      province: _province,
      district: _district,
      localLevel: _localLevel,
      wardNumber: _wardNumber,
    );
  }

  @override
  void initState() {
    super.initState();
    _syncFromAddress(widget.value ?? widget.initialValue);
  }

  @override
  void didUpdateWidget(NepalAddressPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      _syncFromAddress(widget.value);
    }
  }

  void _syncFromAddress(SelectedAddress? address) {
    if (address == null) {
      _province = null;
      _district = null;
      _localLevel = null;
      _wardNumber = null;
      return;
    }

    _province = address.provinceId != null
        ? NepalAddress.getProvinceById(address.provinceId!)
        : null;

    _district = address.districtId != null
        ? NepalAddress.getDistrictById(address.districtId!)
        : null;

    if (_district != null && _province == null) {
      _province = NepalAddress.getProvinceById(_district!.provinceId);
    }

    _localLevel = address.localLevelId != null
        ? NepalAddress.getLocalLevelById(address.localLevelId!)
        : null;

    if (_localLevel != null) {
      _district ??= NepalAddress.getDistrictById(_localLevel!.districtId);
      _province ??= NepalAddress.getProvinceById(_localLevel!.provinceId);
    }

    _wardNumber = address.wardNumber;
    if (_localLevel != null && _wardNumber != null) {
      if (_wardNumber! < 1 || _wardNumber! > _localLevel!.wardCount) {
        _wardNumber = null;
      }
    }
  }

  void _onProvinceChanged(Province? province) {
    if (_province == province) return;
    setState(() {
      _province = province;
      _district = null;
      _localLevel = null;
      _wardNumber = null;
    });
    widget.onChanged?.call(_currentAddress);
  }

  void _onDistrictChanged(District? district) {
    if (_district == district) return;
    setState(() {
      _district = district;
      if (district != null && _province == null) {
        _province = NepalAddress.getProvinceById(district.provinceId);
      }
      _localLevel = null;
      _wardNumber = null;
    });
    widget.onChanged?.call(_currentAddress);
  }

  void _onLocalLevelChanged(LocalLevel? localLevel) {
    if (_localLevel == localLevel) return;
    setState(() {
      _localLevel = localLevel;
      if (localLevel != null) {
        _district ??= NepalAddress.getDistrictById(localLevel.districtId);
        _province ??= NepalAddress.getProvinceById(localLevel.provinceId);
      }
      _wardNumber = null;
    });
    widget.onChanged?.call(_currentAddress);
  }

  void _onWardChanged(int? wardNumber) {
    if (_wardNumber == wardNumber) return;
    setState(() {
      _wardNumber = wardNumber;
    });
    widget.onChanged?.call(_currentAddress);
  }

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];

    if (widget.showProvince) {
      items.add(
        ProvinceDropdown(
          value: _province,
          onChanged: _onProvinceChanged,
          language: widget.language,
          decoration: widget.provinceDecoration,
          enabled: widget.enabled,
        ),
      );
    }

    if (widget.showDistrict) {
      items.add(
        DistrictDropdown(
          province: _province,
          value: _district,
          onChanged: _onDistrictChanged,
          language: widget.language,
          decoration: widget.districtDecoration,
          enabled: widget.enabled,
          allowAllIfNoProvince: !widget.showProvince,
        ),
      );
    }

    if (widget.showLocalLevel) {
      items.add(
        LocalLevelDropdown(
          district: _district,
          value: _localLevel,
          onChanged: _onLocalLevelChanged,
          language: widget.language,
          decoration: widget.localLevelDecoration,
          enabled: widget.enabled,
        ),
      );
    }

    if (widget.showWard) {
      items.add(
        WardDropdown(
          localLevel: _localLevel,
          value: _wardNumber,
          onChanged: _onWardChanged,
          language: widget.language,
          decoration: widget.wardDecoration,
          enabled: widget.enabled,
        ),
      );
    }

    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    if (widget.direction == Axis.vertical) {
      final children = <Widget>[];
      for (var i = 0; i < items.length; i++) {
        if (i > 0 && widget.spacing > 0) {
          children.add(SizedBox(height: widget.spacing));
        }
        children.add(items[i]);
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: children,
      );
    } else {
      final children = <Widget>[];
      for (var i = 0; i < items.length; i++) {
        if (i > 0 && widget.spacing > 0) {
          children.add(SizedBox(width: widget.spacing));
        }
        children.add(Expanded(child: items[i]));
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      );
    }
  }
}
