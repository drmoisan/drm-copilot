# Remediation Inputs: drm-harness residual sweep and guard enforcement (#1257)

Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: full
Remediation-Mode: proportionate

Reviewed head: ead669680379d3347930efd1397086c6ec9671c3
Base: epic/drm-harness-rename-integration (merge base 06332e613e1d90897fd2a067253747cfbc2a1348)

Artifacts:
- `.dev/active/1257-drm-harness-residual-sweep-and-guard-enforcement/policy-audit.2026-12-06T22-00.md`
- `.dev/active/1257-drm-harness-residual-sweep-and-guard-enforcement/code-review.2026-12-06T22-00.md`
- `.dev/active/1257-drm-harness-residual-sweep-and-guard-enforcement/feature-audit.2026-12-06T22-00.md`

Remediation plan target (authored by atomic-planner through the remediation handoff): `.dev/active/1257-drm-harness-residual-sweep-and-guard-enforcement/remediation-plan.<entry-timestamp>.md`

Path rationale: seven blocking findings (more than three), including tool code and tool data changes, so the light path does not apply. Every autonomous fix stays inside files already in the branch diff or the rename tool and ledger files of this epic plus their tests, so the mode is proportionate. Classification follows the owner rule that defects of this epic's rename tool, its data, and sibling surfaces exposed by this sweep are remediated in this item.

## Blocking finding CR-1: ProcessReductionChain ledger replay (F-1257-2)

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the ledger entries and stored patch are repository files on this branch; adding later-landing records needs no external system, and #1252 and #1253 deferred these nodes to this item.
Finding-Scope: contained

- Files: `.dev/engineering/process-reductions/0015-epic-child-ci-opt-out.md`, `0017-epic-fast-mode.md`, `patches/0010-early-dependent-starts.patch` (confirm the exact set from the chain errors), `tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py` (read only).
- Expected behavior: `PRC-LEDGER-CHAIN-HOLDS` and `PRC-LEDGER-SUBCHAIN-HOLDS` pass. Record the #1252 re-baseline as `### Later Landing: #1252` blocks at the end of `## Prior Text` of each affected entry, per `.dev/engineering/process-reductions/README.md`.
- Verification: launcher `pester` with `-TestPath tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1` and the other ProcessReduction test files; 0 failures.

## Blocking finding CR-2: Enter-DrmHarnessShell.ps1 coverage (F-1257-4)

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: a Pester case with a mocked Start-DrmHarnessPromptSession covers the six lines without a production change; no external dependency.
Finding-Scope: contained

- Files: `tests/scripts/dev-tools/Enter-DrmHarnessShell.Tests.ps1` (add a Describe block for the entry script); `scripts/dev-tools/Enter-DrmHarnessShell.ps1` unchanged unless a seam proves necessary.
- Expected behavior: the entry script reaches at least 85% line coverage (target 6/6); the test asserts the forwarded `-RepoRootPath`, `-VirtualEnvironmentPath`, and `-PromptName` values. No temporary files.
- Verification: launcher `pester` coverage run over the test file; per-file line coverage recorded in evidence.

## Blocking finding CR-3: zero-change run boundary for the release changelog (F-1257-3)

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the tool data file is in this repository and owned by this epic; adding the exclusion and re-running the dry run needs no external system.
Finding-Scope: contained

- Files: `scripts/product-rename/rename-surfaces.json` (`permanent_exclusions` gains `extensions/*/CHANGELOG.md`); the tool's surface or exclusion test under `tests/scripts/product-rename/`.
- Expected behavior: a new whole-tree `Invoke-ProductRename.ps1 -DryRun` report reports 0 files, 0 occurrences, 0 path renames; the guard still reports `PRODUCT_RENAME_GUARD_PASS` with `full=true`. Then spec AC "A whole-tree tool dry run after the apply reports no remaining changes." and user-story AC 8 can be checked off, and spec AC 15 re-verified.
- Verification: new evidence files `evidence/regression-testing/zero-change-run.<timestamp>.md` and `guard-full-enforcement.<timestamp>.md`; existing evidence is not edited.

## Blocking finding CR-4: tool report undercount (F-1257-1)

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the defect is one dictionary construction in a repository module of this epic's tool; a code fix and a unit test need no external system.
Finding-Scope: contained

- Files: `scripts/product-rename/ProductRename.Mapping.psm1` (`Invoke-ProductRenameRewrite`, `$counts = [ordered]@{}` near line 352); its Pester test file.
- Expected behavior: counts keyed with ordinal comparison, so `drmCopilotExtension` and `drmcopilotextension` are counted separately; the report total equals the number of rewritten occurrences.
- Verification: new Pester case with two case-variant keys; launcher `pester` over the product-rename tests; changed-line coverage recorded.

## Blocking finding CR-5: Codespaces workspace path in the generated profile

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the script and its contract test are repository files; writing the resolved workspace path instead of a literal needs no external system or owner action.
Finding-Scope: contained

- Files: `.devcontainer/post-create.sh` (profile heredoc near line 74); the devcontainer contract test that reads it (pytest host-environment contracts or the bats suite, whichever already covers post-create.sh).
- Expected behavior: the profile sets `WORKSPACE_DIR` from the resolved `$WORKSPACE_DIR` of the script, so it matches `/workspaces/drm-copilot` in Codespaces before the repository rename and `/workspaces/drm-harness` in the local container. No new Python.
- Verification: the extended contract test passes; shfmt and shellcheck clean (CI shell-coverage job).

## Blocking finding CR-6: modified workflows have no green run at the branch head

Severity: Blocking
Remediability: awaiting_ci
Remediability-Evidence: awaited workflow ci.yml with the renamed reusable workflow _drm-harness-extension-tests.yml; child CI is integration_only, so the run occurs on the integration PR.
Finding-Scope: contained

- Required outcome: a green run of `ci.yml` (including `drm-harness-extension-tests`) whose head satisfies the modified-workflow-needs-green-run rule. The orchestrator's S9 CI green gate stays responsible for `ci_gate.conclusion == "success"` with `ci_gate.head_sha` equal to the final PR head before DONE. The ruleset update for the renamed required check is an owner action.

## Blocking finding CR-7: shell coverage evidence

Severity: Blocking
Remediability: awaiting_ci
Remediability-Evidence: awaited workflow job shell-coverage / Shell Coverage (Bats + kcov); kcov and the bats nodes run on Linux CI only.
Finding-Scope: contained

- Required outcome: a green `shell-coverage` job on the integration PR with its kcov artifact recorded.

## Do not do

- Do not hand-edit swept content outside the named files; do not re-run the residual apply.
- Do not edit or delete existing evidence; write new timestamped evidence files only.
- Do not weaken or skip the ledger chain tests, the guard, or coverage thresholds; do not add coverage exclusions.
- Do not add Python; do not edit hooks or generated harness files by hand.
- Do not lift the `drmoisan/drm-copilot` slug protection or any X-1 protected span.

## Non-blocking

- `.devcontainer/TROUBLESHOOTING.md` line 193 names a retired volume `drm-harness-workspace` that never existed (Minor); fix with CR-5 if convenient.
