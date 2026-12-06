# Rename Guard and Post-Apply Checks ([P3-T4])

Timestamp: 2026-12-06T11-41
Command: pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRenameGuard.ps1 (through SCRATCH/exec/issue-1256-pwsh.sh), run with `scripts/product-rename/enforced/extension.json` staged; preceded by pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRename.ps1 -Surface extension -DryRun -ReportPath .dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/other/rename-dry-run-post-apply.2026-12-06T11-39.md (through SCRATCH/exec/issue-1256-rename.sh)
EXIT_CODE: 0
Output Summary:
- Guard: exit 0; summary line `PRODUCT_RENAME_GUARD_PASS: enforced=extension; full=false`.
- Post-apply dry run: exit 0; header `- Mode: dry-run`, `- Scope: full-mapping`; `## Summary` rows `Files changed` 0, `Occurrences` 0, `Path renames` 0; `## Files` and `## Path Renames` read `None.`; `## Cross-Surface References` reads `None.`; no row names a path under `src/legacy-identity/`, `test/legacy-identity/`, or the README (AC-2, AC-14). `git status --porcelain` before and after the run differs only by the new report file.
- Marker: `scripts/product-rename/enforced/extension.json` holds exactly `schema_version` 1 and `surface` `extension`, no `exclude` key; `git ls-files scripts/product-rename/enforced` lists `.gitkeep` and `extension.json`.
- Split-aware old-form search on the post-apply tree against the post-apply report:
  - With the plan's form list (joined `/`, `\`, `\\`; quoted segments within one statement; SCRATCH/exec/issue-1256-oldforms.ps1): `LISTED=0 FAIL=0`.
  - With the same list plus the regular-expression character-class form between the segments (SCRATCH/exec/issue-1256-oldforms2.ps1, added after the [P1-T5] finding of premise-falsified.2026-12-06T10-27.md row 1): 2 files listed, both release-owned and both pending integration: `tests/scripts/dev-tools/Invoke-FullRelease.Tests.ps1` (3 occurrences of `extensions[\\/]drm-copilot`, pending node 1) and `tests/scripts/dev-tools/Invoke-MarketplacePublish.Tests.ps1` (1 occurrence, pending node 2), per orchestrator-decision.2026-12-06T10-29.md and pending-integration.2026-12-06T10-33.md. No extension-owned file and no other surface's file holds an old folder path form.
