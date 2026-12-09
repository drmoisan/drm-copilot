# Task Check [P1-T2]

Timestamp: 2026-12-06T06-17
Command: see the command list below
EXIT_CODE: 0
Output Summary: format 0 differing files and analyzer 0 findings on the changed PowerShell files; Pester selection 144 passed, 0 failed; committed-surfaces check 80 rows PASS.

Changed files:
- scripts/product-rename/ProductRename.Surface.psm1 (new)
- scripts/product-rename/rename-surfaces.json (new)
- scripts/product-rename/enforced/.gitkeep (new, empty)
- tests/scripts/product-rename/ProductRename.Surface.Tests.ps1 (new)
- tests/scripts/product-rename/ProductRename.SpecTables.ps1 (extended with the surface table)

Selection and rule: the mirrored test file of the new module, `tests/scripts/product-rename/ProductRename.Surface.Tests.ps1` (it dot-sources the support file and reads `rename-surfaces.json` and `rename-mapping.json`). `ProductRename.Mapping.Tests.ps1` does not call the changed support-file functions.

Commands:
1. sh SCRATCH/issue-1250-static-each.sh (one pwsh process per file: in-memory `Invoke-Formatter` comparison and `Invoke-ScriptAnalyzer` with `scripts/powershell/PoshQC/settings/pssa.settings.psd1`) over the three PowerShell files: EXIT_CODE 0; 0 differing files; 0 findings. The first pass reported 1 differing file and 16 findings in the module (14 PSAlignAssignmentStatement in one hashtable, 2 PSUseOutputTypeCorrectly); both were fixed and the re-run is clean. A combined multi-file analyzer run ended in a transient analyzer NullReferenceException, so each file runs in its own process.
2. sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/product-rename/ProductRename.Surface.Tests.ps1: EXIT_CODE 0; 144 passed, 0 failed (earlier runs failed on an unwrapped JSON array read in the module and on a test assertion shape; both fixed before this run).
3. sh SCRATCH/issue-1250-committed-check.sh surfaces (TG-D18): EXIT_CODE 0; evidence/other/committed-surfaces-check.2026-12-06T06-17.md, 80 rows, all PASS.
