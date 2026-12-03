# marketplace-trusted-publishing (Spec)

- **Issue:** #724
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-03T20-27
- **Status:** Draft
- **Version:** 0.3

## Context
- Summary: the `Publish to Marketplace` step of job `publish` in `.github/workflows/publish-extension.yml` publishes with `vsce publish --pat` and the repository secret `VSCE_PAT`. Azure DevOps retired global personal access tokens on 2026-12-01 (the earlier token had already expired on 2026-09-27), so every extension release fails at that step.
- Observed environment: GitHub Actions, `ubuntu-latest`, tag push matching `v*`.
- Impact: every VS Code extension release is blocked until the workflow authenticates without a PAT.
- First observed: v1.1.12 release failure on 2026-09-27; permanent since 2026-12-01.

## Repro & Evidence
- Steps: push a `v*` tag; the `publish` job reaches the publish step.
- Expected: the extension publishes. Actual: authentication fails because the PAT is retired or expired.
- Frequency: always.

## Scope & Non-Goals
- In scope: the `publish` job permissions and publish command; the stale CI/CD text in `extensions/drm-copilot/PUBLISHING.md`; the extension release text in `README.md`; one Pester structural regression test.
- Out of scope: the manual `vsce login` PAT guidance in `PUBLISHING.md` One-Time Setup, the `pull_request` trigger and paths, the tag guard, the npm publish workflow, release tagging, and the Marketplace-side policy (owner-configured).
- Excluded: no tag is created and no release is run.

## Root Cause Analysis
- Root cause: the workflow authenticates with a long-lived PAT, a credential type Azure DevOps no longer issues.
- Evidence: `vsce publish --help` of the latest release (4.1.1, verified 2026-12-03) lists `--oidc`; the VS Code publishing documentation specifies Trusted Publishing with job permissions `contents: read` and `id-token: write`.
- Affected: `.github/workflows/publish-extension.yml`, `extensions/drm-copilot/PUBLISHING.md`, `README.md`.

## Proposed Fix

### Design summary (what changes where):
- Job `publish` gains job-level `permissions` with `contents: read` and `id-token: write`; the publish step runs `npx --yes @vscode/vsce publish --oidc`. The test job keeps default permissions.

### Boundaries and invariants to preserve:
- The step keeps its `if: startsWith(github.ref, 'refs/tags/v')` guard and `working-directory`. The job declares no `environment:` key, because the Marketplace policy has an empty environment. `vsce` stays unpinned (decision D-3).

### Dependencies or blocked work:
- The Marketplace Trusted Publishing policy (owner drmoisan, repository drm-copilot, workflow publish-extension.yml, empty environment) already exists.

### Implementation strategy (what changes, not sequencing):

#### Files/modules to change:
- `.github/workflows/publish-extension.yml`, `extensions/drm-copilot/PUBLISHING.md`, `README.md`, and new `tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1`.

#### Rollback/feature-flag considerations (if applicable):
- Revert the commit; no flag.

### Technical specifications (interfaces/contracts):

#### Backward-compatibility expectations:
- No secret is required for extension publishing; `VSCE_PAT` is no longer read by any workflow.

## Assumptions, Constraints, Dependencies
- The Marketplace credential lives 15 minutes and each GitHub OIDC token exchanges once; the `publish` step runs once per job.
- Constraint: no new Python; Pester only.

## Data / API / Config Impact
- Workflow permissions change only on the `publish` job. No API or schema change.

## Test Strategy
- Regression test: `tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1` reads the workflow as text (the technique of `PublishMcpNpmWorkflow.Tests.ps1`) and asserts the `publish` job permissions, the publish command, the absence of `--pat` and `VSCE_PAT`, the tag guard, and the absence of `environment:`; it is written first and fails until the workflow is fixed.
- Edge cases: the `test` job must not gain permissions (no top-level `permissions:` key).
- Toolchain: PowerShell format, lint, Pester through the launcher. No production code changes, so there is no coverage delta.
- Manual validation: the PR run of the workflow is green (publish step skipped by its tag guard).

## Acceptance Criteria
- [x] AC-1: Job `publish` declares `permissions` with `contents: read` and `id-token: write`, and the workflow declares no top-level `permissions:` key.
- [x] AC-2: The publish step runs exactly `npx --yes @vscode/vsce publish --oidc` under the unchanged tag guard, and the workflow contains neither `--pat` nor `VSCE_PAT`.
- [x] AC-3: Job `publish` declares no `environment:` key.
- [x] AC-4: `PUBLISHING.md` and `README.md` state that extension publishing uses Marketplace Trusted Publishing through `vsce publish --oidc`, needs no secret, and that the policy is configured in the Marketplace publisher management page; README still states that npm publishing uses OIDC with no npm token.
- [x] AC-5: Regression tests in `tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1` fail before the workflow fix and pass after it.
- [x] AC-6: No existing test or contract suite is broken (full Pester gate has no new failure against the Phase 0 baseline).
- [x] AC-7: Full toolchain pass completed (format, lint, test) and the PR run of `publish-extension.yml` is green.
- [x] AC-8: Job `publish` runs `actions/setup-node` with `node-version` 22 or later.
- [x] AC-9: Both vsce invocations of job `publish` are pinned to `@vscode/vsce@^4.1.1`, the same range for `package` and `publish`.
- [ ] AC-10: The PR run of `publish-extension.yml` is green and its log shows `npm ci` and `vsce package` succeeding under Node 22 for job `publish` (CI-dependent; stays unchecked until S9).

## Revision 0.3
- Decision D-3 (vsce unpinned) is superseded. The `--oidc` option exists only from `@vscode/vsce` 4.1.1, which declares Node 22 or later in its engines. Job `publish` ran Node 20 with an unpinned vsce, so `npx` resolved an older engine-compatible release without the option and the v2.0.3 tag run failed with an unknown-option error.
- Job `publish` now runs Node 22, and both vsce invocations use `@vscode/vsce@^4.1.1`. Job `drm-copilot-extension-tests` stays on Node 20.

## Risks & Mitigations
- Risk: the Marketplace policy does not match the workflow identity. Mitigation: no `environment:` key; file name unchanged.
- Risk: an unpinned `vsce` resolves a version without `--oidc`. Mitigation: decision D-3 accepted; latest verified 4.1.1.

## Rollout & Follow-up
- Release steps: merge, then the owner tags the next release; the publish run is the live proof.
- Links: issue #724.
