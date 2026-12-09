# drm-harness-push-down-compatibility (Issue #1253)

- Date captured: 2026-11-29
- Author: epic-planner (epic #1249, drm-harness-rename)
- Status: Promoted -> .dev/active/1253-drm-harness-push-down-compatibility/ (Issue #1253)

- Issue: #1253
- Issue URL: https://github.com/drmoisan/drm-copilot/issues/1253
- Last Updated: 2026-11-29
- Work Mode: full-feature

## Problem / Why

Destination repositories that received a push-down under the old name carry `.mcp.json` server keys, hook matchers, and permission rules that name `drm-copilot` and `mcp__drm-copilot__*`. After the rename, a fresh push-down writes new names, but destination-owned files (for example `.claude/settings.json` permission rules or a destination-modified hook) keep old names, and hooks then fail to match.

## Proposed Behavior

- Run the rename tool with `-Surface push-down` over the extension's push-down and push-down-integration modules and their tests.
- Add a conversion step (TypeScript) in the push-down refresh path that detects old names in destination `.mcp.json`, hook matchers, and permission rules and either rewrites them (for files the push-down owns per `.push-down-manifest.json`) or reports them in `.push-down-integration-needed.json` (for destination-owned or modified files) so `push-down-integration` converts them.
- Consume the server-key transition decision recorded by the extension-and-mcp-identity child.
- Add this surface's guard marker file once clean.

## Acceptance Criteria (early draft)

- [ ] A fixture destination with an old push-down converts to the new names through push-down plus `push-down-integration`; tests cover manifest-owned files rewritten, destination-modified files reported, and an already-converted destination left unchanged.
- [ ] `.push-down-integration-needed.json` names each destination file still using old names with the exact old and new tokens.
- [ ] No old-name token remains in the push-down surface outside the exclusion list and compatibility mapping data; the surface's guard marker exists and the guard passes for it.
- [ ] Line >= 85% and branch >= 75% coverage on new TypeScript.

## Constraints & Risks

- The compatibility mapping data necessarily contains old names; it is listed in the tool's exclusion list.
- Must not rewrite destination-owned content without reporting it.

## Next Step

- [ ] Promote (feature) and prepare under epic #1249.
