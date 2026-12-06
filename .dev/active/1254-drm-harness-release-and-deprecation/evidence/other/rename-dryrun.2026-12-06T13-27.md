# Rename Tool Dry Run (release surface)

Timestamp: 2026-12-06T13-27
Command: pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRename.ps1 -Surface release -DryRun -Repository drmoisan/drm-copilot -ReportPath .dev/active/1254-drm-harness-release-and-deprecation/evidence/other/rename-dryrun-report.2026-12-06T13-26.md (run through a sh file under SCRATCH)
EXIT_CODE: 0
Output Summary: dry-run report written to rename-dryrun-report.2026-12-06T13-26.md in this folder: 16 files changed, 78 occurrences, 2 path renames, 0 skipped files, Cross-Surface References: None.

## Inventory comparison

| Inventory path | Dry-run status |
| --- | --- |
| .github/workflows/publish-extension.yml | claimed (release), 3 occurrences |
| .github/workflows/publish-mcp-npm.yml | claimed, 6 occurrences |
| .github/workflows/verify-published-releases.yml | claimed, 1 occurrence |
| extensions/drm-harness/PUBLISHING.md | claimed, 10 occurrences |
| extensions/drm-harness/CHANGELOG.md | claimed, 8 occurrences (includes the released [0.0.1] section; see executor-decisions) |
| scripts/powershell/Publish-DrmCopilotExtension.ps1 | claimed, 5 occurrences, planned git mv to Publish-DrmHarnessExtension.ps1 |
| tests/scripts/powershell/Publish-DrmCopilotExtension.Tests.ps1 | claimed, 14 occurrences, planned git mv to Publish-DrmHarnessExtension.Tests.ps1 |
| scripts/dev-tools/Invoke-FullRelease.ps1, Invoke-ReleaseVerification.ps1, SideloadedExtensionPublish.psm1 | claimed, with occurrences |
| scripts/dev-tools/Invoke-FullReleaseFlow*.ps1, Invoke-MarketplacePublish.ps1, Invoke-ReleaseReconciliation.ps1, Invoke-ReleaseTagPush.ps1, publish-sideloaded-extension.ps1 | claimed by the surface include globs, no old-name token, no change |
| matching tests under tests/scripts/dev-tools and tests/scripts/workflows | claimed (7 with occurrences) |

Cross-child contract check: the report's Cross-Surface References table is `None` and the release surface has `reference_follow_through: false`, so every changed file is owned by the release surface; no file owned by another surface is rewritten. The 3 included `.dev/active` folders (open issues unrelated to this child) hold no release-surface file and are not rewritten.

## Residual gap (recorded for the residual child)

- `scripts/ci/Wait-PinnedMcpServerVersion.ps1` (4 old-name occurrences) and `tests/scripts/ci/Wait-PinnedMcpServerVersion.Tests.ps1` (6) are release-related (the publish-extension.yml npm gate step runs the script) but are not claimed by the release include set; they fall to the `residual` surface and are left unchanged by this child.
