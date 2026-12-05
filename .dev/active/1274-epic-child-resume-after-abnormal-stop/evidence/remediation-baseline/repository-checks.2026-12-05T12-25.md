# Repository Checks Remediation Baseline (P0-T2)

Timestamp: 2026-12-05T12-25
Plan: remediation-plan.2026-12-05T11-32.md
Command: sh SCRATCH/issue-1274-repochecks.sh p0t2 (with VIRTUAL_ENV unset, in the worktree: poetry run black --check .; poetry run ruff check .; poetry run pyright; pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check; poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check; poetry run python -m scripts.dev_tools.check_quality_tiers --repo-root <worktree>)
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:

| Step | Command | Exit code | Findings |
|---|---|---|---|
| Black check | `poetry run black --check .` | 0 | 0 (`1072 files would be left unchanged.`) |
| Ruff | `poetry run ruff check .` | 0 | 0 (`All checks passed!`) |
| Pyright | `poetry run pyright` | 0 | 0 (`0 errors, 0 warnings, 0 informations`) |
| Harness generator check | `Invoke-HarnessGeneration.ps1 -Check` | 0 | 0 (`harness-generation: no drift`) |
| Codex generator check | `python -m scripts.dev_tools.generate_codex_agent_variants --check` | 0 | 0 (no output) |
| Tier check (pre-change) | `python -m scripts.dev_tools.check_quality_tiers --repo-root <worktree>` | 1 | 1 |

- The artifact's `EXIT_CODE` records the tier check, the only non-zero step; that exit 1 is the expected fail-before observation of finding R3.
- Tier check output (one line): `QT008: discovered project '.claude/lib/child-recovery' has no entry`.
- Both generator checks exit 0.
