# rename-drm-copilot-to-drm-harness (Issue #1249)

- Date captured: 2026-11-28
- Author: Dan Moisan
- Status: Promoted -> .dev/active/1249-rename-drm-copilot-to-drm-harness/ (Issue #1249)
- Work Mode: full-feature
- Promotion type: epic

- Issue: #1249
- Issue URL: https://github.com/drmoisan/drm-copilot/issues/1249
- Last Updated: 2026-11-29
## Problem / Why

Owner instruction, 2026-11-28: "I want to change the name of this extension. Instead of everything being based on `drm-copilot`. I would like to call it `drm-harness`. What started out as a copilot harness has become a claude and codex first agentic harness and toolset. So the name needs to change."

Measured 2026-11-28 on main `839a6b206`: the strings `drm-copilot`, `drmCopilot`, and `drm_copilot` appear in about 1,900 tracked files (about 9,200 occurrences) outside `.dev/`, and 318 files reference `mcp__drm-copilot__` tool names.

## Owner Decisions (2026-11-28)

- D1, depth: full rename. This covers:
  - the VS Code extension id and folder `extensions/drm-copilot`;
  - the npm package `@danmoisan/drm-copilot-mcp`;
  - the MCP server key `drm-copilot`, so tool names become `mcp__drm-harness__*`;
  - command ids `drmCopilotExtension.*`, settings keys, and folder names;
  - the Python distribution `drm-copilot-discovery` and the import package `drm_copilot_discovery`.

  Historical records of finished work under `.dev/` stay unchanged, as D1a defines.
- D1a (amends D1, 2026-11-28): the rename tool's exclusion list covers records of finished work only. That means `.dev/completed/`, `.dev/archive/`, `.dev/potential/promoted/`, and any `.dev/active/<folder>` whose GitHub issue is closed at execution time. The tool rewrites the `.dev/active/` folders of issues that are still open at execution time, including their plans, so those plans stay valid after the rename. The tool determines open and closed status at run time with `gh issue view` (read-only), not from a list frozen at planning time. GitHub issue bodies are not edited.
- D2, publishing: publish new listings `DanMoisan.drm-harness` and `@danmoisan/drm-harness-mcp`. Mark the old Marketplace extension as deprecated in favor of the new one, and run `npm deprecate` on the old package with a pointer to the new one.
- D3, repository: the owner renames the GitHub repository from `drmoisan/drm-copilot` to `drmoisan/drm-harness` in GitHub settings after the code rename merges. GitHub redirects old URLs and remotes. Renaming the local folder changes the Claude Code per-project memory path, so the memory directory must be moved with it; record the steps in a runbook.
- D4, timing: plan as an epic now; execute only after #1248 and the 2026-11-28 four-item parallel run have merged, and run with no other work in flight.

## Proposed Behavior

- A deterministic rename tool (TypeScript or PowerShell; no new Python) with an explicit mapping table (for example `drm-copilot` to `drm-harness`, `drmCopilotExtension` to `drmHarnessExtension`, `drm_copilot` to `drm_harness`, `mcp__drm-copilot__` to `mcp__drm-harness__`) and an exclusion list (finished-work records per D1a: `.dev/completed/`, `.dev/archive/`, `.dev/potential/promoted/`, and each `.dev/active/` folder whose issue is closed at run time; lock files regenerated rather than edited, external URLs that must keep the old name until D3). The epic executes the sweep by running the tool, not with hand edits. That way, files added by in-flight work before execution starts are covered, and the plan does not go stale.
- Path renames with `git mv`. Harness sources are renamed, and every generated surface and bundle copy is regenerated through `Invoke-HarnessGeneration.ps1`.
- Compatibility for existing users and destination repositories:
  - a one-time settings migration from the old settings keys to the new ones;
  - the old command ids kept as deprecated aliases for one release;
  - a push-down refresh path that rewrites `.mcp.json`, hook matchers, and permission rules in destination repositories from `drm-copilot` to `drm-harness`, reported by `.push-down-integration-needed.json` when a destination still uses the old names.

  Research decides whether the MCP server also accepts the old server key during a transition period.
- Release: new listings per D2, release workflows and secrets checked against the new ids, the old listings deprecated after the new ones are live.
- A guard (CI check) that fails when the old name reappears outside the exclusion list.

## Acceptance Criteria (early draft)

- [ ] No occurrence of the old names remains outside the exclusion list; the CI guard enforces it.
- [ ] The tool rewrites the `.dev/active/` folders, including plans, of issues open at run time and excludes those of issues closed at run time; issue state is read at run time with `gh issue view` (read-only), and no GitHub issue body is edited (D1a).
- [ ] The dry-run report lists each `.dev/active` folder with its issue state and its include or exclude decision (D1a).
- [ ] The extension packages, installs, and runs as `DanMoisan.drm-harness`; the MCP server runs as `@danmoisan/drm-harness-mcp` under the key `drm-harness`.
- [ ] All hooks, permission rules, agent tool lists, and skills use `mcp__drm-harness__*`, and the enforcement hooks still match (verified by their tests).
- [ ] Existing user settings migrate; old command ids work for one release with a deprecation notice.
- [ ] A destination repository with an old push-down converts to the new names through push-down plus `push-down-integration`.
- [ ] The Python discovery runtime imports as `drm_harness_discovery`, with all callers updated.
- [ ] New listings are published, and the old Marketplace and npm listings are deprecated with a pointer.
- [ ] A runbook covers the GitHub repository rename, the local folder rename, and the Claude Code memory directory move.
- [ ] The full CI suite passes on the integration PR.

## Constraints & Risks

- It touches most files, so it must run alone (D4). Epic children should be split by surface (rename tool and guard; extension and MCP ids plus compatibility; harness sources and regeneration; Python runtime; release and deprecation; runbook) so they can merge without overlapping.
- The Marketplace publisher token and npm token must allow the new names; the release workflows have known issues (#723, #724).
- Hook matchers that miss a renamed tool name fail open or closed silently. Tests must cover every renamed matcher.
- No new Python; parallel-only test runs; evidence append-only; no absolute paths in artifacts.

## Next Step

- [ ] Plan via `/epic-plan`, execution held until D4 is met.
