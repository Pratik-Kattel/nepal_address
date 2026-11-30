# Contributing to nepal_address_flutter

Thank you for contributing to `nepal_address_flutter`! This guide covers reporting bugs, contributing widgets, and working with data updates.

---

## Reporting Issues

- For **UI/Widget bugs or feature requests** (e.g. form fields, dropdowns, layout direction, theme integration), open an issue on the [Flutter Issue Tracker](https://github.com/Pratik-Kattel/nepal_address/issues).
- For **underlying address data discrepancies** (e.g. district names, local level counts, typos), report them on the [nepal_address Issue Tracker](https://github.com/Pratik-Kattel/nepal_address/issues).

---

## Data Updates & Aliases

The underlying address dataset is maintained in the root `data/` directory.

To propose a spelling alias or fix an administrative name:
1. Add an entry to `data/manual_aliases.json`:
   ```json
   {
     "entity": "localLevel",
     "id": 331,
     "field": "nameEn",
     "alias": "Patan",
     "reason": "common name of Lalitpur city"
   }
   ```
2. Run the data build pipeline:
   ```bash
   dart run tool/build_data.dart
   dart run tool/validate_data.dart
   dart run tool/generate_dart.dart
   ```

---

## Rebuilding the Data

The raw datasets are located in `data/raw/`. To rebuild the data from fresh upstream checkouts:

1. Clone the three upstream repositories into `data/raw/`:
   ```bash
   git clone https://github.com/sagautam5/local-states-nepal.git data/raw/sagautam5
   git clone https://github.com/younginnovations/nepal-locallevel-map.git data/raw/younginnovations
   git clone https://github.com/bedbyaspokhrel/nepal-geo-data.git data/raw/bedbyaspokhrel
   ```

2. Run the build, validation, and Dart data code generation scripts from the repository root:
   ```bash
   dart run tool/build_data.dart
   dart run tool/validate_data.dart
   dart run tool/generate_dart.dart
   ```

---

## Development & Verification

When developing widgets in `nepal_address_flutter`:

```bash
cd nepal_address_flutter

# Format code
dart format lib test

# Run static analysis (strict mode enabled)
flutter analyze

# Run widget and unit tests
flutter test

# Test the example app
cd example
flutter analyze
flutter test
```
