# Static Baseline: PowerShell

Timestamp: 2026-12-04T02-37
Command: pwsh -NoProfile -File SCRATCH/issue-1270-static-ps.ps1 (imports scripts/powershell/PoshQC/PoshQC.psd1; Invoke-PoshQCFormat with a non-writing -WriteFile seam over the file list; Invoke-ScriptAnalyzer per file with scripts/powershell/PoshQC/settings/pssa.settings.psd1)
EXIT_CODE: 0
Output Summary:
- Files in scope (16): the four TestCadenceDiagnostic.psm1 copies (.claude, .agents, two bundle copies); the six hook test files named in spec AC-6 under tests/scripts/claude-hooks and tests/scripts/codex-hooks; scripts/dev-tools/new-potential-entry.ps1 and extensions/drm-copilot/resources/templates/new-potential-entry.ps1; tests/scripts/dev-tools/new-potential-entry.Tests.ps1, .EntryGuards.Tests.ps1, .TemplateRoot.Tests.ps1, .CopyParity.Tests.ps1
- PoshQC format check-only: format drift 0 ("Formatted:" log lines 0); no file written
- PSScriptAnalyzer: findings 0
