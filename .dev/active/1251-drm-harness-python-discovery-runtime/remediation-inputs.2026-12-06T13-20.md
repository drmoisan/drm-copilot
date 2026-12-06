# Remediation Inputs (Issue #1251), integration sync 2026-12-06T13-20

Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: full
Remediation-Mode: proportionate

**Entry timestamp:** 2026-12-06T13-20
**Feature folder:** `.dev/active/1251-drm-harness-python-discovery-runtime`
**Trigger:** integration sync. `git merge --no-ff origin/epic/drm-harness-rename-integration` (incoming tip `9c174e78a545781ddd76a1835ca65cd977c701ab`, which carries #1256 extension and MCP identity) into `feature/drm-harness-python-discovery-runtime-1251` at `33c2c2381c3e500596c501ea20f66ed57df9d845` stopped with two content conflicts. The merge is left in progress in the worktree; it is not aborted.
**Origin:** synthetic Blocking finding (Merge-Conflict Remediation of the orchestrate skill). The regenerate path was not run: `config/orchestration-regeneration.json` is absent (`no_config`). The additive index pass was not run: the resolver tool is not exposed in this session and neither conflicted path is an index file.
**Cycle:** remediation cycle 2 (completed_attempts before this cycle: 1). Merge-conflict cycles are never light.

## Findings

### F3 - Integration-sync merge conflicts in two python-surface files

Severity: Blocking
Remediability: autonomous
Finding-Scope: contained

Conflicted paths (both owned by the python surface of this child):

1. `scripts/dev_tools/codex_native_converter/README.md`, paragraph naming the VS Code command. Ours: `drmHarnessExtension.runCodexNativeConverter` with `extensions/drm-harness/src/lib/codex-native-converter/`. Theirs: `drmCopilotExtension.runCodexNativeConverter` with the same path. The integration branch's `extensions/drm-harness/package.json` registers `drmHarnessExtension.runCodexNativeConverter`, so the resolved paragraph is the ours side.
2. `tests/scripts/dev_tools/test_host_environment_contracts.py`, test `test_local_workspace_uses_live_source` (the `mounts` list). Ours: `/workspaces/drm-harness/...` targets with `extensions/drm-harness/node_modules`. Theirs: `/workspaces/drm-copilot/...` targets with `extensions/drm-harness/node_modules`. The ours side already carries both renames (the python-surface sweep of the workspace name and the extension folder move), so the resolved list is the ours side. The data file `.devcontainer/local/devcontainer.json` is owned by another surface and still carries the pre-rename tokens on both sides, so this test node is expected to fail locally as pending integration (rule below).

Required change: resolve both conflicts to the ours side (no hand edit beyond the conflict markers), complete the merge commit with `git commit -F <message file>`, then run the sync check.

### F1 - Per-file coverage of two owned files (carried forward, re-measure after sync)

Severity: Blocking
Remediability: autonomous
Finding-Scope: contained

Files: `scripts/dev_tools/skill_bundle_contract_cli.py` (51.72% line / 18.18% branch at the last gate) and `scripts/dev_tools/generate_codex_agent_variants.py` (76.38% / 47.73%). Covering tests: `tests/scripts/dev_tools/test_skill_bundle_contract_cli.py`, `tests/scripts/dev_tools/test_skill_bundle_contract_repo.py`, `tests/scripts/dev_tools/test_generate_codex_agent_variants.py`. The earlier cause was the absence of `extensions/drm-harness/**`, which #1256 has now created on the integration branch.

Required change: after the sync, measure both files in the final gate run. They are owned by this child, so their coverage is not pending integration. If either file is below 85% line or 75% branch, find the cause in the failing covering nodes; when a covering node fails because a data file it reads is owned by another surface that has not merged yet, add or adjust unit tests in the mirrored test files that exercise the same code paths with injected in-memory inputs (no temporary files, no reads of other-surface data), so both files reach the thresholds. Do not hand-edit swept constants, add a coverage exclusion, or lower a threshold.

## Non-blocking items to re-check

- D-R1: re-run `scripts.dev_tools.generate_codex_agent_variants --check` (module form) after the sync and record the result; when it fails only on content owned by another surface, record it as pending integration with the file and token.
- D-R2: QT008 tier findings on the integration base are unrelated to this item and are an epic-level residual; record them, do not fix them.

## Pending-integration rule (owner instruction, applies to every local gate of this cycle)

A failing test node is pending integration only when its test file, or a data file it reads, is owned by another surface (resolve ownership with `Get-ProductRenameSurfaceMap` in `scripts/product-rename/ProductRename.Surface.psm1`) and the failure is a pre-rename token. List each such node by id in a new append-only `evidence/other/pending-integration.<timestamp>.md` with its owning surface, the data file, and the token; deselect only those nodes in local gates. Every other failure is a defect fixed in this cycle. Coverage of files this child owns is never pending integration.

## Do not do

- Do not rebase, force-push, or abort the in-progress merge.
- Do not hand-edit `poetry.lock` or swept content; do not edit files owned by another surface, hooks, validators, CI workflows, or generated harness files.
- No new Python production code; tests only where F1 requires them.
- Full test suite only in the final QA loop; the sync check and task checks use launcher selections; parallel runs only.
- Evidence is append-only under `.dev/active/1251-drm-harness-python-discovery-runtime/evidence/<kind>/`, with clock-read timestamps and no absolute paths.
