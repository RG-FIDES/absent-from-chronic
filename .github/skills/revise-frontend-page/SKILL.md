---
name: revise-frontend-page
description: 'Safely revise one existing human-edited page in a Publishing Orchestra frontend without regenerating or overwriting accepted prose. Use when: the user wants to edit home, section index, Docs index, or Site Map wording without changing site structure; agentically editing an existing _frontend-N/content .qmd or .md page after manual edits; aligning its contract before a bounded in-place revision. Source-report refreshes belong to update-frontend; structural changes belong to Publishing Interviewer.'
argument-hint: 'Required: <frontend-id> <page-name-or-content-path>. Optional: describe the bounded revision, for example `/revise-frontend-page 1 content/index.qmd tighten the opening paragraph`.'
user-invocable: true
---

# Revise One Existing Frontend Page

Safely modifies one durable EDITED page while preserving human work that may
have occurred after its original contract was executed.

## Invocation

```text
/revise-frontend-page <frontend-id> <page> [revision request]
```

Examples:

```text
/revise-frontend-page 1 index.qmd tighten the study orientation
/revise-frontend-page 1 content/pipeline/pipeline-guide.qmd emphasize validation
```

Both the frontend ID and page are mandatory. The page may be an exact path
relative to `_frontend-<ID>/` or a unique filename or stem within `content/`.
Never guess either argument. If the revision request is omitted, resolve and
inspect the page, then ask one focused question about the bounded change.

## When To Use

Use this skill when the human wants AI assistance editing an existing
non-REDIRECT page in `_frontend-N/content/`, especially after manual edits.

Do not use it to:

- create a new page;
- refresh a REDIRECT target from RAW;
- replace a draft wholesale from RAW;
- change navigation, audience, page identity, or site structure.

Route those operations to the Publishing Interviewer or `/update-frontend`.

## Safety Invariants

- The current EDITED page is the authoritative prose baseline.
- Read the EDITED page before its contract entry or RAW inputs.
- Preserve every part outside the bounded Revision Delta.
- Never reconstruct the page from RAW or from the old brief.
- Never use `REFRESH_FROM_RAW` in this workflow.
- A baseline hash mismatch stops the write.
- A successful operation is consumed and returns the contract to `PRESERVE`.

## Procedure

Run commands from the repository root.

### Step 1 - Deterministic Preflight

Run:

```powershell
& ".github/skills/revise-frontend-page/scripts/inspect-edited-page.ps1" `
  -FrontendId <frontend-id> `
  -Page "<page>"
```

The script must return exactly one existing `.qmd` or `.md` page and its
`edited_sha256`. It rejects missing pages, ambiguous names, missing contracts,
and REDIRECT stubs. Stop on any error.

### Step 2 - Establish The Status Quo

In this order, read:

1. the resolved EDITED page in full;
2. its entry in `_frontend-<ID>/publishing-contract.prompt.md`;
3. the latest relevant intent in `_frontend-<ID>/README.md`;
4. only the RAW inputs needed to ground the requested factual change.

Treat wording, emphasis, examples, links, comments, and structure in the EDITED
page as intentional, including content absent from the old contract or RAW.

### Step 3 - Bound The Revision

Translate the request into a concise Revision Delta naming the sections or
passages allowed to change and the intended effect. If the request is broad or
could affect unrelated prose, ask one focused clarification before editing.

Determine whether the current protocol still describes the page:

- Keep ADAPTED only when the revision is non-editorial and fits
  `allowed_transforms`.
- Use COMPOSED for substantive wording, synthesis, analysis, or emphasis.
- A human-edited VERBATIM body must be reclassified as ADAPTED or COMPOSED.

### Step 4 - Arm The Contract

Before changing the page, update only its contract entry with:

```markdown
- **Revision Mode**: REVISE_IN_PLACE
- **Edited Page**: <resolved content path>
- **edited_sha256**: <preflight hash>
- **Revision Delta**: <bounded requested change>
```

Align its protocol and brief with the existing EDITED page when needed. The
brief describes future intent; it must not replace or duplicate the page prose.
Append a concise timestamped intent entry to the frontend `README.md` when the
request introduces durable emphasis or messaging guidance.

### Step 5 - Recheck And Edit In Place

Immediately before editing, rerun the preflight and require the returned hash
to equal the contract's `edited_sha256`. Stop and report a reconciliation
blocker if it differs.

Edit the resolved page in place with the smallest patch that satisfies the
Revision Delta. Do not rewrite unmentioned sections. Do not invoke the general
Writer to regenerate the page.

### Step 6 - Validate And Consume

Run the narrowest available page validation, normally:

```powershell
quarto render "_frontend-<ID>/<resolved-content-path>"
```

If the page depends on website project context, render `_frontend-<ID>` instead.
Then rerun the preflight to obtain the resulting hash.

Update the page contract entry:

```markdown
- **Revision Mode**: PRESERVE
- **Edited Page**: <resolved content path>
- **edited_sha256**: <resulting hash>
```

Remove the consumed Revision Delta or move it into a concise revision-history
note. Record the matched baseline and resulting hash in `FIDELITY_REPORT.md` if
the frontend audit supports page-level lifecycle records; otherwise report both
hashes in the final response.

### Step 7 - Report

Report the frontend, page, protocol, bounded delta, baseline hash, resulting
hash, and validation result. Explicitly state that content outside the Revision
Delta was preserved.

## Failure Rules

- Missing or ambiguous page: stop and request an exact path.
- REDIRECT stub: stop and route to `/update-frontend`.
- Baseline hash changed: stop; never merge or overwrite implicitly.
- Requested structural change: stop and route to the Publishing Interviewer.
- Requested wholesale replacement: require the separate, explicitly destructive
  `REFRESH_FROM_RAW` workflow.
