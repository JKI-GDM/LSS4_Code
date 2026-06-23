# Changelog

All notable changes to **LSS4_Code** are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] — 2026-06-21

### Added

- Initial public release of the LSS4 *Bodenerosion* teaching materials.
- Consolidated R helper script `Helper.R` implementing the ABAG model
  (DIN 19708) for the Könnern study area at 90 m resolution, with a 2×2
  factorial design (K from VBK50 vs. Bodenschätzung × LS free vs.
  field-block-bounded).
- Demonstration of two technical building blocks: R↔SAGA-GIS coupling
  via `Rsagacmd` (LS factor) and Random Forest variable importance
  via `caret` / `ranger`.
- Exercise task description (`2026_Aufgabenstellung_LSS4_Bodenerosion.pdf`)
  and FAIR code-publication guideline (`2026_GUIDELINE_FDM_CodePublishing_Codeberg.pdf`).
- Input data inventory for Könnern (DGM 90 m, VBK50, Bodenschätzung,
  Feldblöcke, R-Faktor raster) with `INPUT/readme.md`.
- Repository infrastructure: `README.md`, `CITATION.cff`, `.zenodo.json`,
  `LICENSE` (MIT, code), `LICENSE-docs` (CC BY 4.0, documentation),
  `INPUT/LICENSE-data` (custom `LicenseRef-LSS4-CourseUse-Only` for the
  input geodata), `.gitignore`, this `CHANGELOG.md`.
- Bridge workflow `.github/workflows/publish-from-codeberg.yml` on the
  GitHub mirror (`JKI-GDM/LSS4_Code`) for the Codeberg → GitHub → Zenodo
  release path.

[1.0.0]: https://codeberg.org/MarkusMoeller/LSS4_Code/releases/tag/v1.0.0
