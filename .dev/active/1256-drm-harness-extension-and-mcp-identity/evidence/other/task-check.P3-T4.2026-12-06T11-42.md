# Task Check [P3-T4]

Timestamp: 2026-12-06T11-42
Command: git add -- scripts/product-rename/enforced/extension.json; sh SCRATCH/exec/issue-1256-readers-lit.sh <worktree> SCRATCH/exec p3t4 "product-rename/enforced" "enforced/extension" (D-18 selection); sh SCRATCH/exec/issue-1256-tcprep.sh <worktree> SCRATCH/exec p3t4 write (prettier --check, eslint, typecheck on the marker test; npx prettier --check on the marker; launcher suites jest-extension and pester -TestPath over the selection below)
EXIT_CODE: 0
Output Summary:
- Changed files: `scripts/product-rename/enforced/extension.json` (new, staged before the rule checks), `extensions/drm-harness/test/legacy-identity/guard-marker.test.ts` (new; test `extension guard marker holds only schema_version and surface`).
- prettier 0 on the test and on the marker ("All matched files use Prettier code style!"), eslint 0, tsc 0.
- jest-extension: 1 test passed.
- Pester (`ProductRename.RepoGate.Tests.ps1`, `ProductRename.Surface.Tests.ps1`, `Invoke-ProductRenameGuard.Tests.ps1`): 227 cases, 0 failed, 0 skipped. D-20 cases with the staged marker: `holds only .gitkeep and valid markers in enforced/ (rule R6)` PASS; `passes the guard on the current tree (rule R10)` PASS; the other three R10 cases PASS.
- No file under `tests/scripts/product-rename/` appears in `git diff --name-only` from the merge base `git merge-base origin/epic/drm-harness-rename-integration HEAD` or in `git status --porcelain`.
- Post-apply dry run, guard, and split-aware search: rename-guard.2026-12-06T11-41.md and rename-dry-run-post-apply.2026-12-06T11-39.md.

## Selection and Rule

Rule: the marker test, `ProductRename.RepoGate.Tests.ps1`, and the D-18 readers of the `enforced/` directory (ordinal search of the test trees for `product-rename/enforced` and `enforced/extension`).

| Suite | Test file |
|---|---|
| jest-extension | test/legacy-identity/guard-marker.test.ts |
| pester | tests/scripts/product-rename/ProductRename.RepoGate.Tests.ps1 |
| pester | tests/scripts/product-rename/ProductRename.Surface.Tests.ps1 |
| pester | tests/scripts/product-rename/Invoke-ProductRenameGuard.Tests.ps1 |
