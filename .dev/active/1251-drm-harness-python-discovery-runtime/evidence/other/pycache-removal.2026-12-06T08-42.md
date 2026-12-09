# Stale __pycache__ Removal (P1-T1)

Timestamp: 2026-12-06T08-42
Command: sh SCRATCH/issue-1251-pycache.sh (PowerShell Remove-Item on each __pycache__ directory under packages/discovery-runtime/src/drm_copilot_discovery, deepest first), then git status --porcelain --ignored -- packages/discovery-runtime/src/drm_copilot_discovery
EXIT_CODE: 0
Output Summary: precondition held: the status command listed only three ignored entries, `__pycache__/`, `analyzer/__pycache__/`, `analyzer/optional/__pycache__/`. All three removed. After removal the same status command listed no untracked or ignored entry. No Python process has run since (the next step is the PowerShell dry run).
