# Final Static Gate: PowerShell (P3-T1)

Timestamp: 2026-12-10T17-34
Command: sh artifacts/issue-1286/final-static.sh, then pwsh -NoProfile -File artifacts/issue-1286/issue-1286-ps-static.ps1 -Root <worktree> -PathList "<the 11 PowerShell files the branch changed or created>"
EXIT_CODE: 0
Pass type: full
Tier: CURRENT
Output Summary:
- Step 1, format (Invoke-Formatter non-writing comparison with `scripts/powershell/PoshQC/settings/pssa.settings.psd1` over the 11 PowerShell files that `git diff --name-only <merge base> HEAD` lists): EXIT_CODE 0, 0 files with drift. Tree unchanged before and after the step (`git status --porcelain` digest `e69de29b`, the empty status, in both readings).
- Step 2, PSScriptAnalyzer over the same 11 files: EXIT_CODE 0, 0 findings. Repository-wide `Invoke-PoshQCAnalyze -Root '.'` (the CI analyze step): EXIT_CODE 0, `PSScriptAnalyzer passed: no findings under .`, 0 findings.
- Step 3, `Invoke-PoshQCLeakScan -Root '.'`: EXIT_CODE 0, `Leak scan: 980 files, 81 findings, 79 exempt, 2 allowlisted, 0 failures` (0 failing findings). A warning names the absent scan folder `tests/powershell`, which is skipped.
- Step 4, `scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check`: EXIT_CODE 0, `harness-generation: no drift`, 0 drift findings.
- Step 5, `scripts/product-rename/Invoke-ProductRenameGuard.ps1`: EXIT_CODE 0, `PRODUCT_RENAME_GUARD_PASS: enforced=extension,harness,push-down,python,release,residual; full=true`, 0 findings.
- Run note: the first invocation of the step 1 and step 2 helper inside `final-static.sh` received a path list that ended with a separator. The empty entry resolved to the worktree root, so that invocation scanned 2081 files, including the untracked `node_modules` and `.venv` trees. Its counts are not this gate's result. The helper was re-run with the exact 11-file list, and that run is recorded above. The step 3, 4, and 5 results come from the same `final-static.sh` run and are unaffected.
