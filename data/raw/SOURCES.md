# Raw Data Sources

Release date: 2026-11-30
Last reviewed: 2026-11-30

| Source Name | URL | Download Date | License | What Data It Contains |
| :--- | :--- | :--- | :--- | :--- |
| `sagautam5` (`local-states-nepal`) | https://github.com/sagautam5/local-states-nepal | 2026-11-30 | MIT License (`Copyright (c) 2020 Sagar Gautam`) | Structured dataset about local states in Nepal in English and Nepali (Province, District, Municipality, Category, and Nested Data Set, with Province -> District -> Municipality -> Wards). |
| `younginnovations` (`nepal-locallevel-map`) | https://github.com/younginnovations/nepal-locallevel-map | 2026-11-30 | MIT License (`Copyright (c) 2019 YoungInnovations`) | High-resolution and simplified GeoJSON (`municipalities.high.geojson`, `municipalities.simplified.geojson`) and CSV (`municapalities.csv`) with 775 entries (754 palika polygon entries across 753 municipalities plus other regions like national parks/reserves), including codes, names (English/Nepali), type, and ward counts. |
| `bedbyaspokhrel` (`nepal-geo-data`) | https://github.com/bedbyaspokhrel/nepal-geo-data | 2026-11-30 | MIT License (`Copyright (c) 2026`) | GeoJSON (WGS84 / EPSG:4326) and metadata (English names, Nepali names, official codes) for all 7 Provinces, 77 Districts, and 753 Local Levels (Municipalities/Gaunpalikas). |

## Uncommitted Files & Download Instructions

To keep git repository clone sizes small and avoid GitHub file-size limits, large raw geometry files that are not required for building the address datasets are ignored in version control:

### `younginnovations/nepal-locallevel-map`
- **Files not committed**:
  - `data/raw/younginnovations/out/municipalities.high.geojson` (44.71 MB)
  - `data/raw/younginnovations/out/municipalities.simplified.geojson` (3.46 MB)
- **Upstream Repository**: https://github.com/younginnovations/nepal-locallevel-map
- **Download URLs**:
  - [municipalities.high.geojson](https://raw.githubusercontent.com/younginnovations/nepal-locallevel-map/master/out/municipalities.high.geojson)
  - [municipalities.simplified.geojson](https://raw.githubusercontent.com/younginnovations/nepal-locallevel-map/master/out/municipalities.simplified.geojson)

### `sagautam5/local-states-nepal`
- **Files not committed**: None (all files in this dataset are committed).
- **Upstream Repository**: https://github.com/sagautam5/local-states-nepal

### `bedbyaspokhrel/nepal-geo-data`
- **Files not committed**: None (all files, including `municipalities.geojson` [8.51 MB] which is read by `tool/build_data.dart`, are committed).
- **Upstream Repository**: https://github.com/bedbyaspokhrel/nepal-geo-data

