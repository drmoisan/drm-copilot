# Task Check: P9-T6

Timestamp: 2026-11-29T17-59
Command: sh SCRATCH/issue-1244-static-files.sh (non-writing Invoke-Formatter comparison and Invoke-ScriptAnalyzer with the PoshQC settings); sh SCRATCH/issue-1244-format-files.sh (formatter write after the first pass); sh SCRATCH/issue-1244-sel.sh tests/scripts/ci/HarnessSelfTest.Tests.ps1 (launcher pester -TestPath)
EXIT_CODE: 0
Output Summary:
- Created `scripts/ci/HarnessSelfTest.psm1` with `Get-HarnessSelfTestMatrix` (the six rows of the normative self-test table, the Python artifact `python-coverage-self-test` by D16), the reader seam `Read-HarnessSelfTestEventPayload -Path`, `Get-HarnessSelfTestEventContext` (base SHA from `pull_request.base.sha`, table C), and `Get-HarnessSelfTestSelection` (one boolean per stem, table S). Created `tests/scripts/ci/HarnessSelfTest.Tests.ps1` with `selects <ExpectedStems> for row <Id>` over S01 to S24 and `event context row <Id> returns <ExpectedBaseSha>` over C01 to C06 (C06 one case per event; the reader is mocked in the module scope and `Should -Invoke` asserts the reader-called column), each table with its completeness check and in-memory negative case.
- First pass: the formatter would change the test file (assignment alignment) and the analyzer reported `PSAvoidAssignmentToAutomaticVariable` for a loop variable named `$event`; the variable was renamed, the formatter applied, and the check restarted.
- Second pass: format 0 files would change, analyzer 0 findings; Pester 41 tests passed, 0 failed (exit 0).
- Selection rule: the mirrored test of the new module.
