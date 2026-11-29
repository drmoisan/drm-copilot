# `drm-harness-rename-tool-and-guard` — User Story

- Issue: #1250
- Parent: epic #1249 (`drm-harness-rename`), wave 0
- Owner: drmoisan
- Status: Draft
- Last Updated: 2026-11-29

## Story Statement

- As the executor of a surface child of epic #1249, I want to run one deterministic rename tool with my surface name, so that my sweep covers exactly my files at execution time, including files added after planning, and never touches another surface's files or a record of finished work.
- As the repository owner, I want a dry-run report that lists every file, occurrence count, path rename, and `.dev/active` folder decision before anything is written, so that I can review the sweep and confirm that closed-issue records are left unchanged.
- As the residual child's executor, I want a guard that each surface switches on with its own marker file and that I can switch to full enforcement at the end, so that the old name cannot reappear in a renamed surface and no two children edit the same guard configuration.

## Problem / Why

Epic #1249 renames the product from `drm-copilot` to `drm-harness` across about 1,800 tracked files. The owner requires that the sweep be executed by a deterministic rename tool with an explicit mapping table and exclusion list, run at execution time, so that files added by in-flight work are covered and plans do not go stale. A CI guard must then prevent the old name from reappearing.

## Personas & Scenarios

- Persona: surface-child executor (an atomic executor or orchestrator running one of the extension, python, harness, push-down, release, or residual children).
  - Works in an isolated worktree with `gh` authentication and the `main` harness.
  - Cares about touching only its own surface and producing a reviewable, reproducible sweep.
  - Constrained by parallel-only test runs, append-only evidence, and no absolute paths in artifacts.
  - Frustrated by plans that go stale when other work lands before execution.
- Persona: repository owner.
  - Reviews the integration PR and the dry-run evidence.
  - Cares that records of finished work and GitHub issue bodies are unchanged, and that the repository slug `drmoisan/drm-copilot` stays until the GitHub rename (D3).
- Persona: CI reviewer.
  - Reads the `product-rename-guard / Product Rename Guard` check on every pull request.
  - Expects a finding line that names the path, line, column, token, and surface.

- Scenario: python child sweep.
  - The python child's executor runs `Invoke-ProductRename.ps1 -Surface python -DryRun -ReportPath <feature>/evidence/other/rename-dry-run.<timestamp>.md`.
  - The tool reads the tracked tree, rejects nothing (no collisions), looks up each `.dev/active` folder's issue state once, and writes the report.
  - The executor reviews the Files and Path Renames sections, then runs `-Surface python -Apply` on a clean tree.
  - The tool rewrites the python surface's files and moves `packages/discovery-runtime/src/drm_copilot_discovery` with `git mv`.
  - A second dry run reports zero changes. The executor adds `scripts/product-rename/enforced/python.json`, and the guard now fails any reintroduced token in the python surface.
- Scenario: lookup failure.
  - During a dry run, `gh issue view` fails for one folder's issue.
  - The tool does not stop and does not prompt; it reports the folder as `LOOKUP_FAILED` with decision `exclude`, so the folder is not rewritten.
- Scenario: full enforcement.
  - After all surface children have merged into the integration branch, the residual child sweeps the remainder and adds `scripts/product-rename/enforced/full.json`.
  - The guard then scans every tracked path outside the exclusions and `.dev/**`.

## Acceptance Criteria

Each criterion is verified by the spec acceptance criterion named in parentheses and its named Pester test or deterministic check.

- [ ] US-01 Running the tool twice on the same tree produces identical reports, and a run after an apply reports zero changes (spec AC-03, `Invoke-ProductRename.Tests.ps1`).
- [ ] US-02 A path claimed by two surfaces stops the tool with `PRODUCT_RENAME_SURFACE_COLLISION`, unclaimed paths are reported as `residual`, the committed surface table encodes the epic's surface reassignments (X-6) and has no collision before or after the extension folder move, and the extension run carries the old-folder path references in other surfaces' files with its folder move (X-3) (spec AC-04, AC-05, and AC-12, `ProductRename.Surface.Tests.ps1`, `ProductRename.RepoGate.Tests.ps1`).
- [ ] US-03 Excluded paths (D1a, P2, and the epic's permanent exclusions X-4), lock files, the frozen persisted identifiers and repository slug (X-1), and the line-scoped literals (X-5) are never rewritten; `.dev/active` folders of open issues, bound through the `Issue: #N` line of `issue.md` (X-8), are included, and folders with no binding or of closed, mismatched, or failed-lookup issues are excluded and reported (spec AC-01, AC-06, AC-07, and AC-19, `ProductRename.Mapping.Tests.ps1`, `Invoke-ProductRename.Tests.ps1`).
- [ ] US-04 Issue state is read at run time only through `gh issue view <N> --json state`, and no gh call edits, comments on, closes, or creates an issue (spec AC-07, `Invoke-ProductRename.Tests.ps1`).
- [ ] US-05 The dry-run report lists each `.dev/active` folder with its issue state and its include or exclude decision (spec AC-08, `ProductRename.Report.Tests.ps1`).
- [ ] US-06 Path renames are performed with `git mv`, deepest first, and a dry run writes no file (spec AC-09 and AC-11, `Invoke-ProductRename.Tests.ps1`).
- [ ] US-07 The guard fails on a reintroduced old-name token in a surface with a marker, passes a clean marked surface, ignores surfaces without a marker, rejects invalid markers, and in full-enforcement mode checks every non-excluded path (spec AC-13 and AC-14, `Invoke-ProductRenameGuard.Tests.ps1`).
- [ ] US-08 This child renames nothing in the product, ships no marker (one-time scope evidence at this child's head), and the guard passes on the current tree (spec AC-15, `ProductRename.RepoGate.Tests.ps1`, which accepts the valid markers later children add).
- [ ] US-09 Line coverage is >= 85% for each new PowerShell production file (spec AC-17).
- [ ] US-10 The guard CI job runs on pull requests and reports success on the integration PR (spec AC-18; pending integration CI, `child_ci: integration_only`).

## Non-Goals

- Renaming any product file, folder, identifier, package, or listing; the surface children do that by running this tool.
- Adding any marker file under `scripts/product-rename/enforced/`.
- Editing GitHub issue bodies, using the GitHub sub-issue API, or renaming the GitHub repository (D3).
- Rewriting records of finished work (D1a) or the epic's own records (P2).
- Regenerating lock files or hash-coupled files; the owning children do that.
- Changing `scripts/ci/CiRequiredGate.psm1`.
