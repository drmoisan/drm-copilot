# Final QC Static Artifact (PowerShell)

Timestamp: 2026-12-06T14-20
Command: mcp run_poshqc_format; sh SCRATCH/issue-1254-final-static.sh (Invoke-ScriptAnalyzer and Invoke-Formatter with scripts/powershell/PoshQC/settings/pssa.settings.psd1 on the 15 changed PowerShell files, then scripts/dev-tools/run-actionlint.ps1 on each of the three release workflows)
EXIT_CODE: 0
Output Summary:
- Format: MCP format exit ok, `git status --porcelain` unchanged afterwards (0 files rewritten); Invoke-Formatter on 15 files: all unchanged, 0 findings.
- Lint: Invoke-ScriptAnalyzer on the same 15 files: 0 findings each (Phase 0 baseline for Invoke-ReleaseReconciliation.ps1 was also 0).
- Type check: not applicable to PowerShell.
- actionlint: publish-extension.yml exit 0, publish-mcp-npm.yml exit 0, verify-published-releases.yml exit 0, 0 findings each.
- Product rename guard: exit 0 (PRODUCT_RENAME_GUARD_PASS: enforced=extension,release; full=false) as recorded in the P3 gate and re-run before the final commit.
