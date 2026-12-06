# Code Review: drm-harness residual sweep and guard enforcement (#1257)

---

**Review Date:** 2026-12-06
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1257-drm-harness-residual-sweep-and-guard-enforcement`
**Feature Folder Selection Rule:** the folder whose suffix matches issue 1257 in the branch name
**Base Branch:** `epic/drm-harness-rename-integration` (merge base `06332e613e1d90897fd2a067253747cfbc2a1348`)
**Head Branch:** `feature/drm-harness-residual-sweep-and-guard-enforcement-1257` @ `ead669680379d3347930efd1397086c6ec9671c3`
**Review Type:** Initial review

---

## Executive Summary

The branch contains one tool-produced sweep commit (`2b5f0cf4f`, 116 files: 112 content rewrites and 4 `git mv` renames), two data-only guard markers (`scripts/product-rename/enforced/residual.json`, `full.json`), and the feature folder's plan, AC check-offs, and evidence. No production or test logic was written by hand. Static checks are clean in all languages; pytest and Jest pass; Pester has 2 failures.

**What changed:**
Residual-surface tokens (`drm-copilot`, `DrmCopilot`, `drmCopilotExtension`, and the other X-2 rows) are rewritten across `.devcontainer/`, `.github/workflows/` (X-6 rename of `_drm-copilot-extension-tests.yml`, its `name:`, and job id `drm-harness-extension-tests`), `scripts/ci/CiRequiredGate.psm1`, `scripts/dev-tools/` (two renamed scripts), `config/`, `examples/`, `schemas/docs/v1/`, `tests/fixtures/`, open-issue `.dev/active` folders (1069, 1082), and other `.dev` areas. X-1 protected identifiers and the repository slug are unchanged (verified by the exclusion-invariants evidence). The guard reports `PRODUCT_RENAME_GUARD_PASS ... full=true` locally.

Review verdict: REMEDIATION_REQUIRED. Five autonomous blocking findings and two awaiting_ci findings; one non-blocking Minor finding.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|----------|------|----------|---------|----------------|-----------|----------|
| Blocker | tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1 (data: .dev/engineering/process-reductions/0015-epic-child-ci-opt-out.md, 0017-epic-fast-mode.md, patches/0010-early-dependent-starts.patch) | PRC-LEDGER-CHAIN-HOLDS, PRC-LEDGER-SUBCHAIN-HOLDS | CR-1 (F-1257-2): the committed ledger chain no longer replays. #1252 re-baselined `PINNED_FROZEN_SURFACE_HASHES` in tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py (`RE-BASELINED by issue #1252`) and the ledger entries that quote that region carry no `### Later Landing: #1252` record, so a revert block `Current` is not found. Both siblings (#1252, #1253) deferred these nodes to this item. | Add `### Later Landing: #1252` revert blocks at the end of `## Prior Text` of each affected entry per `.dev/engineering/process-reductions/README.md` (or adjust the stored patch per its hunk-by-hunk rule) so the chain replays; run the ledger test file and the full chain to confirm 0 failures. | All suites must pass in final QA (spec AC 16); the defect comes from a sibling child of this epic and was routed to this item. | evidence/qa-gates/final-gate-pester.2026-12-06T21-49.md; evidence/regression-testing/pending-integration-closure.2026-12-06T21-17.md; executor decision D-EX-9 |
| Blocker | scripts/dev-tools/Enter-DrmHarnessShell.ps1 | lines 5, 8, 15, 16, 18, 20 | CR-2 (F-1257-4): renamed and modified production file has 0/6 lines covered, below the 85% line threshold for modified files. The mirrored test file tests only DrmHarnessPromptSupport.ps1. | Add a Pester case in tests/scripts/dev-tools/Enter-DrmHarnessShell.Tests.ps1 that invokes the entry script with explicit `-RepoRootPath`, `-VirtualEnvironmentPath`, `-PromptName` and a mocked `Start-DrmHarnessPromptSession`, asserting the forwarded values (Pester mocks take precedence over the dot-sourced function). | Modified-file coverage threshold; the policy has no carve-out for pre-existing gaps in modified files. | artifacts/pester/powershell-coverage.xml (`LINE missed=6 covered=0`); final-gate-pester per-file table |
| Blocker | scripts/product-rename/rename-surfaces.json | `permanent_exclusions` | CR-3 (F-1257-3): the whole-tree dry run after the apply reports `extensions/drm-harness/CHANGELOG.md` (10 occurrences). The release marker excludes `extensions/*/CHANGELOG.md` from the guard, but the tool data has no matching exclusion, so the zero-change run can never report 0. | Add `extensions/*/CHANGELOG.md` to `permanent_exclusions` (tool data, rename-related, in scope under the owner rule), keep the release surface's history untouched, add or extend the tool's exclusion test, then re-run the whole-tree dry run as new evidence and confirm 0 files, 0 occurrences, 0 renames. | Spec AC 14 and user-story AC 8 require a zero-change whole-tree run. | evidence/regression-testing/zero-change-assessment.2026-12-06T21-18.md; zero-change-run.2026-12-06T21-18.md |
| Blocker | scripts/product-rename/ProductRename.Mapping.psm1 | `Invoke-ProductRenameRewrite`, line 352 (`$counts = [ordered]@{}`) | CR-4 (F-1257-1): `[ordered]@{}` compares keys case-insensitively, so the case-variant `from` keys `drmCopilotExtension` and `drmcopilotextension` collapse and the later count overwrites the earlier. The dry-run report understates occurrences (871 reported, 873 rewritten); rewritten bytes are correct. | Build the counts with an ordinal-comparer ordered dictionary (for example `[System.Collections.Specialized.OrderedDictionary]::new([System.StringComparer]::Ordinal)`) and add a Pester case with two case-variant keys asserting separate counts. | The dry-run report is the audit basis for spec AC 1; a tool defect of this epic is in scope under the owner rule. | evidence/other/halt-check.2026-12-06T20-49.md `## Finding F-1257-1`; executor decision D-EX-7 |
| Blocker | .devcontainer/post-create.sh | line 74 (heredoc `PROFILE_END`) | CR-5: the generated PowerShell profile now sets `$env:WORKSPACE_DIR = '/workspaces/drm-harness'`. Codespaces mounts the repository at `/workspaces/<repository name>`, which stays `drm-copilot` until the owner renames the repository (D3); the codespaces devcontainer.json sets no `workspaceFolder`. In Codespaces the profile likely points at a path that does not exist, so venv activation in the profile fails. The local container sets an explicit `workspaceMount` target and is consistent. | Write the resolved `$WORKSPACE_DIR` of the script into the profile instead of a literal (for example an unquoted heredoc segment or a `printf` of the value), so the path follows the actual mount; extend the devcontainer contract test to assert no hard-coded workspace path in the profile. | Same rationale as D-R4: names tied to the live repository must resolve today. Rename-related, in scope. | git diff of .devcontainer/post-create.sh; .devcontainer/codespaces/devcontainer.json (no workspaceFolder) |
| Blocker | .github/workflows/_drm-harness-extension-tests.yml; .github/workflows/ci.yml | file rename, job id `drm-harness-extension-tests` | CR-6: modified workflows have no green run against the branch head (child CI `integration_only`). Required check names change to `drm-harness-extension-tests / drm-harness Extension Tests (...)`; the ruleset edit is an owner action. | Wait for the integration PR CI; record the green run and head SHA. S9 stays responsible for `ci_gate.conclusion == "success"` at the final head. | modified-workflow-needs-green-run rule. | evidence/other/pending-integration.2026-12-06T21-17.md |
| Blocker | .devcontainer/post-create.sh; tests/shell/*.bats | shell-coverage job | CR-7: no kcov coverage artifact in the item worktree for the changed bash files; the bats nodes are CI-only. | Wait for the integration CI `shell-coverage` job and record its result. | Coverage verification is mandatory for each changed language. | evidence/regression-testing/pending-integration-closure.2026-12-06T21-17.md |
| Minor | .devcontainer/TROUBLESHOOTING.md | line 193 | The sentence about the retired volume now reads `drm-harness-workspace`. The retired volume a user holds is named after the old checkout (`<basename>-workspace`), so the rewritten name never existed. | Reword to `${localWorkspaceFolderBasename}-workspace` or restore the historical name through a tool-supported exclusion; non-blocking. | Accuracy of historical documentation. | git diff of .devcontainer/TROUBLESHOOTING.md |
| Info | scripts/product-rename/enforced/full.json; residual.json | whole files | Markers follow the contract: schema_version 1, `surface` equals the stem, no `exclude` in full.json. | None. | Spec behavior step 6. | file contents at HEAD |

No covered file in the branch diff is at or above 700 logical lines (largest: scripts/dev-tools/HostBootstrap.psm1, 529), so no file-size Warning row applies.

---

## Language Notes

- PowerShell: token rename only in 7 production files; approved verbs retained; static clean.
- Python: no Python file changed; no typed-Python review applies.
- TypeScript: one test file (`extensions/drm-harness/test/package-typecheck-script.test.ts`) rewritten by the residual surface; Jest passes.
- Bash: one literal change in `.devcontainer/post-create.sh` (CR-5) and token changes in two bats files.
- Workflows: the X-6 set is consistent (file name, `name:`, job id, `uses:`, `needs:`, and `CiRequiredGate.psm1` docs-only job list); no `drm-copilot` string remains under `.github/`.

## Readiness Recommendation

Not ready for merge. Run a full remediation cycle for CR-1 to CR-5, then wait on integration CI for CR-6 and CR-7.
