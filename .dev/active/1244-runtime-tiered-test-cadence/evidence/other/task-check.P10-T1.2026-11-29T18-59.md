# Task Check: P10-T1

Timestamp: 2026-11-29T18-59
Command: sh SCRATCH/issue-1244-p10t1-readme.sh (README edit); sh SCRATCH/issue-1244-p10-unit.sh p10t1 (launcher pester -TestPath, launcher pytest, and launcher jest-extension over every test file that names `.github/workflows/README.md` or `extensions/drm-copilot/CHANGELOG.md`, plus the five ledger tests)
EXIT_CODE: 0
Output Summary:
- Changed `.github/workflows/README.md`: the intro counts ten reusable workflows; `## Triggers` states the `workflow_dispatch` and weekly `schedule` triggers of `_harness-self-test.yml`; the per-stage dispatch table lists `_harness-self-test.yml`; the docs-only material under `## Change-Scope Decision (Issue #962)` names `harness-self-test` as a caller skipped at job level (the `run-heavy` paragraph, a new row 28 of the required-contexts table, row 21's four skipped callers, and the non-required jobs line); `## CI Required Gate (Issue #1074)` adds `harness-self-test` to the needs list, the skippable set row, and the docs-only row; `## Destination Harness Workflows (Issue #1050)` replaces the sentence that `ci.yml` does not call the harness workflows (they are now called through `harness-self-test`), names the new inputs and their defaults, rewrites the byte-identity sentence to describe build-time derivation, and adds the legacy .NET variant cadence (path-selected pull requests identical to modern, every non-pull-request `CI` run, and weekly through the `schedule` trigger of `.github/workflows/_harness-self-test.yml`).
- Changed `extensions/drm-copilot/CHANGELOG.md`: an `### Added` entry for the new harness inputs and the derived bundle.
- Selection rule: every test file under `tests/` and `extensions/drm-copilot/test/` that names either path (31 files: 16 Pester, 11 pytest, 4 Jest, listed in SCRATCH/p10-union.txt) plus the five ledger tests.
- Results: Pester 21 files, 1067 tests, 0 failures; pytest 241 passed; Jest 57 passed.
- Acceptance criteria checked off in the #1247 spec: the legacy cadence criterion and the README and CHANGELOG criterion.
