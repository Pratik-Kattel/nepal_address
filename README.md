# Nepal Address

An offline-first, zero-dependency Dart and Flutter monorepo providing comprehensive administrative division data, bilingual search, structured address formatting, and cascading UI form controls for Nepal's provinces, districts, local levels, and wards.

---

## Packages

| Package | Pub | Description | Links |
| :--- | :---: | :--- | :--- |
| [`nepal_address`](nepal_address/) | [![pub package](https://img.shields.io/pub/v/nepal_address.svg)](https://pub.dev/packages/nepal_address) | Pure Dart embedded database, relational queries, and bilingual search engine for Nepal's administrative divisions. | [README](nepal_address/README.md) • [Changelog](nepal_address/CHANGELOG.md) |
| [`nepal_address_flutter`](nepal_address_flutter/) | [![pub package](https://img.shields.io/pub/v/nepal_address_flutter.svg)](https://pub.dev/packages/nepal_address_flutter) | Cascading address pickers, standalone dropdowns, and Flutter FormField components with multilingual labels. | [README](nepal_address_flutter/README.md) • [Changelog](nepal_address_flutter/CHANGELOG.md) |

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
├── tool/                      # Data ingestion, reconciliation, and code generation scripts
├── THIRD_PARTY_NOTICES.md     # Upstream licenses and source attributions
└── VERIFICATION.md            # Cross-source verification audit report
```

---

## License

This repository is licensed under the MIT License. See [nepal_address/LICENSE](nepal_address/LICENSE) and [nepal_address_flutter/LICENSE](nepal_address_flutter/LICENSE).
