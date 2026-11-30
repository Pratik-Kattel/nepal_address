# Contributing to nepal_address

Thank you for your interest in contributing to `nepal_address`! This guide explains how to report data issues, propose corrections, add aliases, and run the compilation pipeline.

---

## Reporting Data Issues

If you find a typo, spelling inconsistency, missing alias, or administrative boundary mismatch:
1. Open an issue on our [Issue Tracker](https://github.com/Pratik-Kattel/nepal_address/issues).
2. Include:
   - Administrative entity (Province, District, or Local Level) and its ID.
   - Current spelling / value in English and Nepali.
   - Proposed correction and supporting references (e.g. government gazette, MoFAGA publication, or local government portal).

---

## Adding Manual Aliases

Common alternative spellings, Romanized variants, or colloquial names should be added to `data/manual_aliases.json` rather than modifying raw data files.

1. Open `data/manual_aliases.json`.
2. Add a new JSON entry:
   ```json
   {
     "entity": "localLevel",
     "id": 331,
     "field": "nameEn",
     "alias": "Patan",
     "reason": "common name of Lalitpur city"
   }
   ```
   - `entity`: `"province"`, `"district"`, or `"localLevel"`.
   - `id`: integer ID of the entity.
   - `field`: `"nameEn"` or `"nameNp"`.
   - `alias`: the alternate spelling or variant.
   - `reason`: rationale for the alias.

3. Re-run the build pipeline (see below).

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

## Data Build and Code Generation Pipeline

Whenever data or aliases are modified, run the pipeline scripts from the repository root:

```bash
# 1. Compile, cross-check, and normalize upstream datasets
dart run tool/build_data.dart

# 2. Validate dataset integrity, counts, and cross-references
dart run tool/validate_data.dart

# 3. Generate formatted Dart code files in nepal_address/lib/src/data/
dart run tool/generate_dart.dart
```

---

## Development & Verification

Before submitting a pull request, ensure all tests, analysis, and formatting checks pass:

```bash
# Check code formatting (must exit with 0)
dart format --set-exit-if-changed nepal_address tool

# Run static analysis in strict mode
cd nepal_address
dart analyze

# Run all unit and data integrity tests
dart test
```
