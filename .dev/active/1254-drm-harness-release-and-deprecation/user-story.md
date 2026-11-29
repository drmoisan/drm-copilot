# drm-harness-release-and-deprecation — User Story

- Issue: #1254
- Owner: drmoisan
- Status: Draft
- Last Updated: 2026-11-28

## Story Statement

- As the maintainer releasing the renamed product, I want the release workflows, scripts, and documents to use the new names and a recorded publish-then-verify-then-deprecate procedure, so that the first release of `DanMoisan.drm-harness` and `@danmoisan/drm-harness-mcp` can be run after merge without improvisation and without a failing daily reconciliation.
- As an existing user of the old extension or the old npm package, I want the old listings to point to the new ones and the changelog to describe the migration, so that I can move to the new listings without losing settings or breaking my commands.

## Problem / Why

Owner decision D2 requires new Marketplace and npm listings and deprecation of the old ones. Publishing is irreversible and happens only from `main` after the integration PR merges, so this child prepares the workflows and the procedure and performs no publish. Two known issues bear on the release: the Marketplace token path expires (#724, fixed here by Trusted Publishing), and the npm verify window (#723, already fixed, recorded as context).

## Personas & Scenarios

- Persona: maintainer (repository owner)
  - Runs releases through the existing patch-bump and tag-push scripts.
  - Needs each irreversible step ordered, with a check after it and a recovery path.
  - Owns the credentials and policies that an agent cannot read or create.
- Scenario: first release of the renamed listings
  - Trigger: the integration PR has merged and CI on `main` is green.
  - Steps: confirm the new names are unclaimed; bootstrap the npm package and create the trusted-publisher record; create the Marketplace policy; run the version bump and the tag push; verify both listings and dispatch `verify-published-releases`; then deprecate the old npm package and request deprecation of the old Marketplace extension.
  - Obstacle: a red verify step after a green publish step; the runbook directs the maintainer to query the registry and push the paired extension tag instead of re-publishing.
  - Expected outcome: both new listings are live and verified before any deprecation.
- Persona: existing user of the old listings
  - Has the old extension installed or the old package configured.
  - Wants a clear pointer to the replacement and unchanged behavior after migrating.
- Scenario: user sees the deprecation
  - The old npm package shows a deprecation message naming the new package; the old Marketplace extension is listed as deprecated with the new extension as the alternative; the changelog describes the rename, the settings migration, and the deprecated command aliases.

## Acceptance Criteria

- [ ] The release workflows, release scripts, `PUBLISHING.md`, and `CHANGELOG.md` were rewritten by the rename tool (dry-run then apply) and reference the new extension folder and package; actionlint passes locally.
- [ ] `publish-extension.yml` uses Marketplace Trusted Publishing (`--oidc`, `id-token: write`) with no `VSCE_PAT` reference, pinned by a new Pester suite.
- [ ] The daily reconciliation ignores tags at or below the last pre-rename version, with the floor read from `packages/mcp-server/package.json` at execution time and boundary cases covered by tests.
- [ ] The runbook in this feature folder gives the ordered publish, verify, and deprecate procedure with a verification check per step, the recovery path for a red verify step, the token-scope findings with an owner action each, and the exact npm and Marketplace deprecation texts.
- [ ] `PUBLISHING.md` points to issue #1254 for the one-time procedure using new names only, and `CHANGELOG.md` describes the rename, the migration, the deprecated aliases, and the planned deprecation of the old listings.
- [ ] No old-name token remains in the release surface outside the tool's exclusion mechanism, the release surface marker exists, and the guard passes for it.
- [ ] No publish, tag push, deprecation, or token change was performed by this child.
- [ ] Workflow behavior on the integration PR is green — pending integration CI.

## Non-Goals

- Publishing, tagging, deprecating, or changing any token or policy during the epic.
- Renaming the GitHub repository (owner action under D3) and updating trusted-publisher records after it, which the runbook records as a handoff.
- Editing the rename tool's tables, release scripts the tool reports as residual, or GitHub issue bodies.
- Adding a CI job that runs actionlint.
