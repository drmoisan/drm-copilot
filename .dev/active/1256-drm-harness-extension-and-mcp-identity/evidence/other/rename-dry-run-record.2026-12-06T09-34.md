# Rename Dry-Run Record ([P1-T2], AC-1, resumed run)

Timestamp: 2026-12-06T09-30
Command: pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRename.ps1 -Surface extension -DryRun -ReportPath .dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/other/rename-dry-run.2026-12-06T09-30.md (run through sh SCRATCH/exec/issue-1256-rename.sh)
EXIT_CODE: 0
Output Summary:
- Report: rename-dry-run.2026-12-06T09-30.md (repository-relative paths only).
- Header: `- Mode: dry-run`, `- Surface: extension`, `- Scope: full-mapping`, `- Mapping version: 1`.
- Sections present: the header block and the eight `##` sections `## Summary`, `## Files`, `## Path Renames`, `## .dev/active Folders`, `## Skipped Files`, `## Cross-Surface References`, `## Hash-Coupled Advisories`, `## .dev Areas Outside D1a` (nine parts; ED-6 reconciliation).
- `## Summary`: Files changed 115; Occurrences 726; Path renames 1; .dev/active folders included 3; .dev/active folders excluded 122; Skipped files 3.
- The report body below its header is identical to rename-dry-run.2026-12-06T09-08.md (compared with diff; no difference).
- Standard error: empty.

## git status --porcelain Before the Run

```text
```

(empty: the tree was clean at head b61f9d389)

## git status --porcelain After the Run

```text
?? .dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/other/rename-dry-run.2026-12-06T09-30.md
```

The only new entry is the report itself, inside FEATURE/. No status entry outside FEATURE/ was added by the run.
