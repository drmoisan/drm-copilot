# Task Check: P2-T1

Timestamp: 2026-12-10T16-54
Command: sh artifacts/issue-1286/assemble-release.sh (assembles the title, the shared `## Start here` section, and the revised body, then runs `grep -c -F` for each zero-match string, lists every `danmoisan` hit, and counts `git remote` and table lines in release step 12 and `### Owner step 12`); pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRenameGuard.ps1
EXIT_CODE: 0
Output Summary:
- Changed file: `.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md` (295 lines, LF).
- Structure: `# ` title, then `## Start here` (AC-16 elements in order: the start sentence, the scope table, the eight-row sequence table with the columns Order, Runbook, Steps, Actor, Starts when, Status, and the conflict rule), then `## Terms` (AC-17), then `## About this runbook` holding the former intro paragraphs (names `docs/drm-harness-rename-runbook.md`, AC-15), then `## Decisions and context` with the scope-move record (AC-12), the token table, the ordered procedure, and the owner instructions.
- Zero-match searches (each count 0): `@danmoisan/drm-harness-mcp`, `release child`, `rename runbook child`, `(D3)`, `No step runs during the epic`, `decision P5`, `a day earlier`, `<new-name>`, `only file that names the old listings`.
- Every remaining `danmoisan` hit (15 lines) is the old package `@danmoisan/drm-copilot-mcp` (step 10, owner step 10), the deferred step 10 sign-in account (sequence row 6, step 9, step 10, `Order and timing`, `### Before you start`, owner step 10), or the scope-move decision record (AC-8).
- Release step 12 and `### Owner step 12`: 0 `git remote` lines and 0 table lines; each holds only the pointer to rename Stage 2 by path and heading (AC-18).
- Product rename guard: EXIT_CODE 0, `PRODUCT_RENAME_GUARD_PASS ... full=true`. The runbook is under `.dev/`, which the guard does not scan.
- The task names no test selection; the shared section is pinned by `tests/scripts/docs/OwnerRunbookStartHere.Tests.ps1` in P2-T2.
