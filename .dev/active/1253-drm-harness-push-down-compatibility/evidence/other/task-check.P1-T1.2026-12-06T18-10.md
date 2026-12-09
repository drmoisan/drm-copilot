Timestamp: 2026-12-06T18-10
Task: P1-T1
Command: sh SCRATCH/issue-1253-tcstatic.sh p1t1 SCRATCH/issue-1253-p1-changed.txt; sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension test/lib/push-down/ test/lib/push-down-integration/ test/.*push-down.*; sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/ci/Set-CiRequiredChecks.Tests.ps1 tests/scripts/ci/HarnessSelfTest.Tests.ps1 tests/scripts/ci/Invoke-HarnessSelfTest.Tests.ps1 tests/scripts/product-rename tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1; env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <3 gitignore test files>
EXIT_CODE: 0
Output Summary: scoped static checks clean except one pre-existing prettier finding outside the project's format scope (see below); Jest selection 86 suites, 1289 tests passed; Pester selection 575 tests, 0 failures; pytest selection 31 passed.

## Changed Files

The 47 push-down surface paths listed in `rename-apply.push-down.2026-12-06T18-03.md` (`## Changed Paths`), all written by the rename tool.

## Selection and Rule

- Jest: every test under `test/lib/push-down/` and `test/lib/push-down-integration/` and every `test/**` file whose name holds `push-down` (mirrored tests of the changed modules plus the files that import them or read the CI bundle), including the two extension tests named in P0-T1.
- Pester: `tests/scripts/ci/Set-CiRequiredChecks.Tests.ps1` (mirrored test), `tests/scripts/ci/HarnessSelfTest.Tests.ps1` and `tests/scripts/ci/Invoke-HarnessSelfTest.Tests.ps1` (read the changed `harness-*.yml` workflows), `tests/scripts/product-rename` (names the PD5a files in the tool data), and `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1` (reads generated output, per the plan).
- pytest: the three gitignore tests (mirrored tests of the Python twin and readers of the parity fixture).

## Static Steps

| Step | Exit | Findings |
| --- | --- | --- |
| prettier --check (changed .ts/.json in the extension) | 1 | 1: `resources/ci-workflows/ci-required-checks.json`, pre-existing (the HEAD version fails the same check) and outside the extension's `format` globs (`src/**/*.ts`, `test/**/*.ts`, `*.json`, `*.cjs`); swept content is not hand-edited (executor decision D10) |
| eslint (changed .ts) | 0 | 0 |
| tsc (both projects) | 0/0 | 0 |
| PowerShell formatter check and PSScriptAnalyzer (3 changed .ps1) | 0 | 0 |
| black --check, ruff, pyright (4 changed .py) | 0/0/0 | 0 |

The four `.github/workflows/harness-*.yml` files changed; their green CI run is pending integration CI (executor decision D9).
