# Final QA: Pester Gate

Timestamp: 2026-12-06T16-26
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester (full suite, one Invoke-PoshQCParallelTest with coverage; run through sh SCRATCH/issue-1252-pester.sh p3t2)
EXIT_CODE: 1
Head: 7a2e16b34
Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 704
Output Summary: one full run, 8 shards, completed 2026-12-06T16-38, launcher exit 1 because listed pending-integration cases fail. Counts from the eight shard JUnit files (no merged file is written when a shard fails): 33983 tests, 33663 passed, 302 failed, 18 skipped or not run. Every one of the 302 failures is a listed pending-integration node (evidence/other/pending-integration.2026-12-06T15-12.md groups C, D, and E: 294 + 4 + 4); no other test fails, so the gate passes under the pending-integration rule. New failing tests versus the Phase 0 baseline: none outside the pending-integration record (the 4 baseline failures are group D; groups C and E are cross-surface token mismatches that the sweep exposes in suites reading residual-owned data). tests/scripts/claude-hooks/mcp-tool-name-matchers.Tests.ps1 appears in the JUnit: 47 tests, 0 failures. Coverage (shard reports merged in memory with Merge-PoshQCCoverageReport): repo-wide line coverage 96.92% (51347/52978), versus 97.04% (51409/52978) at the Phase 0 baseline. Per-file line coverage of every production PowerShell file changed since the merge base 9c174e78a545781ddd76a1835ca65cd977c701ab is identical to its Phase 0 baseline value (table below; a line-for-line comparison of the two tables shows no difference). The 62-line repo-wide difference lies in files this child did not change: the group C cadence failures stop table cases in TestCadenceTier.psm1 (233/281 now) and Invoke-TestCadence.ps1 (168/195 now), both exercised only by the pending-integration suites; the difference is pending integration and is not a regression in a changed file. Files already below 85% at baseline among the changed set: none in the population (bundle copies and .psd1 manifests are outside the coverage population). Linux hook suites (poshqc / PowerShell hook suites (Linux)) and the full CI run are pending integration CI under child_ci: integration_only.

## Shard Aggregate and Per-File Coverage (changed production PowerShell files)


SHARDS=8 TESTS_TOTAL=33983 PASSED=33663 FAILED=302 SKIPPED_OR_NOTRUN=18
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-01 records the table seconds and job names
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-02 records the table seconds and job names
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-03 records the table seconds and job names
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-04 records the table seconds and job names
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-05 records the table seconds and job names
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-06 records the table seconds and job names
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-07 records the table seconds and job names
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-08 records the table seconds and job names
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-09 records the table seconds and job names
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-10 records the table seconds and job names
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-11 records the table seconds and job names
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-12 records the table seconds and job names
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-13 records the table seconds and job names
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-14 records the table seconds and job names
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-01 selects the table run and writes the record as stated
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-02 selects the table run and writes the record as stated
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-03 selects the table run and writes the record as stated
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-04 selects the table run and writes the record as stated
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-05 selects the table run and writes the record as stated
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-06 selects the table run and writes the record as stated
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-07 selects the table run and writes the record as stated
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-08 selects the table run and writes the record as stated
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-09 selects the table run and writes the record as stated
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-10 selects the table run and writes the record as stated
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-11 selects the table run and writes the record as stated
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-16 selects the table run and writes the record as stated
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-17 selects the table run and writes the record as stated
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-18 selects the table run and writes the record as stated
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-19 selects the table run and writes the record as stated
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-20 selects the table run and writes the record as stated
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-REFRESH-QUALIFY-NEGATIVE-DURATION skips the newer run and selects the older qualifying run
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-REFRESH-QUALIFY-NO-STARTED-AT skips the newer run and selects the older qualifying run
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-REFRESH-QUALIFY-NO-COMPLETED-AT skips the newer run and selects the older qualifying run
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-REFRESH-QUALIFY-NO-JOB-PYTEST skips the newer run and selects the older qualifying run
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-REFRESH-QUALIFY-NO-JOB-JEST skips the newer run and selects the older qualifying run
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-REFRESH-QUALIFY-NO-JOB-JEST-EXTENSION skips the newer run and selects the older qualifying run
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-REFRESH-QUALIFY-JOB-NOT-SUCCESS-PYTEST skips the newer run and selects the older qualifying run
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-REFRESH-QUALIFY-JOB-NOT-SUCCESS-JEST skips the newer run and selects the older qualifying run
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-REFRESH-QUALIFY-JOB-NOT-SUCCESS-JEST-EXTENSION skips the newer run and selects the older qualifying run
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-REFRESH-RECORD writes the TR-2 fields and no path, host, user, or session value
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-REFRESH-DEFAULT-PATH writes artifacts/test-cadence/ci-timings.json when no path is given
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence command results and exit codes.ITC-EXIT-refresh-0 returns exit 0
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence command results and exit codes.ITC-EXIT-resolve-0 returns exit 0
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence command results and exit codes.ITC-RESOLVE-DIAGNOSE-SAME-RUN downloads the artifacts of the timing record run
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence command results and exit codes.ITC-RESOLVE-DOWNLOAD-FAILURE gives DIAGNOSTIC_NOT_RUN and CURRENT
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence evidence, paths, and dot-sourcing.ITC-EVIDENCE-RESOLVE renders the FR-2 fields
FAILED_CASE: tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1 :: Committed process-reduction ledger chain.PRC-LEDGER-CHAIN-HOLDS reverts every entry newest-first with no error
FAILED_CASE: tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1 :: Committed process-reduction ledger chain.PRC-LEDGER-SUBCHAIN-HOLDS reverts the newer entries and later landings before each stored patch with no error
FAILED_CASE: tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1 :: Committed process-reduction ledger chain.PRC-LEDGER-NO-EXCEPTIONS holds for the brief and carries no skip or allowed-error list
FAILED_CASE: tests/scripts/ci/Wait-PinnedMcpServerVersion.Tests.ps1 :: Wait-PinnedMcpServerVersion gate.config read seam.returns the text of the repository's bundled config
FAILED_CASE: tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1 :: Committed examples.validates the docs-validation-receipt example with Test-Json True and no Test-DocsArtifactText finding
FAILED_CASE: tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1 :: Artifact schema rejections.accepts docs-validation-receipt with the root extensions member vendor.note and rejects the member note at /extensions/note
FAILED_CASE: tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1 :: Runtime copies, parity and references.keeps the runtime schema file set equal to schemas/docs/v1 with byte-identical pairs
FAILED_CASE: tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1 :: Ledger entry 0016 key table (LK).RTL-BLOCK-ORDER orders the blocks by class, LK row, and file position
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-09 gives the table record state, detail, reasons, and seconds
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-21 gives the table record state, detail, reasons, and seconds
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-22 gives the table record state, detail, reasons, and seconds
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-26 gives the table record state, detail, reasons, and seconds
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-27 gives the table record state, detail, reasons, and seconds
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-31 gives the table record state, detail, reasons, and seconds
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-32 gives the table record state, detail, reasons, and seconds
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-39 gives the table record state, detail, reasons, and seconds
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-41 gives the table record state, detail, reasons, and seconds
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-42 gives the table record state, detail, reasons, and seconds
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-53 gives the table record state, detail, reasons, and seconds
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-63 gives the table record state, detail, reasons, and seconds
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-64 gives the table record state, detail, reasons, and seconds
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-65 gives the table record state, detail, reasons, and seconds
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-66 gives the table record state, detail, reasons, and seconds
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-71 gives the table record state, detail, reasons, and seconds
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-72 gives the table record state, detail, reasons, and seconds
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-73 gives the table record state, detail, reasons, and seconds
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-78 gives the table record state, detail, reasons, and seconds
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-95 gives the table record state, detail, reasons, and seconds
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-96 gives the table record state, detail, reasons, and seconds
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-99 gives the table record state, detail, reasons, and seconds
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-100 gives the table record state, detail, reasons, and seconds
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-105 gives the table record state, detail, reasons, and seconds
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-124 gives the table record state, detail, reasons, and seconds
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-130 gives the table record state, detail, reasons, and seconds
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-132 gives the table record state, detail, reasons, and seconds
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-133 gives the table record state, detail, reasons, and seconds
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-134 gives the table record state, detail, reasons, and seconds
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-03@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-03@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-03@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-03@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-03@mstest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-03@bats resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-07@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-07@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-07@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-07@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-07@mstest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-07@bats resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-08@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-08@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-08@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-08@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-08@mstest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-08@bats resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-09@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-09@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-09@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-09@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-09@mstest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-09@bats resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-10@mstest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-10@bats resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-11@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-11@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-11@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-11@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-12@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-12@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-12@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-12@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-13@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-13@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-13@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-13@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-14@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-14@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-14@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-14@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-15@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-15@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-15@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-15@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-16@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-16@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-16@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-16@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-17@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-17@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-17@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-17@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-18@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-18@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-18@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-18@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-19@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-19@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-19@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-19@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-20@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-20@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-20@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-20@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-21@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-21@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-21@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-21@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-22@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-22@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-22@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-22@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-23@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-23@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-23@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-23@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-24@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-24@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-24@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-24@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-25@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-25@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-25@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-25@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-26@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-26@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-26@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-26@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-27@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-27@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-27@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-27@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-28@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-28@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-28@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-28@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-29@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-29@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-29@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-29@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-30@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-30@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-30@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-30@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-31@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-31@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-31@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-31@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-32@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-32@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-32@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-32@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-33@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-33@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-33@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-33@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-34@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-34@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-34@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-34@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-35@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-35@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-35@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-35@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-36@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-36@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-36@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-36@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-37@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-37@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-37@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-37@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-38@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-38@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-38@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-38@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-39@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-39@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-39@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-39@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-40@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-40@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-40@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-40@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-41@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-41@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-41@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-41@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-42@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-42@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-42@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-42@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-43@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-43@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-43@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-43@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-44 resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-45@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-45@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-46@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-46@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-46@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-46@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-47@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-47@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-47@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-47@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-48@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-48@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-48@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-48@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-49@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-49@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-49@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-49@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-50@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-50@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-50@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-50@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-51@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-51@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-51@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-51@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-52@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-52@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-52@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-52@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-53@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-53@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-53@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-53@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-54@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-54@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-54@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-54@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-55@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-55@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-55@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-55@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-56@pester resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-56@pytest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-56@jest resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-56@jest-extension resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-57 resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-58 resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-59 resolves every suite field and the exit code
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier configuration.TCT-CONFIG-COMMITTED declares every default, the four prefixes, and the coverage artifacts
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier configuration.TCT-CONFIG-OVERRIDE-t0MaxSeconds changes the decision at the shifted boundary
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier configuration.TCT-CONFIG-OVERRIDE-diagnosticMinSeconds changes the decision at the shifted boundary
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier configuration.TCT-CONFIG-OVERRIDE-t4MinSeconds changes the decision at the shifted boundary
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier configuration.TCT-CONFIG-OVERRIDE-t6MinSeconds changes the decision at the shifted boundary
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier configuration.TCT-CONFIG-OVERRIDE-staleAfterSeconds changes the decision at the shifted boundary
FAILED_CASE: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier configuration.TCT-CONFIG-OVERRIDE-maxRuntimeSeconds changes the decision at the shifted boundary
FAILED_CASE: tests/scripts/dev-tools/Invoke-FullRelease.Tests.ps1 :: Invoke-FullRelease.ps1 - Invoke-FullReleaseGuarded.confirmed run opens a PR.bumps both manifests and opens a PR against main
FAILED_CASE: tests/scripts/dev-tools/Invoke-MarketplacePublish.Tests.ps1 :: Invoke-MarketplacePublish.ps1 - Invoke-MarketplacePublishGuarded.confirmed run opens a PR.bumps only the extension manifest and opens a PR against main
FAILED_CASE: tests/scripts/dev-tools/publish-sideloaded-extension.Tests.ps1 :: publish-sideloaded-extension.ps1 entry point - real orchestrator.AC05-PUBLISH-WHATIF-NOSEAMS makes no state-changing seam call under -WhatIf
FAILED_CASE: tests/scripts/dev-tools/publish-sideloaded-extension.Tests.ps1 :: publish-sideloaded-extension.ps1 entry point - real orchestrator.AC15-PUBLISH-INHERITED-WHATIF-NOSEAMS makes no state-changing seam call under an inherited WhatIfPreference
REPO_LINE_COVERAGE=96.92% (51347/52978) merged from 8 shard reports
COVERAGE_FILES=515

| File | Line coverage | Covered/Total |
| --- | --- | --- |
| `.claude/hooks/enforce-pr-author-skill-helpers.ps1` | 97.73% | 129/132 |
| `.claude/hooks/enforce-pr-author-skill.ps1` | 91.23% | 52/57 |
| `.claude/hooks/enforce-promotion-mcp-only.ps1` | 92.42% | 61/66 |
| `.claude/hooks/enforce-test-execution-policy.ps1` | 91.67% | 121/132 |
| `.claude/hooks/validate-executor-output.ps1` | 100.00% | 167/167 |
| `.claude/lib/discovery-validation/DiscoveryAuthority.psd1` | not in coverage population | - |
| `.claude/lib/discovery-validation/DiscoveryCapability.psm1` | 99.48% | 193/194 |
| `.claude/lib/discovery-validation/DiscoveryObservation.psm1` | 100.00% | 65/65 |
| `.claude/lib/discovery-validation/DiscoveryToolRouting.psm1` | 98.59% | 70/71 |
| `.claude/lib/docs/DocsReceipt.psm1` | 100.00% | 95/95 |
| `.claude/lib/orchestrator-state/OrchestratorState.psm1` | 100.00% | 113/113 |
| `.claude/lib/orchestrator-state/OrchestratorStateRoutingMatrix.psm1` | 100.00% | 74/74 |
| `.codex/hooks/enforce-epic-child-worktree-binding.ps1` | 95.78% | 159/166 |
| `.codex/hooks/enforce-epic-planning-only.ps1` | 95.93% | 165/172 |
| `.codex/hooks/enforce-epic-wave-barrier.ps1` | 95.89% | 140/146 |
| `.codex/hooks/enforce-promotion-mcp-only.ps1` | 100.00% | 71/71 |
| `.codex/hooks/enforce-test-execution-policy.ps1` | 98.54% | 135/137 |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-pr-author-skill-helpers.ps1` | not in coverage population | - |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-pr-author-skill.ps1` | not in coverage population | - |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-promotion-mcp-only.ps1` | not in coverage population | - |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-test-execution-policy.ps1` | not in coverage population | - |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/validate-executor-output.ps1` | not in coverage population | - |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryAuthority.psd1` | not in coverage population | - |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryCapability.psm1` | not in coverage population | - |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryObservation.psm1` | not in coverage population | - |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryToolRouting.psm1` | not in coverage population | - |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsReceipt.psm1` | not in coverage population | - |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/orchestrator-state/OrchestratorState.psm1` | not in coverage population | - |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/orchestrator-state/OrchestratorStateRoutingMatrix.psm1` | not in coverage population | - |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-child-worktree-binding.ps1` | not in coverage population | - |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-planning-only.ps1` | not in coverage population | - |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-wave-barrier.ps1` | not in coverage population | - |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-promotion-mcp-only.ps1` | not in coverage population | - |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-test-execution-policy.ps1` | not in coverage population | - |
| `extensions/drm-harness/resources/lib/discovery-validation/DiscoveryAuthority.psd1` | not in coverage population | - |
| `extensions/drm-harness/resources/lib/discovery-validation/DiscoveryCapability.psm1` | not in coverage population | - |
| `extensions/drm-harness/resources/lib/discovery-validation/DiscoveryObservation.psm1` | not in coverage population | - |
| `extensions/drm-harness/resources/lib/discovery-validation/DiscoveryToolRouting.psm1` | not in coverage population | - |

