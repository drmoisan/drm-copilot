# drm-harness-harness-sources-regeneration (Issue #1252)

- Date captured: 2026-11-29
- Author: epic-planner (epic #1249, drm-harness-rename)
- Status: Promoted -> .dev/active/1252-drm-harness-harness-sources-regeneration/ (Issue #1252)

- Issue: #1252
- Issue URL: https://github.com/drmoisan/drm-copilot/issues/1252
- Last Updated: 2026-11-29
- Work Mode: full-feature

## Problem / Why

The harness surfaces (`.claude/`, `.agents/`, `.codex/`, `.github/` customization files, `.mcp.json`, `AGENTS.md`, `CLAUDE.md`) and their bundle copies under the extension's `resources/` reference `drm-copilot` and `mcp__drm-copilot__*` tool names in hooks, permission rules, agent tool lists, and skills. Hook matchers that miss a renamed tool name fail open or closed silently.

## Proposed Behavior

- Run the rename tool with `-Surface harness` over the harness sources under `scripts/harness-generation/sources/` and the native (non-generated) harness files, then regenerate every generated surface and bundle copy with `Invoke-HarnessGeneration.ps1` into `extensions/drm-harness/resources/` (the folder renamed by the extension child). Generated files change only through sources and the generator.
- MCP server key `drm-harness` in `.mcp.json`, `.codex/config.toml`, and `scripts/harness-generation/sources/mcp-servers.json`, consistent with the extension child's server-key transition decision.
- Every hook, permission rule, and agent tool list that names an MCP tool uses `mcp__drm-harness__*`; every renamed matcher is covered by a hook test.
- `config/harness-parity-matrix.json` and the generator's own path references follow the renamed extension folder.
- Add this surface's guard marker file once clean.

## Acceptance Criteria (early draft)

- [ ] `Invoke-HarnessGeneration.ps1 -Check` reports no drift after regeneration.
- [ ] No old-name token remains in the harness surface outside the exclusion list; the surface's guard marker exists and the guard passes for it.
- [ ] Each hook that matches an MCP tool name has a test that matches the `mcp__drm-harness__` name and does not match a non-matching name; all hook suites pass (Linux hook suites pending integration CI).
- [ ] `.claude/settings.json` permission rules and every agent `tools:` list use the new names.
- [ ] Bundle copies are byte-identical to their sources where the parity matrix requires it.

## Constraints & Risks

- Largest surface; plan size must stay within 20 tasks (the regeneration counts as one generator task).
- The running session uses `main`'s harness during execution; the new names take effect after merge and restart (runbook child).
- Never hand-edit a generated file.

## Next Step

- [ ] Promote (feature) and prepare under epic #1249.
