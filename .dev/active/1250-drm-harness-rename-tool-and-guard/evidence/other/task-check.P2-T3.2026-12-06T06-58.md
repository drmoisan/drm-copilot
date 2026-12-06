# Task Check [P2-T3]

Timestamp: 2026-12-06T06-58
Command: see the command list below
EXIT_CODE: 0
Output Summary: format 0 differing files and analyzer 0 findings on the changed PowerShell files; Pester selection (every file under tests/scripts/product-rename/) 457 passed, 0 failed, with the new files staged; committed-surfaces check 80 rows PASS.

Changed files:
- tests/scripts/product-rename/ProductRename.RepoGate.Tests.ps1 (new)
- scripts/product-rename/rename-surfaces.json (TG-D26: single-level push-down globs)
- tests/scripts/product-rename/ProductRename.SpecTables.ps1 (TG-D26 in the fixture)
- tests/scripts/product-rename/ProductRename.Surface.Tests.ps1 (two claim rows for the single-level push-down files)

Selection and rule: the new repository gate file, plus every test file that reads the changed data file or dot-sources the changed fixture, which is every file under `tests/scripts/product-rename/`.

Commands:
1. git add -- tests/scripts/product-rename/ProductRename.RepoGate.Tests.ps1 scripts/product-rename/rename-surfaces.json (the gate reads `git ls-files`, so the new files are staged before it runs).
2. sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/product-rename/ProductRename.RepoGate.Tests.ps1 (first run): EXIT_CODE 1; 44 passed, 2 failed: the R7 row `testResults.xml` (0 tracked forms; the file is no longer tracked on the base) and the R7 row `extensions/drm-copilot/src/push-down-command-support.ts` (claimed by extension). Fixed by TG-D27 and TG-D26 (evidence/other/executor-decisions.2026-12-06T06-58.md).
3. sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/product-rename: EXIT_CODE 0; 457 passed, 0 failed (7 workers).
4. sh SCRATCH/issue-1250-static-each.sh over the three changed PowerShell test files: EXIT_CODE 0; 0 differing files; 0 findings.
5. sh SCRATCH/issue-1250-committed-check.sh surfaces (TG-D18, re-run because the data changed): EXIT_CODE 0; evidence/other/committed-surfaces-check.2026-12-06T06-58.md, 80 rows, all PASS.

Existing tests: no existing test reads the new files (unchanged). #1256 decisions D-14 and D-17 need no edit of this child's tests (disposition "unchanged"); no #1256 file is edited here.
