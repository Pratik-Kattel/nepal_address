# Nepal Address

[![pub package](https://img.shields.io/pub/v/nepal_address.svg?label=nepal_address)](https://pub.dev/packages/nepal_address)
[![pub package](https://img.shields.io/pub/v/nepal_address_flutter.svg?label=nepal_address_flutter)](https://pub.dev/packages/nepal_address_flutter)
[![CI](https://github.com/Pratik-Kattel/nepal_address/actions/workflows/ci.yml/badge.svg)](https://github.com/Pratik-Kattel/nepal_address/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](nepal_address/LICENSE)

An offline-first, zero-dependency Dart and Flutter monorepo providing comprehensive administrative division data, bilingual search, structured address formatting, and cascading UI form controls for Nepal's provinces, districts, local levels, and wards.

**Now available on pub.dev:**
- Dart core: [pub.dev/packages/nepal_address](https://pub.dev/packages/nepal_address)
- Flutter widgets: [pub.dev/packages/nepal_address_flutter](https://pub.dev/packages/nepal_address_flutter)

<table align="center">
  <tr>
    <td align="center">
      <a href="https://pub.dev/packages/nepal_address">
        <img src="docs/images/pub_dev_dart.png" alt="nepal_address on pub.dev" width="420">
      </a>
      <br>
      <sub><b>nepal_address</b> (Dart)</sub>
    </td>
    <td align="center">
      <a href="https://pub.dev/packages/nepal_address_flutter">
        <img src="docs/images/pub_dev_flutter.png" alt="nepal_address_flutter on pub.dev" width="420">
      </a>
      <br>
      <sub><b>nepal_address_flutter</b> (Flutter)</sub>
    </td>
  </tr>
</table>

---

## Installation

**Dart / server / CLI** (data, queries and search only):

```bash
dart pub add nepal_address
```

**Flutter apps** (includes the pickers, dropdowns and form fields):

```bash
flutter pub add nepal_address_flutter
```

Or add them to your `pubspec.yaml`:

```yaml
dependencies:
  nepal_address: ^0.1.2
  nepal_address_flutter: ^0.1.0
```

Then import what you need:

```dart
import 'package:nepal_address/nepal_address.dart';
import 'package:nepal_address_flutter/nepal_address_flutter.dart';
```

See the package READMEs for usage examples and the full API:
[`nepal_address`](nepal_address/README.md) • [`nepal_address_flutter`](nepal_address_flutter/README.md)

---

## Packages

| Package | Pub | Description | Links |
| :--- | :---: | :--- | :--- |
| [`nepal_address`](nepal_address/) | [![pub package](https://img.shields.io/pub/v/nepal_address.svg)](https://pub.dev/packages/nepal_address) | Pure Dart embedded database, relational queries, and bilingual search engine for Nepal's administrative divisions. | [pub.dev](https://pub.dev/packages/nepal_address) • [README](nepal_address/README.md) • [Changelog](nepal_address/CHANGELOG.md) |
| [`nepal_address_flutter`](nepal_address_flutter/) | [![pub package](https://img.shields.io/pub/v/nepal_address_flutter.svg)](https://pub.dev/packages/nepal_address_flutter) | Cascading address pickers, standalone dropdowns, and Flutter FormField components with multilingual labels. | [pub.dev](https://pub.dev/packages/nepal_address_flutter) • [README](nepal_address_flutter/README.md) • [Changelog](nepal_address_flutter/CHANGELOG.md) |

---

## Dataset Provenance

Cross-checked from three open MIT-licensed sources (sagautam5/local-states-nepal, younginnovations/nepal-locallevel-map, bedbyaspokhrel/nepal-geo-data). Not an official government dataset. 12 known source conflicts are listed as unverified.

For detailed audit information and upstream attribution:
- See [VERIFICATION.md](VERIFICATION.md) for complete conflict listings, pending matches, and verification status.
- See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for licenses and copyright notices from original upstream sources.

---

## Repository Structure

```text
nepal_address_workspace/
├── data/                      # Raw datasets, manual match definitions, and build pipelines
├── nepal_address/             # Core Dart package (pure Dart, zero dependencies)
│   ├── lib/                   # Embedded datasets, models, queries, and search engine
│   └── test/                  # Data integrity, search, and hierarchy unit test suite
├── nepal_address_flutter/     # Flutter UI package
│   ├── lib/                   # Pickers, dropdowns, and form fields
│   ├── example/               # Multi-tab interactive demo app
│   └── test/                  # Widget, form validation, and cascading tests
├── docs/images/               # README screenshots
├── tool/                      # Data ingestion, reconciliation, and code generation scripts
├── THIRD_PARTY_NOTICES.md     # Upstream licenses and source attributions
└── VERIFICATION.md            # Cross-source verification audit report
```

---

## Contributing

Issues and pull requests are welcome at [github.com/Pratik-Kattel/nepal_address](https://github.com/Pratik-Kattel/nepal_address/issues).

---

## License

This repository is licensed under the MIT License. See [nepal_address/LICENSE](nepal_address/LICENSE) and [nepal_address_flutter/LICENSE](nepal_address_flutter/LICENSE).
