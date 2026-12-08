# ITFPlot and the Calvert Design System v1.0

This note describes how the `itfplot` R package relates to Calvert v1.0,
the ITF's design system. It is intended for the brand guide editorial
team and should be treated as a candidate source for the *"Aligning
R/ggplot, eCharts, Office CRTX and Mermaid styling"* standard and the
*"How to apply the ggplot Calvert theme"* procedure in Chapter 06.

## The relationship in outline

Calvert is the ITF's single authoritative source of visual rules. It
encodes the identity as design tokens (colour, typography, spacing,
line weights, transparency, figure dimensions) and, through a Style
Dictionary build pipeline, translates those tokens into the format each
output platform requires: CSS and eCharts for the website, an Office
theme XML and CRTX colour overrides for Word, PowerPoint and Excel, a
Mermaid theme for diagrams, and an R/ggplot2 theme for statistical
plotting. The web token set is in production today; the dataviz token
pipeline that feeds the non-web outputs is in draft. The stated
principle is "define each visual rule once, regenerate it everywhere".

`itfplot` is the R package that carries those rules into ggplot2, the
environment ITF's researchers and data modelling team actually chart
in. It is maintained by ITF Design and consumed by researchers with no
design-system awareness: a researcher loads `itfplot`, calls
`theme_itf()` (or applies `itf_set_geom_defaults()` once per session),
and every chart is styled to the identity automatically. In the wider
Calvert architecture, `itfplot` is therefore the *delivery vehicle* for
the R/ggplot2 channel – the analogue of the Office CRTX templates for
Excel or the eCharts theme for the website.

## How the two projects came to share values

`itfplot` and Calvert's dataviz tokens were developed as independent
derivations from the same upstream source materials: the ITF Data
Visualisation Guidelines (D03), the Excel Design Sandbox working spec,
and the Excel CRTX chart templates. As a result, the two token sets
already agree on most substantive values. `itfplot`'s canonical
11-step neutral palette (`#0b1529` through `#f5f7fa`) is the same ink
and surface ladder recorded in Calvert's CRTX token extract. Its
three-tier spacing system (6pt / 12pt / 18pt) matches Calvert's
spacing tokens. Its 7-colour qualitative highlight palette is the CRTX
accent sequence, including highlight-7 `#a83eb7`, a colour that exists
in Calvert's dataviz token source even though no CRTX file carries it.
Noto Sans is the shared typeface, with the same caveats about Light
weight availability on researcher machines.

The alignment is by provenance rather than by mechanism, however.
`itfplot` hand-authors its tokens into `inst/config/itf_theme.yaml`,
edited directly by the designer, while Calvert's plan anticipates
generating an R theme (`calvert-ggplot-theme.R`) as an automated
output of the Style Dictionary pipeline. Today these are two parallel
ggplot2 surfaces resting on the same design decisions, not one
pipeline feeding the other. This is deliberate for now (YAML gives the
designer comment support and direct editing control during the
solo-maintenance phase), but it creates a duplication risk the
integration described below is meant to close.

## Current friction points

Three known divergences need resolution as Calvert's dataviz pipeline
stabilises. First, colour space: Calvert stores chart colours in oklch
and resolves them to hex at build time, while `itfplot` pins the
sandbox hex values directly and treats them as canonical. The resolved
hex of the oklch tokens differs slightly from the pinned values, so a
chart from `itfplot` and the same chart re-rendered by an eventual
generated theme would not be pixel-identical. Either the generated
theme should consume `itfplot`'s hex values, or `itfplot` should adopt
Calvert's resolved hex output, and the decision should be recorded the
same way Calvert's other cross-platform decisions (D1 through D6) are.

Second, series colour order. Calvert has resolved (decision D1) to
design a new canonical series order optimised for colour vision
deficiency across all platforms, which will supersede both the CRTX
accent order and Calvert's earlier aesthetic ordering. `itfplot`'s
qualitative palette still reflects the legacy 7-colour sequence. When
the new order is finalised, `itf_scale_colour_itf()` / `itf_palette()`
must follow it, and the CRTX templates and eCharts theme will change
in the same release so all channels stay in step.

Third, ink and furniture roles that exist in one project but not the
other. The sandbox's graph-title ink `#1b3c80` is actively used by
`itfplot` but has no Calvert token (Calvert's gap analysis recommends
adding `--calvert-ink-dataviz-heading`); the converse applies to
Calvert's chart-surface and baseline-stroke tokens, which `itfplot`
currently hardcodes (for example the 0.5pt baseline at 91% opacity).
Harmonising these roles is a prerequisite for any mechanical
integration, because the YAML schema and the Calvert token sources
need to describe the same roles with the same names before one can be
generated from the other.

## Integration opportunities

The practical path forward treats `itfplot` as the R consumer of
Calvert dataviz tokens rather than a sibling theme. Concretely: the
Style Dictionary build can emit an R-flavoured token file (or a
generated YAML fragment) mapping Calvert chart tokens to the roles
`itf_theme.yaml` expects; `itf_load_config()` can then prefer
generated values with the hand-edited YAML retained as fallback. This
preserves the designer's direct-editing workflow while guaranteeing
that a token change in Calvert propagates to R charts without manual
re-entry – the same "change once, regenerate everywhere" guarantee the
other channels already enjoy. Capabilities that exist so far only in
Calvert's plan (CVD-tested series ramps, a dataviz dark surface,
opacity ramps for layered charts) would then be defined once and
consumed by `itfplot`'s light/dark mode switch for free.

Several of `itfplot`'s open questions resolve more cleanly if the two
projects share a token source: dark-mode chart palettes (open question
4) become a Calvert dark-token decision that both eCharts and ggplot
inherit; accessibility testing of the line-style sequence (open
question 5) folds into Calvert's CVD evaluation process rather than
being a separate study; and the transparency ladder `itfplot` already
specifies (15 opacity levels) should be adopted as the Calvert opacity
ramp standard for the reverse benefit. Conversely, whatever `itfplot`
learns first (redline-derived spacing,
export frame sizes, light/dark mode mechanics) is ready-made reference
material for the brand guide's Chapter 06 procedures.

## Status and ownership

Framing for the guide: Calvert v1.0 is the source of truth; `itfplot`
is its R implementation channel, currently synchronised by hand and
scheduled for mechanical token integration as part of the dataviz
pipeline phases. The brand guide should not present `itfplot`'s
hand-authored theme and a generated `calvert-ggplot-theme.R` as
alternative choices but as one evolving
system: until the integration lands, follow `itfplot`'s documented
values; after that, values change only through the token pipeline.
ITF Design owns both ends of that contract – the YAML the researchers
never have to look at, and the tokens everything else regenerates
from.
