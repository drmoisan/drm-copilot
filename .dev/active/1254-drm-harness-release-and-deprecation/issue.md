# drm-harness-release-and-deprecation (Issue #1254)

- Date captured: 2026-11-29
- Author: epic-planner (epic #1249, drm-harness-rename)
- Status: Promoted -> .dev/active/1254-drm-harness-release-and-deprecation/ (Issue #1254)

- Issue: #1254
- Issue URL: https://github.com/drmoisan/drm-copilot/issues/1254
- Last Updated: 2026-11-29
- Work Mode: full-feature

## Problem / Why

Owner decision D2: publish new listings `DanMoisan.drm-harness` and `@danmoisan/drm-harness-mcp`, deprecate the old Marketplace extension in favor of the new one, and `npm deprecate` the old package with a pointer. The release workflows have known issues (#723, #724), and the Marketplace and npm tokens must allow the new names.

## Proposed Behavior

- Run the rename tool with `-Surface release` over `.github/workflows/publish-*.yml`, `.github/workflows/verify-published-releases.yml`, the extension `PUBLISHING.md` and `CHANGELOG.md`, and release scripts.
- Update the workflows for the new folder and package identity; verify (read-only) that the configured secrets' scope can publish the new names, or record what the owner must change.
- Record the ordered post-merge procedure (epic planner decision P5): publish the new listings from `main`, verify them with `verify-published-releases`, then mark the old Marketplace extension deprecated in favor of `DanMoisan.drm-harness` and run `npm deprecate @danmoisan/drm-copilot-mcp` with a pointer. Publishing is irreversible and happens only after the integration PR merges.
- CHANGELOG entry describing the rename, the migration, and the deprecated aliases.
- Add this surface's guard marker file once clean.

## Acceptance Criteria (early draft)

- [ ] Publish workflows reference `extensions/drm-harness` and `@danmoisan/drm-harness-mcp`; actionlint passes.
- [ ] Token-scope findings are recorded; any owner action is listed in the procedure.
- [ ] The publish-then-deprecate procedure is documented with verification steps and the deprecation text.
- [ ] No old-name token remains in the release surface outside the exclusion list (deprecation text naming the old listings is excluded); the surface's guard marker exists and the guard passes for it.
- [ ] Workflow behavior verification is pending integration CI.

## Constraints & Risks

- No publish or deprecate action runs during the epic.
- #723 and #724 are context; fix them here only when they block the new listings, otherwise record them.

## Next Step

- [ ] Promote (feature) and prepare under epic #1249.
