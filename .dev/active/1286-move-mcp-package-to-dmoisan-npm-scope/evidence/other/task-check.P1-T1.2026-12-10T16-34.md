# Task Check: P1-T1

Timestamp: 2026-12-10T16-34
Command: pwsh -NoProfile -File artifacts/issue-1286/issue-1286-ps-static.ps1 -Root <worktree> -PathList "scripts/product-rename/ProductRename.Mapping.psm1;tests/scripts/product-rename/ProductRename.Mapping.Tests.ps1"; env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/product-rename
EXIT_CODE: 0
Output Summary:
- Changed files: `scripts/product-rename/ProductRename.Mapping.psm1` (new helper `ConvertFrom-ProductRenameScopeMove`, rule M7; `Assert-ProductRenameMappingEntry` parameter `ScopeMoves` and the M2 scope move; returned property `ScopeMoves`; comment-based help lists M7 and the order M4, M7, M1, M5, M3, M2, M6), `tests/scripts/product-rename/ProductRename.Mapping.Tests.ps1` (new Describe `Scope moves: rule M7 and the M2 scope move (fixture)`).
- Selection rule: the mirrored test folder of the changed production file plus every test file that imports the module; the plan names `tests/scripts/product-rename/`.
- Format check (non-writing Invoke-Formatter comparison): EXIT_CODE 0, 0 files with drift. PSScriptAnalyzer: EXIT_CODE 0, 0 findings. Type check: not applicable for PowerShell.
- Pester selection: EXIT_CODE 0; JUnit tests=474, failures=0, errors=0, skipped=0. New Its passed: `loads a mapping whose scoped to follows a declared scope move`, `names M2 for a @dmoisan/ target without scope_moves`, `names M2 for a scoped to that no declared move produces`, `names M7 for <Case>` (11 cases), `validates a mapping without scope_moves as before`.
- File size: `ProductRename.Mapping.psm1` 624 lines (at or below 700, no module split needed); `ProductRename.Mapping.Tests.ps1` 441 lines.
- The test file contains no `@danmoisan/drm-harness-mcp` literal (AC-1). The task check measures no coverage; it is not gate evidence.
