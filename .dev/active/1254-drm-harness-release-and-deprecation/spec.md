# drm-harness-release-and-deprecation — Spec

- **Issue:** #1254
- **Parent:** epic #1249 (`drm-harness-rename`), wave 2, complexity C2
- **Owner:** drmoisan
- **Last Updated:** 2026-11-28
- **Status:** Draft
- **Version:** 1.0

## Overview

Owner decision D2 publishes new listings `DanMoisan.drm-harness` and `@danmoisan/drm-harness-mcp`, deprecates the old Marketplace extension in favor of the new one, and runs `npm deprecate` on the old package. This child prepares the release surface for those listings and records the ordered post-merge procedure. It performs no publish, tag push, deprecation, or token change (epic decision P5).

Execution-time context: the upstream child `drm-harness-extension-and-mcp-identity` has merged. The extension folder is `extensions/drm-harness`, the extension id is `DanMoisan.drm-harness`, and the MCP package is `@danmoisan/drm-harness-mcp`. Every requirement below holds in that post-move tree. The authoritative findings are in `research/research.md` in this feature folder.

## Behavior

### B1. Mechanical sweep through the rename tool

- The release surface is rewritten only by running the rename tool (wave-0 child `drm-harness-rename-tool-and-guard`) with the release surface selected, first in dry-run mode and then in apply mode. No swept content is edited by hand.
- The dry-run report is recorded as evidence before apply. The report is compared with the release inventory in the research: workflows `publish-*.yml` and `verify-published-releases.yml`, the extension `PUBLISHING.md` and `CHANGELOG.md`, and the release scripts (including the packaging script whose file name carries the old token and is renamed by the tool through `git mv`). A release script reported by the tool as residual is recorded as a gap in evidence and left to the residual child. The tool's surface table is not edited from this child.
- Precondition: the tool's parameter spellings, guard invocation, and release-surface marker path are taken from the merged tool child. This child references the tool interface by name only and does not invent paths or parameters. If the merged tool lacks a surface selector, dry-run mode, apply mode, or marker mechanism, the executor stops and reports.
- The release surface marker is added exactly as the merged tool child specifies, after the surface is clean, and the guard passes for the release surface.

### B2. Hand-design items

| Item | Content | Handling |
| --- | --- | --- |
| H1 | Deprecation text names the old listings | Kept out of every swept file. It lives only in the runbook in this feature folder (B5), which is excluded from the sweep during the epic and, after closure, by decision D1a. |
| H2 | Reconciliation sweep in `verify-published-releases` compares every historical `mcp-server-v*` tag with the new package | Add an exclusive version floor (B4). |
| H3 | `CHANGELOG.md` released history and old-name text in the new rename bullets | Use the tool's per-file or per-segment exclusion mechanism if it provides one: the released `[0.0.1]` section stays byte-identical, and the new rename bullets keep their old-name text. Precondition: if the tool provides no exclusion mechanism, the executor stops and reports to the orchestrator. It does not edit the tool's mapping or exclusion tables from this child. |
| H4 | `publish-extension.yml` authenticates with `vsce publish --pat ${{ secrets.VSCE_PAT }}` | Move to Marketplace Trusted Publishing (B3). |

The research also lists H5 (first-publish window in which `.mcp.json` and the Codex pin reference a package version that is not yet published). It is not removable in this child and is documented in the runbook only.

### B3. Marketplace Trusted Publishing (#724, decision OD-1254-1)

- `publish-extension.yml` publishes with `vsce publish --oidc`. The publish job declares `permissions` with `contents: read` and `id-token: write`. The publish step stays guarded on a `v*` tag ref. The `pull_request` trigger paths and the `needs` job name use the new extension folder and job identity produced by the sweep.
- No `VSCE_PAT` reference remains in the workflow. No `NPM_TOKEN` or `NODE_AUTH_TOKEN` reference is added to any workflow (the existing npm token guard test stays green).
- The owner's Trusted Publishing policy for `publish-extension.yml` on the publisher page is a prerequisite recorded in the runbook, with the documented fallback (manual first publish by the owner) if a policy cannot authorize a first publish.
- A new Pester contract suite under `tests/scripts/workflows/` pins the workflow (B7).
- Context only (decision OD-1254-2): #723 (npm verify window) is already fixed in the tree. The runbook records that a red verify step after a green publish step is not a failed release and points to the existing operator runbook for missed npm publishes.

### B4. Reconciliation floor (H2, decision OD-1254-4)

- The reconciliation in `verify-published-releases` gains an exclusive version floor: only `mcp-server-v*` tags whose version is strictly greater than the floor are compared with the published versions of the package.
- The floor value is the last pre-rename `packages/mcp-server/package.json` version, read from that file at execution time on the integration base. It is never hard-coded in the script, workflow, or tests (tests pass the floor as an input).
- Version comparison uses a numeric version type. The existing set-difference function stays pure; logic lives in the release script, not inline in workflow YAML. A new `pwsh` step, if any, follows `.claude/rules/ci-workflows.md` (reset the exit code after a deliberately failing nested command).
- Invalid floor strings fail with a specific error and do not silently disable the filter.

### B5. Publish, verify, deprecate procedure (P5)

- The procedure is a runbook file in this feature folder (the file is named by the plan). It is the only place that names the old listings.
- `PUBLISHING.md` gains a short section, written with new names only, stating that the first release of the renamed listings follows the one-time procedure recorded in issue #1254. It refers to the issue number, not to a file path. The stale `## CI/CD (Future)` section is updated to describe the existing workflows.
- The runbook records, in order, with a verification check per step: preconditions (main contains the rename merge with green CI; both new names re-checked as unclaimed; repository visibility and #723/#724 states); owner npm bootstrap of the new package with a non-colliding prerelease version on a non-`latest` dist-tag; npm trusted-publisher record for `publish-mcp-npm.yml` (completion window per the npm documentation, re-confirmed at execution); Marketplace Trusted Publishing policy; version bump through `Invoke-FullRelease.ps1` and its PR; tag push through `Invoke-ReleaseTagPush.ps1`; verification of both listings and a manual dispatch of `verify-published-releases`; recovery from a red verify step (query the registry, do not re-publish, push the paired extension tag); deprecation only after both listings verify; handoff after the repository rename (D3) to update the trusted-publisher record, the Marketplace policy, and manifest repository URLs.
- The release version is the next patch version produced by the existing automation. A hand-edited bump is not used.
- Token-scope findings are recorded in the runbook with the owner action for each: `VSCE_PAT` validity and the retirement of global Azure DevOps PATs on 2026-12-01; `NPM_TOKEN` scope for a new package name (not used by any workflow, so only relevant to a token-based bootstrap); npm and Marketplace policy creation. Values and scopes are not readable by an agent; the findings state which checks are owner-only.
- Deprecation text, specified verbatim in the runbook:
  - npm: `npm deprecate "@danmoisan/drm-copilot-mcp" "This package was renamed. Use @danmoisan/drm-harness-mcp instead. @danmoisan/drm-copilot-mcp receives no further releases."` (with `--otp` when two-factor is required; verification reads the old package's registry document for a `deprecated` value on each version).
  - Marketplace: a comment request in the VS Code Deprecated extensions discussion thread, naming `DanMoisan.drm-copilot` and its Marketplace link, the replacement `DanMoisan.drm-harness` and its link, the reason (product renamed), the publisher statement, and the migration behavior (settings migration; old command ids kept as deprecated aliases for the period defined by the extension child). `vsce unpublish` is rejected as a deprecation mechanism.
- No step of the procedure runs during the epic.

### B6. CHANGELOG entry

- `extensions/drm-harness/CHANGELOG.md` follows Keep a Changelog 1.1.0 under `## [Unreleased]`. Bullets name the issue in parentheses. Released sections are not modified.
- `### Changed`: the rename (issue #1249): extension id, MCP package, MCP server key and tool prefix, command id prefix, and settings key prefix move from the old names to the new names.
- `### Added`: the one-time settings migration and the deprecated command aliases. Wording and the alias retention period are taken from the merged `drm-harness-extension-and-mcp-identity` spec, not from the research.
- `### Changed` (or `### Removed`): the old listings are deprecated after the first release of the new listings (statement of intent, not a completed action).
- The preamble is rewritten to the new name by the sweep. Old-name text appears only where H3 allows.

### B7. Tests

Every changed behavior has a named test. Dispositions of existing tests (paths shown as they exist at planning time; folder and file names follow the tool's renames at execution):

| Test | Disposition |
| --- | --- |
| `tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1` | Updated mechanically (package operand in the verify step). Other assertions unchanged. |
| `tests/scripts/workflows/VerifyPublishedReleasesWorkflow.Tests.ps1` | Extended: the sweep passes the floor to the reconciliation script. |
| `tests/scripts/workflows/CiChangeScopeWorkflow.Tests.ps1` | Unaffected by this surface (owned by the extension surface); recorded as such. |
| `tests/scripts/dev_tools/test_workflow_npm_token_guard.py` and `npm_token_guard_test_support.py` | Unchanged and green; constrains B3. |
| `tests/scripts/dev-tools/Invoke-ReleaseTagPush.Tests.ps1`, `Invoke-ReleaseVerification.Tests.ps1`, `Invoke-ReleaseVerificationHelpers.Tests.ps1`, `Invoke-FullRelease.Tests.ps1`, `Invoke-MarketplacePublish.Tests.ps1`, `Invoke-FullReleaseFlow.Tests.ps1` | Updated mechanically by the tool. The `Invoke-FullRelease` throw-message substring changes in script and test together. |
| `tests/scripts/dev-tools/Invoke-FullReleaseFlow.*.Tests.ps1` variants and `Invoke-ReleaseTagPushCallSiteBudgets.Tests.ps1` | Unchanged. |
| `tests/scripts/dev-tools/Invoke-ReleaseReconciliation.Tests.ps1` | Extended with floor cases: floor equal to a tag version, floor above all tags, empty tag list, invalid version string, and a mix of tags below and above the floor. |
| `tests/scripts/dev-tools/SideloadedExtensionPublish.Tests.ps1`, `SideloadedExtensionPublish.Invoke.Tests.ps1`, `publish-sideloaded-extension.Tests.ps1` | Updated mechanically. |
| `tests/scripts/powershell/Publish-DrmCopilotExtension.Tests.ps1` | Updated mechanically and renamed to follow the script. The shard-weight config key is owned by the residual child. |
| New `tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1` | Asserts: `id-token: write` and `contents: read` on the publish job; `--oidc` present; `--pat` and `VSCE_PAT` absent; `v*` ref guard on the publish step; `pull_request` trigger paths; `needs` job exists. Mirrors the structure of the npm workflow suite. |

Tests read workflow text from the repository through the same path resolution as existing suites, use in-memory literals for reconciliation cases, and create no temporary files. No existing test file may grow past the file-size limits; new tests go in new files where a file is near a limit. Suite names and file names are final only after the plan confirms them against the tree.

### B8. Validation

- `actionlint` runs locally through `scripts/dev-tools/run-actionlint.ps1` for both changed publish workflows and the verify workflow. No workflow runs actionlint in CI, so no criterion cites a CI actionlint job.
- Workflow behavior (packaging and tests on the `pull_request` runs, rule `modified-workflow-needs-green-run`) is verified on the integration PR (`child_ci: integration_only`). The publish steps themselves are not exercised before the first real publish.
- Mirror check: a task searches the generated copies of the execution-environment brief and `.claude/rules/ci-workflows.md` for statements about `publish-*.yml`, the verify workflow, or release scripts. Any needed change is routed to the harness child; if none is stated, record "no mirror update" as evidence.

## Inputs / Outputs

- Inputs: the merged rename tool and guard interface; the merged extension child spec (aliases, migration behavior); `packages/mcp-server/package.json` version at execution; `research/research.md`.
- Outputs: the swept release surface; `publish-extension.yml` with OIDC; the reconciliation floor; the new and updated Pester suites; the runbook; the `PUBLISHING.md` pointer section; the CHANGELOG entry; the release surface marker; append-only evidence under `evidence/<kind>/` of this folder (dry-run report, applied report, actionlint output, guard result, registry and Marketplace unclaimed checks with timestamps).

## Data & State

No runtime data model changes. The floor is a script input read from a manifest at run time. The runbook is documentation. Evidence is append-only, records scratch locations as the token `SCRATCH`, and contains no absolute paths and no secret values.

## Constraints & Risks

- P5: no publish, tag push, deprecation, or token action during the epic. `tag_or_publish` is an always-refused owner-directive class.
- No new Python. Release logic is PowerShell. Generated harness files change only through their sources and `Invoke-HarnessGeneration.ps1`.
- Parallel-only test runs. The full suite runs only at the Phase 0 baseline and in final QA; task and phase checks use targeted selections.
- PowerShell line coverage is at least 85% for changed files (no branch gate for PowerShell).
- No absolute paths in any artifact.
- Risk: a Marketplace policy may not authorize the first publish of a new extension name. Mitigation: documented fallback in the runbook.
- Risk: window between the integration merge and the first publish in which the pinned package version does not exist (H5). Mitigation: documented sequencing in the runbook.
- Risk: the tool lacks an in-file exclusion mechanism (H3). Mitigation: stop and escalate.

## Implementation Strategy

- Scope: run the tool (dry-run then apply) for the release surface; add the reconciliation floor to the release script and workflow; change the publish authentication; add and extend tests; write the runbook, the `PUBLISHING.md` pointer, and the CHANGELOG entry; add the marker.
- Dependency changes: none.
- Rollout: none during the epic. The runbook is executed by the owner, or by a main-session run on the owner's instruction, after the integration PR merges.

## Acceptance Criteria

- [ ] The release surface was rewritten by running the rename tool in dry-run and then apply mode with the release surface selected; the dry-run report and the applied report are recorded as evidence, and no swept file contains a hand edit.
- [ ] `publish-extension.yml`, `publish-mcp-npm.yml`, and `verify-published-releases.yml` reference `extensions/drm-harness` and `@danmoisan/drm-harness-mcp` where they reference the extension folder or package, and `scripts/dev-tools/run-actionlint.ps1` passes for each of them (local gate; output recorded as evidence).
- [ ] `publish-extension.yml` publishes with `vsce publish --oidc`, the publish job grants `id-token: write`, and the file contains no `VSCE_PAT` reference; the new `PublishExtensionWorkflow.Tests.ps1` passes and asserts each of these.
- [ ] `test_workflow_npm_token_guard.py` passes, and no workflow references `NPM_TOKEN` or `NODE_AUTH_TOKEN`.
- [ ] The reconciliation floor excludes tags with a version less than or equal to the floor, reads the floor from `packages/mcp-server/package.json` at execution time, and is not hard-coded in the script, workflow, or tests; `Invoke-ReleaseReconciliation.Tests.ps1` covers floor equal to a tag, floor above all tags, empty tag list, invalid version string, and mixed tags, and passes.
- [ ] `VerifyPublishedReleasesWorkflow.Tests.ps1` asserts that the registry sweep passes the floor to the reconciliation script, and passes.
- [ ] Every test listed in section B7 has its recorded disposition applied, and each targeted Pester selection for the changed files passes; PowerShell line coverage of changed files is at least 85%, read from the coverage output.
- [ ] The runbook in this feature folder lists the ordered publish, verify, and deprecate steps with a verification check per step, the recovery path for a red verify step, the first-publish window, the token-scope findings with an owner action per finding, the #723 context note, the #724 decision, and the handoff after the repository rename.
- [ ] The runbook contains the npm deprecation command and message and the Marketplace deprecation request text specified in B5, and neither text appears in any file of the release surface.
- [ ] `PUBLISHING.md` contains a new-name-only pointer section that refers to issue #1254, and its CI/CD section describes the existing workflows.
- [ ] `CHANGELOG.md` has Keep a Changelog entries for the rename, the migration, the deprecated aliases, and the planned deprecation of the old listings, consistent with the merged extension child; the released `[0.0.1]` section is unchanged from its pre-sweep content.
- [ ] No match of the old-name token set remains in the release surface outside the tool's exclusion mechanism; the release surface marker exists as the merged tool child specifies, and the guard passes for the release surface (guard output recorded as evidence).
- [ ] No publish, tag push, `npm deprecate`, Marketplace deprecation request, or token change was performed by this child; no evidence artifact contains an absolute path or a secret value.
- [ ] The mirror check is recorded: either a routed change request to the harness child or the evidence entry "no mirror update".
- [ ] Workflow behavior of the modified publish and verify workflows on the integration PR (`pull_request` runs, packaging and tests) is green — pending integration CI.

## Definition of Done

- [ ] Acceptance criteria are mapped to tests or recorded evidence
- [ ] Toolchain loop completed for PowerShell in scope (format, lint, tests) with one clean pass
- [ ] Evidence recorded append-only under this feature folder
- [ ] CI-dependent criteria checked off at the integration PR green gate
