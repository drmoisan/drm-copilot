# Committed Mapping Check (TG-D18)

Timestamp: 2026-12-06T07-42
Command: sh SCRATCH/issue-1250-committed-check.sh mapping (pwsh 7 helper under SCRATCH: loads scripts/product-rename/rename-mapping.json through the module loader and compares it exactly with the spec tables transcribed in tests/scripts/product-rename/ProductRename.SpecTables.ps1)
EXIT_CODE: 0
Output Summary: 38 rows, 38 PASS, 0 FAIL.

| Item | Result | Detail |
| --- | --- | --- |
| schema_version | PASS | value 1 |
| mapping_version | PASS | value 1 |
| entry count | PASS | committed 17, spec 17 |
| entry 1 `@danmoisan/drm-copilot-mcp` | PASS | from and to equal, same position |
| entry 2 `DanMoisan.drm-copilot` | PASS | from and to equal, same position |
| entry 3 `danmoisan.drm-copilot` | PASS | from and to equal, same position |
| entry 4 `drmCopilotExtension` | PASS | from and to equal, same position |
| entry 5 `drmcopilotextension` | PASS | from and to equal, same position |
| entry 6 `mcp__drm-copilot__` | PASS | from and to equal, same position |
| entry 7 `mcp_drmcopilotext_` | PASS | from and to equal, same position |
| entry 8 `drmcopilotshell` | PASS | from and to equal, same position |
| entry 9 `drmcopilotext` | PASS | from and to equal, same position |
| entry 10 `DRM Copilot` | PASS | from and to equal, same position |
| entry 11 `DRM-COPILOT` | PASS | from and to equal, same position |
| entry 12 `DRM_COPILOT` | PASS | from and to equal, same position |
| entry 13 `drm-copilot` | PASS | from and to equal, same position |
| entry 14 `drm_copilot` | PASS | from and to equal, same position |
| entry 15 `DrmCopilot` | PASS | from and to equal, same position |
| entry 16 `drmCopilot` | PASS | from and to equal, same position |
| entry 17 `drmcopilot` | PASS | from and to equal, same position |
| span count | PASS | committed 17, spec 17 |
| span 1 | PASS | value, paths, line_contains equal, same position |
| span 2 | PASS | value, paths, line_contains equal, same position |
| span 3 | PASS | value, paths, line_contains equal, same position |
| span 4 | PASS | value, paths, line_contains equal, same position |
| span 5 | PASS | value, paths, line_contains equal, same position |
| span 6 | PASS | value, paths, line_contains equal, same position |
| span 7 | PASS | value, paths, line_contains equal, same position |
| span 8 | PASS | value, paths, line_contains equal, same position |
| span 9 | PASS | value, paths, line_contains equal, same position |
| span 10 | PASS | value, paths, line_contains equal, same position |
| span 11 | PASS | value, paths, line_contains equal, same position |
| span 12 | PASS | value, paths, line_contains equal, same position |
| span 13 | PASS | value, paths, line_contains equal, same position |
| span 14 | PASS | value, paths, line_contains equal, same position |
| span 15 | PASS | value, paths, line_contains equal, same position |
| span 16 | PASS | value, paths, line_contains equal, same position |
| span 17 | PASS | value, paths, line_contains equal, same position |
