# Static baseline - PowerShell (P0-T1)

Timestamp: 2026-11-30T13-07
Command: pwsh -NoProfile -File SCRATCH/issue-1262-static.ps1 -Root <worktree> -File <five files> (launched through SCRATCH/issue-1262-static.sh)
EXIT_CODE: 0
Output Summary: Format check (no write: Invoke-Formatter with scripts/powershell/PoshQC/settings/pssa.settings.psd1, content compared with the file text) reported FORMAT_DRIFT_COUNT=0 across the five files. PSScriptAnalyzer (Error, Warning, Information) with the same settings reported PSSA_FINDING_COUNT=0. An earlier attempt in the same task hit the known intermittent PSScriptAnalyzer NullReferenceException and a script argument-binding error; the script was then given a module-reload retry and a comma split of -File, and this run is the clean result.

Files:
- .claude/lib/docs/DocsProfileSourceRoot.psm1
- extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsProfileSourceRoot.psm1
- tests/scripts/claude-lib/docs/DocsProfileSourceRoot.Tests.ps1
- tests/scripts/claude-lib/docs/DocsProfileCommands.Tests.ps1
- tests/scripts/claude-lib/docs/Invoke-DocsCommand.Tests.ps1

| Step | Exit code | Finding count |
|---|---|---|
| format check without write | 0 | 0 |
| PSScriptAnalyzer | 0 | 0 |
