# Static baseline: PowerShell (tree without the draft)

Timestamp: 2026-12-11T18-43
Command: Invoke-ScriptAnalyzer -Path <folder> -Recurse -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1 (scripts/product-rename, tests/scripts/product-rename); mcp__drm-harness__run_poshqc_format with scan_folders scripts/product-rename and tests/scripts/product-rename
EXIT_CODE: 0
Output Summary: PSScriptAnalyzer reported 0 findings in both folders. The PoshQC format run returned ok; git status --porcelain before and after was identical (only the two untracked paths: the promoted record and the feature folder), so the format run made no tracked change and no drift was recorded. The MCP result carries no output, so ok proves only that the tool was invoked; the unchanged porcelain is the observation.

| Step | Exit code | Finding count |
|---|---|---|
| PSScriptAnalyzer scripts/product-rename | 0 | 0 |
| PSScriptAnalyzer tests/scripts/product-rename | 0 | 0 |
| PoshQC format (write mode) | 0 (tool ok) | 0 tracked changes |
