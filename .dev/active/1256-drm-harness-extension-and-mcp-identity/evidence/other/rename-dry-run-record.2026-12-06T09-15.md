# Rename Dry-Run Record ([P1-T2], AC-1)

Timestamp: 2026-12-06T09-08
Command: pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRename.ps1 -Surface extension -DryRun -ReportPath .dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/other/rename-dry-run.2026-12-06T09-08.md (run through sh SCRATCH/exec/issue-1256-rename.sh)
EXIT_CODE: 0
Output Summary:
- Report: rename-dry-run.2026-12-06T09-08.md (repository-relative paths only).
- Header: `- Mode: dry-run`, `- Surface: extension`, `- Scope: full-mapping`, `- Mapping version: 1`.
- Sections present: the header block and the eight `##` sections `## Summary`, `## Files`, `## Path Renames`, `## .dev/active Folders`, `## Skipped Files`, `## Cross-Surface References`, `## Hash-Coupled Advisories`, `## .dev Areas Outside D1a` (nine parts; the merged #1250 report format has eight `##` sections, recorded as a trivial reconciliation).
- `## Summary`: Files changed 115; Occurrences 726; Path renames 1; .dev/active folders included 3; .dev/active folders excluded 122; Skipped files 3.
- Standard error: empty.

## git status --porcelain Before the Run

```text
 M .dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/other/executor-decisions.2026-12-06T08-41.md
 M .dev/active/1256-drm-harness-extension-and-mcp-identity/plan.2026-11-28T21-25.md
 M .dev/active/1256-drm-harness-extension-and-mcp-identity/spec.md
 M scripts/product-rename/rename-mapping.json
 M scripts/product-rename/rename-surfaces.json
?? .dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/other/task-check.P1-T1.2026-12-06T09-06.md
?? .dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/other/tool-data-edits.2026-12-06T09-06.md
```

## git status --porcelain After the Run

```text
 M .dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/other/executor-decisions.2026-12-06T08-41.md
 M .dev/active/1256-drm-harness-extension-and-mcp-identity/plan.2026-11-28T21-25.md
 M .dev/active/1256-drm-harness-extension-and-mcp-identity/spec.md
 M scripts/product-rename/rename-mapping.json
 M scripts/product-rename/rename-surfaces.json
?? .dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/other/rename-dry-run.2026-12-06T09-08.md
?? .dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/other/task-check.P1-T1.2026-12-06T09-06.md
?? .dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/other/tool-data-edits.2026-12-06T09-06.md
```

The only new entry is the report itself, inside FEATURE/. No status entry outside FEATURE/ was added by the run.
