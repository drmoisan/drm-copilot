# Rename Tool Resolution (P0-T1)

Timestamp: 2026-12-06T08-35
Command: git ls-files scripts/product-rename/Invoke-ProductRename.ps1 scripts/product-rename/Invoke-ProductRenameGuard.ps1 scripts/product-rename/enforced/
EXIT_CODE: 0
Output Summary: tool script, guard script, and the enforced/.gitkeep marker directory are tracked; every item below resolved from the tree and the merged #1250 feature folder.

Sources: `.dev/active/1250-drm-harness-rename-tool-and-guard/spec.md` (`### Report Format`, `### Marker Files`, error table), `scripts/product-rename/Invoke-ProductRename.ps1` (param block), `scripts/product-rename/Invoke-ProductRenameGuard.ps1`, `scripts/product-rename/ProductRename.Surface.psm1` (`Test-ProductRenameMarker`, `Get-ProductRenameExclusionRule`), `scripts/product-rename/rename-surfaces.json`, `scripts/product-rename/rename-mapping.json`.

| Item | Resolved value |
| --- | --- |
| Tool script | `scripts/product-rename/Invoke-ProductRename.ps1` (tracked) |
| Surface switch | `-Surface <name>`; this child uses `-Surface python` only |
| Dry-run switch | `-DryRun` (also the default mode; writes no file, runs no git mv) |
| Apply switch | `-Apply` (requires `-Surface`; refuses a dirty tree with `PRODUCT_RENAME_TREE_DIRTY`, exit 5) |
| Other parameters | `-ReferenceScope` (not used), `-ReportPath <repo-relative path>`, `-Repository <owner>/<name>` |
| Report format | Markdown: `# Product Rename Report` with Mode/Surface/Scope/Mapping version lines, then `## Summary`, `## Files`, `## Path Renames`, `## .dev/active Folders`, `## Skipped Files`, `## Cross-Surface References`, `## Hash-Coupled Advisories`, `## .dev Areas Outside D1a`; written to stdout when `-ReportPath` is absent |
| Guard script | `scripts/product-rename/Invoke-ProductRenameGuard.ps1` (tracked); no surface switch: enforcement is selected only by marker files; exit 0 pass (`PRODUCT_RENAME_GUARD_PASS:`), 1 findings |
| Python surface marker | `scripts/product-rename/enforced/python.json`, schema version 1, keys `schema_version`, `surface`, optional `exclude` (globs claimed by the python surface only) |
| Python surface rewrites | full mapping (`rename-mapping.json`, 17 entries, protected spans masked) over python-surface-owned paths; `directory_renames` `packages/discovery-runtime/src/drm_copilot_discovery`; `reference_follow_through` false |
| Exclusions relevant here | X6 lock files (`poetry.lock` is never text-rewritten); python surface `exclude` list (includes `tests/scripts/dev_tools/test_discovery_documentation_contracts.py`, owned by the extension surface) |
| Protected D-A spans | `urn:drm-copilot:`, `drm-copilot/discovery`, `drm-copilot.generation`, `drm-copilot.migration-v1` (literal protected spans in `rename-mapping.json`) |
