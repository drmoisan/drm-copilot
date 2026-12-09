# Integration CI Acceptance Check-Off (#1257)

Timestamp: 2026-12-09T14-54
Command: gh run view 48219551489 --json headSha,event,status,conclusion,jobs
EXIT_CODE: 0
Output Summary: The CI run 48219551489 on the integration pull request #1282 ran on head 1a75e7c69796510067f2365177933ec3cfdb8791 as a pull_request run, completed with conclusion success: 38 jobs succeeded, 2 .NET matrix cells were skipped by the workflow design, and no job failed. Pull request #1282 merged into main as 18eda70ab04f04b1ec36211e0009ce387048980d with that head as its second parent.

Head: 1a75e7c69796510067f2365177933ec3cfdb8791

## Criteria checked off against this run

| Criterion | Source | Evidence |
| --- | --- | --- |
| S16: Every test suite that reads residual content passes in the final QA run ... Full CI on the integration PR, including the Linux-only and case-sensitive-path checks, is pending integration CI. | spec.md | Local part: local-qc-gate.2026-12-09T03-07.md (EXIT_CODE 0 at the reviewed head). Integration CI part: run 48219551489 success, including the PowerShell QC shards, the Linux hook suites, the Python coverage shards, both drm-harness Extension Tests jobs (ubuntu-latest and windows-latest), and the Shell Coverage (Bats + kcov) job. |
| U9: Every test suite that reads residual content passes in the final QA run (parallel runs only); full CI on the integration PR is pending integration CI. | user-story.md | Same as S16. |

## Deferred review findings

- CR-6 (green run for ci.yml and _drm-harness-extension-tests.yml): verified by run 48219551489; the drm-harness Extension Tests jobs on ubuntu-latest and windows-latest succeeded.
- CR-7 (Linux-only shell coverage, Bats + kcov): verified by run 48219551489; the Shell Coverage (Bats + kcov) job succeeded.

## Not checked off

- S15 stays unchecked. It is PARTIAL for a reason that CI does not change: the enforcement markers were committed after a run that still reported one file (local-qc-gate.2026-12-09T03-07.md).
