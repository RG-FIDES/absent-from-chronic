---
name: update-frontend
description: 'Propagate completed analyst edits from RAW sources through EDITED content/ into PRINTED _site/ for a mandatory frontend ID. Use when: the user says they updated a page, refreshed or edited a report, changed words or graphs and now want to publish; promoting a commit or range into a named frontend; refreshing source documents, reports, dependent home or index content, or an approved structure change. Classify and preview scope before unapproved writes; do not redo completed authoring.'
argument-hint: 'Required: the frontend ID (for example `2` for `_frontend-2`). Optional: changed source paths, a commit or range, and a preview-only request.'
user-invocable: true
---

# Update Frontend After Source Changes

Rebuilds the frontend identified by `<ID>` so its PRINTED site reflects the
current RAW sources, without breaking the reproducible contract handoff.

Edits flow one direction only:

```text
RAW (repo sources)  ->  EDITED (content/)  ->  PRINTED (_site/)
   analyst edits         assembled copies       rendered HTML
```

Each frontend owns its update instructions. This skill resolves `<ID>` to a
frontend root, defers to that frontend's own update guide, and falls back to the
generic procedure below when the frontend does not publish one.

## Invocation

```text
/update-frontend <ID>
```

`<ID>` is **mandatory** and is the numeric suffix of the frontend directory:
`/update-frontend 1` targets `_frontend-1`. If the user omits `<ID>`, ask for it
before doing anything else — never guess a default and never assume
`_frontend-1`.

Optionally the user may name changed sources after the ID to scope the update,
for example `/update-frontend 1 manipulation/pipeline.md`.

The user may instead identify a commit or range in natural language, for example
"Preview promotion of commit 2e62a15 into frontend 2; do not write or render."
Respect preview-only scope. Naming a commit selects changes, not permission to
overwrite existing drafts or include later working-tree changes.

## Authoring Versus Publication

For a bounded edit still to be made to an analytical QMD under `analysis/`, use
`/revise-analysis-page`. For a bounded edit to frontend-authored prose, use
`/revise-frontend-page`. Changes to site structure require the Publishing
Interviewer. Source documents elsewhere follow their own namespace rules.
Completed manual edits need no repeat authoring pass; this skill handles their
publication. A redirect wrapper is not the report body it points to.

## When to Use

- An analyst edited a RAW source and a specific frontend must be rebuilt to
  match.
- You want a repeatable, self-verifying update rather than manual step-picking.
- You are unsure whether a change needs only scripts, the Writer, or the
  Interviewer.

Do **not** use this to design a new frontend from scratch — start with
`@publishing-interviewer` and `.github/prompts/publishing-new.prompt.md`.

## Inputs

| Input | Source | Required |
|-------|--------|----------|
| Frontend ID | Slash-command argument (for example `1`) | Yes |
| Frontend update guide | `_frontend-<ID>/UPDATE-GUIDE.md`, else `_frontend-<ID>/README.md` | Yes, if present |
| Publishing contract | `_frontend-<ID>/publishing-contract.prompt.md` | Yes (the classifier) |
| Changed RAW sources | `git diff` or user-named files | Yes |
| Assembly / audit scripts | `_frontend-<ID>/scripts/*.R` | Yes (generated per frontend) |

## Procedure

Run every command from the **repository root**. Substitute the supplied ID for
`<ID>` throughout.

### Step 0 - Resolve The Frontend And Its Own Instructions

Confirm `_frontend-<ID>` exists. If it does not, list the available
`_frontend-*` directories and stop.

Then read the frontend's own update instructions, in this order of precedence:

1. `_frontend-<ID>/UPDATE-GUIDE.md` — the authoritative, frontend-specific
   procedure. If it exists, **follow it**; the steps below supply only the
   shared vocabulary for lanes and verification.
2. `_frontend-<ID>/README.md` — the intent record; read it for audience,
   protocol, and structural constraints that shape the update.

Only when neither document specifies a procedure do you execute Steps 1-6
verbatim.

### Step 1 - Determine What Changed

When the user supplies a commit or range, inspect that explicit change set
instead of relying on unstaged/staged diffs. Otherwise discover changed sources:

```powershell
git diff --name-only
git diff --name-only --staged
```

If the user named the changed source(s) explicitly, use that list instead. Never
inspect `_site/` to decide what to do; it is generated output. Do inspect
`content/` before any prose-bearing update because it contains durable,
human-edited EDITED drafts. Existing prose defaults to preservation.

Compare selected source versions and current EDITED files with the last approved
publication baselines. Report later working-tree changes separately; do not
silently include them or reset files to the selected commit. Identify missing
or stale rendered artifacts, including Git-ignored HTML and snippets. A source
commit alone does not establish artifact freshness or authorize analytical runs.

### Step 2 - Classify Each Changed Source Against The Contract

Open `_frontend-<ID>/publishing-contract.prompt.md` and locate each changed
source, resolving authoring QMD/R files to registered HTML or snippet outputs
when the contract publishes those products. Do not treat paired source edits as
unpublished solely because the registry names their rendered artifact. The row
gives the page and **protocol**, selecting the lane below. A source with no
contracted publication dependency is unpublished; flag it, do not invent a page,
and stop for a scope decision.

Preview direct refresh targets, dependent summaries requiring review, baseline
conflicts, and required renders. Dependencies are not permission to rewrite
composed prose. Confirm the frontend's scripts and auditor support the approved
revision operation before writing. If they support only initialization, stop
and report that limitation; do not replay initialization or regenerate hashes
to hide drift. Preserve the previous checkpoint when recording an approved
revision. A preview-only request ends with this report, without writes or renders.

### Step 3 - Execute The Lane For Each Change

| Protocol / change | Lane | Action |
|-------------------|------|--------|
| VERBATIM (`.md` body) | Scripts or Interviewer | Report RAW drift; refresh only with explicit `REFRESH_FROM_RAW` approval |
| REDIRECT (`.R`/`.qmd` -> `.html`) | Scripts | Re-render the report (Step 3b) |
| Existing ADAPTED / COMPOSED prose | Interviewer -> Writer | Contract `PRESERVE` or hash-guarded `REVISE_IN_PLACE` |
| Site structure or intent (new/moved/renamed page, new audience) | Interviewer -> Writer | `@publishing-interviewer`, then Writer (Step 3d) |

**The boundary is fixed:** scripts reproduce REDIRECT targets mechanically;
existing EDITED prose is durable. The Interviewer contracts changes against the
current draft, and the Writer applies only the approved operation. The Writer
never infers overwrite permission or invents structure.

#### Step 3a - VERBATIM

First compare RAW with the EDITED body. If they differ because of human edits,
the page is no longer VERBATIM; route to the Interviewer to reclassify it. If
the human explicitly approves replacement, record `REFRESH_FROM_RAW` and the
current `edited_sha256`, then run the frontend's assembly script, for example:

```powershell
Rscript "_frontend-<ID>/scripts/copy-contract-assets.R" "_frontend-<ID>"
```

#### Step 3b - REDIRECT

Re-render the changed report so its standalone HTML is current (the site copies
it in during Step 4; it never re-runs the analysis):

```powershell
quarto render analysis/<report>/<report>.qmd
```

#### Step 3c - ADAPTED / COMPOSED (content only)

```text
@publishing-writer update _frontend-<ID> from the contract
```

The Writer re-reads the contract, preserves existing pages by default, applies
only approved revision modes, and regenerates `_quarto.yml`.

For a human-requested bounded change to one existing EDITED page, use
`/revise-frontend-page <ID> <page> [revision request]` instead of this general
Writer lane. The page-scoped skill preserves all content outside the delta.

#### Step 3d - Structure / intent

```text
@publishing-interviewer revise the _frontend-<ID> contract for <the structural change>
```

Then hand off to `@publishing-writer` as in Step 3c.

### Step 4 - Render The PRINTED Site

```powershell
quarto render _frontend-<ID>
```

This renders all contracted pages and runs the registered hooks (images,
redirect-target HTML, and asset copies).

### Step 5 - Verify The Reproducibility Gate

```powershell
Rscript "_frontend-<ID>/scripts/audit-fidelity.R" "_frontend-<ID>"
```

Read `_frontend-<ID>/FIDELITY_REPORT.md`. Interpret the overall status:

- **PASS** — everything reconciles; done.
- **WARN** — advisories only; safe to share.
- **FAIL** — real drift (a VERBATIM copy no longer matches its source, or a page
  is missing). Stop, fix the cause, and rebuild. Do not publish a FAIL.

### Step 6 - Report

Summarize: the frontend ID targeted, whether its own update guide governed the
run, each changed source and the lane it took, the render outcome, and the
fidelity status. Point the user at
`Start-Process "_frontend-<ID>/_site/index.html"` to inspect locally.

## Decision Points

- No ID supplied? Ask for it; do not default to the first or only frontend.
- `_frontend-<ID>` missing? List existing `_frontend-*` directories and stop.
- Frontend publishes its own `UPDATE-GUIDE.md`? Its steps win over Steps 1-6.
- Multiple sources changed across lanes? Run every applicable Step 3 branch,
  then Steps 4-6 once.
- Changed source not found in the contract? It is unpublished — surface it; do
  not invent a page.
- Both a report's `.qmd` and its contract entry changed? Treat it as a structure
  change (Step 3d), then re-render (Step 3b) before Step 4.

## Related Files

| File | Role |
|------|------|
| `_frontend-<ID>/UPDATE-GUIDE.md` | Frontend-specific update procedure (authoritative when present) |
| `_frontend-<ID>/README.md` | Intent record: audience, protocol, structural constraints |
| `_frontend-<ID>/publishing-contract.prompt.md` | Source -> page -> protocol map (the classifier) |
| `.github/agents/publishing-writer.agent.md` | Executes content lanes |
| `.github/agents/publishing-interviewer.agent.md` | Re-plans the contract for structure changes |
| `.github/skills/revise-frontend-page/SKILL.md` | Safely revises one durable EDITED page in place |
| `.github/skills/publishing-fidelity-audit/SKILL.md` | Deeper fidelity analysis |
| `.github/publishing-orchestra.md` | Two-agent architecture reference |
