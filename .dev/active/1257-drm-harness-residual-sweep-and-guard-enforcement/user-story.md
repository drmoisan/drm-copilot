# `drm-harness-residual-sweep-and-guard-enforcement` — User Story

- Issue: #1257
- Owner: drmoisan
- Status: Draft
- Last Updated: 2026-11-29T02-38

## Story Statement

- As a repository maintainer, I want the rename tool to sweep every remaining path and the guard to enforce the whole tree, so that the old product name cannot remain or reappear outside the documented exclusions.
- As a destination-repository user, I want the shared schemas, examples, configuration, and open work plans to use the new name consistently, so that the artifacts I receive and the plans I continue are valid after the rename.

## Problem / Why

After the surface children sweep their surfaces, the remainder of the tree (`schemas/`, `examples/`, `tests/fixtures/`, `config/`, `docs/`, `.devcontainer/`, other workflows, root files such as `README.md`, `quality-tiers.yml`, `.gitignore`, `.github/dependabot.yml`) still names `drm-copilot`. Under owner decision D1a, the `.dev/active/` folders of issues open at execution time, including their plans, must also be rewritten so those plans stay valid.

## Personas & Scenarios

- Persona: repository maintainer
  - Owns the rename epic and reviews the integration pull request.
  - Needs a sweep that is produced by the tool, auditable from its reports, and free of hand edits.
  - Constraint: records of finished work, evidence, and GitHub issue bodies must not change.
- Scenario: the maintainer runs the final child after all other children merge.
  - The maintainer records a whole-tree dry-run report and reviews each `.dev/active` folder's issue state and include or exclude decision.
  - If the report shows an unmapped old-name form or a missing required exclusion, the run stops and the finding goes to the tool child.
  - Otherwise the maintainer applies the residual surface, regenerates staged discovery resources, adds the residual marker, and runs the whole-tree check and the guard in full-enforcement mode.
  - The expected outcome is a zero-change whole-tree run and a passing guard.
- Persona: destination-repository user
  - Receives pushed-down harness files and schemas and continues open work from existing plans.
  - Needs identifiers and plans consistent with the renamed product.
- Scenario: the user continues an open issue after the rename.
  - The open issue's plan under `.dev/active/` names the new paths and identifiers, so its tasks remain executable.
  - Repository URLs that must resolve today still name the current repository until the owner renames it.

## Acceptance Criteria

- [ ] The whole-tree dry-run report lists each `.dev/active` folder with its issue state (read at run time, read-only) and its include or exclude decision.
- [ ] Open-issue `.dev/active/` folders are rewritten; closed-issue folders, `.dev/completed/`, `.dev/archive/`, `.dev/potential/promoted/`, the epic's own records, evidence under `.dev/active/*/evidence/`, and the runbook show no change against the merge base; no GitHub issue body is edited.
- [ ] The run halts before the apply, with the finding recorded and no hand edit, when the dry run reports an unmapped old-name form or a required exclusion is missing from the tool.
- [ ] The URN and `drm-copilot.dev` schema identifiers are renamed, and `drmoisan/drm-copilot` repository slug URLs keep the old name until the owner renames the repository.
- [ ] Staged discovery resources match their sources (the build script's check mode passes) and `Invoke-HarnessGeneration.ps1 -Check` reports no drift.
- [ ] A whole-tree tool run after the apply reports zero remaining changes, and the guard in full-enforcement mode passes locally; the guard CI result is pending integration CI.
- [ ] Every test suite that reads residual content passes in the final QA run (one parallel run per gate); full CI on the integration PR is pending integration CI.

## Non-Goals

- Hand edits to swept content, or changes to the rename tool; a defect found in the tool is reported to the tool child.
- Renaming the GitHub repository (owner action under D3) and lifting the slug exclusion.
- Editing GitHub issue bodies, finished-work records, or evidence artifacts.
- Reassigning surfaces to resolve lockstep ordering (D-R3); that is an epic-level decision.
- Publishing or deprecating listings, and ruleset edits (owner actions).
- Executing any part of this feature before the epic's D4 conditions hold.
