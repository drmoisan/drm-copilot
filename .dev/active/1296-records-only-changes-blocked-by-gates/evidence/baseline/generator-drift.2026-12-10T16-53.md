# Static Baseline: Generator Drift

Timestamp: 2026-12-10T16-53
Command: pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check; env -u VIRTUAL_ENV poetry -C <worktree> run python -m scripts.dev_tools.generate_codex_agent_variants --check
EXIT_CODE: 0
Output Summary:
- Invoke-HarnessGeneration.ps1 -Check: exit 0, "harness-generation: no drift".
- generate_codex_agent_variants --check: exit 0, no output (no drift).
