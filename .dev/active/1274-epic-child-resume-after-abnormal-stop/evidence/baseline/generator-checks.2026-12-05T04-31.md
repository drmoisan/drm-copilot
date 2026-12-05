# Generator Checks Baseline (Phase 0) — Issue #1274

Task: [P0-T5]
Timestamp (UTC, read from the clock at write): 2026-12-05T04-31

Run on the unchanged tree through the SCRATCH wrapper `issue-1274-gen.sh check`, from the worktree root with `VIRTUAL_ENV` unset.

| Step | Command | Exit code | Output |
|---|---|---|---|
| Harness generator | `pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` | 0 | `harness-generation: no drift` |
| Codex generator | `poetry run python scripts/dev_tools/generate_codex_agent_variants.py --check` | 0 | (no output) |

Pre-existing drift by target path: none.

`git status --porcelain` after both checks: empty.

EXIT_CODE: 0
