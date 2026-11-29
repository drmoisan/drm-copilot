# Bundle Byte Copy (issue #1245, [P3-T2])

Timestamp: 2026-11-29T05-08
Command: sh SCRATCH/issue-1245-run-ps.sh SCRATCH/issue-1245-bundle-copy.ps1 ([System.IO.File]::WriteAllBytes of each source's bytes to its bundle path, then Get-FileHash -Algorithm SHA256 of both; no generator produces these files)
EXIT_CODE: 0
Output Summary: four files copied; every pair of hashes is equal.

| Source | Bundle copy (under extensions/drm-copilot/resources/claude-customizations/) | SHA-256 (source = copy) |
|---|---|---|
| .claude/skills/epic-progress-report/SKILL.md | .claude/skills/epic-progress-report/SKILL.md | 2E47854E674DCD3D44BF9F917539AF108528F68D5CFDC76941B7D4EE668C933C |
| .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.ps1 | .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.ps1 | 82456B91AC4D65ACAFA8ED134B2A5312E0905BDC44724A9F87F8AFC3F6455EDF |
| .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Logic.ps1 | .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Logic.ps1 | 8B03786B120F7E2A6D4F3E972B86CBBEFD9E30AAB1E9CE44B8893F389B0BCB0A |
| .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Render.ps1 | .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Render.ps1 | A7B459B3F428EB425D7ACF07C900A46CA97FE7F45E0829E332DD16BC013C2962 |

No source file is edited after this copy; a later source edit repeats [P3-T2].
