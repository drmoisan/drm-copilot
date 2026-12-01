# Task Check: P9-T7

Timestamp: 2026-11-29T18-04
Command: sh SCRATCH/issue-1244-format-files.sh; sh SCRATCH/issue-1244-static-files.sh scripts/ci/HarnessSelfTest.psm1 tests/scripts/ci/HarnessSelfTest.Tests.ps1; sh SCRATCH/issue-1244-sel.sh tests/scripts/ci/HarnessSelfTest.Tests.ps1 (launcher pester -TestPath)
EXIT_CODE: 0
Output Summary:
- Added to `scripts/ci/HarnessSelfTest.psm1` (262 lines): `Test-HarnessSelfTestArtifact` (parsed needs object, folder-test and entry-reader script-block seams; one finding per table O row that reports) and `Compare-HarnessPackagedWorkflow` (zip-entry reader and source reader seams over the `extension/resources/ci-workflows/workflows/` entries; findings per table P).
- Extended `tests/scripts/ci/HarnessSelfTest.Tests.ps1` (338 lines) with `verifier row <Id> reports <ExpectedResult>` over O01 to O15 (O13 one case per non-success select result) with the O completeness check and its negative case, a select-absent case, and `package comparison row <Id> reports <ExpectedResult>` over P01 to P05 (distinct byte arrays with CRLF and non-ASCII bytes) with its completeness check and negative case.
- Passes: formatter unchanged; first analyzer run hit the intermittent engine NullReferenceException and was re-run; the analyzer then reported `PSUseShouldProcessForStateChangingFunctions` for two `New-*` test helpers, renamed to `Get-*`, and the check restarted. Final pass: format 0 files would change, analyzer 0 findings; Pester 68 tests passed, 0 failed (exit 0).
- Selection rule: the mirrored test of the changed module.
