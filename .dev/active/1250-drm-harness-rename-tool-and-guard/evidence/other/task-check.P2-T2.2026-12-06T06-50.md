# Task Check [P2-T2]

Timestamp: 2026-12-06T06-50
Command: see the command list below
EXIT_CODE: 0
Output Summary: format 0 differing files and analyzer 0 findings on the changed PowerShell files after one formatter rewrite; Pester selection 346 passed, 0 failed.

Changed files:
- scripts/product-rename/Invoke-ProductRenameGuard.ps1 (new)
- tests/scripts/product-rename/Invoke-ProductRenameGuard.Tests.ps1 (new; no split sibling was needed)

Selection and rule: the guard test file plus the three module test files it imports (the plan's [P2-T2] acceptance selection).

Commands:
1. sh SCRATCH/issue-1250-static-each.sh over both files: the first pass reported 1 differing file (the test file) with 8 PSAlignAssignmentStatement findings; sh SCRATCH/issue-1250-format.sh rewrote the test file ("Formatted: tests/scripts/product-rename/Invoke-ProductRenameGuard.Tests.ps1") and the loop restarted. Re-run: EXIT_CODE 0; 0 differing files; 0 findings.
2. sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/product-rename/Invoke-ProductRenameGuard.Tests.ps1 tests/scripts/product-rename/ProductRename.Mapping.Tests.ps1 tests/scripts/product-rename/ProductRename.Surface.Tests.ps1 tests/scripts/product-rename/ProductRename.Report.Tests.ps1 (after the rewrite): EXIT_CODE 0; 346 passed, 0 failed.
3. No case reads a committed data file or asserts a committed span count: data files, markers, and scanned files are in-memory, the data serialized from `ProductRename.SpecTables.ps1` (rule R5).
