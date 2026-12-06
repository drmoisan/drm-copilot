# Task Check [P2-T1]

Timestamp: 2026-12-06T06-43
Command: see the command list below
EXIT_CODE: 0
Output Summary: format 0 differing files and analyzer 0 findings on the changed PowerShell files; Pester selection 374 passed, 0 failed.

Changed files:
- scripts/product-rename/Invoke-ProductRename.ps1 (new)
- tests/scripts/product-rename/Invoke-ProductRename.Tests.ps1 (new: parameters, exit codes, named errors, lookups, dry run, default seams)
- tests/scripts/product-rename/Invoke-ProductRename.Apply.Tests.ps1 (new split sibling under the [P2-T1] split clause: apply, reference scope, and the X-1, X-3, X-4, X-8 contract rows)
- tests/scripts/product-rename/ProductRename.SpecTables.ps1 (extended: in-memory test world, simulated git and gh over it)

Selection and rule: the two test files of the new entry script plus the three module test files it imports (the plan's [P2-T1] acceptance selection; the support file is dot-sourced by all five).

Commands:
1. sh SCRATCH/issue-1250-static-each.sh over the changed PowerShell files: EXIT_CODE 0; 0 differing files; 0 findings. The first pass reported 4 findings (PSUseShouldProcessForStateChangingFunctions on the store builder and on two test helpers named New-World, PSReviewUnusedParameter on the closure-captured Root); the store builder carries justified suppressions and the test helpers were renamed Get-TestWorld; the re-run is clean.
2. sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/product-rename/Invoke-ProductRename.Tests.ps1 tests/scripts/product-rename/Invoke-ProductRename.Apply.Tests.ps1 tests/scripts/product-rename/ProductRename.Mapping.Tests.ps1 tests/scripts/product-rename/ProductRename.Surface.Tests.ps1 tests/scripts/product-rename/ProductRename.Report.Tests.ps1: EXIT_CODE 0; 374 passed, 0 failed. Earlier runs of the two new files failed on an unset `$LASTEXITCODE` read under strict mode in the wrappers, a non-generic key collection passed to a generic list, a loop variable that shadowed the typed `-Unit` parameter, and two test titles whose angle brackets Pester read as template variables; all were fixed before this run.
3. No case reads a committed data file: the in-memory store holds data files serialized from `ProductRename.SpecTables.ps1` (rule R5).
