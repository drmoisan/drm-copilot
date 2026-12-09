# Phase 0 Baseline - Pester Gate [P0-T3]

Timestamp: 2026-12-06T20-38
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester (one Invoke-PoshQCParallelTest run, 8 workers, integration and golden lanes excluded); results read by sh SCRATCH/issue-1257-pester-sum.sh from the eight shard JUnit and coverage files under artifacts/pester/parallel/ (coverage merged with Merge-PoshQCCoverageReport)
EXIT_CODE: 1
Output Summary: 34003 tests: 33687 passed, 298 failed, 18 skipped. Repo-wide line coverage 96.92% (51361/52993) over 515 files. Launcher exit 1 (shards 1, 3, 4, and 8 non-zero; no merged artifact written; wall-clock 785.6 s). All 298 failures are the interim-state nodes recorded by #1252 and #1253 as pending integration on the residual surface (#1257): their test files or the data files they read hold a pre-rename token in residual-owned files (config/test-cadence.json, schemas/docs/v1/, .dev/engineering/process-reductions/0016 and 0017, tests/scripts/ci/Wait-PinnedMcpServerVersion.Tests.ps1). The failed set equals the 298-node list of .dev/active/1253-drm-harness-push-down-compatibility/evidence/other/pending-integration.2026-12-06T19-56.md.

## Failures by test file

| Test file | Failed | Cause |
| --- | --- | --- |
| tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 | 244 | residual `config/test-cadence.json` job-name prefix `drm-copilot-extension-tests / drm-copilot Extension Tests (` against renamed fixtures |
| tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 | 46 | same job-name prefix |
| tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1 | 3 | residual `schemas/docs/v1/` and `examples/docs/v1/` still carry `drm-copilot-docs` against the renamed harness runtime copies |
| tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1 | 3 | residual ledger 0017 revert blocks quote pre-rename harness skill text |
| tests/scripts/ci/Wait-PinnedMcpServerVersion.Tests.ps1 | 1 | residual test expects `@danmoisan/drm-copilot-mcp@` against the renamed harness config |
| tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1 | 1 | residual ledger 0016 block quotes pre-rename text |

## Failing tests (file :: JUnit name)

- tests/scripts/ci/Wait-PinnedMcpServerVersion.Tests.ps1 :: Wait-PinnedMcpServerVersion gate.config read seam.returns the text of the repository's bundled config
- tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1 :: Artifact schema rejections.accepts docs-validation-receipt with the root extensions member vendor.note and rejects the member note at /extensions/note
- tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1 :: Committed examples.validates the docs-validation-receipt example with Test-Json True and no Test-DocsArtifactText finding
- tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1 :: Runtime copies, parity and references.keeps the runtime schema file set equal to schemas/docs/v1 with byte-identical pairs
- tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1 :: Ledger entry 0016 key table (LK).RTL-BLOCK-ORDER orders the blocks by class, LK row, and file position
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence command results and exit codes.ITC-EXIT-refresh-0 returns exit 0
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence command results and exit codes.ITC-EXIT-resolve-0 returns exit 0
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence command results and exit codes.ITC-RESOLVE-DIAGNOSE-SAME-RUN downloads the artifacts of the timing record run
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence command results and exit codes.ITC-RESOLVE-DOWNLOAD-FAILURE gives DIAGNOSTIC_NOT_RUN and CURRENT
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence evidence, paths, and dot-sourcing.ITC-EVIDENCE-RESOLVE renders the FR-2 fields
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-01 records the table seconds and job names
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-02 records the table seconds and job names
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-03 records the table seconds and job names
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-04 records the table seconds and job names
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-05 records the table seconds and job names
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-06 records the table seconds and job names
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-07 records the table seconds and job names
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-08 records the table seconds and job names
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-09 records the table seconds and job names
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-10 records the table seconds and job names
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-11 records the table seconds and job names
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-12 records the table seconds and job names
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-13 records the table seconds and job names
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-14 records the table seconds and job names
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-REFRESH-DEFAULT-PATH writes artifacts/test-cadence/ci-timings.json when no path is given
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-REFRESH-QUALIFY-JOB-NOT-SUCCESS-JEST skips the newer run and selects the older qualifying run
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-REFRESH-QUALIFY-JOB-NOT-SUCCESS-JEST-EXTENSION skips the newer run and selects the older qualifying run
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-REFRESH-QUALIFY-JOB-NOT-SUCCESS-PYTEST skips the newer run and selects the older qualifying run
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-REFRESH-QUALIFY-NEGATIVE-DURATION skips the newer run and selects the older qualifying run
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-REFRESH-QUALIFY-NO-COMPLETED-AT skips the newer run and selects the older qualifying run
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-REFRESH-QUALIFY-NO-JOB-JEST skips the newer run and selects the older qualifying run
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-REFRESH-QUALIFY-NO-JOB-JEST-EXTENSION skips the newer run and selects the older qualifying run
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-REFRESH-QUALIFY-NO-JOB-PYTEST skips the newer run and selects the older qualifying run
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-REFRESH-QUALIFY-NO-STARTED-AT skips the newer run and selects the older qualifying run
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-REFRESH-RECORD writes the TR-2 fields and no path, host, user, or session value
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-01 selects the table run and writes the record as stated
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-02 selects the table run and writes the record as stated
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-03 selects the table run and writes the record as stated
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-04 selects the table run and writes the record as stated
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-05 selects the table run and writes the record as stated
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-06 selects the table run and writes the record as stated
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-07 selects the table run and writes the record as stated
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-08 selects the table run and writes the record as stated
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-09 selects the table run and writes the record as stated
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-10 selects the table run and writes the record as stated
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-11 selects the table run and writes the record as stated
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-16 selects the table run and writes the record as stated
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-17 selects the table run and writes the record as stated
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-18 selects the table run and writes the record as stated
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-19 selects the table run and writes the record as stated
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-20 selects the table run and writes the record as stated
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier configuration.TCT-CONFIG-COMMITTED declares every default, the four prefixes, and the coverage artifacts
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier configuration.TCT-CONFIG-OVERRIDE-diagnosticMinSeconds changes the decision at the shifted boundary
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier configuration.TCT-CONFIG-OVERRIDE-maxRuntimeSeconds changes the decision at the shifted boundary
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier configuration.TCT-CONFIG-OVERRIDE-staleAfterSeconds changes the decision at the shifted boundary
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier configuration.TCT-CONFIG-OVERRIDE-t0MaxSeconds changes the decision at the shifted boundary
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier configuration.TCT-CONFIG-OVERRIDE-t4MinSeconds changes the decision at the shifted boundary
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier configuration.TCT-CONFIG-OVERRIDE-t6MinSeconds changes the decision at the shifted boundary
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-03@bats resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-03@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-03@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-03@mstest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-03@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-03@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-07@bats resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-07@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-07@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-07@mstest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-07@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-07@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-08@bats resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-08@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-08@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-08@mstest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-08@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-08@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-09@bats resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-09@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-09@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-09@mstest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-09@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-09@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-10@bats resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-10@mstest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-11@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-11@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-11@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-11@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-12@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-12@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-12@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-12@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-13@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-13@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-13@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-13@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-14@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-14@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-14@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-14@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-15@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-15@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-15@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-15@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-16@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-16@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-16@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-16@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-17@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-17@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-17@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-17@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-18@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-18@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-18@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-18@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-19@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-19@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-19@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-19@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-20@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-20@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-20@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-20@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-21@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-21@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-21@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-21@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-22@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-22@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-22@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-22@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-23@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-23@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-23@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-23@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-24@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-24@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-24@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-24@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-25@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-25@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-25@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-25@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-26@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-26@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-26@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-26@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-27@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-27@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-27@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-27@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-28@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-28@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-28@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-28@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-29@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-29@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-29@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-29@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-30@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-30@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-30@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-30@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-31@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-31@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-31@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-31@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-32@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-32@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-32@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-32@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-33@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-33@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-33@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-33@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-34@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-34@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-34@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-34@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-35@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-35@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-35@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-35@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-36@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-36@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-36@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-36@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-37@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-37@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-37@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-37@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-38@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-38@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-38@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-38@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-39@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-39@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-39@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-39@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-40@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-40@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-40@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-40@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-41@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-41@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-41@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-41@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-42@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-42@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-42@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-42@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-43@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-43@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-43@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-43@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-44 resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-45@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-45@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-46@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-46@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-46@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-46@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-47@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-47@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-47@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-47@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-48@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-48@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-48@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-48@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-49@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-49@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-49@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-49@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-50@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-50@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-50@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-50@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-51@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-51@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-51@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-51@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-52@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-52@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-52@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-52@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-53@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-53@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-53@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-53@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-54@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-54@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-54@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-54@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-55@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-55@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-55@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-55@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-56@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-56@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-56@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-56@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-57 resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-58 resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-59 resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-09 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-100 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-105 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-124 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-130 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-132 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-133 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-134 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-21 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-22 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-26 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-27 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-31 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-32 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-39 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-41 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-42 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-53 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-63 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-64 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-65 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-66 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-71 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-72 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-73 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-78 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-95 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-96 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-99 gives the table record state, detail, reasons, and seconds
- tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1 :: Committed process-reduction ledger chain.PRC-LEDGER-CHAIN-HOLDS reverts every entry newest-first with no error
- tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1 :: Committed process-reduction ledger chain.PRC-LEDGER-NO-EXCEPTIONS holds for the brief and carries no skip or allowed-error list
- tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1 :: Committed process-reduction ledger chain.PRC-LEDGER-SUBCHAIN-HOLDS reverts the newer entries and later landings before each stored patch with no error

## Per-file coverage

| File | Covered lines | Total lines | Line % |
| --- | --- | --- | --- |
| .claude/hooks/bash-command-shape-guidance.ps1 | 65 | 65 | 100 |
| .claude/hooks/check-powershell-test-purity.ps1 | 57 | 61 | 93.44 |
| .claude/hooks/check-python-test-purity.ps1 | 62 | 66 | 93.94 |
| .claude/hooks/discovery-capability-probe.ps1 | 32 | 33 | 96.97 |
| .claude/hooks/docs-role-contract.ps1 | 80 | 80 | 100 |
| .claude/hooks/enforce-batch-budget-route.ps1 | 32 | 34 | 94.12 |
| .claude/hooks/enforce-checkpoint-monotonic.ps1 | 96 | 100 | 96 |
| .claude/hooks/enforce-completion-consistency.ps1 | 155 | 161 | 96.27 |
| .claude/hooks/enforce-completion-helpers.ps1 | 90 | 96 | 93.75 |
| .claude/hooks/enforce-discovery-artifact-gate.ps1 | 33 | 33 | 100 |
| .claude/hooks/enforce-discovery-planning-gate.ps1 | 27 | 27 | 100 |
| .claude/hooks/enforce-docs-complete-gate-target.ps1 | 134 | 134 | 100 |
| .claude/hooks/enforce-docs-complete-gate.ps1 | 114 | 120 | 95 |
| .claude/hooks/enforce-docs-role-write-scope.ps1 | 68 | 68 | 100 |
| .claude/hooks/enforce-epic-invocation-origin.ps1 | 69 | 76 | 90.79 |
| .claude/hooks/enforce-epic-merge-gate-authorization.ps1 | 102 | 103 | 99.03 |
| .claude/hooks/enforce-epic-merge-gate-child-ci.ps1 | 166 | 166 | 100 |
| .claude/hooks/enforce-epic-merge-gate-command.ps1 | 55 | 55 | 100 |
| .claude/hooks/enforce-epic-merge-gate-direct.ps1 | 217 | 218 | 99.54 |
| .claude/hooks/enforce-epic-merge-gate-green-ci.ps1 | 57 | 57 | 100 |
| .claude/hooks/enforce-epic-merge-gate-regeneration.ps1 | 44 | 44 | 100 |
| .claude/hooks/enforce-epic-merge-gate-release.ps1 | 95 | 95 | 100 |
| .claude/hooks/enforce-epic-merge-gate-resolution.ps1 | 44 | 47 | 93.62 |
| .claude/hooks/enforce-epic-merge-gate-review.ps1 | 162 | 163 | 99.39 |
| .claude/hooks/enforce-epic-merge-gate.ps1 | 149 | 151 | 98.68 |
| .claude/hooks/enforce-epic-wave-barrier.ps1 | 103 | 103 | 100 |
| .claude/hooks/enforce-epic-worktree-removal-gate-resolution.ps1 | 56 | 58 | 96.55 |
| .claude/hooks/enforce-epic-worktree-removal-gate.ps1 | 120 | 126 | 95.24 |
| .claude/hooks/enforce-evidence-locations.ps1 | 41 | 46 | 89.13 |
| .claude/hooks/enforce-feature-folder-order.ps1 | 62 | 67 | 92.54 |
| .claude/hooks/enforce-file-size-limit.ps1 | 79 | 79 | 100 |
| .claude/hooks/enforce-mermaid-validation.ps1 | 80 | 85 | 94.12 |
| .claude/hooks/enforce-model-routing-receipt-docs.ps1 | 77 | 81 | 95.06 |
| .claude/hooks/enforce-model-routing-receipt-parallel.ps1 | 21 | 21 | 100 |
| .claude/hooks/enforce-model-routing-receipt-release.ps1 | 28 | 28 | 100 |
| .claude/hooks/enforce-model-routing-receipt.ps1 | 112 | 116 | 96.55 |
| .claude/hooks/enforce-orchestration-preimplementation-gate-bookkeeping.ps1 | 85 | 85 | 100 |
| .claude/hooks/enforce-orchestration-preimplementation-gate-child-recovery.ps1 | 94 | 94 | 100 |
| .claude/hooks/enforce-orchestration-preimplementation-gate-classify.ps1 | 101 | 101 | 100 |
| .claude/hooks/enforce-orchestration-preimplementation-gate-cleanup.ps1 | 155 | 157 | 98.73 |
| .claude/hooks/enforce-orchestration-preimplementation-gate-commands.ps1 | 199 | 201 | 99 |
| .claude/hooks/enforce-orchestration-preimplementation-gate-docs.ps1 | 131 | 135 | 97.04 |
| .claude/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1 | 148 | 151 | 98.01 |
| .claude/hooks/enforce-orchestration-preimplementation-gate-helpers.ps1 | 166 | 167 | 99.4 |
| .claude/hooks/enforce-orchestration-preimplementation-gate-modes.ps1 | 137 | 139 | 98.56 |
| .claude/hooks/enforce-orchestration-preimplementation-gate-operands.ps1 | 154 | 154 | 100 |
| .claude/hooks/enforce-orchestration-preimplementation-gate-parallel-records.ps1 | 35 | 35 | 100 |
| .claude/hooks/enforce-orchestration-preimplementation-gate-release-receipt.ps1 | 24 | 24 | 100 |
| .claude/hooks/enforce-orchestration-preimplementation-gate-release.ps1 | 32 | 32 | 100 |
| .claude/hooks/enforce-orchestration-preimplementation-gate-targets.ps1 | 167 | 168 | 99.4 |
| .claude/hooks/enforce-orchestration-preimplementation-gate.ps1 | 175 | 181 | 96.69 |
| .claude/hooks/enforce-owner-directive-pass-down.ps1 | 149 | 163 | 91.41 |
| .claude/hooks/enforce-parallel-abandon-gate.ps1 | 80 | 85 | 94.12 |
| .claude/hooks/enforce-parallel-cohort-barrier-helpers.ps1 | 107 | 108 | 99.07 |
| .claude/hooks/enforce-parallel-cohort-barrier.ps1 | 85 | 85 | 100 |
| .claude/hooks/enforce-parallel-drift-gate-helpers.ps1 | 67 | 67 | 100 |
| .claude/hooks/enforce-parallel-drift-gate.ps1 | 129 | 130 | 99.23 |
| .claude/hooks/enforce-parallel-worktree-removal-gate.ps1 | 118 | 123 | 95.93 |
| .claude/hooks/enforce-powershell-batch-budget.ps1 | 143 | 152 | 94.08 |
| .claude/hooks/enforce-pr-author-command-allowlist.ps1 | 87 | 87 | 100 |
| .claude/hooks/enforce-pr-author-skill-helpers.ps1 | 129 | 132 | 97.73 |
| .claude/hooks/enforce-pr-author-skill.artifact-root.ps1 | 64 | 66 | 96.97 |
| .claude/hooks/enforce-pr-author-skill.cleanup.ps1 | 72 | 73 | 98.63 |
| .claude/hooks/enforce-pr-author-skill.current-branch.ps1 | 21 | 22 | 95.45 |
| .claude/hooks/enforce-pr-author-skill.docs-only.ps1 | 54 | 55 | 98.18 |
| .claude/hooks/enforce-pr-author-skill.epic-base-branch.ps1 | 29 | 31 | 93.55 |
| .claude/hooks/enforce-pr-author-skill.ps1 | 52 | 57 | 91.23 |
| .claude/hooks/enforce-pr-author-skill.release.ps1 | 53 | 53 | 100 |
| .claude/hooks/enforce-prd-feature-before-planner-helpers.ps1 | 72 | 73 | 98.63 |
| .claude/hooks/enforce-prd-feature-before-planner.ps1 | 96 | 99 | 96.97 |
| .claude/hooks/enforce-promotion-mcp-only.ps1 | 61 | 66 | 92.42 |
| .claude/hooks/enforce-python-batch-budget.ps1 | 143 | 152 | 94.08 |
| .claude/hooks/enforce-test-execution-policy.ps1 | 121 | 132 | 91.67 |
| .claude/hooks/enforce-worktree-poetry-venv.ps1 | 35 | 35 | 100 |
| .claude/hooks/enforce-worktree-removal-gate-planner.ps1 | 46 | 49 | 93.88 |
| .claude/hooks/epic-invocation-nesting-depth.ps1 | 19 | 19 | 100 |
| .claude/hooks/epic-wave-barrier-early-start.ps1 | 30 | 30 | 100 |
| .claude/hooks/feature-folder-resolution.ps1 | 118 | 119 | 99.16 |
| .claude/hooks/feature-review-coverage-thresholds.ps1 | 22 | 22 | 100 |
| .claude/hooks/hook-cleanup-context.ps1 | 96 | 98 | 97.96 |
| .claude/hooks/hook-command-heredoc.ps1 | 44 | 44 | 100 |
| .claude/hooks/hook-command-invocation-operands.ps1 | 40 | 40 | 100 |
| .claude/hooks/hook-command-invocation.ps1 | 154 | 154 | 100 |
| .claude/hooks/hook-command-payload-powershell.ps1 | 73 | 73 | 100 |
| .claude/hooks/hook-command-payload.ps1 | 198 | 198 | 100 |
| .claude/hooks/hook-command-scanner.ps1 | 160 | 160 | 100 |
| .claude/hooks/hook-dependency-guard.ps1 | 19 | 19 | 100 |
| .claude/hooks/hook-docs-estate-context.ps1 | 58 | 58 | 100 |
| .claude/hooks/hook-docs-only-diff.ps1 | 129 | 131 | 98.47 |
| .claude/hooks/hook-epic-bound-child.ps1 | 70 | 70 | 100 |
| .claude/hooks/hook-epic-fan-in.ps1 | 143 | 143 | 100 |
| .claude/hooks/hook-epic-regeneration.ps1 | 89 | 91 | 97.8 |
| .claude/hooks/hook-parallel-records-context.ps1 | 57 | 57 | 100 |
| .claude/hooks/hook-planner-worktree-removal.ps1 | 132 | 132 | 100 |
| .claude/hooks/hook-release-allowance-context.ps1 | 171 | 171 | 100 |
| .claude/hooks/hook-release-pull-request-context.ps1 | 27 | 27 | 100 |
| .claude/hooks/invoke-pretooluse-dispatch.ps1 | 42 | 42 | 100 |
| .claude/hooks/owner-directive-pass-down-target.ps1 | 111 | 120 | 92.5 |
| .claude/hooks/persist-session-id.ps1 | 37 | 42 | 88.1 |
| .claude/hooks/premortem-section.ps1 | 48 | 48 | 100 |
| .claude/hooks/record-discovery-agent-start.ps1 | 38 | 38 | 100 |
| .claude/hooks/subagentstop-envelope.ps1 | 60 | 60 | 100 |
| .claude/hooks/subagentstop-target-worktree.ps1 | 99 | 99 | 100 |
| .claude/hooks/test-execution-command-form.ps1 | 267 | 276 | 96.74 |
| .claude/hooks/test-execution-lock-decision.ps1 | 44 | 44 | 100 |
| .claude/hooks/test-execution-lock.ps1 | 42 | 46 | 91.3 |
| .claude/hooks/test-execution-policy.ps1 | 173 | 173 | 100 |
| .claude/hooks/validate-agent-memory-committed.ps1 | 49 | 53 | 92.45 |
| .claude/hooks/validate-bash.ps1 | 98 | 104 | 94.23 |
| .claude/hooks/validate-discovery-artifact-gate.ps1 | 32 | 32 | 100 |
| .claude/hooks/validate-docs-role-output.ps1 | 41 | 41 | 100 |
| .claude/hooks/validate-executor-output.ps1 | 167 | 167 | 100 |
| .claude/hooks/validate-feature-review-coverage-freshness.ps1 | 78 | 79 | 98.73 |
| .claude/hooks/validate-feature-review-coverage-metrics.ps1 | 76 | 76 | 100 |
| .claude/hooks/validate-feature-review-coverage-rules.ps1 | 99 | 100 | 99 |
| .claude/hooks/validate-feature-review-coverage.ps1 | 136 | 136 | 100 |
| .claude/hooks/validate-human-exception-runbook-output.ps1 | 54 | 58 | 93.1 |
| .claude/hooks/validate-orchestrator-output-feature-folder.ps1 | 25 | 27 | 92.59 |
| .claude/hooks/validate-orchestrator-output-owner-pass-down.ps1 | 125 | 132 | 94.7 |
| .claude/hooks/validate-orchestrator-output-rejection.ps1 | 43 | 43 | 100 |
| .claude/hooks/validate-orchestrator-output-resolution.ps1 | 94 | 95 | 98.95 |
| .claude/hooks/validate-orchestrator-output-routing.ps1 | 27 | 28 | 96.43 |
| .claude/hooks/validate-orchestrator-output-target.ps1 | 38 | 38 | 100 |
| .claude/hooks/validate-orchestrator-output.ps1 | 147 | 148 | 99.32 |
| .claude/hooks/validate-planner-output.ps1 | 219 | 220 | 99.55 |
| .claude/hooks/validate-pr-author-output.ps1 | 33 | 33 | 100 |
| .claude/hooks/validate-prd-feature-output.ps1 | 80 | 80 | 100 |
| .claude/hooks/validate-required-artifact-output.ps1 | 79 | 80 | 98.75 |
| .claude/hooks/validate-task-researcher-output.ps1 | 125 | 127 | 98.43 |
| .claude/hooks/worktree-poetry-venv-policy.ps1 | 117 | 117 | 100 |
| .claude/lib/agent-memory/AgentMemoryCommit.psm1 | 137 | 137 | 100 |
| .claude/lib/agent-memory/Invoke-AgentMemoryCommitCheck.ps1 | 72 | 74 | 97.3 |
| .claude/lib/blast-radius/BlastRadius.psm1 | 116 | 116 | 100 |
| .claude/lib/blast-radius/BlastRadiusAccess.psm1 | 66 | 66 | 100 |
| .claude/lib/blast-radius/BlastRadiusAggregate.psm1 | 37 | 37 | 100 |
| .claude/lib/blast-radius/BlastRadiusCombination.psm1 | 72 | 72 | 100 |
| .claude/lib/blast-radius/BlastRadiusConfig.psm1 | 83 | 83 | 100 |
| .claude/lib/blast-radius/BlastRadiusConflict.psm1 | 98 | 100 | 98 |
| .claude/lib/blast-radius/BlastRadiusExtraction.psm1 | 83 | 83 | 100 |
| .claude/lib/blast-radius/BlastRadiusGlob.psm1 | 78 | 78 | 100 |
| .claude/lib/blast-radius/BlastRadiusNormalization.psm1 | 58 | 58 | 100 |
| .claude/lib/blast-radius/BlastRadiusScheduling.psm1 | 136 | 136 | 100 |
| .claude/lib/blast-radius/BlastRadiusTokenShape.psm1 | 42 | 42 | 100 |
| .claude/lib/blast-radius/BlastRadiusValidation.psm1 | 99 | 102 | 97.06 |
| .claude/lib/blast-radius/BlastRadiusWriteIntent.psm1 | 109 | 111 | 98.2 |
| .claude/lib/child-recovery/ChildWorktreeRecovery.psm1 | 147 | 147 | 100 |
| .claude/lib/child-recovery/Invoke-ChildWorktreeRecovery.ps1 | 16 | 17 | 94.12 |
| .claude/lib/ci-gate/Invoke-CiGateParser.ps1 | 46 | 46 | 100 |
| .claude/lib/ci-gate/Invoke-MergeConfirmationParser.ps1 | 48 | 48 | 100 |
| .claude/lib/cleanup-manifest/CleanupWorktreeManifest.psm1 | 105 | 115 | 91.3 |
| .claude/lib/codex-routing/CodexDeployment.psm1 | 68 | 68 | 100 |
| .claude/lib/codex-routing/CodexDiscoveryRouting.psm1 | 68 | 68 | 100 |
| .claude/lib/codex-routing/CodexTopology.psm1 | 112 | 112 | 100 |
| .claude/lib/development-docs/DevelopmentDocsRoot.psm1 | 100 | 103 | 97.09 |
| .claude/lib/discovery-validation/DiscoveryAuthority.psm1 | 139 | 147 | 94.56 |
| .claude/lib/discovery-validation/DiscoveryAuthorization.psm1 | 177 | 185 | 95.68 |
| .claude/lib/discovery-validation/DiscoveryCapability.psm1 | 193 | 194 | 99.48 |
| .claude/lib/discovery-validation/DiscoveryEncoding.psm1 | 44 | 46 | 95.65 |
| .claude/lib/discovery-validation/DiscoveryManifest.psm1 | 125 | 133 | 93.98 |
| .claude/lib/discovery-validation/DiscoveryObservation.psm1 | 65 | 65 | 100 |
| .claude/lib/discovery-validation/DiscoveryPayload.psm1 | 88 | 88 | 100 |
| .claude/lib/discovery-validation/DiscoveryPlanning.psm1 | 127 | 130 | 97.69 |
| .claude/lib/discovery-validation/DiscoveryRootGrant.psm1 | 49 | 49 | 100 |
| .claude/lib/discovery-validation/DiscoveryStart.psm1 | 137 | 140 | 97.86 |
| .claude/lib/discovery-validation/DiscoveryStartRecord.psm1 | 97 | 102 | 95.1 |
| .claude/lib/discovery-validation/DiscoveryStop.psm1 | 131 | 135 | 97.04 |
| .claude/lib/discovery-validation/DiscoveryToolRouting.psm1 | 70 | 71 | 98.59 |
| .claude/lib/discovery-validation/DiscoveryValidation.psm1 | 78 | 78 | 100 |
| .claude/lib/docs/DocsAnalyzerArchitecture.psm1 | 103 | 103 | 100 |
| .claude/lib/docs/DocsAnalyzerConfigFiles.psm1 | 132 | 133 | 99.25 |
| .claude/lib/docs/DocsAnalyzerDotnetApi.psm1 | 109 | 111 | 98.2 |
| .claude/lib/docs/DocsAnalyzerDotnetConfig.psm1 | 105 | 106 | 99.06 |
| .claude/lib/docs/DocsAnalyzerDotnetHttp.psm1 | 181 | 182 | 99.45 |
| .claude/lib/docs/DocsAnalyzerExtensionImport.psm1 | 195 | 195 | 100 |
| .claude/lib/docs/DocsAnalyzerPythonApi.psm1 | 151 | 151 | 100 |
| .claude/lib/docs/DocsAnalyzerPythonCli.psm1 | 159 | 159 | 100 |
| .claude/lib/docs/DocsAnalyzerPythonHttp.psm1 | 137 | 137 | 100 |
| .claude/lib/docs/DocsAnalyzerPythonNative.psm1 | 93 | 93 | 100 |
| .claude/lib/docs/DocsAnalyzerRegistry.psm1 | 135 | 135 | 100 |
| .claude/lib/docs/DocsAnalyzerTypeScriptCli.psm1 | 155 | 163 | 95.09 |
| .claude/lib/docs/DocsAnalyzerTypeScriptExports.psm1 | 226 | 234 | 96.58 |
| .claude/lib/docs/DocsAnalyzerTypeScriptHttp.psm1 | 78 | 82 | 95.12 |
| .claude/lib/docs/DocsCompleteGate.psm1 | 39 | 39 | 100 |
| .claude/lib/docs/DocsCoverageReport.psm1 | 97 | 97 | 100 |
| .claude/lib/docs/DocsCSharpMember.psm1 | 114 | 115 | 99.13 |
| .claude/lib/docs/DocsCSharpSyntax.psm1 | 229 | 229 | 100 |
| .claude/lib/docs/DocsCSharpTokens.psm1 | 178 | 192 | 92.71 |
| .claude/lib/docs/DocsEvidencePins.psm1 | 92 | 95 | 96.84 |
| .claude/lib/docs/DocsExtensionShape.psm1 | 104 | 104 | 100 |
| .claude/lib/docs/DocsFamilyCheck.psm1 | 100 | 100 | 100 |
| .claude/lib/docs/DocsFinding.psm1 | 88 | 88 | 100 |
| .claude/lib/docs/DocsInventory.psm1 | 121 | 121 | 100 |
| .claude/lib/docs/DocsInventorySnapshot.psm1 | 102 | 102 | 100 |
| .claude/lib/docs/DocsJson.psm1 | 120 | 120 | 100 |
| .claude/lib/docs/DocsJsonSchemaKeys.psm1 | 140 | 140 | 100 |
| .claude/lib/docs/DocsLedger.psm1 | 170 | 173 | 98.27 |
| .claude/lib/docs/DocsLedgerBatch.psm1 | 166 | 166 | 100 |
| .claude/lib/docs/DocsLedgerBindRefs.psm1 | 48 | 48 | 100 |
| .claude/lib/docs/DocsLedgerCommands.psm1 | 329 | 330 | 99.7 |
| .claude/lib/docs/DocsLedgerMutation.psm1 | 61 | 62 | 98.39 |
| .claude/lib/docs/DocsLedgerRules.psm1 | 94 | 95 | 98.95 |
| .claude/lib/docs/DocsPageCheck.psm1 | 160 | 160 | 100 |
| .claude/lib/docs/DocsPageDiataxis.psm1 | 54 | 54 | 100 |
| .claude/lib/docs/DocsPageFrontMatter.psm1 | 189 | 189 | 100 |
| .claude/lib/docs/DocsPageLinks.psm1 | 120 | 120 | 100 |
| .claude/lib/docs/DocsPageMarkdown.psm1 | 109 | 109 | 100 |
| .claude/lib/docs/DocsPageMetadata.psm1 | 128 | 128 | 100 |
| .claude/lib/docs/DocsPageOrphans.psm1 | 28 | 28 | 100 |
| .claude/lib/docs/DocsPagePlaceholder.psm1 | 37 | 37 | 100 |
| .claude/lib/docs/DocsParity.psm1 | 184 | 186 | 98.92 |
| .claude/lib/docs/DocsProfile.psm1 | 91 | 91 | 100 |
| .claude/lib/docs/DocsProfileCommands.psm1 | 92 | 94 | 97.87 |
| .claude/lib/docs/DocsProfileFamilies.psm1 | 65 | 65 | 100 |
| .claude/lib/docs/DocsProfileSourceRoot.psm1 | 45 | 46 | 97.83 |
| .claude/lib/docs/DocsPythonBindings.psm1 | 166 | 166 | 100 |
| .claude/lib/docs/DocsPythonCliArgparse.psm1 | 191 | 191 | 100 |
| .claude/lib/docs/DocsPythonCliClick.psm1 | 162 | 162 | 100 |
| .claude/lib/docs/DocsPythonCliTyper.psm1 | 153 | 153 | 100 |
| .claude/lib/docs/DocsPythonHttpSites.psm1 | 132 | 132 | 100 |
| .claude/lib/docs/DocsPythonNativeProtocol.psm1 | 132 | 132 | 100 |
| .claude/lib/docs/DocsPythonSyntax.psm1 | 180 | 181 | 99.45 |
| .claude/lib/docs/DocsPythonTokens.psm1 | 151 | 151 | 100 |
| .claude/lib/docs/DocsReceipt.psm1 | 95 | 95 | 100 |
| .claude/lib/docs/DocsReceiptRevision.psm1 | 40 | 40 | 100 |
| .claude/lib/docs/DocsReferenceFrontMatter.psm1 | 91 | 91 | 100 |
| .claude/lib/docs/DocsReferenceMarkers.psm1 | 175 | 175 | 100 |
| .claude/lib/docs/DocsReferencePlan.psm1 | 168 | 168 | 100 |
| .claude/lib/docs/DocsReferenceRender.psm1 | 49 | 49 | 100 |
| .claude/lib/docs/DocsReferenceReport.psm1 | 80 | 80 | 100 |
| .claude/lib/docs/DocsReferenceSplit.psm1 | 87 | 87 | 100 |
| .claude/lib/docs/DocsReferenceWriter.psm1 | 231 | 231 | 100 |
| .claude/lib/docs/DocsReviewCadence.psm1 | 76 | 76 | 100 |
| .claude/lib/docs/DocsScannerCommon.psm1 | 178 | 181 | 98.34 |
| .claude/lib/docs/DocsSchema.psm1 | 132 | 132 | 100 |
| .claude/lib/docs/DocsSchemaWalk.psm1 | 87 | 87 | 100 |
| .claude/lib/docs/DocsSourceText.psm1 | 117 | 117 | 100 |
| .claude/lib/docs/DocsStaleness.psm1 | 46 | 46 | 100 |
| .claude/lib/docs/DocsSurface.psm1 | 130 | 131 | 99.24 |
| .claude/lib/docs/DocsSurfaceDelta.psm1 | 70 | 70 | 100 |
| .claude/lib/docs/DocsSurfaceDeltaCommands.psm1 | 73 | 75 | 97.33 |
| .claude/lib/docs/DocsTomlKeys.psm1 | 185 | 186 | 99.46 |
| .claude/lib/docs/DocsTypeScriptCliSupport.psm1 | 120 | 120 | 100 |
| .claude/lib/docs/DocsTypeScriptHttpDeclaration.psm1 | 89 | 89 | 100 |
| .claude/lib/docs/DocsTypeScriptHttpSupport.psm1 | 154 | 154 | 100 |
| .claude/lib/docs/DocsTypeScriptSyntax.psm1 | 213 | 215 | 99.07 |
| .claude/lib/docs/DocsTypeScriptTokens.psm1 | 230 | 237 | 97.05 |
| .claude/lib/docs/DocsValidateCommands.psm1 | 108 | 108 | 100 |
| .claude/lib/docs/DocsValidation.psm1 | 164 | 166 | 98.8 |
| .claude/lib/docs/DocsYamlKeys.psm1 | 154 | 155 | 99.35 |
| .claude/lib/docs/Invoke-DocsCommand.ps1 | 194 | 213 | 91.08 |
| .claude/lib/epic-wave/EpicCrossDependency.psm1 | 359 | 366 | 98.09 |
| .claude/lib/epic-wave/EpicWave.psm1 | 56 | 56 | 100 |
| .claude/lib/epic-wave/Invoke-EpicCrossReadiness.ps1 | 5 | 5 | 100 |
| .claude/lib/epic-wave/Invoke-EpicWave.ps1 | 5 | 5 | 100 |
| .claude/lib/file-size-policy/FileSizePolicy.psm1 | 105 | 105 | 100 |
| .claude/lib/hook-dispatch/HookDispatch.psm1 | 107 | 107 | 100 |
| .claude/lib/hook-dispatch/HookDispatchRunner.psm1 | 70 | 85 | 82.35 |
| .claude/lib/hook-payload/HookPayload.psm1 | 102 | 104 | 98.08 |
| .claude/lib/mermaid/MermaidGrammar.psm1 | 143 | 144 | 99.31 |
| .claude/lib/mermaid/MermaidLineScanner.psm1 | 168 | 169 | 99.41 |
| .claude/lib/mermaid/MermaidMarkdownFences.psm1 | 83 | 83 | 100 |
| .claude/lib/mermaid/MermaidValidation.psm1 | 153 | 155 | 98.71 |
| .claude/lib/model-routing/ModelRouting.psm1 | 47 | 47 | 100 |
| .claude/lib/orchestrator-state/OrchestratorState.psm1 | 113 | 113 | 100 |
| .claude/lib/orchestrator-state/OrchestratorStateCheckpointValue.psm1 | 72 | 72 | 100 |
| .claude/lib/orchestrator-state/OrchestratorStateCodexModelReceipts.psm1 | 85 | 85 | 100 |
| .claude/lib/orchestrator-state/OrchestratorStateCodexTopologyReceipts.psm1 | 86 | 86 | 100 |
| .claude/lib/orchestrator-state/OrchestratorStateCompletion.psm1 | 106 | 106 | 100 |
| .claude/lib/orchestrator-state/OrchestratorStateCompletionChecks.psm1 | 153 | 155 | 98.71 |
| .claude/lib/orchestrator-state/OrchestratorStateEpicCrossDependency.psm1 | 52 | 52 | 100 |
| .claude/lib/orchestrator-state/OrchestratorStateEpicWaveBarrier.psm1 | 140 | 140 | 100 |
| .claude/lib/orchestrator-state/OrchestratorStateFastMode.psm1 | 18 | 18 | 100 |
| .claude/lib/orchestrator-state/OrchestratorStateFeatureFolderRecord.psm1 | 39 | 39 | 100 |
| .claude/lib/orchestrator-state/OrchestratorStateIssueAdoption.psm1 | 120 | 120 | 100 |
| .claude/lib/orchestrator-state/OrchestratorStateModelReceipts.psm1 | 93 | 93 | 100 |
| .claude/lib/orchestrator-state/OrchestratorStateOwnerDirectiveDecision.psm1 | 67 | 68 | 98.53 |
| .claude/lib/orchestrator-state/OrchestratorStateOwnerDirectives.psm1 | 209 | 209 | 100 |
| .claude/lib/orchestrator-state/OrchestratorStateOwnerDirectiveSelection.psm1 | 110 | 110 | 100 |
| .claude/lib/orchestrator-state/OrchestratorStateReceipts.psm1 | 123 | 123 | 100 |
| .claude/lib/orchestrator-state/OrchestratorStateRemediationAccounting.psm1 | 146 | 146 | 100 |
| .claude/lib/orchestrator-state/OrchestratorStateRoutingContract.psm1 | 114 | 115 | 99.13 |
| .claude/lib/orchestrator-state/OrchestratorStateRoutingMatrix.psm1 | 74 | 74 | 100 |
| .claude/lib/orchestrator-state/OrchestratorStateUnconditional.psm1 | 29 | 29 | 100 |
| .claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1 | 249 | 258 | 96.51 |
| .claude/lib/parallel-admission/ParallelAdmission.psm1 | 142 | 142 | 100 |
| .claude/lib/parallel-admission/ParallelAdmissionJson.psm1 | 55 | 55 | 100 |
| .claude/lib/parallel-admission/ParallelAdmissionPrecedence.psm1 | 179 | 179 | 100 |
| .claude/lib/parallel-admission/ParallelAdmissionPrecedenceGate.psm1 | 42 | 42 | 100 |
| .claude/lib/parallel-drift/Invoke-ParallelDriftDetection.ps1 | 91 | 96 | 94.79 |
| .claude/lib/parallel-drift/ParallelDrift.psm1 | 128 | 128 | 100 |
| .claude/lib/parallel-drift/ParallelDriftAccess.psm1 | 14 | 14 | 100 |
| .claude/lib/parallel-drift/ParallelDriftHalt.psm1 | 67 | 67 | 100 |
| .claude/lib/project-file-merge/ProjectFileMerge.psm1 | 125 | 125 | 100 |
| .claude/lib/project-file-merge/ProjectFileMergeGrammar.psm1 | 122 | 123 | 99.19 |
| .claude/lib/project-file-merge/Resolve-MergeableConflict.ps1 | 56 | 65 | 86.15 |
| .claude/lib/regeneration/Invoke-RegenerationPath.ps1 | 295 | 323 | 91.33 |
| .claude/lib/regeneration/RegenerationClassifier.psm1 | 30 | 30 | 100 |
| .claude/lib/regeneration/RegenerationConfig.psm1 | 98 | 100 | 98 |
| .claude/lib/regeneration/RegenerationDelta.psm1 | 102 | 102 | 100 |
| .claude/lib/requirements/GeneratedDocumentCounters.psm1 | 16 | 16 | 100 |
| .claude/lib/review-verdict/Invoke-ReviewVerdictStatus.ps1 | 46 | 47 | 97.87 |
| .claude/lib/review-verdict/ReviewVerdictEligibility.psm1 | 208 | 208 | 100 |
| .claude/lib/runbook/RunbookCommandVersion.psm1 | 129 | 129 | 100 |
| .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | 80 | 81 | 98.77 |
| .claude/lib/worktree-resolution/EpicScopeReadiness.psm1 | 49 | 50 | 98 |
| .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | 106 | 112 | 94.64 |
| .claude/lib/worktree-resolution/HookTargetWorktree.psm1 | 152 | 153 | 99.35 |
| .claude/lib/worktree-resolution/WorktreeItemResolution.psm1 | 134 | 136 | 98.53 |
| .claude/lib/worktree-resolution/WorktreeResolution.psm1 | 146 | 148 | 98.65 |
| .claude/lib/worktree-resolution/WorktreeRunRecordPath.psm1 | 43 | 43 | 100 |
| .claude/lib/worktree-resolution/WorktreeRunResolution.psm1 | 151 | 151 | 100 |
| .claude/lib/worktree-resolution/WorktreeTargetResolution.psm1 | 106 | 106 | 100 |
| .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.CriticalPath.ps1 | 116 | 116 | 100 |
| .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.CrossEpic.ps1 | 56 | 56 | 100 |
| .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Durations.ps1 | 122 | 124 | 98.39 |
| .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Gather.ps1 | 196 | 197 | 99.49 |
| .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Logic.ps1 | 150 | 150 | 100 |
| .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Metrics.ps1 | 59 | 59 | 100 |
| .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.ps1 | 110 | 114 | 96.49 |
| .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Render.ps1 | 249 | 249 | 100 |
| .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Schedule.ps1 | 210 | 210 | 100 |
| .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Stages.ps1 | 64 | 64 | 100 |
| .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.State.ps1 | 153 | 153 | 100 |
| .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Steps.ps1 | 135 | 137 | 98.54 |
| .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Velocity.ps1 | 109 | 109 | 100 |
| .claude/skills/test-execution-policy/scripts/Invoke-PesterSuite.ps1 | 36 | 38 | 94.74 |
| .claude/skills/test-execution-policy/scripts/Invoke-TestCadence.ps1 | 168 | 195 | 86.15 |
| .claude/skills/test-execution-policy/scripts/Invoke-TestSuite.ps1 | 123 | 131 | 93.89 |
| .claude/skills/test-execution-policy/scripts/TestCadenceCoverage.psm1 | 86 | 86 | 100 |
| .claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1 | 110 | 112 | 98.21 |
| .claude/skills/test-execution-policy/scripts/TestCadenceTier.psm1 | 233 | 281 | 82.92 |
| .codex/hooks/agent-target-worktree.ps1 | 77 | 78 | 98.72 |
| .codex/hooks/authorize-root-epic-invocation.ps1 | 111 | 113 | 98.23 |
| .codex/hooks/check-powershell-test-purity.ps1 | 68 | 68 | 100 |
| .codex/hooks/check-python-test-purity.ps1 | 73 | 73 | 100 |
| .codex/hooks/codex-agent-profile-attestation.ps1 | 87 | 94 | 92.55 |
| .codex/hooks/codex-authority-store.ps1 | 45 | 59 | 76.27 |
| .codex/hooks/codex-epic-child-launch-attestation.ps1 | 65 | 66 | 98.48 |
| .codex/hooks/codex-pretooluse-file-mapping.ps1 | 102 | 103 | 99.03 |
| .codex/hooks/discovery-capability-probe.ps1 | 27 | 28 | 96.43 |
| .codex/hooks/discovery-start-attestation.ps1 | 76 | 76 | 100 |
| .codex/hooks/enforce-batch-budget-route.ps1 | 32 | 34 | 94.12 |
| .codex/hooks/enforce-checkpoint-monotonic.ps1 | 109 | 110 | 99.09 |
| .codex/hooks/enforce-codex-model-routing.ps1 | 80 | 80 | 100 |
| .codex/hooks/enforce-completion-consistency.ps1 | 164 | 164 | 100 |
| .codex/hooks/enforce-completion-helpers.ps1 | 96 | 96 | 100 |
| .codex/hooks/enforce-discovery-artifact-gate.ps1 | 57 | 57 | 100 |
| .codex/hooks/enforce-discovery-planning-gate.ps1 | 50 | 50 | 100 |
| .codex/hooks/enforce-epic-child-worktree-binding.ps1 | 159 | 166 | 95.78 |
| .codex/hooks/enforce-epic-merge-gate-child-ci.ps1 | 164 | 166 | 98.8 |
| .codex/hooks/enforce-epic-merge-gate-command.ps1 | 55 | 55 | 100 |
| .codex/hooks/enforce-epic-merge-gate-direct.ps1 | 217 | 218 | 99.54 |
| .codex/hooks/enforce-epic-merge-gate-regeneration.ps1 | 43 | 44 | 97.73 |
| .codex/hooks/enforce-epic-merge-gate-release.ps1 | 95 | 95 | 100 |
| .codex/hooks/enforce-epic-merge-gate-review.ps1 | 152 | 163 | 93.25 |
| .codex/hooks/enforce-epic-merge-gate.ps1 | 189 | 190 | 99.47 |
| .codex/hooks/enforce-epic-planning-only.ps1 | 165 | 172 | 95.93 |
| .codex/hooks/enforce-epic-root-invocation.ps1 | 58 | 58 | 100 |
| .codex/hooks/enforce-epic-wave-barrier.ps1 | 140 | 146 | 95.89 |
| .codex/hooks/enforce-epic-worktree-removal-gate-planner.ps1 | 42 | 45 | 93.33 |
| .codex/hooks/enforce-epic-worktree-removal-gate.ps1 | 87 | 87 | 100 |
| .codex/hooks/enforce-evidence-locations.ps1 | 49 | 49 | 100 |
| .codex/hooks/enforce-file-size-limit.ps1 | 96 | 96 | 100 |
| .codex/hooks/enforce-orchestration-preimplementation-gate-bookkeeping.ps1 | 85 | 85 | 100 |
| .codex/hooks/enforce-orchestration-preimplementation-gate-classify.ps1 | 101 | 101 | 100 |
| .codex/hooks/enforce-orchestration-preimplementation-gate-cleanup.ps1 | 144 | 157 | 91.72 |
| .codex/hooks/enforce-orchestration-preimplementation-gate-commands.ps1 | 199 | 201 | 99 |
| .codex/hooks/enforce-orchestration-preimplementation-gate-docs.ps1 | 128 | 135 | 94.81 |
| .codex/hooks/enforce-orchestration-preimplementation-gate-epic-resolution.ps1 | 141 | 147 | 95.92 |
| .codex/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1 | 157 | 160 | 98.12 |
| .codex/hooks/enforce-orchestration-preimplementation-gate-helpers.ps1 | 166 | 167 | 99.4 |
| .codex/hooks/enforce-orchestration-preimplementation-gate-modes.ps1 | 135 | 137 | 98.54 |
| .codex/hooks/enforce-orchestration-preimplementation-gate-operands.ps1 | 154 | 154 | 100 |
| .codex/hooks/enforce-orchestration-preimplementation-gate-release.ps1 | 32 | 32 | 100 |
| .codex/hooks/enforce-orchestration-preimplementation-gate-targets.ps1 | 167 | 168 | 99.4 |
| .codex/hooks/enforce-orchestration-preimplementation-gate.ps1 | 186 | 186 | 100 |
| .codex/hooks/enforce-powershell-batch-budget.ps1 | 114 | 119 | 95.8 |
| .codex/hooks/enforce-promotion-mcp-only.ps1 | 71 | 71 | 100 |
| .codex/hooks/enforce-python-batch-budget.ps1 | 114 | 119 | 95.8 |
| .codex/hooks/enforce-test-execution-policy.ps1 | 135 | 137 | 98.54 |
| .codex/hooks/enforce-worktree-poetry-venv.ps1 | 38 | 38 | 100 |
| .codex/hooks/epic-wave-barrier-early-start.ps1 | 30 | 30 | 100 |
| .codex/hooks/feature-folder-resolution.ps1 | 118 | 119 | 99.16 |
| .codex/hooks/feature-review-coverage-target.ps1 | 83 | 84 | 98.81 |
| .codex/hooks/feature-review-coverage-thresholds.ps1 | 22 | 22 | 100 |
| .codex/hooks/file-size-policy.ps1 | 102 | 102 | 100 |
| .codex/hooks/hook-cleanup-context.ps1 | 96 | 98 | 97.96 |
| .codex/hooks/hook-command-heredoc.ps1 | 44 | 44 | 100 |
| .codex/hooks/hook-command-invocation-operands.ps1 | 40 | 40 | 100 |
| .codex/hooks/hook-command-invocation.ps1 | 154 | 154 | 100 |
| .codex/hooks/hook-command-payload-powershell.ps1 | 73 | 73 | 100 |
| .codex/hooks/hook-command-payload.ps1 | 198 | 198 | 100 |
| .codex/hooks/hook-command-scanner.ps1 | 160 | 160 | 100 |
| .codex/hooks/hook-dependency-guard.ps1 | 19 | 19 | 100 |
| .codex/hooks/hook-dispatch.ps1 | 144 | 155 | 92.9 |
| .codex/hooks/hook-docs-estate-context.ps1 | 58 | 58 | 100 |
| .codex/hooks/hook-docs-only-diff.ps1 | 128 | 131 | 97.71 |
| .codex/hooks/hook-epic-fan-in.ps1 | 143 | 143 | 100 |
| .codex/hooks/hook-epic-regeneration.ps1 | 89 | 91 | 97.8 |
| .codex/hooks/hook-planner-worktree-removal.ps1 | 132 | 132 | 100 |
| .codex/hooks/hook-release-allowance-context.ps1 | 171 | 171 | 100 |
| .codex/hooks/hook-release-pull-request-context.ps1 | 26 | 27 | 96.3 |
| .codex/hooks/hook-target-worktree.ps1 | 149 | 150 | 99.33 |
| .codex/hooks/invoke-pretooluse-dispatch.ps1 | 40 | 40 | 100 |
| .codex/hooks/record-subagent-routing-attestation.ps1 | 201 | 216 | 93.06 |
| .codex/hooks/subagentstop-envelope.ps1 | 58 | 60 | 96.67 |
| .codex/hooks/test-execution-command-form.ps1 | 267 | 276 | 96.74 |
| .codex/hooks/test-execution-lock-decision.ps1 | 44 | 44 | 100 |
| .codex/hooks/test-execution-lock.ps1 | 44 | 46 | 95.65 |
| .codex/hooks/test-execution-policy.ps1 | 173 | 173 | 100 |
| .codex/hooks/validate-bash.ps1 | 82 | 82 | 100 |
| .codex/hooks/validate-codex-subagent-routing.ps1 | 74 | 74 | 100 |
| .codex/hooks/validate-discovery-agent-output.ps1 | 56 | 56 | 100 |
| .codex/hooks/validate-feature-review-coverage-freshness.ps1 | 78 | 79 | 98.73 |
| .codex/hooks/validate-feature-review-coverage.ps1 | 185 | 185 | 100 |
| .codex/hooks/validate-pr-author-output.ps1 | 41 | 41 | 100 |
| .codex/hooks/worktree-poetry-venv-policy.ps1 | 117 | 117 | 100 |
| .codex/scripts/codex-routing-cli-common.ps1 | 117 | 117 | 100 |
| .codex/scripts/epic-child-launch-contract.ps1 | 222 | 236 | 94.07 |
| .codex/scripts/epic-child-launch-runtime.ps1 | 221 | 236 | 93.64 |
| .codex/scripts/epic-child-persistence-runtime.ps1 | 29 | 51 | 56.86 |
| .codex/scripts/epic-child-sandbox-preflight.ps1 | 26 | 34 | 76.47 |
| .codex/scripts/launch-epic-child-wave.ps1 | 97 | 293 | 33.11 |
| .codex/scripts/post-codex-worktree-session.ps1 | 0 | 87 | 0 |
| .codex/scripts/Resolve-CodexDeployment.ps1 | 31 | 31 | 100 |
| .codex/scripts/Resolve-CodexTopology.ps1 | 46 | 46 | 100 |
| .codex/scripts/resume-epic-child.ps1 | 38 | 181 | 20.99 |
| .github/hooks/discovery-agent-start.ps1 | 34 | 34 | 100 |
| .github/hooks/discovery-agent-stop.ps1 | 39 | 39 | 100 |
| .github/hooks/discovery-capability-probe.ps1 | 27 | 28 | 96.43 |
| .github/hooks/discovery-planning.ps1 | 25 | 25 | 100 |
| .github/hooks/discovery-pre-tool.ps1 | 30 | 30 | 100 |
| scripts/ci/CiChangeScope.psm1 | 132 | 141 | 93.62 |
| scripts/ci/CiRequiredGate.psm1 | 90 | 90 | 100 |
| scripts/ci/FileSizeBaseline.psm1 | 54 | 54 | 100 |
| scripts/ci/HarnessSelfTest.psm1 | 85 | 85 | 100 |
| scripts/ci/Invoke-CiChangeScope.ps1 | 103 | 113 | 91.15 |
| scripts/ci/Invoke-CiRequiredGate.ps1 | 27 | 30 | 90 |
| scripts/ci/Invoke-HarnessSelfTest.ps1 | 44 | 48 | 91.67 |
| scripts/ci/Invoke-NpmAuditGate.ps1 | 50 | 55 | 90.91 |
| scripts/ci/New-FileSizeBaseline.ps1 | 32 | 32 | 100 |
| scripts/ci/NpmAuditGate.psm1 | 161 | 161 | 100 |
| scripts/ci/PushDownPrivacyScan.psm1 | 178 | 178 | 100 |
| scripts/ci/Select-PythonTestShard.ps1 | 62 | 69 | 89.86 |
| scripts/ci/Set-CiRequiredChecks.ps1 | 61 | 62 | 98.39 |
| scripts/ci/Wait-PinnedMcpServerVersion.ps1 | 51 | 55 | 92.73 |
| scripts/dev-tools/activate.ps1 | 52 | 54 | 96.3 |
| scripts/dev-tools/bootstrap-host.ps1 | 8 | 8 | 100 |
| scripts/dev-tools/DrmCopilotPromptSupport.ps1 | 35 | 40 | 87.5 |
| scripts/dev-tools/Enter-DrmCopilotShell.ps1 | 0 | 6 | 0 |
| scripts/dev-tools/format-powershell.ps1 | 0 | 5 | 0 |
| scripts/dev-tools/Get-EpicProgressReport.ps1 | 5 | 5 | 100 |
| scripts/dev-tools/Get-StageTimingReport.ps1 | 11 | 11 | 100 |
| scripts/dev-tools/HookProcessCost.psm1 | 176 | 177 | 99.44 |
| scripts/dev-tools/HostBootstrap.psm1 | 191 | 191 | 100 |
| scripts/dev-tools/HostBootstrapWorkspace.psm1 | 66 | 66 | 100 |
| scripts/dev-tools/HostTooling.psm1 | 40 | 42 | 95.24 |
| scripts/dev-tools/HostVerification.psm1 | 153 | 153 | 100 |
| scripts/dev-tools/Invoke-FullRelease.ps1 | 95 | 104 | 91.35 |
| scripts/dev-tools/Invoke-FullReleaseFlow.CheckHelpers.ps1 | 30 | 30 | 100 |
| scripts/dev-tools/Invoke-FullReleaseFlow.MergeWait.ps1 | 23 | 23 | 100 |
| scripts/dev-tools/Invoke-FullReleaseFlow.ps1 | 134 | 142 | 94.37 |
| scripts/dev-tools/Invoke-MarketplacePublish.ps1 | 56 | 62 | 90.32 |
| scripts/dev-tools/Invoke-ReleaseReconciliation.ps1 | 39 | 43 | 90.7 |
| scripts/dev-tools/Invoke-ReleaseTagPush.ps1 | 105 | 107 | 98.13 |
| scripts/dev-tools/Invoke-ReleaseVerification.ps1 | 32 | 32 | 100 |
| scripts/dev-tools/link-feature-docs.ps1 | 42 | 46 | 91.3 |
| scripts/dev-tools/link-parent-child.ps1 | 93 | 100 | 93 |
| scripts/dev-tools/load-openai-key.ps1 | 0 | 16 | 0 |
| scripts/dev-tools/Measure-HookProcessCost.ps1 | 14 | 44 | 31.82 |
| scripts/dev-tools/new-claude-worktree-session.ps1 | 46 | 75 | 61.33 |
| scripts/dev-tools/new-potential-entry.ps1 | 87 | 93 | 93.55 |
| scripts/dev-tools/ProcessReductionChain.psm1 | 254 | 254 | 100 |
| scripts/dev-tools/ProcessReductionLedger.psm1 | 195 | 195 | 100 |
| scripts/dev-tools/publish-sideloaded-extension.ps1 | 30 | 32 | 93.75 |
| scripts/dev-tools/run-actionlint.ps1 | 4 | 50 | 8 |
| scripts/dev-tools/run-pester.ps1 | 0 | 5 | 0 |
| scripts/dev-tools/run-poshqc-suite.ps1 | 51 | 56 | 91.07 |
| scripts/dev-tools/run-psscriptanalyzer.ps1 | 0 | 5 | 0 |
| scripts/dev-tools/SideloadedExtensionPublish.psm1 | 137 | 140 | 97.86 |
| scripts/dev-tools/StageTiming.psm1 | 168 | 168 | 100 |
| scripts/dev-tools/Test-DiscoveryHostCapability.ps1 | 20 | 21 | 95.24 |
| scripts/dev-tools/tree.ps1 | 11 | 19 | 57.89 |
| scripts/dev-tools/verify-host.ps1 | 8 | 8 | 100 |
| scripts/dev-tools/vscode-cli.helpers.ps1 | 10 | 27 | 37.04 |
| scripts/harness-generation/HarnessAgentGeneration.psm1 | 115 | 115 | 100 |
| scripts/harness-generation/HarnessGeneration.psm1 | 140 | 140 | 100 |
| scripts/harness-generation/HarnessInstructions.psm1 | 64 | 64 | 100 |
| scripts/harness-generation/HarnessMcpConfig.psm1 | 100 | 100 | 100 |
| scripts/harness-generation/HarnessRuleGeneration.psm1 | 93 | 93 | 100 |
| scripts/harness-generation/HarnessSkillMirror.psm1 | 67 | 67 | 100 |
| scripts/harness-generation/Invoke-HarnessGeneration.ps1 | 13 | 15 | 86.67 |
| scripts/harness/HarnessHookParity.psm1 | 43 | 43 | 100 |
| scripts/harness/HarnessInventory.psm1 | 220 | 220 | 100 |
| scripts/harness/HarnessParityMatrix.psm1 | 133 | 134 | 99.25 |
| scripts/harness/HarnessSkillContract.psm1 | 66 | 66 | 100 |
| scripts/powershell/PoshQC/convert-poshqc-coverage.ps1 | 0 | 16 | 0 |
| scripts/powershell/PoshQC/PoshQC.Analyzer.psm1 | 77 | 91 | 84.62 |
| scripts/powershell/PoshQC/PoshQC.Coverage.psm1 | 112 | 118 | 94.92 |
| scripts/powershell/PoshQC/PoshQC.CoverageMerge.psm1 | 72 | 72 | 100 |
| scripts/powershell/PoshQC/PoshQC.FileDiscovery.psm1 | 40 | 49 | 81.63 |
| scripts/powershell/PoshQC/PoshQC.LeakAllowlist.psm1 | 86 | 90 | 95.56 |
| scripts/powershell/PoshQC/PoshQC.LeakScan.psm1 | 221 | 225 | 98.22 |
| scripts/powershell/PoshQC/PoshQC.Parallel.psm1 | 173 | 177 | 97.74 |
| scripts/powershell/PoshQC/PoshQC.psm1 | 54 | 61 | 88.52 |
| scripts/powershell/PoshQC/PoshQC.ScanConfig.psm1 | 42 | 46 | 91.3 |
| scripts/powershell/PoshQC/PoshQC.Shard.psm1 | 138 | 138 | 100 |
| scripts/powershell/PoshQC/PoshQC.Testing.psm1 | 215 | 228 | 94.3 |
| scripts/powershell/PoshQC/PoshQC.VendoredCoverage.psm1 | 109 | 110 | 99.09 |
| scripts/powershell/Publish-DrmHarnessExtension.ps1 | 109 | 116 | 93.97 |
| scripts/product-rename/Invoke-ProductRename.ps1 | 152 | 157 | 96.82 |
| scripts/product-rename/Invoke-ProductRenameGuard.ps1 | 63 | 64 | 98.44 |
| scripts/product-rename/ProductRename.Mapping.psm1 | 199 | 199 | 100 |
| scripts/product-rename/ProductRename.Report.psm1 | 128 | 129 | 99.22 |
| scripts/product-rename/ProductRename.Surface.psm1 | 286 | 286 | 100 |
