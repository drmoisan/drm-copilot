# Static Baseline: PowerShell (P0-T1)

Timestamp: 2026-12-10T16-09
Command: sh SCRATCH/issue-1286-ps-static.sh "scripts/product-rename/ProductRename.Mapping.psm1;scripts/ci/Wait-PinnedMcpServerVersion.ps1;scripts/dev-tools/Invoke-FullRelease.ps1;scripts/dev-tools/Invoke-ReleaseVerification.ps1;tests/scripts/product-rename"
EXIT_CODE: 0
Output Summary:
- Step 1, format check (non-writing): `Invoke-Formatter -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1` over 12 files (the four production files and the eight files of `tests/scripts/product-rename/`), each compared with its LF-normalized text; no file is written. EXIT_CODE: 0. Finding count (files with drift): 0.
- Step 2, PSScriptAnalyzer: `Invoke-ScriptAnalyzer -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1 -Severity Error, Warning, Information` over the same 12 files. EXIT_CODE: 0. Finding count: 0.
- Step 3, generator check: `pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check`. EXIT_CODE: 0. Output: `harness-generation: no drift`. Finding count: 0.
- Step 4, product rename guard: `pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRenameGuard.ps1`. EXIT_CODE: 0. Output: `PRODUCT_RENAME_GUARD_PASS: enforced=extension,harness,push-down,python,release,residual; full=true`. Finding count: 0.
- The helper scripts are under SCRATCH (`issue-1286-ps-static.sh`, `issue-1286-ps-static.ps1`).
