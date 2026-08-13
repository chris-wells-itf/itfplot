# itfplot — Product Requirements Document

**Version:** 0.4 (working draft)
**Author:** Chris Wells, ITF Design
**Last updated:** August 2026

---

## Summary

`itfplot` is a custom R package that gives ITF's in-house designer meaningful visual control over the data visualisations produced by the organisation's researchers and data modelling team. It bridges the gap between the ITF design system and the R/ggplot2 charting environment by translating designer-authored configuration into publication-ready chart styling — without requiring researchers to change their existing workflows.

The package is maintained by ITF Design and consumed by ITF's research and data modelling teams. It is hosted on GitHub at `chris-wells-itf/itfplot`.

---



## Problem statement

ITF's researchers produce data visualisations using R and ggplot2. The current visual quality of these outputs falls short of the standard expected of an intergovernmental organisation's publications. Researchers have applied basic theme customisations (brand colours, typeface) but have not exploited the full depth of ggplot2's styling capabilities. The result is charts that look like they came from a statistics tool rather than from a professional design system.

The root causes are threefold. First, ggplot2's theme system is powerful but opaque — its ~100 parameters are documented in R's technical language, not in design language. Second, there is no single source of truth linking the ITF visual identity to R's rendering engine. Third, the existing ecosystem of R theme packages (e.g. `hrbrthemes`, `ggthemes`) solves for generic aesthetics, not for ITF's specific publishing requirements — numbered figures, source lines, multi-destination export, and a neutral palette designed for policy publications.

---



## Product vision

A researcher loads `itfplot` at the top of their R script. From that point on, every chart they produce is styled to ITF's visual identity — correct colours, correct typography, correct spacing, correct export dimensions — without any additional effort. The design intelligence lives in a YAML configuration file that the designer controls directly, and in a set of R functions that translate those design decisions into ggplot2's language.

The designer iterates on the visual system by editing the YAML file. The researcher's workflow does not change. The charts improve.

---



## Architecture

The package has three layers, built in sequence:

### Layer 1 — Foundation (YAML-driven design tokens)

A configuration file (`inst/config/itf_theme.yaml`) that expresses the ITF visual identity in a designer-friendly format. A parser (`R/config.R`) reads this file and makes every design token accessible to the rest of the package through simple function calls.

**Design tokens captured:**

- **Typography** — font family (Noto Sans), size, weight, and colour for every text element: chart title, subtitle, figure marker, graph/facet title, axis titles, axis value labels, category labels, callout annotations, data labels (title and body variants), legend text, and source/note lines.
- **Colours** — a canonical 11-step neutral palette (Neutral 110 `#0b1529` through Neutral 210 `#f5f7fa`), a 7-colour qualitative highlight palette for data series (`#2e6ae7`, `#ffbf00`, `#008f00`, `#d02a39`, `#f66d00`, `#00b3c0`, `#a83eb7`), a 4-colour semantic palette for meaning-bearing use, and named colours for chart furniture (gridlines, axis lines, baselines, callout connectors, figure canvas fill, stripes, subordinated data).
- **Spacing** — a three-tier system (6pt / 12pt / 18pt) with precise redline-derived layout specifications for every element in the title stack, below-panel region, panel internals, and legend positioning (see "Layout specification" below).
- **Lines** — explicit weights and colours for baselines (0.5pt, `#0b1529` at 91% opacity), axis lines (0.5pt, `#e7e9ee`), gridlines (0.3pt, `#e7e9ee`), data lines (1.0pt), callout connectors (0.5pt, `#8f95a1`), and tick marks (0.3pt, 4pt length).
- **Transparency** — 15 pre-defined opacity levels for layered charts.
- **Export dimensions** — default chart width (16.3cm), six named frame sizes matching the ITF report template grid (all 17.4cm wide, heights from 5.5cm to 20.3cm), default DPI (300), and default format (PNG).

**Key functions:**

- `itf_load_config()` — reads and caches the YAML file.
- `itf_token("path.to.value")` — retrieves any token by dot-separated path.
- `itf_colours(n)` — returns the qualitative palette, optionally limited to n colours.
- `itf_neutrals()` — returns the full neutral palette as a named vector.

**Status:** Built. Config parser and YAML schema are functional and tested.

### Layer 2 — Extension (custom ggplot2 theme elements)

Uses ggplot2's `register_theme_elements()` mechanism to add ITF-specific first-class theme elements that go beyond what vanilla ggplot2 offers.

**Planned custom elements:**

- **Source line** — automatic "Source: ..." text below the chart, styled per the note typography token, positioned at plot level.
- **Figure number** — automatic "Figure N" marker above the title, styled per the figure marker token.
- **Classification marking** — optional label (e.g. "UNCLASSIFIED") positioned at top-right, for IGO publishing requirements.

**Status:** Schema defined in YAML. R implementation pending.

### Layer 3 — Convenience (chart-type profiles, smart palettes, export helpers)

A set of wrapper functions that make researchers' lives easier while silently enforcing the design system.

**Built:**

- `theme_itf(mode)` — a complete ggplot2 theme function that translates all design tokens into theme settings. Supports dual light/dark modes (light: white background with `#f5f7fa` panel canvas; dark: `#0b1529` background with `#1e2738` panel). All spacing derived from redline overlay specifications.
- `itf_style(style)` — chart-type-specific overrides for gridline visibility and axis expansion. Supports `"bar"`, `"stacked_bar"`, `"time_series"`, `"area"`, and `"scatter"` profiles.
- `scale_fill_itf()` / `scale_colour_itf()` — discrete colour scales using the ITF qualitative palette.
- `itf_set_geom_defaults(mode)` — sets global geom defaults (point colour/size, line colour/width, bar fill, text styling) to ITF values.
- `itf_save(plot, filename, frame)` — wraps ggsave with ITF standard dimensions, resolution, and background. Accepts named frame sizes (`"portrait"`, `"square"`, `"landscape_l"`, `"landscape_m"`, `"landscape_s"`, `"landscape_xs"`) mapped to the report template grid.

**Planned:**

- `itf_publish()` — multi-destination export (see "Multi-destination export" below).
- `itf_palette(type, n)` — intelligent palette selection that distinguishes between sequential, diverging, and qualitative data and returns the appropriate colour ramp.
- `itf_label()` — harmonised labelling wrapper that converts the design system's type scale into correct units for geom_text/geom_label, solving the points-vs-millimetres mismatch.
- Chart-type-specific constructor functions (stretch goal) — e.g. `itf_bar()`, `itf_line()` — that combine theme, style, scale, and sensible defaults into a single call.

---



## Layout specification

Precise spacing values extracted from the ITF Data Visualisation Guidelines redline overlay diagrams. These are encoded in the YAML config and consumed by `theme_itf()`.

### Title stack (top to bottom)


| Element                         | Spacing  | Value |
| ------------------------------- | -------- | ----- |
| Frame top edge to figure marker | margin   | 6pt   |
| Figure marker to main title     | gap      | 3pt   |
| Main title line height          | per line | 24pt  |
| Main title to subtitle          | gap      | 6pt   |
| Subtitle to legend              | gap      | 12pt  |
| Legend to panel top edge        | gap      | 6pt   |




### Below panel (top to bottom)


| Element                               | Spacing | Value |
| ------------------------------------- | ------- | ----- |
| Panel bottom edge to axis tick labels | gap     | 6pt   |
| Axis tick labels to axis title        | gap     | 3pt   |
| Axis title to notes region            | gap     | 6pt   |
| Notes/source region                   | height  | 12pt  |
| Notes to frame bottom edge            | margin  | 12pt  |




### Frame and margins


| Dimension                                    | Value                              |
| -------------------------------------------- | ---------------------------------- |
| Total frame width                            | 462pt                              |
| Left margin                                  | 6pt                                |
| Right margin                                 | 6pt (12pt when no external legend) |
| Facet gutter (between side-by-side panels)   | 6pt                                |
| Legend entry spacing (horizontal layout)     | 24pt                               |
| Legend entry spacing (vertical/right layout) | 18pt                               |


---



## Multi-destination export

A planned Phase 3 feature. The concept: a single chart is not one artifact but a family of artifacts. The same data and story appear in different contexts, each with different constraints — not just dimensions but level of detail, text scaling, and category count.

**Proposed destinations:**


| Destination      | Format | Dimensions  | Text scale | Detail level               |
| ---------------- | ------ | ----------- | ---------- | -------------------------- |
| InDesign / print | SVG    | 480pt wide  | 1.0x       | Full                       |
| PowerPoint       | PNG    | 1080×1080px | 1.4x       | Full                       |
| Social media     | PNG    | 1080×1080px | 1.8x       | Reduced (max 4 categories) |


Destination profiles would be defined in the YAML config and consumed by an `itf_publish()` function. Category simplification for small-format exports (collapsing minor categories into "Other") would require data-layer logic and should be opt-in rather than automatic.

---



## Design system source materials

The YAML configuration is derived from the following source documents:

- **ITF Data Visualisation Guidelines** (D03, RGB) — typographic specifications, chart anatomy, redline overlay diagrams showing precise spacing for bar, line, and area chart layouts.
- **ITF Summit Branding Guidelines** — semantic colour palette (blue `#0843BE`, green `#008F00`, yellow `#FFBF00`, red `#D02A39`).
- **ITF Excel Design Sandbox** — current working spec for font sizes, weights, and colours; element colour tables for linear, area, typographic, and iconographic elements; highlight palette (7 colours); transparency levels; spacing tiers; line weights; chart dimensions.
- **ITF Excel .CRTX templates** — reference chart types (bar, stacked bar, stacked percentage bar, line, area, stacked area, scatter, bubble, radar, sunburst) in light and dark variants. Used as visual targets for the ggplot2 theme but not directly parseable.

**Notes on colour discrepancies:** The Excel sandbox uses slightly different hex values from the branding guidelines PDF for some typographic colours (e.g. graph title `#1b3c80` vs `#003e7e`). The sandbox values are treated as canonical for `itfplot` as they represent the more current working spec.

---



## Chart types supported


| Chart type                  | Profile in itf_style() | Status |
| --------------------------- | ---------------------- | ------ |
| Vertical bar                | `"bar"`                | Built  |
| Horizontal bar (coord_flip) | `"bar"`                | Built  |
| Stacked bar                 | `"stacked_bar"`        | Built  |
| Stacked percentage bar      | `"stacked_bar"`        | Built  |
| Line / time series          | `"time_series"`        | Built  |
| Stacked area                | `"area"`               | Built  |
| Percentage area             | `"area"`               | Built  |
| Scatter plot                | `"scatter"`            | Built  |
| Bubble chart                | Planned                | —      |
| Radar / spider chart        | Planned (extension)    | —      |
| Sunburst / treemap          | Planned (extension)    | —      |


Bubble charts can be handled through scatter with size aesthetic. Radar and sunburst charts require ggplot2 extension packages or custom geoms and are Phase 3 stretch goals.

---



## Development environment

- **Machine:** Dell PC, Windows 11 (ITF work laptop)
- **R version:** 4.5.2
- **IDEs:** RStudio (initial setup and testing), Cursor IDE (active development)
- **Build tools:** Rtools (installed), pkgbuild confirmed
- **Version control:** Git (installed), GitHub (reachable through corporate network)
- **Repository:** github.com/chris-wells-itf/itfplot
- **Authentication:** GitHub Personal Access Token via gitcreds
- **Package dependencies:** ggplot2, yaml (declared in DESCRIPTION)
- **Development dependencies:** devtools, usethis, testthat, roxygen2

All four environment gates (R/RStudio, CRAN access, Git/GitHub, build tools) passed during initial setup. Local development is fully operational.

---



## Phasing



### Phase 1 — Foundation (current)

- [x] YAML schema designed and populated from brand guidelines
- [x] Config parser built (`R/config.R`)
- [x] Core theme function built (`R/theme_itf.R`)
- [x] Light and dark mode support
- [x] Qualitative colour scales (`scale_fill_itf`, `scale_colour_itf`)
- [x] Geom defaults function (`itf_set_geom_defaults`)
- [x] Chart-type style profiles (`itf_style`)
- [x] Export function with named frame sizes (`itf_save`)
- [x] GitHub repository initialised and connected
- [x] Redline overlay spacing encoded in YAML and theme function
- [x] Axis label alignment fix (y-axis right-justified)
- [ ] Full canonical neutral palette confirmed and tested
- [ ] Noto Sans font availability testing across researcher machines
- [ ] First full test with real ITF data and chart types
- [ ] Refinement pass on spacing, margins, and label positioning
- [ ] `coord_flip` gridline direction handling in `itf_style`



### Phase 2 — Extension layer

- [ ] `register_theme_elements()` for source line
- [ ] `register_theme_elements()` for figure number
- [ ] `register_theme_elements()` for classification marking
- [ ] Smart geom defaults per chart type
- [ ] Sequential and diverging colour palettes
- [ ] Full test suite (testthat)
- [ ] Package documentation (roxygen2 / pkgdown site)



### Phase 3 — Convenience layer

- [ ] `itf_publish()` — multi-destination export with per-destination styling
- [ ] `itf_palette()` — intelligent palette selection by data type
- [ ] `itf_label()` — harmonised data label sizing
- [ ] Destination profiles in YAML (InDesign, PowerPoint, social media)
- [ ] Category simplification for small-format exports
- [ ] Bubble chart profile
- [ ] Radar chart support (extension package integration)
- [ ] Sunburst/treemap support (extension package integration)



### Phase 4 — Stretch goal

- [ ] Shiny-based visual theme editor
- [ ] Live preview of YAML changes
- [ ] Export updated YAML from visual editor
- [ ] Researcher onboarding documentation and examples

---



## Comparable projects

- **bbplot** (BBC Visual Journalism) — custom ggplot2 theme + helper functions. Closest precedent for `itfplot`'s approach. Single-file package, widely adopted internally.
- **hrbrthemes** (Bob Rudis) — typographically correct ggplot2 themes. Demonstrates advanced font handling in R.
- **thematic** (RStudio/Posit) — centralised colour theming for R graphics. Demonstrates the config-driven approach.
- **ggedit** (Shiny gadget) — interactive ggplot theme editor. Demonstrates the visual editing concept but aimed at one-off tweaking rather than reusable systems.

---



## Key technical decisions

1. **YAML over JSON** for the config format — more readable, supports comments, better for a solo designer editing by hand.
2. `register_theme_elements()` for custom elements rather than surface-level theme hacks — makes source lines, figure numbers, etc. first-class citizens in the theme tree.
3. **Dual light/dark mode** from a single config — both variants are fully specified in the neutral palette, switched via a single parameter.
4. **Named frame sizes** matching the report template grid — removes dimensional guesswork from the export step.
5. `%||%` **null-coalescing pattern** throughout — every token lookup has a hardcoded fallback, so the package functions even if the YAML is incomplete or damaged.
6. **Redline-derived spacing** — layout values taken directly from the brand guidelines overlay diagrams rather than estimated, ensuring pixel-accurate reproduction of the design intent.
7. **Chart-type profiles via** `itf_style()` — per-chart overrides (gridline direction, axis expansion, bar spacing) layered on top of the base theme, keeping `theme_itf()` clean and universal.

---



## Known issues and quirks

1. `coord_flip` **gridline direction** — when a bar chart uses `coord_flip()` to produce horizontal bars, ggplot2 swaps the x and y axes internally. `itf_style("bar")` currently sets gridlines for the unflipped orientation, so flipped bar charts may show the wrong set of gridlines. Needs detection or a separate `"bar_horizontal"` profile.
2. **Font weight limitation** — ggplot2 only supports `"plain"`, `"bold"`, `"italic"`, and `"bold.italic"` as font face values. The ITF brand specifies "Light" weight extensively, which maps to `"plain"` in the theme. If Noto Sans Light is installed as a separate font family, `family_light` in the YAML can point to it directly.
3. **RStudio preview vs export sizing** — font sizes are absolute (points), while the plot area is relative. Charts look disproportionate in the RStudio preview panel but render correctly at target dimensions via `itf_save()`. This is expected behaviour, not a bug, but may confuse researchers unfamiliar with the distinction.

---



## Open questions

1. Is Noto Sans (including Light weight) reliably installed across all researcher machines, or do we need a font fallback chain?
2. Should the package set the theme globally on load (via `.onAttach`), or require the researcher to call `theme_itf()` explicitly?
3. For multi-destination export (`itf_publish`), how much data simplification is acceptable? Should category collapsing be automatic or require explicit opt-in?
4. Should dark mode charts use the same highlight palette or a brightness-adjusted variant for screen legibility?
5. What is the canonical line style sequence for multi-scenario line charts (solid, dashed, dotted, etc.) and does it need to be accessibility-tested for colourblind readers?
6. How should the package handle charts with more than 7 data categories (exceeding the highlight palette)? Recycle, interpolate, or warn?

