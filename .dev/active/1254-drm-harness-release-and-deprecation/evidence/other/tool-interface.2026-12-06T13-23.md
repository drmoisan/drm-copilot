# Rename Tool Interface (delivered tool, read from the tree)

Timestamp: 2026-12-06T13-23
Command: Read of scripts/product-rename/Invoke-ProductRename.ps1, Invoke-ProductRenameGuard.ps1, rename-surfaces.json, rename-mapping.json, ProductRename.Surface.psm1 (Test-ProductRenameMarker)
EXIT_CODE: 0
Output Summary: every interface item the plan needs is present in the delivered tool; no stop-and-report condition applies.

| Item | Delivered value |
| --- | --- |
| Surface selector | `-Surface <name>`; the release surface value is `release` (owner child `drm-harness-release-and-deprecation`, invocable) |
| Dry-run | `-DryRun` (default mode; no file written) |
| Apply | `-Apply` (requires `-Surface`; requires a clean working tree; honors `-WhatIf`) |
| Report destination | `-ReportPath <repository-relative path with / separators>` |
| Guard invocation | `scripts/product-rename/Invoke-ProductRenameGuard.ps1` (no parameters; exit 0 clean, 1 findings) |
| Release marker path | `scripts/product-rename/enforced/release.json` with keys `schema_version` (1), `surface` (`release`), optional `exclude` (array of globs, each matching only release-surface paths) |
| Exclusion mechanism | Apply: permanent exclusions and `protected_spans` of `rename-mapping.json` (tool tables, not editable from this child). Guard: the marker `exclude` globs (per-file). |
| `extensions/drm-harness` exists | yes |
| Release surface include set | publish-*.yml, verify-published-releases.yml, extensions/*/PUBLISHING.md and CHANGELOG.md, scripts/powershell/Publish-*Extension.ps1 and test, the scripts/dev-tools release scripts and tests, PublishMcpNpmWorkflow and VerifyPublishedReleasesWorkflow tests |

Observation: `.github/workflows/publish-extension.yml` and `tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1` are already post-move (extensions/drm-harness paths, OIDC publish) on this base; the release include glob `publish-*.yml` claims the workflow.
