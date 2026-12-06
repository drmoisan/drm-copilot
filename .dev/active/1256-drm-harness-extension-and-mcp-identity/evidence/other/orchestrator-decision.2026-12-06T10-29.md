# Orchestrator Decision: Cross-Child Failures at the P1 Phase Gate

Timestamp: 2026-12-06T10-29
Command: grep of scripts/product-rename/rename-mapping.json and scripts/product-rename/rename-surfaces.json; epic checkpoint read of features[].depends_on and wave layout
EXIT_CODE: 0
Output Summary: The 30 failures of phase-gate.P1.2026-12-06T10-27.md (premise-falsified.2026-12-06T10-27.md, rows 1 to 4) each involve a test or data file owned by the release, push-down, harness, or residual surface. The owning children (#1254 release and #1252 harness in wave 2, #1253 push-down in wave 3, #1257 residual in wave 4) all depend on #1256, so they cannot land before this child and the failures cannot pass on this branch alone.

## Findings

- Rows 1 and 2 (release surface): `rename-surfaces.json` release `include` lists `scripts/dev-tools/Invoke-FullRelease*.ps1`, `scripts/dev-tools/Invoke-MarketplacePublish.ps1`, `scripts/dev-tools/SideloadedExtensionPublish.psm1`, `tests/scripts/dev-tools/Invoke-FullRelease*.Tests.ps1`, and `tests/scripts/dev-tools/Invoke-MarketplacePublish.Tests.ps1`. `rename-mapping.json` holds the entry `drm-copilot` to `drm-harness`, so the release child's full-mapping run rewrites the regular-expression literal `extensions[\\/]drm-copilot` and the `drm-copilot-<stamp>.vsix` producer name. No data change in this child is needed.
- Row 3 (push-down surface): the release of the `drmCopilotExtension.*` lookups is the push-down child's own run.
- Row 4 (harness and residual surfaces): the skills, the shared alias fixture, and the handoff envelope fixtures are rewritten by the harness and residual children.

## Decision (autonomous mode, recommended option taken)

- Extend the pending-integration class of orchestrator-decision.2026-12-06T09-28.md: a failing node is pending integration when its test file, or a data file it reads, is owned by a surface whose child depends on #1256 (release, push-down, harness, residual) or by the python surface (#1251), as resolved by `Get-ProductRenameSurfaceMap` over the committed `rename-surfaces.json`, and the failure is traced to that file still holding a pre-rename token.
- Each such node is listed by node id with its owning surface, the file it reads, and the token, in an append-only `pending-integration.<timestamp>.md`, and deselected by node id in local gates; integration CI on the epic integration pull request is its gate.
- No swept file, test, or #1250 file is hand-edited, and no test is tagged `[expect-fail]`. A failure whose test and read data are both extension-owned, or whose cause is not a pre-rename token in another surface's file, still applies the plan's halting rule.

## Rejected options

- Wait for the owning children: they depend on #1256 and cannot start before it merges.
- Data changes in this child for rows 1 and 2: the release child's run already rewrites both files; adding pairs here would move release-owned content into this child's sweep.
- Plan revision with a revert of the apply: the design is correct; only the local verifiability of cross-surface tests is affected.
