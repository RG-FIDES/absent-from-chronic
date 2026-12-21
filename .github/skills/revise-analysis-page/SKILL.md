---
name: revise-analysis-page
description: 'Safely revise one existing human-edited Quarto page in analysis/ without regenerating or overwriting accepted prose. Use when: the user wants to edit report wording, captions, graphs, or tables in an existing analytical QMD; agentically editing after manual human edits; resuming an EDA, report, model, talk, or data primer; coordinating bounded QMD changes with its paired R script and intent record. Completed edits awaiting publication belong to update-frontend, not another authoring pass.'
argument-hint: 'Required: <analysis-page-name-or-path>. Optional: describe the bounded revision, for example `/revise-analysis-page eda-72.qmd strengthen the interpretation below g24`.'
user-invocable: true
---

# Revise One Existing Analysis Page

Safely modifies one RAW analytical QMD while preserving human edits made since
its contract or the Report Composer's previous pass.

## Invocation

```text
/revise-analysis-page <page> [revision request]
```

Examples:

```text
/revise-analysis-page eda-72.qmd strengthen the interpretation below g24
/revise-analysis-page analysis/model-3/model-3.qmd clarify the limitations
```

The page is mandatory and must resolve to exactly one existing `.qmd` below
`analysis/`. If the revision request is omitted, run preflight and ask one
focused question about the bounded change.

## Why This Is Separate From Report Composer

Report Composer governs broad iterative analytical development. This skill is
the protected re-entry path when the current QMD may contain later human edits.
It establishes the QMD as the prose baseline before consulting the report
contract or proposing broader development.

## Safety Invariants

- The current QMD is the authoritative prose and emphasis baseline.
- Read the QMD before the report contract, R script, or rendered output.
- Preserve everything outside the bounded Revision Delta.
- Never regenerate the QMD from templates or the report contract.
- Fingerprint both QMD and paired R script before writing.
- Stop on baseline drift rather than choosing which edits win.
- Preserve artifact IDs permanently and maintain R/QMD chunk synchronization.
- Never modify `analysis/eda-1/`, which is a protected style reference.

## Procedure

Run commands from the repository root.

### Step 1 - Deterministic Preflight

Run:

```powershell
& ".github/skills/revise-analysis-page/scripts/inspect-analysis-page.ps1" `
  -Page "<page>"
```

The script resolves one QMD and returns `qmd_sha256`, the neighboring
`report-contract.prompt.md` and `README.md` paths when present, and the paired
`.R` path and hash when present. It rejects missing or ambiguous pages and
`analysis/eda-1/`. A contract is optional for talks and other standalone QMDs.

### Step 2 - Establish The Status Quo

Read in this order:

1. the resolved QMD in full;
2. `report-contract.prompt.md` when present, otherwise the neighboring
  `README.md` intent record when present;
3. the paired R script when present;
4. only the upstream evidence required by the requested change.

Treat QMD wording, ordering, emphasis, comments, captions, and section structure
as intentional even when absent from or inconsistent with the older contract.
The contract is a living brief, not a canonical copy of the QMD.

### Step 3 - Bound And Classify The Revision

Translate the request into a concise Revision Delta naming the passages,
sections, chunks, or artifacts allowed to change.

Classify the operation:

- **Narrative-only**: prose, emphasis, captions, headings, or interpretation;
  preserve the paired R script byte-identically.
- **Presentation-linked**: QMD chunk options or artifact placement; maintain
  exact chunk-label and artifact-ID synchronization with R.
- **Analytical**: computation, data preparation, graph, table, figure, or model
  changes; patch both R and QMD as needed and run behavior-scoped validation.

If the request is broad, could change conclusions, or does not identify a
bounded surface, ask one focused clarification before editing.

### Step 4 - Align The Governing Record Before Writing

When `report-contract.prompt.md` exists, update it only where the existing
human-edited QMD has made it stale or where the requested revision changes
mission, scope, research questions, or Artifact Inventory. Align the contract
to the accepted QMD; never align the QMD backward by regenerating it from the
contract.

For a contractless page such as a talk, use the neighboring `README.md` as the
durable intent and revision-history record when it exists. Do not create a
report contract merely to perform a bounded prose revision.

If neither contract nor README exists, retain the preflight hashes and Revision
Delta within the current skill execution, recheck them before writing, and
report baseline and resulting hashes at completion. Do not create a metadata
file solely to make the revision possible.

When a contract or intent record exists, add or update a temporary revision
block there:

```markdown
## Active Revision

- **Mode**: REVISE_IN_PLACE
- **Analysis Page**: <resolved QMD path>
- **qmd_sha256**: <preflight QMD hash>
- **R Script**: <paired R path or none>
- **r_sha256**: <preflight R hash or none>
- **Revision Delta**: <bounded requested change>
```

### Step 5 - Recheck And Patch In Place

Immediately before editing, rerun preflight. Require QMD and R hashes to match
the Active Revision block, or the retained preflight values when no governing
record exists. Any mismatch is a reconciliation blocker.

Apply the smallest grounded patch:

- narrative-only revisions edit QMD only;
- presentation-linked revisions preserve chunk bodies and synchronize labels;
- analytical revisions edit the owning R chunks first, then the corresponding
  empty QMD chunk references and narrative.

Do not rewrite unmentioned sections. Do not renumber or reuse artifact IDs.

### Step 6 - Validate And Consume

After the first substantive edit, run the narrowest executable validation:

- narrative-only: render the QMD;
- presentation-linked: verify R/QMD labels, then render;
- analytical: run the touched R slice or report script, then render the QMD.

Rerun preflight to capture resulting hashes. When an Active Revision block
exists, replace it with a concise revision-history entry containing the bounded
delta, matched baseline hashes, resulting hashes, and validation result. In all
cases mark the operation consumed so it cannot be replayed.

### Step 7 - Report

Report the page, revision class, bounded delta, files changed, baseline and
resulting hashes, and validation result. State explicitly that content outside
the Revision Delta was preserved.

## Routing Rules

- New analysis: use `/composing-new` or Report Composer.
- Broad exploratory development without a specific existing-page revision: use
  Report Composer.
- Existing QMD with human edits and a bounded requested change: use this skill.
- Publishing an updated rendered report into a frontend: use `/update-frontend`.
