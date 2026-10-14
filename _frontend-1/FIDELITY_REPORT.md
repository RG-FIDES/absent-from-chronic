# Fidelity Report

- Overall Status: **WARN**
- Frontend Path: `C:/Users/andriy.koval/Documents/GitHub/absent-from-chronic/_frontend-1`
- Taxonomy Source: `.github/instructions/publishing-rules.instructions.md` (Section "Taxonomy and Mapping Registry" — designates Protocol, Mode, Output Type concepts)

## Contract Protocol Counts

- VERBATIM pages: 3
- REDIRECTED pages: 17
- ADAPTED pages: 2
- COMPOSED pages: 2

## Check Results

1. [PASS] Contract file found.
2. [PASS] content/ exists.
3. [PASS] _site/ exists.
4. [PASS] Transform log requirement satisfied.
5. [WARN] No source_sha256 fields found in contract (recommended for deterministic drift checks).
6. [WARN] Technical Bridge pages detected but allowed_transforms metadata was not found.
7. [PASS] Site Map pre-write snapshot matches the approved edited_sha256.
8. [PASS] Bounded Site Map delta only: reversing Docs additions and Talks appendix restores exact baseline bytes.
9. [PASS] Preservation snapshot: 30 files checked; drift: none (other EDITED prose, talk QMD/R sources, human .gitignore and README).
10. [PASS] _frontend-1/content/docs/project-overview.qmd: INITIALIZE applied only to an absent page; resulting SHA256 798BAA296495D7F93CE90ECAA7CC303AA44B1141BE917BE730FD550759D7C454. Creation consumed; preserve on later runs.
11. [PASS] _frontend-1/content/docs/ai4-ds-teams.qmd: INITIALIZE applied only to an absent page; resulting SHA256 E86861C79F030BADB2BC241DDF3F451752C1EA26356617ADEBD49DA049B12986. Creation consumed; preserve on later runs.
12. [PASS] Explicit render list retains all 24 prior entries and adds only two talk stubs.
13. [PASS] All prior navbar entries, labels, hierarchy, and right-side links are preserved.
14. [PASS] Rendered page reconciliation: 26 pages plus root index.html.
15. [PASS] Actual printed Docs menu labels and ordering match all five contracted entries.
16. [PASS] All printed navbar local links resolve.
17. [PASS] minding-the-agents: 89 published bundle files match source SHA256; no extra files or source notes.
18. [PASS] minding-the-agents: printed meta redirect resolves to the contracted deck.
19. [PASS] minding-the-agents: actual Docs menu link resolves to its rendered stub.
20. [PASS] minding-the-agents: no external HTML runtime resources or active CDN MathJax loader; native MathML rendering.
21. [PASS] minding-the-agents: 17 rendered slide sections; 39 local HTML/CSS dependencies checked; missing/escaping: none.
22. [PASS] minding-the-agents: no external resources in loaded HTML/CSS dependency chain.
23. [PASS] project-overview: 89 published bundle files match source SHA256; no extra files or source notes.
24. [PASS] project-overview: printed meta redirect resolves to the contracted deck.
25. [PASS] project-overview: actual Docs menu link resolves to its rendered stub.
26. [PASS] project-overview: no external HTML runtime resources or active CDN MathJax loader; native MathML rendering.
27. [PASS] project-overview: 29 rendered slide sections; 41 local HTML/CSS dependencies checked; missing/escaping: none.
28. [PASS] project-overview: no external resources in loaded HTML/CSS dependency chain.
29. [PASS] ai4-ds-teams: 90 published bundle files match source SHA256; no extra files or source notes.
30. [PASS] ai4-ds-teams: printed meta redirect resolves to the contracted deck.
31. [PASS] ai4-ds-teams: actual Docs menu link resolves to its rendered stub.
32. [PASS] ai4-ds-teams: no external HTML runtime resources or active CDN MathJax loader; native MathML rendering.
33. [PASS] ai4-ds-teams: 16 rendered slide sections; 42 local HTML/CSS dependencies checked; missing/escaping: none.
34. [PASS] ai4-ds-teams: no external resources in loaded HTML/CSS dependency chain.
35. [PASS] Offline browser evidence covers all three talks in Docs order.
36. [PASS] minding-the-agents: SHA256-locked offline Edge test PASS; 18 slides including title, 15 images loaded, 0 native MathML elements, no deck request failures or JS exceptions.
37. [PASS] project-overview: SHA256-locked offline Edge test PASS; 30 slides including title, 17 images loaded, 6 native MathML elements, no deck request failures or JS exceptions.
38. [PASS] ai4-ds-teams: SHA256-locked offline Edge test PASS; 17 slides including title, 18 images loaded, 0 native MathML elements, no deck request failures or JS exceptions.
39. [WARN] Existing Flatly website CSS requests Google Fonts (Lato) on redirect stubs. Offline redirects and all three decks work; the broader site is not fully network-independent. Remediation: separately approve localizing/disabling the site-theme webfont; no unrelated theme repair was made.
40. [PASS] Site Map contract is PRESERVE; the approved revision operation is consumed.

## Site Map Revision Ledger

- Operation: `2026-10-14-three-talks`, REVISE_IN_PLACE, **consumed**; never replay.
- Matched pre-write edited_sha256: `2FE4FD395D6911BC8E2BD128A70E404E4967DB3C75E39D22D13B4EAA6C20F559`.
- Resulting edited SHA256: `97FE7BFB7B662CBDC6FFE127E9FC06CFB081A71AE0A9D61E362217561C0BF3CB`.
- All prose outside the exact Docs branch delta and appended Talks section is byte-identical.
- Grounding: contracted navigation and the three `analysis/talks/<slug>/slides.qmd` presentations; no new statistical coverage claims.
- Contract owner consumed the operation and set Site Map mode to PRESERVE; the baseline remains historical evidence.

## Notes

- This run adds scoped slide, navigation, dependency, bundle SHA256, and bounded revision checks to the existing baseline gate.
- Existing VERBATIM/ADAPTED/COMPOSED pages outside the approved Site Map delta were preserved, not reassembled; their historical protocol issues remain outside this update.
- Metadata warnings require contract-owner reconciliation, not an implicit refresh of EDITED prose.
