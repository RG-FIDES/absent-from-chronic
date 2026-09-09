# AI for Data Science Teams

Talk for the quarterly planning branch meeting of **Public Safety and Emergency
Services**, 2026-09-09.

## Files

| File | Role |
| --- | --- |
| `slides.qmd` | Deck source (revealjs, 1122 x 794 canvas = landscape A4 at 96 dpi) |
| `render-talk-pdf.R` | Renders the deck, then exports a one-page-per-slide PDF via decktape |
| `overview-top-left-anchor.html` | Keeps the overview grid anchored top-left |
| `images/SOURCES.md` | Provenance of every image in `images/` |

## Slide provenance

| # | New slide | Source |
| --- | --- | --- |
| 1 | Title | new |
| 2 | About the Audience | `minding-the-agents` slide 2 |
| 3 | (A) About the Author | `minding-the-agents` slide 3 (A), retitled |
| 4 | (A1) Data Analysis as Software | `minding-the-agents` slide 4 (A1) |
| 5 | (A2) Reproducible Research | `minding-the-agents` slide 5 (A2) |
| 6 | (B) Data Science is a Team Sport | `peal-4099` Backdrop, retitled |
| 7 | B1 Critique of the Standard Model | `peal-4099`, retitled |
| 8 | B2 Data Science in the Age of Agentic AI | `peal-4099`, retitled |
| 9 | (C) Scientific Reporting | `minding-the-agents` slide 6 (B) |
| 10 | (D) Agent Harnesses | `minding-the-agents` slide 10 (C) |
| 11 | (E) Examples | new |
| 12 | E1 Reflection and Expression | `minding-the-agents` (D1) |
| 13 | E2 Focus and Learning | `minding-the-agents` (D2) |
| 14 | E3 Communication Model | `minding-the-agents` slide 17 (D3) |
| 15 | Closing — epistemological elephant | `minding-the-agents` slide 18 |

Section letters were resequenced (`B`, `C`, `D`, `E`) so the labels read in order
in the new arrangement; the body content is otherwise carried over unchanged.

## Build

```powershell
# HTML only
quarto render analysis/talks/ai4-ds-teams/slides.qmd

# HTML + landscape-A4 PDF stack (run from the project root)
Rscript analysis/talks/ai4-ds-teams/render-talk-pdf.R
```

Print the resulting `slides.pdf` at 100% scale on A4 landscape — page geometry
already matches, so no shrink-to-fit is needed.
