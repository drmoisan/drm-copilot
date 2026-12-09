# Acceptance Criteria Verification, Cycle 1 [P2-T3]

Timestamp: 2026-12-09T02-21
Command: review of the cycle 1 evidence against spec.md `## Acceptance Criteria` (16 items) and user-story.md `## Acceptance Criteria` (9 items); the check-off edits change only `- [ ]` to `- [x]`
EXIT_CODE: 1
Output Summary: 23 of 25 criteria are checked: spec 15 of 16, user story 8 of 9. This run checks S14 and U8. S16 and U9 stay unchecked, so the P2-T3 acceptance ("the four criteria are checked") is not met and the task stays open. EXIT_CODE 1 records that, not a command failure.

## Why S16 and U9 stay unchecked

The plan tells P2-T3 to check all four criteria. The later coordinator instruction says that CR-6 and CR-7 are UNVERIFIED, pending integration CI, and that their acceptance criteria stay unchecked (coordinator-decision-cr6-cr7.2026-12-07T16-39.md, committed in 7c20c8158). S16 and U9 are the criteria that carry full integration CI, and S16 also names the Linux-only checks, so the later instruction is applied to them. The decision record does not name criteria by number; this mapping is the executor's reading. The deferral covers CR-6 and CR-7 only and is not used for any other row.

Local part of both criteria, for information: the final pytest and Jest gates have 0 failures. The final Pester gate has 2 failures, PRC-LEDGER-CHAIN-HOLDS and PRC-LEDGER-SUBCHAIN-HOLDS, and both pass in remediation-gate.2026-12-09T02-18.md. No single full Pester run has passed, because this cycle runs targeted selections only.

## Findings of the review

| Finding | Status | Evidence |
| --- | --- | --- |
| CR-1 ledger replay | closed | remediation-gate.2026-12-09T02-18.md |
| CR-2 Enter-DrmHarnessShell.ps1 coverage | closed, 9 of 9 lines | remediation-gate.2026-12-09T02-18.md |
| CR-3 zero-change boundary | closed | zero-change-assessment.2026-12-09T02-20.md |
| CR-4 report undercount | closed | fail-before.P1-T2.2026-12-07T16-51.md; remediation-gate.2026-12-09T02-18.md |
| CR-5 Codespaces workspace path | closed | task-check.P1-T5.2026-12-07T17-02.md; remediation-gate.2026-12-09T02-18.md |
| CR-6 green run of the modified workflows | UNVERIFIED, pending integration CI | coordinator-decision-cr6-cr7.2026-12-07T16-39.md; pending-integration.2026-12-07T17-03.md |
| CR-7 shell coverage (Bats + kcov) | UNVERIFIED, pending integration CI | coordinator-decision-cr6-cr7.2026-12-07T16-39.md; pending-integration.2026-12-07T17-03.md |

## spec.md

Rows marked "carried" were verified in ac-verification.2026-12-06T21-50.md, which lists their evidence, and are not affected by this cycle's changes.

| # | Criterion (short) | Status | Evidence |
| --- | --- | --- | --- |
| S1 | Whole-tree dry-run report before the apply | PASS (checked) | carried; rename-dry-run.2026-12-06T20-44.md |
| S2 | Report lists each .dev/active folder with state and decision | PASS (checked) | carried; the new zero-change-run.2026-12-09T02-18.md shows the same form |
| S3 | Precondition check passes before the apply | PASS (checked) | carried; halt-check.2026-12-06T20-49.md |
| S4 | Apply with -Surface residual, no hand change | PASS (checked) | carried; apply-run.2026-12-06T20-56.md. The later hand edits are the review fixes that the remediation plan and the coordinator decision name |
| S5 | Open folders rewritten, finished records unchanged | PASS (checked) | carried; exclusion-invariants.2026-12-06T21-04.md |
| S6 | Epic records, evidence, runbook unchanged | PASS (checked) | carried; exclusion-invariants.2026-12-06T21-04.md |
| S7 | No X-1 or slug rewrite | PASS (checked) | carried; exclusion-invariants.2026-12-06T21-04.md |
| S8 | No old extension folder path form before the apply | PASS (checked) | carried; rename-dry-run-extension-reference.2026-12-06T20-44.md |
| S9 | X-6 set renamed together, workflow tests pass | PASS (checked) | carried; brief-parity.2026-12-06T21-05.md. The green CI run of these workflows is CR-6, UNVERIFIED |
| S10 | Brief CI section updated in every copy | PASS (checked) | carried; brief-parity.2026-12-06T21-05.md |
| S11 | Discovery resources match their sources | PASS (checked) | carried; generation-checks.2026-12-06T21-02.md |
| S12 | Harness generator reports no drift | PASS (checked) | remediation-gate.2026-12-09T02-18.md |
| S13 | Renamed test files keep consistent keys | PASS (checked) | carried; phase-gate.P2.2026-12-06T21-17.md |
| S14 | Whole-tree dry run after the apply reports no remaining changes | PASS (checked in this run) | zero-change-run.2026-12-09T02-18.md; zero-change-assessment.2026-12-09T02-20.md |
| S15 | Markers added only after the no-change run; guard passes with full=true | PARTIAL (checked earlier, left as is) | The end state holds: zero-change-assessment.2026-12-09T02-20.md and guard-full-enforcement.2026-12-09T02-20.md. The order does not: the markers were added on 2026-12-06 after a run that still reported the changelog (1 file, 10 occurrences). Guard CI is pending integration CI |
| S16 | Every suite that reads residual content passes in the final QA run; integration CI pending | UNVERIFIED (unchecked) | see above |

## user-story.md

| # | Criterion (short) | Status | Evidence |
| --- | --- | --- | --- |
| U1 | Dry-run report lists folders with state and decision | PASS (checked) | carried; as S2 |
| U2 | Open folders rewritten, finished records unchanged | PASS (checked) | carried; as S5 and S6 |
| U3 | Run halts before the apply on a missing precondition | PASS (checked) | carried; halt-check.2026-12-06T20-49.md |
| U4 | No X-1 or slug rewrite | PASS (checked) | carried; as S7 |
| U5 | Old extension folder path forms already rewritten | PASS (checked) | carried; as S8 |
| U6 | X-6 set renamed together, brief updated | PASS (checked) | carried; as S9 and S10 |
| U7 | Discovery check passes, generator reports no drift | PASS (checked) | carried for discovery; remediation-gate.2026-12-09T02-18.md for the generator |
| U8 | Whole-tree run reports no remaining changes; guard passes locally | PASS (checked in this run) | zero-change-assessment.2026-12-09T02-20.md; guard-full-enforcement.2026-12-09T02-20.md. Guard CI is pending integration CI, as the criterion states |
| U9 | Every suite that reads residual content passes in the final QA run; integration CI pending | UNVERIFIED (unchecked) | see above |

### Acceptance Criteria Status
- Source: spec.md, user-story.md
- Total AC items: 25 (spec 16, user story 9)
- Checked off (delivered): 23 (spec 15, user story 8)
- Remaining (unchecked): 2
- Items remaining: S16 "Every test suite that reads residual content passes in the final QA run: ..." and U9 "Every test suite that reads residual content passes in the final QA run (parallel runs only); ..."
