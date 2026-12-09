# Local QC Gate (#1257)

Timestamp: 2026-12-09T03-07
Head: 5f9e6b6ed370954ffbb2e2ebe3678f921972232e
Command: the commands in the table, all run on the Head commit between 2026-12-09T02-43 and 2026-12-09T03-06
EXIT_CODE: 0
Output Summary: Every command in the table exited 0 on the reviewed head. The review at this head returned PASS with no blocking finding (policy-audit.2026-12-09T02-50.md).

| Command | Exit code | Result |
| --- | --- | --- |
| PoshQC format check (non-writing) | 0 | 0 files with drift |
| Invoke-PoshQCAnalyze | 0 | 0 findings |
| Invoke-PoshQCLeakScan | 0 | 0 failures |
| black --check, ruff check, pyright | 0, 0, 0 | 0 findings |
| Prettier check, ESLint, tsc (root) | 0, 0, 0 | 0 findings |
| Prettier check, ESLint, tsc (extensions/drm-harness) | 0, 0, 0 | 0 findings |
| shfmt -d, shellcheck -x on .devcontainer/post-create.sh | 0, 0 | 0 findings |
| Invoke-HarnessGeneration.ps1 -Check | 0 | no drift |
| generate_codex_agent_variants --check | 0 | no drift |
| Invoke-ProductRenameGuard.ps1 | 0 | PRODUCT_RENAME_GUARD_PASS, full=true |
| launcher pester (full) | 0 | 34014 tests, 0 failures, 18 skipped, 4 disabled; lines 51432/52996 (97.05%); 728 s |
| launcher pytest (full) | 0 | 17147 passed, 6 skipped; 181 s |
| launcher jest-extension (full) | 0 | 7375 passed; lines 97.73%, branches 95.25% |
| launcher jest (full) | 0 | 7392 passed; lines 98.54%, branches 94.88% |

The reviewer wrote its four review files into this feature folder, uncommitted, while these commands ran. No other file changed.

Not covered by EXIT_CODE 0:
- CR-6 and CR-7 are UNVERIFIED, pending integration CI. The epic coordinator deferred them to the integration pull request, which may not merge without them green.
- Dependency-cruiser is not configured in this repository and was not run.

Acceptance criteria: 22 of 25 are checked. S16 and U9 are UNVERIFIED. S15 is PARTIAL: the guard passes with full=true, but the markers were committed after a run that still reported one file. Its box had been checked; the orchestrator cleared it with this commit, because a PARTIAL criterion stays unchecked. The review artifacts therefore count 23 checked boxes.
