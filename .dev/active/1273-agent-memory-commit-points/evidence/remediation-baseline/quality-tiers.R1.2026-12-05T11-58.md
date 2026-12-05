# quality-tiers.R1

Timestamp: 2026-12-05T11-58
Plan: remediation-plan.2026-12-05T11-29.md
Command: env -u VIRTUAL_ENV poetry -C <main checkout> run python -m scripts.dev_tools.check_quality_tiers --repo-root <this worktree>
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- Output: `QT008: discovered project '.claude/lib/agent-memory' has no entry`
- Finding count: 1 (QT008, naming .claude/lib/agent-memory). This is finding R1 before the fix.
- No tracked file changed.
