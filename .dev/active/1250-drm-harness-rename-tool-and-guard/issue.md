# drm-harness-rename-tool-and-guard (Issue #1250)

- Date captured: 2026-11-29
- Author: epic-planner (epic #1249, drm-harness-rename)
- Status: Promoted -> .dev/active/1250-drm-harness-rename-tool-and-guard/ (Issue #1250)

- Issue: #1250
- Issue URL: https://github.com/drmoisan/drm-copilot/issues/1250
- Last Updated: 2026-11-29
- Work Mode: full-feature

## Problem / Why

Epic #1249 renames the product from `drm-copilot` to `drm-harness` across about 1,800 tracked files. Owner design requirement: the sweep is executed by a deterministic rename tool with an explicit mapping table and exclusion list, run at execution time, so files added by in-flight work before execution are covered and plans do not go stale. A CI guard must then stop the old name from reappearing.

## Proposed Behavior

- A PowerShell 7.4 tool (no new Python) under the repository's PowerShell library layout, with:
  - an explicit, versioned mapping table (longest-first, case-sensitive; see the epic Shared Design);
  - the surface table from `.dev/epics/drm-harness-rename/epic.md` encoded as data, with a check that rejects a path claimed by two surfaces and reports unclaimed paths as `residual`;
  - an exclusion list per D1a and epic planner decision P2 (the epic home, the epic's own child `.dev/active/` folders, the tool's mapping and fixtures, the guard fixtures, the runbook), lock files, and external URLs that keep `drmoisan/drm-copilot` until D3;
  - run-time issue-state lookup for each `.dev/active/<folder>` with `gh issue view` (read-only) behind an injectable adapter, so tests never call the network;
  - `-Surface <name>`, `-DryRun`, and apply modes; content rewrite plus `git mv` path renames;
  - a dry-run report listing each file with occurrence counts, each path rename, and each `.dev/active` folder with its issue state and include or exclude decision.
- A guard script and CI job that fail when an old-name token appears in an enforced surface. A surface is enforced when its own marker file exists (one file per surface, so children never edit a shared file). A full-enforcement mode for the residual child to switch on at the end.
- This child renames nothing in the product; it ships the tool, the guard, tests, and the guard CI job only.

## Acceptance Criteria (early draft)

- [ ] The tool applies the mapping table deterministically: two runs on the same tree produce identical output and the second run reports zero changes.
- [ ] A path claimed by two surfaces makes the tool fail with a named error; unclaimed paths are reported as `residual`.
- [ ] Excluded paths (D1a and P2) are never rewritten; `.dev/active/` folders of issues open at run time are rewritten, those of closed issues are excluded, and issue state is read at run time through `gh issue view` (read-only). No GitHub issue body is edited.
- [ ] The dry-run report lists each `.dev/active` folder with its issue state and its include or exclude decision.
- [ ] Path renames are performed with `git mv`.
- [ ] The guard fails on a fixture that reintroduces an old-name token in an enforced surface, passes when the surface is clean, and ignores surfaces without a marker; full-enforcement mode checks every non-excluded path.
- [ ] Tests cover mapping order, case handling, exclusions, surface collisions, issue-state adapter results (open, closed, lookup failure fails closed), dry-run output, and guard modes; line coverage >= 85% on new PowerShell.
- [ ] The guard CI job runs on pull requests (verification pending integration CI under `child_ci: integration_only`).

## Constraints & Risks

- No new Python; parallel-only test runs; no temporary files in tests; no absolute paths in artifacts.
- Binary files must be skipped; line endings must be preserved.
- Lookup failure for an issue must fail closed (exclude and report), not rewrite.

## Next Step

- [ ] Promote (feature) and prepare under epic #1249.
