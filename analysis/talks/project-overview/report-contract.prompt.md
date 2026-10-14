# Report Contract: Project Overview

## Type

Presentation deck: static Reveal.js slides, following the existing talks convention.
No new analysis or analytical R companion is introduced.

## Date

2026-10-14

## Status

Draft adapted from the reference deck; HTML rendering and structural checks passed.

## Mission

Present Absent from Chronic as a standalone project overview, retaining the
reference assignment's six-topic structure without competition-specific framing.

## Data Sources

- Presentation source: `rg-fides/_dev/peal-4099-dev/analysis/talk/slides.qmd`.
- Figures: copied from the reference deck's `images/` directory, retaining filenames
  and upstream analytical artifact IDs.
- Communication model: byte-identical copy of
  `analysis/talks/ai4-ds-teams/images/ai-communication-model.png`.
- Existing analytical provenance: CCHS source data, Ellis outputs, and the upstream
  reports linked from the slides. No respondent-level data are copied into the deck.

## Presentation Structure

1. Business Context
2. Data and Preparation
3. Model Development
4. Operationalization
5. Outcomes
6. Leadership and Project Management

Goals and addressed topics precede these sections; acknowledgements and the
appendix follow them. The appendix includes "Knowledge is a conversation" and
the existing Dialects of Data Expression slide.

## Accepted Changes

- Exact title: "Absent from Chronic. Project overview".
- Remove competition subtitle/footer references and the entire backdrop section.
- Move Outcomes before Leadership and update numbering in headings and agenda.
- Put Andriy first as Data Scientist in both role tables and align the author line.
- Add the requested PNG to the appendix; preserve the existing appendix figure.

## Artifact Inventory

| Source | Retained Artifacts |
| --- | --- |
| eda-5 | g0, g04 |
| eda-61 | g12 |
| eda-71 | g23, g32, g33 |
| model-1 | g2, g3, g4, g6 |
| model-2 | g4 |
| model-3 | g4 |
| eda-81 | g11 |
| Pipeline | pipeline-architecture.jpg |
| Appendix | ai-communication-model.png, dialects-data-expression.jpg, Blind_men_and_elephant3.jpg |

These are imported presentation assets, not newly generated analytical artifacts.
Graph IDs retain their upstream report context; no IDs are reassigned.

## Scope Boundaries

Preserve the reference deck's remaining prose, tables, figures, links, theme, and
navigation helper. Numerical claims and model descriptions are inherited, not
re-estimated or independently audited in this adaptation. Do not modify the
reference deck, other talks, the pipeline, or the published frontend.

## Build

Output format: Reveal.js HTML.

```powershell
quarto render analysis/talks/project-overview/slides.qmd
```

Open `slides.html` in a browser. PDF export is outside this initial adaptation.