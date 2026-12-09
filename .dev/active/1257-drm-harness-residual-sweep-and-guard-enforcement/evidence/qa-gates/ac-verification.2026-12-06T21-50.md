# Acceptance Criteria Verification [P4-T5]

Timestamp: 2026-12-06T21-50
Command: review of the plan's evidence files against spec.md `## Acceptance Criteria` (16 items) and user-story.md `## Acceptance Criteria` (9 items); check-off edits change only `- [ ]` to `- [x]`
EXIT_CODE: 0
Output Summary: spec.md: 14 of 16 checked off, 2 unchecked. user-story.md: 7 of 9 checked off, 2 unchecked. The unchecked items are the whole-tree zero-change run (F-1257-3: the release-owned, marker-excluded extensions/drm-harness/CHANGELOG.md keeps 10 historical old-name occurrences) and the all-suites-pass item (F-1257-2: two ProcessReductionChain ledger cases; plus integration PR CI, pending integration CI under `child_ci: integration_only`).

## spec.md

| # | Criterion (short) | Status | Evidence |
| --- | --- | --- | --- |
| 1 | Whole-tree dry-run report recorded before the apply, listing every file and path rename | PASS (checked) | evidence/other/rename-dry-run.2026-12-06T20-44.md (116 files, 4 renames); one row's occurrence count is undercounted by the tool report (F-1257-1), the file itself is listed |
| 2 | Report lists each .dev/active folder with run-time issue state and decision; unresolved or failed lookup excluded | PASS (checked) | rename-dry-run.2026-12-06T20-44.md `## .dev/active Folders` (125 rows = 125 directories; 5 unresolved excluded); halt-check.2026-12-06T20-49.md condition 4 |
| 3 | Precondition check passes before the apply | PASS (checked) | evidence/other/halt-check.2026-12-06T20-49.md (OUTCOME PASS, conditions 1-7) |
| 4 | Apply with -Surface residual produces the sweep diff with git mv renames, no hand change | PASS (checked) | evidence/other/apply-run.2026-12-06T20-56.md (116 rows: 112 M, 4 R, all in the dry run) |
| 5 | Open-issue folders rewritten; closed folders and finished-work records unchanged; no issue body edit, no gh write verb | PASS (checked) | apply-run.2026-12-06T20-56.md (1069 and 1082 rewritten); evidence/regression-testing/exclusion-invariants.2026-12-06T21-04.md |
| 6 | Epic records, children folders, potentials, evidence, runbook unchanged against the merge base | PASS (checked) | exclusion-invariants.2026-12-06T21-04.md |
| 7 | No rewrite of an X-1 identifier or the slug | PASS (checked) | halt-check.2026-12-06T20-49.md condition 3; exclusion-invariants.2026-12-06T21-04.md X-1 count table (all equal) |
| 8 | No old extension folder path form outside exclusions before the apply | PASS (checked) | rename-dry-run-extension-reference.2026-12-06T20-44.md (`## Cross-Surface References` None.); halt-check condition 5 |
| 9 | X-6 set renamed together; workflow tests pass | PASS (checked) | evidence/regression-testing/brief-parity.2026-12-06T21-05.md; phase-gate.P2.2026-12-06T21-17.md (tests/scripts/workflows passed) |
| 10 | Brief CI section updated in every byte-identical copy; byte identity passes | PASS (checked) | brief-parity.2026-12-06T21-05.md (already rewritten by #1252; four copies identical; test_brief_copies_are_byte_identical passed) |
| 11 | Discovery resources regenerated when schemas/discovery or templates change; check mode passes | PASS (checked) | evidence/regression-testing/generation-checks.2026-12-06T21-02.md (no change in those paths; check mode exit 0) |
| 12 | Invoke-HarnessGeneration.ps1 -Check reports no drift | PASS (checked) | generation-checks.2026-12-06T21-02.md; phase-gate.P2 and phase-gate.P3 |
| 13 | Renamed test files keep consistent keys; file-size, shard-weight, leak suites pass | PASS (checked) | apply-run.2026-12-06T20-56.md (config/poshqc-shard-weights.json rewritten by the tool); phase-gate.P2.2026-12-06T21-17.md (FileSizePolicy.RepoGate, PoshQC.ShardWeights, PoshQC.LeakAllowlist, PoshQC.LeakScan passed; leak scan 0 failures) |
| 14 | Whole-tree dry run after the apply reports no remaining changes | NOT MET (unchecked) | evidence/regression-testing/zero-change-run.2026-12-06T21-18.md and zero-change-assessment.2026-12-06T21-18.md: 1 file, 10 occurrences in the release-owned extensions/drm-harness/CHANGELOG.md (F-1257-3) |
| 15 | Residual then full marker added after the no-change run; guard PASS with full=true locally; guard CI pending | PASS (checked) | evidence/other/marker-commit.2026-12-06T21-20.md; evidence/regression-testing/guard-full-enforcement.2026-12-06T21-20.md; guard CI pending integration CI |
| 16 | Every test suite that reads residual content passes in the final QA run; integration PR CI pending | NOT MET (unchecked) | final-gate-pytest.2026-12-06T21-49.md (0 failed) and final-gate-jest.2026-12-06T21-49.md (0 failed) pass; final-gate-pester.2026-12-06T21-49.md has 2 failures (F-1257-2); integration PR CI pending |

## user-story.md

| # | Criterion (short) | Status | Evidence |
| --- | --- | --- | --- |
| 1 | Dry-run report lists each .dev/active folder with state and decision | PASS (checked) | rename-dry-run.2026-12-06T20-44.md |
| 2 | Open folders rewritten; finished records, epic records, evidence, runbook unchanged; no issue body edit | PASS (checked) | apply-run.2026-12-06T20-56.md; exclusion-invariants.2026-12-06T21-04.md |
| 3 | Run halts before the apply on missing X-2 rows, X-1 spans, or exclusions, or an X-1 occurrence | PASS (checked) | halt-check.2026-12-06T20-49.md evaluated each halt condition before the apply (all passed, so no halt was required) |
| 4 | No X-1 rewrite and no slug rewrite | PASS (checked) | halt-check condition 3; exclusion-invariants X-1 table |
| 5 | Old extension folder path forms already rewritten (X-3) | PASS (checked) | rename-dry-run-extension-reference.2026-12-06T20-44.md |
| 6 | X-6 set renamed together; brief updated in every copy | PASS (checked) | brief-parity.2026-12-06T21-05.md |
| 7 | Discovery check mode passes; generator -Check no drift | PASS (checked) | generation-checks.2026-12-06T21-02.md |
| 8 | Whole-tree run after the apply reports no remaining changes; guard passes locally | NOT MET (unchecked) | zero-change-assessment.2026-12-06T21-18.md (F-1257-3); the guard part passes (guard-full-enforcement.2026-12-06T21-20.md) |
| 9 | Every suite that reads residual content passes in the final QA run; integration PR CI pending | NOT MET (unchecked) | final-gate-pester.2026-12-06T21-49.md (2 failures, F-1257-2); integration PR CI pending |

### Acceptance Criteria Status
- Source: .dev/active/1257-drm-harness-residual-sweep-and-guard-enforcement/spec.md, .dev/active/1257-drm-harness-residual-sweep-and-guard-enforcement/user-story.md
- Total AC items: 25 (spec 16, user story 9)
- Checked off (delivered): 21 (spec 14, user story 7)
- Remaining (unchecked): 4
- Items remaining: spec "A whole-tree tool dry run after the apply reports no remaining changes."; spec "Every test suite that reads residual content passes in the final QA run ..."; user story "A whole-tree tool run after the apply reports no remaining changes, and the guard in full-enforcement mode passes locally; ..."; user story "Every test suite that reads residual content passes in the final QA run (parallel runs only); ..."
