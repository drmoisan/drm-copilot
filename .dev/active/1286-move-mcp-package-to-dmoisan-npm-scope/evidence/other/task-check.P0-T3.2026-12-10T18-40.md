# Task Check P0-T3 (light remediation cycle 1)

Timestamp: 2026-12-10T18-40
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/docs/OwnerRunbookStartHere.Tests.ps1 tests/scripts/product-rename/ProductRename.Surface.Tests.ps1 tests/scripts/product-rename/ProductRename.RepoGate.Tests.ps1 tests/scripts/product-rename/Invoke-ProductRenameGuard.Tests.ps1 tests/scripts/product-rename/Invoke-ProductRename.Apply.Tests.ps1
EXIT_CODE: 0
Output Summary: 266 passed, 0 failed across 5 shards. Product rename guard (`pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRenameGuard.ps1`) exit 0 with `PRODUCT_RENAME_GUARD_PASS`. Both were run after the last runbook edit.

Changed files:
- `.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md` (`### Owner step 2` item 6, R3; `## Ordered procedure` step 4 `Check`, further instance of R2).
- `docs/drm-harness-rename-runbook.md` (`## Ordering Table` Stage 5 precondition; `## Placeholder Legend` `<pack>` row).

Selection rule: a changed Markdown path selects the contract tests that read that path. The release runbook is named only by `tests/scripts/docs/OwnerRunbookStartHere.Tests.ps1`; the rename runbook is also named by the four product-rename test files listed (`ProductRename.SpecTables.ps1` is a helper dot-sourced by them, not a test file).

Static steps:
- Format: N/A - Markdown under `.dev/` and `docs/` has no formatter in the repository toolchain.
- Lint: N/A - no Markdown linter in the toolchain or in CI.
- Type check: N/A - Markdown.
