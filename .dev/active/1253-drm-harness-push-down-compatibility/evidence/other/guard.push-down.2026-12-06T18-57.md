Timestamp: 2026-12-06T18-57
Command: pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRenameGuard.ps1 (with scripts/product-rename/enforced/push-down.json staged)
EXIT_CODE: 0
Head: 45c2d75e0 plus the staged marker scripts/product-rename/enforced/push-down.json
Output Summary: 0 findings; the push-down surface is enforced together with extension, harness, python, and release. The CI guard job result is pending integration CI.

## Guard Output (verbatim)

PRODUCT_RENAME_GUARD_PASS: enforced=extension,harness,push-down,python,release; full=false

## Marker

scripts/product-rename/enforced/push-down.json: { "schema_version": 1, "surface": "push-down" } (no exclude globs).
