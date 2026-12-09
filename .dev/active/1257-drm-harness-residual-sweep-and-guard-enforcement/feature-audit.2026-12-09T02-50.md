# Feature Audit: drm-harness residual sweep and guard enforcement (#1257), re-audit after remediation cycle 1

**Audit Date:** 2026-12-09 (UTC)
**Work Mode:** full-feature (spec.md and user-story.md)

## Scope and Baseline

- Base branch: `epic/drm-harness-rename-integration`; merge base `06332e613e1d90897fd2a067253747cfbc2a1348`.
- Head: `5f9e6b6ed370954ffbb2e2ebe3678f921972232e`. Scope is the full branch diff.
- Epic #1249 child, fast mode, `child_ci: integration_only`.

## Acceptance Criteria Inventory

spec.md has 16 criteria (S1 to S16) and user-story.md has 9 (U1 to U9), numbered in file order. At review start 15 and 8 were checked.

## Acceptance Criteria Evaluation

"Carried" means the previous audit verified the row and cycle 1 did not change what it rests on.

| ID | Criterion (short) | Verdict | Evidence |
|----|-------------------|---------|----------|
| S1 | Dry-run report recorded before the apply | PASS | carried; rename-dry-run.2026-12-06T20-44.md. One count in it was understated by the CR-4 defect, since fixed |
| S2 | Report lists each .dev/active folder and decision | PASS | carried; same report |
| S3 | Precondition check passes before the apply | PASS | carried; halt-check.2026-12-06T20-49.md |
| S4 | Apply produces the sweep; no hand change | PASS | carried; commit 2b5f0cf4f. The later hand edits to swept files are fixes for the first review's findings and the CR-2 coordinator decision |
| S5 | Open folders rewritten; finished records unchanged | PASS | carried; no changed path under completed, archive, or promoted |
| S6 | Epic records, evidence, and runbook unchanged | PASS | carried; the only evidence changes are this item's added files |
| S7 | No X-1 or slug rewrite | PASS | carried; frozen identifiers are still present in config/ at head |
| S8 | No old extension folder path form before the apply | PASS | carried; rename-dry-run-extension-reference.2026-12-06T20-44.md |
| S9 | X-6 set renamed together; workflow tests pass | PASS | diff read at head; full Pester run. The CI run of these workflows is CR-6, UNVERIFIED |
| S10 | Execution-environment brief updated in every copy | PASS | carried; brief-parity.2026-12-06T21-05.md |
| S11 | Discovery resources match their sources | PASS | carried; generation-checks.2026-12-06T21-02.md |
| S12 | Harness generator reports no drift | PASS | remediation-gate.2026-12-09T02-18.md |
| S13 | Renamed test files keep consistent keys | PASS | both changed shard-weight keys name existing files; full Pester run |
| S14 | Dry run after the apply reports no changes | PASS | zero-change-run.2026-12-09T02-18.md; repeated by the reviewer at head |
| S15 | Markers added only after the no-change run; guard passes | PARTIAL | The guard passes with full=true at head. The markers were committed after a run that still reported 1 file, so the order was not followed |
| S16 | Residual-reading suites pass; integration CI pending | UNVERIFIED | All four local suites pass (final-gate-cycle1.2026-12-09T02-42.md). Integration CI has not run |
| U1 | Report lists folders, states, and decisions | PASS | as S2 |
| U2 | Open folders rewritten; finished records unchanged | PASS | as S5 and S6 |
| U3 | Run halts before the apply on a defect | PASS | as S3; no halt condition was present |
| U4 | No X-1 or slug rewrite | PASS | as S7 |
| U5 | Old extension folder path forms already rewritten | PASS | as S8 |
| U6 | X-6 set renamed together; brief updated | PASS | as S9 and S10 |
| U7 | Discovery check passes; generator reports no drift | PASS | as S11 and S12 |
| U8 | Dry run reports no changes; guard passes locally | PASS | as S14; reviewer guard run. The guard CI result is pending |
| U9 | Residual-reading suites pass; integration CI pending | UNVERIFIED | as S16 |

S15 is treated as non-blocking, which is a reviewer judgment: the workflow skill normally asks for remediation on a PARTIAL criterion. No later commit can change the order in which the markers were first added, and the state that the order was meant to protect holds at the head.

## Summary

22 PASS, 1 PARTIAL (S15), 2 UNVERIFIED (S16, U9), 0 FAIL. Verdict: PASS for the child, with CR-6 and CR-7 UNVERIFIED and due on the integration pull request.

### Acceptance Criteria Status
- Source: spec.md, user-story.md
- Total AC items: 25
- Checked off in the source files: 23 (spec 15, user story 8); this includes S15, which is graded PARTIAL
- Remaining (unchecked): 2
- Items remaining: S16 and U9, "Every test suite that reads residual content passes in the final QA run ..."

## Acceptance Criteria Check-off

No checkbox was changed. Every PASS item was already checked. S16 and U9 stay unchecked until integration CI is green. S15 was checked by the executor and kept by the previous review; this review leaves the box as found and records the deviation here.
