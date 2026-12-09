# Local Final QC, Cycle 1 - Issue #1257 [P2-T5]

Timestamp: 2026-12-09T02-23
Command: evaluation of the two P2-T5 conditions against remediation-gate.2026-12-09T02-18.md, final-gate-pester.2026-12-06T21-49.md, final-gate-pytest.2026-12-06T21-49.md, and final-gate-jest.2026-12-06T21-49.md; git status --porcelain listed nothing at Head
EXIT_CODE: 0
Head: 9db4377606dc9b5df94fe4773be7f29076c39dbf
Output Summary: Both P2-T5 conditions hold. (1) The latest remediation gate passed on 5ecd533279add96a07e7f07745b05402cdd0728e; since that commit only files in this feature folder changed. (2) The final pytest and Jest gates have 0 failures, and the only 2 failures of the final Pester gate, PRC-LEDGER-CHAIN-HOLDS and PRC-LEDGER-SUBCHAIN-HOLDS, pass in that remediation gate. Per-file line coverage: ProductRename.Mapping.psm1 199/199 (100%), Enter-DrmHarnessShell.ps1 9/9 (100%).

| Gate | Exit code | Result |
| --- | --- | --- |
| Remediation gate (targeted) | 0 | Static stages 0 findings; Pester 1137 tests, 0 failures; pytest 37 passed; no generator drift |
| Final Pester (full, 2026-12-06) | 1 | 33983 passed, 2 failed, 18 skipped; 97.04% line coverage; both failures pass in the remediation gate |
| Final pytest (full, 2026-12-06) | 0 | 17146 passed, 0 failed, 6 skipped; line 98.03%, branch 95.52% |
| Final Jest extension (full, 2026-12-06) | 0 | 7375 passed, 0 failed; lines 97.73%, branches 95.25% |

Limits of this result:
- The full suites ran before the cycle 1 fixes and were not repeated, because remediation runs targeted selections. The result is therefore composed from two runs; no single full Pester run has passed.
- Dependency-cruiser is not configured in this repository and was not run (D-RC1-1).
- CR-6 and CR-7 are UNVERIFIED, pending integration CI (coordinator-decision-cr6-cr7.2026-12-07T16-39.md). EXIT_CODE 0 does not cover them.
- 23 of 25 acceptance criteria are checked; S16 and U9 stay open, so P2-T3 is not complete (ac-verification.2026-12-09T02-21.md).
