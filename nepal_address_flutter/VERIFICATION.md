# Dataset Verification & Cross-Referencing Report

This document catalogs cross-source discrepancies and verification status among the three upstream open datasets used in this project:
- `sagautam5/local-states-nepal` (primary source)
- `younginnovations/nepal-locallevel-map` (secondary source)
- `bedbyaspokhrel/nepal-geo-data` (tertiary source)

## Corrections applied (1)

Verified field-level corrections applied via `data/overrides.json` (previous values are retained as search aliases):

| ID | Name | Field | Old Value | New Value | Reason | Verified Against |
| :---: | :--- | :--- | :---: | :---: | :--- | :--- |
| 307 | Kathmandu | `nameNp` | काठमाण्डौं | काठमाडौँ | Local level spelled differently from its district (27); aligned with the official spelling | Nepali and English Wikipedia articles on Kathmandu (काठमाडौँ); matches district 27 spelling. Official municipality portal not independently checked. |

## Known spelling differences (unverified) (6)

Spelling variants between district and local level names in the upstream sources; stored names are unchanged and the alternate forms are added as search aliases:

| Entity | ID | Stored Name | Alias |
| :--- | :---: | :---: | :---: |
| localLevel | 18 | ईलाम | इलाम |
| localLevel | 208 | सिरहा | सिराहा |
| localLevel | 550 | प्यूठान | प्युठान |
| district | 3 | इलाम | ईलाम |
| district | 19 | सिराहा | सिरहा |
| district | 54 | प्युठान | प्यूठान |

## Unverified Conflicts (12)

The following records exhibit conflicts between sources that could not be reconciled automatically and are marked as unverified:

| ID | Local Level | District | Field | Primary (`sagautam5`) | Alternative (`younginnovations`) | Status |
| :---: | :--- | :--- | :--- | :---: | :---: | :---: |
| 631 | Shubha Kalika | Kalikot | `wardCount` | 8 | 9 | `unverified` |
| 62 | Budi Ganga | Morang | `wardCount` | 7 | 9 | `unverified` |
| 97 | Necha Salyan | Solukhumbu | `wardCount` | 5 | 6 | `unverified` |
| 95 | Solu Dudhkunda | Solukhumbu | `wardCount` | 11 | 10 | `unverified` |
| 247 | Saptakoshi | Saptari | `type` | municipality | ruralMunicipality | `unverified` |
| 385 | Sunkoshi | Sindhupalchok | `wardCount` | 7 | 5 | `unverified` |
| 392 | Tripurasundari | Sindhupalchok | `wardCount` | 6 | 9 | `unverified` |
| 333 | Godawari | Lalitpur | `wardCount` | 14 | 6 | `unverified` |
| 470 | Byas | Tanahun | `wardCount` | 14 | 7 | `unverified` |
| 545 | Rapti | Dang | `wardCount` | 9 | 8 | `unverified` |
| 598 | Triveni | Salyan | `wardCount` | 6 | 5 | `unverified` |
| 735 | Mahakali | Kanchanpur | `wardCount` | 10 | 19 | `unverified` |

## Pending Matches (10)

Records matched by elimination (e.g. type and ward count) rather than name, pending manual field verification:

| Source | Source Name | District | Candidate ID | Match Basis | Status |
| :--- | :--- | :--- | :---: | :--- | :---: |
| younginnovations | Narphu | Manang | 429 | elimination by type and wardCount only | `pending-verification` |
| younginnovations | Neshyang | Manang | 430 | elimination by type and wardCount only | `pending-verification` |
| younginnovations | Dudhkaushika | Solukhumbu | 98 | elimination by type and wardCount only | `pending-verification` |
| younginnovations | Dudhkoshi | Solukhumbu | 96 | elimination by type and wardCount only | `pending-verification` |
| younginnovations | Duikholi | Rolpa | 567 | elimination by type and wardCount only | `pending-verification` |
| younginnovations | Sukidaha | Rolpa | 566 | elimination by type and wardCount only | `pending-verification` |
| younginnovations | Suwarnabati | Rolpa | 561 | elimination by type and wardCount only | `pending-verification` |
| younginnovations | Dhorchaur | Salyan | 599 | elimination by type and wardCount only | `pending-verification` |
| younginnovations | Kumakhmalika | Salyan | 593 | elimination by type and wardCount only | `pending-verification` |
| younginnovations | Dalome | Mustang | 435 | elimination by type and wardCount only | `pending-verification` |

## Hold Items (5)

Entries in secondary datasets that do not map to official 753 local level definitions or require manual investigation:

| Source | Source Name | District | Status |
| :--- | :--- | :--- | :---: |
| younginnovations | Sunkoshi | Udayapur | `needs-verification` |
| younginnovations | Belhi Chapena | Saptari | `needs-verification` |
| younginnovations | Lamidanda | Khotang | `needs-verification` |
| younginnovations | Pandav Gupha | Bajura | `needs-verification` |
| younginnovations | Kanda | Bajhang | `needs-verification` |
