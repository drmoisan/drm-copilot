# drm-harness-release-and-deprecation - Plan

- **Issue:** #1254
- **Parent (optional):** epic #1249 (`drm-harness-rename`), wave 2, C2
- **Owner:** drmoisan
- **Last Updated:** 2026-11-28T21-24
- **Status:** Draft
- **Version:** 1.0

## Required References

- General Coding Standards: [`.github/instructions/general-code-change.instructions.md`](../../../.github/instructions/general-code-change.instructions.md)
- General Unit Test Policy: [`.github/instructions/general-unit-test.instructions.md`](../../../.github/instructions/general-unit-test.instructions.md)
- PowerShell and CI workflow policy: `.claude/rules/powershell.md`, `.claude/rules/ci-workflows.md`
- Tool routes, launchers, and hook limits: the `execution-environment` skill (not restated here)

**All work must comply with these policies; do not duplicate their content here.**

## Conventions

- `<FEATURE>` is `.dev/active/1254-drm-harness-release-and-deprecation`. `SCRATCH` is `<session scratchpad>/issue-1254/`.
- Execution starts after `drm-harness-extension-and-mcp-identity` and `drm-harness-rename-tool-and-guard` have merged. Paths use the post-move tree: `extensions/drm-harness/PUBLISHING.md` (planning-time `extensions/drm-copilot/PUBLISHING.md`), `extensions/drm-harness/CHANGELOG.md`, `scripts/powershell/Publish-DrmHarnessExtension.ps1` (planning-time `Publish-DrmCopilotExtension.ps1`, renamed by the tool through `git mv`).
- Stop-and-report conditions (the executor stops, does not edit the tool's tables, and does not guess): the merged tool lacks a surface selector, dry-run mode, apply mode, marker mechanism, or per-file or per-segment exclusion mechanism (spec B1, B2/H3).
- No task publishes, tags, deprecates, or touches a token. Evidence is append-only, named `<name>.<timestamp>.md`, with no absolute path and no secret value.

## Implementation Plan (Atomic Tasks)

### Phase 0 — Baseline and Interface Capture

- [x] [P0-T1] Record the merged tool interface in `<FEATURE>/evidence/other/tool-interface.<timestamp>.md`: surface selector and its release value, dry-run and apply spellings, guard invocation, release marker path, exclusion mechanism, and whether `extensions/drm-harness` exists.
  - Acceptance: the artifact answers each item from the merged tool child spec; any missing item ends the run with a stop-and-report.
- [x] [P0-T2] Capture static baselines in `<FEATURE>/evidence/baseline/static-powershell.<timestamp>.md`: PowerShell format and analyzer findings for `scripts/dev-tools/Invoke-ReleaseReconciliation.ps1`, plus `scripts/dev-tools/run-actionlint.ps1` over the three release workflows.
  - Acceptance: artifact carries `Timestamp:`, `Command:`, `EXIT_CODE:`, `Output Summary:` with finding counts; analyzer counts come from a direct `Invoke-ScriptAnalyzer` run with the repository settings file, because PoshQC MCP results carry no output.
- [x] [P0-T3] Run the `Phase 0 baseline` Pester gate (one `Invoke-PoshQCParallelTest` through the launcher `pester` suite, coverage on) and record `<FEATURE>/evidence/baseline/pester.<timestamp>.md`.
  - Acceptance: `Output Summary:` holds pass and fail counts, repo-wide line coverage, and the line coverage of `scripts/dev-tools/Invoke-ReleaseReconciliation.ps1` read from the coverage output.

### Phase 1 — Mechanical Sweep Through the Rename Tool

- [x] [P1-T1] Run the rename tool for the release surface in dry-run mode and record `<FEATURE>/evidence/other/rename-dryrun.<timestamp>.md`; compare the report with the release inventory (three workflows `publish-extension.yml`, `publish-mcp-npm.yml`, `verify-published-releases.yml`, the extension `PUBLISHING.md` and `CHANGELOG.md`, the `scripts/dev-tools` release scripts, and the packaging script).
  - Acceptance: the artifact lists every inventory path as claimed or `residual`; each `residual` release script is recorded as a gap for the residual child.
- [x] [P1-T2] Run the rename tool for the release surface in apply mode and record `<FEATURE>/evidence/other/rename-apply.<timestamp>.md`.
  - Acceptance: `git status --porcelain` shows only paths named in the dry-run report, and the artifact records that no file was hand-edited; the released `[0.0.1]` section of `extensions/drm-harness/CHANGELOG.md` is byte-identical to its pre-sweep text via the tool's exclusion mechanism; the sweep leaves no `Publish-DrmCopilotExtension` path.
- [x] [P1-T3] [phase-gate] Run the phase gate per `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill and record `<FEATURE>/evidence/qa-gates/phase-gate.P1.<timestamp>.md`.
  - Union: the mechanically updated suites in `## Test Dispositions` plus `tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1`; the evidence also records `scripts/dev-tools/run-actionlint.ps1` for `publish-mcp-npm.yml`.

### Phase 2 — Hand Design: OIDC Publish and Reconciliation Floor

- [x] [P2-T1] Edit `.github/workflows/publish-extension.yml`, step `Publish to Marketplace`: publish with `vsce publish --oidc`, remove the secret reference, and give the `publish` job `permissions` `contents: read` and `id-token: write`; keep the `startsWith(github.ref, 'refs/tags/v')` guard on the step.
  - Acceptance: `scripts/dev-tools/run-actionlint.ps1` over the file exits 0 with output recorded in `<FEATURE>/evidence/other/actionlint.<timestamp>.md`; no `NPM_TOKEN` or `NODE_AUTH_TOKEN` text is added to any workflow.
- [x] [P2-T2] Create `tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1` (Describe `publish-extension.yml workflow invariants`, structure mirrored from `PublishMcpNpmWorkflow.Tests.ps1`, repository read only, no temporary file).
  - Cases: publish job grants `id-token: write` and `contents: read`; `--oidc` present; `--pat` and `VSCE_PAT` absent; publish step carries the `v*` ref guard; `pull_request` trigger paths name `extensions/drm-harness/**` and the workflow file; `needs` names an existing job.
  - Acceptance: the file passes through the launcher `pester` suite with `-TestPath`, and each case fails if its asserted text is reverted.
- [x] [P2-T3] Add `Select-TagVersionAboveFloor` and an optional `-VersionFloor` parameter on `Get-ReconciliationReport` and the entry block of `scripts/dev-tools/Invoke-ReleaseReconciliation.ps1`, and extend `tests/scripts/dev-tools/Invoke-ReleaseReconciliation.Tests.ps1`.
  - Design: exclusive floor (keep a tag only when `[System.Version]` of the tag is strictly greater); `Get-UnpublishedTagVersion` stays pure and unchanged; an omitted floor keeps current behavior; a supplied floor that is blank or not a parseable version throws a message starting `INVALID_VERSION_FLOOR:`; a tag that does not parse as a version is kept, not dropped.
  - Cases (floor passed as an in-memory input): floor equal to a tag, floor above all tags, empty tag list, invalid version string, blank floor, mixed tags below and above, unparseable tag kept, report with floor, report without floor.
  - Acceptance: the suite passes and line coverage of the file is at least 85% and not below the `Phase 0 baseline` figure.
- [x] [P2-T4] Create `config/release-reconciliation-floor.json` (key `version_floor`) whose value is copied at execution from the `packages/mcp-server/package.json` version on the integration base, and record the source and value in `<FEATURE>/evidence/other/floor-source.<timestamp>.md`.
  - Acceptance: the value appears in no script, workflow, or test; the artifact records the manifest version and the data-file value as equal (decision recorded in `## Open Questions / Notes`).
- [x] [P2-T5] Edit `.github/workflows/verify-published-releases.yml`, step `Reconcile pushed tags against published versions`: read `version_floor` from `config/release-reconciliation-floor.json`, fail with an `::error::` annotation and `exit 1` when it is missing or blank, and pass it as `-VersionFloor`; add the data file to the `pull_request` paths; keep the exit-code reset after the nested `git ls-remote` and `npm view`. Extend `tests/scripts/workflows/VerifyPublishedReleasesWorkflow.Tests.ps1`.
  - Cases: the sweep step passes `-VersionFloor` and names the data file; no numeric version literal follows `-VersionFloor`; the data file parses and its floor does not exceed the `packages/mcp-server/package.json` version; the existing four cases pass unchanged.
  - Acceptance: `scripts/dev-tools/run-actionlint.ps1` over the workflow exits 0 (appended as a new evidence file under `<FEATURE>/evidence/other/`), and the suite passes.
- [x] [P2-T6] [phase-gate] Run the phase gate and record `<FEATURE>/evidence/qa-gates/phase-gate.P2.<timestamp>.md`.
  - Union: `PublishExtensionWorkflow.Tests.ps1`, `PublishMcpNpmWorkflow.Tests.ps1`, `VerifyPublishedReleasesWorkflow.Tests.ps1`, `Invoke-ReleaseReconciliation.Tests.ps1`, `Invoke-ReleaseTagPush.Tests.ps1`; pytest `tests/scripts/dev_tools/test_workflow_npm_token_guard.py` via one `pytest -n auto` run.

### Phase 3 — Runbook, Documentation, and Marker

- [x] [P3-T1] Create `<FEATURE>/release-and-deprecation.runbook.md` (the only file naming the old listings) with the ordered procedure and a verification check per step: preconditions (rename merge on `main` with green CI, both new names unclaimed, repository visibility, #723 and #724 state); owner npm bootstrap with a prerelease version on a non-`latest` dist-tag; npm trusted-publisher record for `publish-mcp-npm.yml` (completion window re-confirmed at execution); Marketplace Trusted Publishing policy with the manual first-publish fallback; version bump through `Invoke-FullRelease.ps1` and its PR; tag push through `Invoke-ReleaseTagPush.ps1`; verification of both listings and a dispatch of `verify-published-releases`; red-verify recovery (query the registry, do not re-publish, push the paired extension tag); deprecation only after both listings verify; handoff after the repository rename (D3).
  - Also records: the first-publish window (H5), token-scope findings with an owner action each (`VSCE_PAT` validity and the 2026-12-01 retirement, `NPM_TOKEN` scope, policy creation), the #723 context note, the #724 decision (OD-1254-1, OD-1254-2), the floor design decision, the verbatim npm deprecation command and message, and the Marketplace request text from spec B5; `vsce unpublish` is rejected.
  - Acceptance: a search of the release-surface paths for the literal `npm deprecate` returns no file, and the runbook contains it; the runbook also contains the token `drm-harness-mcp instead` (the replacement named in the verbatim deprecation message).
- [x] [P3-T2] Edit `extensions/drm-harness/PUBLISHING.md`: add a new-name-only section stating that the first release of the renamed listings follows the one-time procedure recorded in issue #1254 (issue number, no file path), and rewrite `## CI/CD (Future)` to describe the existing `publish-extension.yml` (OIDC), `publish-mcp-npm.yml`, and `verify-published-releases.yml`.
  - Acceptance: the file contains `#1254` and no `VSCE_PAT`, `not yet implemented`, or `release-and-deprecation` text (the pointer names the issue, not the runbook path).
- [x] [P3-T3] Edit `extensions/drm-harness/CHANGELOG.md` under `## [Unreleased]`, bullets naming the issue: `### Changed` rename (issue #1249: extension id, MCP package, server key and tool prefix, command id prefix, settings key prefix); `### Added` settings migration and deprecated command aliases with wording and retention period taken from the merged extension child spec; `### Changed` statement of intent that the old listings are deprecated after the first release of the new listings.
  - Acceptance: each new bullet contains `#1249` or `#1254`, the released `[0.0.1]` section is byte-identical to its pre-sweep text, and the new bullets keep old-name text only through the tool's exclusion mechanism (H3).
- [x] [P3-T4] Add the release surface marker at the path recorded in `tool-interface` and run the guard for the release surface, recording `<FEATURE>/evidence/other/guard-release-surface.<timestamp>.md`.
  - Acceptance: the guard exits 0, and the artifact shows no old-name token match in the release surface outside the exclusion mechanism.
- [x] [P3-T5] Search the four copies of `execution-environment` `SKILL.md` and `.claude/rules/ci-workflows.md` for statements about `publish-*.yml`, the verify workflow, or the release scripts, and record `<FEATURE>/evidence/other/mirror-check.<timestamp>.md`.
  - Acceptance: the artifact records either a routed change request to the harness child or the entry `no mirror update` (planning-time search found no such statement).
- [x] [P3-T6] [phase-gate] Run the phase gate and record `<FEATURE>/evidence/qa-gates/phase-gate.P3.<timestamp>.md`.
  - Union: the Pester files of the tool's guard tests that read the marker path (empty selection recorded as "no selected tests"), plus `PublishExtensionWorkflow.Tests.ps1` and `VerifyPublishedReleasesWorkflow.Tests.ps1`.

### Phase 4 — Final QA

- [ ] [P4-T1] Run the final QA loop and record `<FEATURE>/evidence/qa-gates/final-static-powershell.<timestamp>.md` (format, analyzer, and actionlint over the three workflows, each with command, exit code, finding count; analyzer counts from a direct `Invoke-ScriptAnalyzer` run, not MCP output), `final-pester.<timestamp>.md` (one full `Invoke-PoshQCParallelTest` with coverage compared with the `Phase 0 baseline`), and `final-pytest-guard.<timestamp>.md` (one `pytest -n auto` of `test_workflow_npm_token_guard.py`).
  - Acceptance: zero failing tests, no new failure against the baseline, line coverage of changed PowerShell files at least 85% with no drop; a failing step or an auto-fix restarts the loop; `<FEATURE>/evidence/` holds no absolute path or secret value.
- [ ] [P4-T2] Walk the policy-audit, code-review, and feature-audit templates under `.dev/templates/policy_audit/` against the branch diff from the merge base of `origin/main` and `HEAD` and write `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md` with one PASS, FAIL, or N/A row per checklist item.
  - Acceptance: no FAIL row; a FAIL row is fixed and the QA loop re-run before the file is rewritten.

## Test Dispositions

| Test | Disposition |
| --- | --- |
| `tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1` | Updated mechanically by the tool (package operand); other assertions unchanged |
| `tests/scripts/workflows/VerifyPublishedReleasesWorkflow.Tests.ps1` | Extended (P2-T5); existing four cases unchanged |
| `tests/scripts/workflows/CiChangeScopeWorkflow.Tests.ps1` | Unaffected; owned by the extension surface |
| `tests/scripts/dev_tools/test_workflow_npm_token_guard.py`, `npm_token_guard_test_support.py` | Unchanged and green (phase gate P2, final QA) |
| `Invoke-ReleaseTagPush.Tests.ps1`, `Invoke-ReleaseVerification.Tests.ps1`, `Invoke-ReleaseVerificationHelpers.Tests.ps1`, `Invoke-FullRelease.Tests.ps1`, `Invoke-MarketplacePublish.Tests.ps1`, `Invoke-FullReleaseFlow.Tests.ps1` (under `tests/scripts/dev-tools/`) | Updated mechanically by the tool; the `Invoke-FullRelease` throw-message substring moves in script and test together; `Invoke-ReleaseTagPush.Tests.ps1` also asserts the unchanged file name `publish-extension.yml` |
| `Invoke-FullReleaseFlow.*.Tests.ps1` variants, `Invoke-ReleaseTagPushCallSiteBudgets.Tests.ps1` | Unchanged |
| `tests/scripts/dev-tools/Invoke-ReleaseReconciliation.Tests.ps1` | Extended (P2-T3); existing cases unchanged because `Get-UnpublishedTagVersion` and the optional parameter keep prior output |
| `SideloadedExtensionPublish.Tests.ps1`, `SideloadedExtensionPublish.Invoke.Tests.ps1`, `publish-sideloaded-extension.Tests.ps1` (`tests/scripts/dev-tools/`) | Updated mechanically |
| `tests/scripts/powershell/Publish-DrmCopilotExtension.Tests.ps1` | Updated and renamed to follow the script by the tool; the shard-weight key belongs to the residual child |
| `tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1` | New (P2-T2) |

Test-tree search for the changed symbols (`Get-ReconciliationReport`, `Get-UnpublishedTagVersion`, `verify-published-releases`, `publish-extension.yml`, `VSCE_PAT`) found no other asserting test; the guard test names `VSCE_PAT` only as an unrelated-secret case.

## Pre-Mortem

- Review checklists: `modified-workflow-needs-green-run` and the exit-code reset of `.claude/rules/ci-workflows.md` are met by keeping the reset in the sweep step and asserting it in the existing suite; every B7 test has a disposition above; old-name text is confined to the runbook and the tool's exclusion mechanism.
- Coverage: the new floor logic is pure and has nine named cases (P2-T3); per-file line coverage of `Invoke-ReleaseReconciliation.ps1` is read from the single final Pester gate run and compared with the P0-T3 figure; PowerShell has no branch gate.
- Mirror parity: the execution-environment brief states no release-workflow facts, so no brief-update task is planned; P3-T5 is the mirror check that proves it, recording either a routed request to the harness child or `no mirror update`.
- File size: edits are small; `Invoke-ReleaseReconciliation.Tests.ps1`, `VerifyPublishedReleasesWorkflow.Tests.ps1`, and the script stay far below 500 logical lines; new cases for other files go into the new `PublishExtensionWorkflow.Tests.ps1`; the tool's mechanical edits must not grow a baselined file.
- Test isolation: gates use one `Invoke-PoshQCParallelTest` run through the launcher and one `pytest -n auto` run; tests read repository files and in-memory literals and create no temporary files; a gate is re-run only after a fix, and a launcher exit 75 is a queue timeout, not a failure.
- CI-only behavior: child CI is `integration_only`, so workflow behavior on `pull_request` runs (packaging, tests, the sweep gated off) is pending integration CI and gated by no task; actionlint is a local gate only; test paths use forward slashes and `Join-Path` for Linux runners.
- Evidence: every artifact is a new `<name>.<timestamp>.md` under `<FEATURE>/evidence/<kind>/` with the clock-read UTC stamp, never rewritten or deleted; scratch is the token `SCRATCH`; no absolute path, host name, or secret value is recorded.

## Test Plan

- Unit: Pester suites in `## Test Dispositions`; one pytest guard file.
- Integration: integration PR `pull_request` runs of the modified workflows (pending integration CI).
- Manual/CLI: actionlint through `scripts/dev-tools/run-actionlint.ps1`; the guard for the release surface; the runbook is executed by the owner after merge and not by this child.
- Coverage evidence: `baseline/pester.<timestamp>.md` (P0-T3) against `qa-gates/final-pester.<timestamp>.md` (P4-T1), per-file for `Invoke-ReleaseReconciliation.ps1`.

## Open Questions / Notes

- Decision (autonomous, recorded): the delegation asked that the floor be read from `packages/mcp-server/package.json` at workflow run time. That manifest version rises with every release bump, so an exclusive floor read at run time would drop the newest tags from the daily sweep and defeat it. The floor is therefore captured once, at this child's execution, from that manifest into `config/release-reconciliation-floor.json`, and the workflow reads the data file at run time. No script, workflow, or test holds the value.
- Acceptance map: AC1 P1-T1, P1-T2; AC2 P1-T2, P2-T1, P2-T5; AC3 P2-T1, P2-T2; AC4 P2-T6, P4-T1; AC5 P2-T3, P2-T4; AC6 P2-T5; AC7 P1-T3, P2-T6, P4-T1; AC8, AC9 P3-T1; AC10 P3-T2; AC11 P3-T3; AC12 P3-T4; AC13 P4-T2; AC14 P3-T5; AC15 pending integration CI.
