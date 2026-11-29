# drm-harness-residual-sweep-and-guard-enforcement (Issue #1257)

- Date captured: 2026-11-29
- Author: epic-planner (epic #1249, drm-harness-rename)
- Status: Promoted -> .dev/active/1257-drm-harness-residual-sweep-and-guard-enforcement/ (Issue #1257)

- Issue: #1257
- Issue URL: https://github.com/drmoisan/drm-copilot/issues/1257
- Last Updated: 2026-11-29
- Work Mode: full-feature

## Problem / Why

After the surface children sweep their surfaces, the remainder of the tree (`schemas/`, `examples/`, `tests/fixtures/`, `config/`, `docs/`, `.devcontainer/`, other workflows, root files such as `README.md`, `quality-tiers.yml`, `.gitignore`, `.github/dependabot.yml`) still names `drm-copilot`. Under owner decision D1a, the `.dev/active/` folders of issues open at execution time, including their plans, must also be rewritten so those plans stay valid.

## Proposed Behavior

- Run the rename tool's dry run over the whole tree first and record the report, including each `.dev/active` folder with its issue state and include or exclude decision (D1a).
- Run the tool with `-Surface residual`, which includes the open-issue `.dev/active/` folders (issue state read at run time with `gh issue view`, read-only) and excludes the epic's own records (planner decision P2).
- Add the residual guard marker and switch the guard to full-enforcement mode so every non-excluded path is checked.
- Confirm the tool reports zero remaining changes over the whole tree.

## Acceptance Criteria (early draft)

- [ ] The dry-run report lists each `.dev/active` folder with its issue state and its include or exclude decision.
- [ ] Open-issue `.dev/active/` folders are rewritten, closed-issue folders and other finished-work records (`.dev/completed/`, `.dev/archive/`, `.dev/potential/promoted/`) are unchanged, and no GitHub issue body is edited.
- [ ] A whole-tree tool run reports zero changes; the guard in full-enforcement mode passes.
- [ ] Every test suite affected by fixture or schema renames passes in the final QA run (parallel); full CI on the integration PR is pending integration CI.

## Constraints & Risks

- Runs last; the tree it sweeps depends on what in-flight work added before execution, which is why the tool runs at execution time.
- Schema `$id` URLs that embed the repository name may need to keep the old URL until D3; research decides and records the exclusion.

## Next Step

- [ ] Promote (feature) and prepare under epic #1249.
