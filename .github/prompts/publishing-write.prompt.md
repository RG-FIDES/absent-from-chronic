---
description: "Start Publishing Writer from chat using an approved publishing contract, then report execution status and next artifact path."
---

# Run Publishing Writer

Use this prompt to initiate Publishing Writer execution for a frontend workspace.

## What This Does

1. Selects a target frontend workspace (`_frontend-N/`).
2. Verifies the publishing contract exists.
3. Invokes `@publishing-writer` with a deterministic execution prompt.
4. Reports what was launched and what output path to check next.

## Instructions

When this prompt is invoked:

1. Classify the request. If the human wants a bounded change to one existing
   EDITED page, stop and use
   `/revise-frontend-page <frontend-id> <page> [revision request]` instead of a
   general Writer run.
2. Determine target frontend:
   - If the user specifies `_frontend-N`, use it.
   - Otherwise, select the highest-numbered existing `_frontend-N/` directory.
3. Verify required input:
   - `_frontend-N/publishing-contract.prompt.md`
4. If the contract is missing, stop and report:
   - Missing file path.
   - A short action list to generate/approve the contract first (typically via Publishing Interviewer).
5. If the contract exists, invoke `@publishing-writer` with this prompt text:

```text
Use _frontend-N/publishing-contract.prompt.md and execute Phase 2-3 for that
frontend. Treat every existing prose-bearing file in content/ as a durable,
human-owned EDITED draft. Default existing pages to PRESERVE; apply changes only
through an explicit revision mode, verify edited_sha256 before
REVISE_IN_PLACE or REFRESH_FROM_RAW, and preserve everything outside a bounded
Revision Delta. Then generate _quarto.yml, render _site/, reconcile outputs,
run fidelity checks, and report the site entry path.
```

6. Return a concise launch summary:
   - Target frontend
   - Contract path
   - Writer invocation prompt used
   - Expected output entry point (`_frontend-N/_site/index.html`)

## Notes

- This command initiates Writer work; it does not replace Publishing Interviewer contract planning.
- If multiple frontends are plausible and intent is ambiguous, ask the human to choose before invoking Writer.
- Existing-page prose revisions are page-scoped operations; do not use this
   prompt as a shortcut around `/revise-frontend-page` preflight.
