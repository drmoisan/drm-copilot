# Final QC static stage: PowerShell (P6-T1)

Timestamp: 2026-12-05T05-36
Files (three production, seven test): scripts/ci/Wait-PinnedMcpServerVersion.ps1, scripts/dev-tools/Invoke-ReleaseTagPush.ps1, scripts/dev-tools/Invoke-ReleaseVerification.ps1, tests/scripts/ci/Wait-PinnedMcpServerVersion.Tests.ps1, tests/scripts/dev-tools/Invoke-ReleaseTagPush.Resume.Tests.ps1, tests/scripts/dev-tools/Invoke-ReleaseTagPush.Tests.ps1, tests/scripts/dev-tools/Invoke-ReleaseTagPushCallSiteBudgets.Tests.ps1, tests/scripts/dev-tools/Invoke-ReleaseVerification.Tests.ps1, tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1, tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1
Command: sh SCRATCH/issue-723-static-run.sh <the ten files>, which runs SCRATCH/issue-723-static.ps1

Steps:
1. Format: Invoke-PoshQCFormat over the ten files with a non-writing -WriteFile seam (Invoke-PoshQCFormat has no check mode); the finding count is the number of `Formatted:` log lines.
   EXIT_CODE: 0; finding count: 0; git status --porcelain identical before and after the step.
2. Lint: Invoke-ScriptAnalyzer -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1 -Severity Error, Warning, Information over the ten files.
   EXIT_CODE: 0; finding count: 0.
3. Type check: not applicable (PowerShell has no type checker).

Context: the run includes the test added under ED5 (evidence/other/executor-decisions.2026-12-05T05-32.md).

Output Summary: format and lint exit 0 with zero findings over all ten files.
