# Build Report

## Three-Talk Update (2026-10-14)

**Scoped result: PASS. Fidelity gate: WARN.** All three talks were refreshed and
all 26 explicit frontend pages rendered. No commit was made.

### Completed Changes

- Added Direct Line (REDIRECTED) stubs for `Project Overview` and
  `AI for Data Science Teams`, after the preserved `Minding the Agents` stub.
- Preserved all 24 previous render entries and every existing navbar entry.
- Applied only the hash-locked Docs branch expansion and appended Talks links to
  `content/site-map.qmd`. Its other sections and coverage rows are byte-identical.
- Extended `scripts/copy-analysis-html.R` to copy and SHA256-verify all three
  bundles. Missing sources, missing members, failed copies, and byte mismatches
  now stop the hook. Old destination bundles are cleared to prevent stale files.
  `SOURCES.md`, other Markdown/QMD notes, R scripts, and PDFs are excluded.
- Extended the R fidelity gate with the durable pre-write snapshot, bounded
  revision reversal check, navbar/render-list preservation, local dependency
  checks, and SHA256-locked offline browser evidence.
- Compatibility defaults: the two absent stubs were INITIALIZE; all other
  existing EDITED pages were PRESERVE except the explicitly approved Site Map
  REVISE_IN_PLACE. No ADAPTED page was reassembled; its transform log is unchanged.

### Verification Evidence

| Talk | Reveal Slides Including Title | Images Loaded Offline | Copied Files With Matching SHA256 | Local HTML/CSS Dependencies |
| --- | --- | --- | --- | --- |
| Minding the Agents | 18 | 15 | 89 | 39 |
| Project Overview | 30 | 17 | 89 | 41 |
| AI for Data Science Teams | 17 | 18 | 90 | 42 |

All five printed Docs menu entries have the contracted order. All three
meta-refresh redirects resolve. Offline Edge reached every presentation, visited
every slide, loaded every deck image, and reported no deck network requests,
failed resources, or JavaScript exceptions. Project Overview contains six native
MathML expressions. The static slide-section counts exclude each title slide:
17, 29, and 16.

The preservation snapshot checks 30 unchanged files: 24 other EDITED prose files,
the three talk QMD sources, one talk R script, the human-edited `.gitignore`,
and the README supplied by the parent. No drift was found. The contract owner
subsequently consumed the Site Map operation and recorded the MathML render option.
The human-edited `content/index.qmd` remains byte-identical.

Five isolated negative tests passed: missing bundle source, missing required
bundle members, failed bundle copy, failed standalone HTML copy, and missing
standalone HTML source all raise hard errors rather than claiming success.

Site Map SHA256:

- Matched baseline:
  `2FE4FD395D6911BC8E2BD128A70E404E4967DB3C75E39D22D13B4EAA6C20F559`.
- Result:
  `97FE7BFB7B662CBDC6FFE127E9FC06CFB081A71AE0A9D61E362217561C0BF3CB`.

### Dependency Fix And Reproduction

Initial deck renders activated a CDN MathJax loader. The final renders use the
mechanical CLI option `-M html-math-method:mathml`: native browser mathematics,
without changing any QMD source or prose. Preserve this option for future talk
refreshes; a default render would reintroduce the external dependency.

Run from the repository root, using the installed Quarto/R paths if needed:

```powershell
quarto render analysis/talks/minding-the-agents/slides.qmd -M html-math-method:mathml
quarto render analysis/talks/project-overview/slides.qmd -M html-math-method:mathml
quarto render analysis/talks/ai4-ds-teams/slides.qmd -M html-math-method:mathml
quarto render _frontend-1
node _frontend-1/scripts/verify-talks-browser.mjs _frontend-1
Rscript _frontend-1/scripts/audit-fidelity.R _frontend-1
```

### Remaining Warnings And Handoff

- **Contract consumption completed:** the Site Map operation is consumed in the
  durable fidelity ledger and its contract mode is now PRESERVE. Do not replay
  the approved baseline or treat this report as a new revision approval.
- **Existing site-theme dependency:** Flatly CSS imports Google Fonts (Lato) on
  the redirect stubs. Blocking it does not prevent navigation or the decks from
  working. All three deck bundles are offline-ready, but this run does not claim
  that the entire preexisting website is network-independent. Localizing or
  disabling that webfont requires a separately scoped theme update.
- **Existing contract metadata gaps:** no `source_sha256` or
  `allowed_transforms` fields. Contract-owner reconciliation is recommended.
- **Existing wider-site discrepancies:** the older contract omits the preserved
  Model-3 and Story-2 entries; Site Map still omits Story 2, outside the approved
  delta. Historical VERBATIM/protocol issues below were not repaired or certified
  as resolved. This is a scoped update, not a clean full-site protocol audit.
- **Source formatting warnings:** Pandoc ignored duplicate `style` attributes
  twice in Minding the Agents and once in AI for Data Science Teams. All renders
  exited successfully; the source prose was not changed.
- **Browser harness recovery:** Edge relaunching initially prevented CDP startup.
  The verifier now uses an isolated profile, its local debugging-port file, and
  direct launch. The final offline tests passed and task-owned browsers closed.

Entry point: `_frontend-1/_site/index.html`.
Evidence: `FIDELITY_REPORT.md`, `scripts/talk-refresh-baseline.json`, and
`scripts/talk-browser-results.json`.

## Build Outcome (2026-07-31 — Add Model Section)

The frontend assembled and rendered all 19 contract pages (16 prior + 3 new `Model` pages). The
post-render hook copied all 12 REDIRECT targets, including the three new model reports. Output
reconciliation passed. The fidelity gate returned **WARN** (non-blocking).

### Model Section

Three Direct Line (REDIRECTED) pages were added under `content/model/`:

| Page | Stub | Target |
|---|---|---|
| Bivariate Models (model-00) | `content/model/bivariate-models.qmd` | `analysis/model-00/model-00.html` |
| Lasso Rehearsal with Predisposing (model-0) | `content/model/lasso-rehearsal.qmd` | `analysis/model-0/model-0.html` |
| Variable Selection with Lasso (model-1) | `content/model/variable-selection.qmd` | `analysis/model-1/model-1.html` |

Each rendered stub was verified to carry the correct `meta http-equiv="refresh"` target, and all
three target HTML files are present in `_site/content/model/`. The `Model` navbar dropdown sits
between `Predictors` and `Site Map`, in contract order (`model-00`, `model-0`, `model-1`).

### Site Map

Regenerated in CONTINUE-FROM-DRAFT mode per the contract. Edits were additive only: the `Model`
branch was inserted into the ASCII navigation tree and three rows were appended to the
**Proposal Coverage** table (mapped to §5.3 and §5.4). The **Content Type** table and all prior
tree branches and coverage rows are unchanged.

### Navbar Reordering

Analytical sections were reordered to `Predictors` → `Outcome` → `Model`. The change was applied
to `_quarto.yml` (both the `render:` list and the navbar), the contract section order, and the
site map (tree branches and coverage rows). The rendered navbar order was verified in
`_site/content/index.html` as: Project, Pipeline, Data Primer, Predictors, Outcome, Model.

### Fidelity Warnings (Non-Blocking)

- No `source_sha256` fields in the contract — deterministic drift checks are unavailable.
- Technical Bridge pages present without `allowed_transforms` metadata.

Both warnings pre-date this revision and are contract-metadata gaps, not assembly defects.

---

## Build Outcome (prior run)

The frontend assembled and rendered all 16 contract pages. The post-render hook copied all 9 REDIRECT targets, including the refreshed EDA-72 Predisposing analysis. Output reconciliation passed, but the run did not pass the strict fidelity gate.

## Confirmed EDA-72 Refresh

The printed target at `_site/content/predictors/eda-72.html` is byte-identical to `analysis/eda-72/eda-72.html` and contains graphs g12, g20, g211, g212, and g24.

## Blocking Fidelity Issue

All three pages declared Direct Line (VERBATIM) fail deterministic source-body equivalence:

- `content/pipeline/cache-manifest.qmd` removes the source H1 heading.
- `content/pipeline/input-manifest.qmd` removes the source H1 heading and sanitizes internal-path text.
- `content/data-primer/variable-inclusion.qmd` sanitizes internal-path text.

The body sanitization appears intended to prevent internal paths from being published, but that operation belongs to Technical Bridge (ADAPTED), not Direct Line (VERBATIM).

## Suggested Resolution

Revise the publishing contract to classify pages requiring sanitization as Technical Bridge and explicitly list their allowed transforms. Alternatively, retain Direct Line (VERBATIM) and restore each source body exactly, limiting assembly changes to YAML frontmatter.

No raw repository source files were modified during frontend assembly.
