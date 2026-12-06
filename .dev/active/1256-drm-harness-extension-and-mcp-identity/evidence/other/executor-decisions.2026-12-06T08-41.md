# Executor Decisions (#1256)

Timestamp: 2026-12-06T08-41
Plan: .dev/active/1256-drm-harness-extension-and-mcp-identity/plan.2026-11-28T21-25.md

Append-only record of plan-to-tool deviations and autonomous-mode decisions made during execution.

- ED-1 ([P0-T1]): the worktree held no `node_modules` in the root or in `extensions/drm-copilot`. Recommended option taken: `npm ci` (lock-faithful local dependency installation, no lock change, no publish) in both packages before the TypeScript baselines. Recorded under D-7 as part of the git-ignored remainder once the folder moves.
- ED-2 ([P0-T1]): `config/poshqc-scan.json` names `tests/powershell`, which does not exist in the tree; the PowerShell static baseline scans the existing folders `scripts` and `tests/scripts`. The same scope is used in [P4-T1].
- ED-3 ([P0-T1]): the PowerShell format baseline runs Invoke-PoshQCFormat with an injected recording -WriteFile so that pre-existing drift is recorded without rewriting files; the PoshQC MCP tools return no output (execution-environment brief).
