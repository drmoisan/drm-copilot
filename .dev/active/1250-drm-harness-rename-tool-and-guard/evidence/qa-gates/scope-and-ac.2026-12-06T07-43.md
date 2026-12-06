# Scope Verification and Acceptance Criteria ([P4-T5])

Timestamp: 2026-12-06T07-43
Command: git merge-base origin/epic/drm-harness-rename-integration HEAD; git diff --name-status B HEAD; git diff --name-status -M B HEAD; git status --porcelain; git ls-files scripts/product-rename/enforced/; sh SCRATCH/issue-1250-committed-check.sh mapping; sh SCRATCH/issue-1250-committed-check.sh surfaces
EXIT_CODE: 0
Output Summary: every changed path is in the `## Implementation Strategy` set or is this child's record; zero rename entries; `scripts/product-rename/enforced/` holds only `.gitkeep`; the TG-D18 re-run on HEAD is all PASS (38 mapping rows, 80 surface rows); AC-01 to AC-17 and AC-19 and US-01 to US-09 checked; AC-18 and US-10 pending integration CI.

## Scope (AC-15)

B = `git merge-base origin/epic/drm-harness-rename-integration HEAD` (this child's base; recorded here as the derivation, not as a commit identifier).

`git diff --name-status B HEAD`, excluding the added evidence files under `.dev/active/1250-drm-harness-rename-tool-and-guard/evidence/`:

| Status | Path | In scope because |
| --- | --- | --- |
| A | scripts/product-rename/ProductRename.Mapping.psm1, ProductRename.Surface.psm1, ProductRename.Report.psm1, Invoke-ProductRename.ps1, Invoke-ProductRenameGuard.ps1, rename-mapping.json, rename-surfaces.json, enforced/.gitkeep | `## Implementation Strategy` new files |
| A | tests/scripts/product-rename/ProductRename.Mapping.Tests.ps1, ProductRename.Surface.Tests.ps1, ProductRename.Report.Tests.ps1, Invoke-ProductRename.Tests.ps1, Invoke-ProductRenameGuard.Tests.ps1, ProductRename.RepoGate.Tests.ps1, ProductRename.SpecTables.ps1 | `## Implementation Strategy` new files |
| A | tests/scripts/product-rename/Invoke-ProductRename.Apply.Tests.ps1 | split sibling of `Invoke-ProductRename.Tests.ps1` under the [P2-T1] split clause |
| A | .github/workflows/_product-rename-guard.yml, tests/scripts/workflows/ProductRenameGuardWorkflow.Tests.ps1 | `## Implementation Strategy` new files |
| M | .github/workflows/ci.yml, tests/scripts/workflows/CiRequiredGateWorkflow.Tests.ps1, .github/workflows/README.md, quality-tiers.yml | `## Implementation Strategy` changed files |
| M | .agents/skills/execution-environment/SKILL.md, .claude/skills/execution-environment/SKILL.md, extensions/drm-copilot/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md, extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md | `## Implementation Strategy` changed files (brief source, generated copy, two bundle copies) |
| M | .dev/active/1250-drm-harness-rename-tool-and-guard/plan.2026-11-28T21-22.md | this child's record |

- Rename entries (`git diff --name-status -M B HEAD`): 0. The promotion move of `2026-11-29-drm-harness-rename-tool-and-guard.md` into `.dev/potential/promoted/` is already on the base, so no rename entry appears; no other rename exists.
- `git status --porcelain`: only the two new TG-D18 check files written by this task (committed with this task).
- `scripts/product-rename/enforced/` (rule R9, one-time): `git ls-files` lists only `scripts/product-rename/enforced/.gitkeep`.
- TG-D18 re-run on HEAD: evidence/other/committed-mapping-check.2026-12-06T07-42.md (38 rows, all PASS) and evidence/other/committed-surfaces-check.2026-12-06T07-42.md (80 rows, all PASS). The surface comparison includes the TG-D26 correction recorded in evidence/other/executor-decisions.2026-12-06T06-58.md.

## Acceptance criteria

| AC | Status | Evidence |
| --- | --- | --- |
| AC-01 Mapping | checked | `ProductRename.Mapping.Tests.ps1` (133 cases; committed load R1, M1 to M6 fixtures, per-entry rewrite, spans 1 to 15); committed-mapping-check PASS |
| AC-02 Bytes | checked | `ProductRename.Mapping.Tests.ps1` byte cases; `Invoke-ProductRename.Tests.ps1` "reports the skip reasons" |
| AC-03 Determinism | checked | `Invoke-ProductRename.Tests.ps1` "produces byte-identical reports on two runs"; `Invoke-ProductRename.Apply.Tests.ps1` "reports zero changes on a run after an apply and writes nothing on a second apply" |
| AC-04 Collision | checked | `ProductRename.Surface.Tests.ps1` collision and residual cases; tool and guard exit 4 cases |
| AC-05 Committed surface table | checked | `ProductRename.RepoGate.Tests.ps1` (R7, R8, R10 both collision checks); `ProductRename.Surface.Tests.ps1` R3; committed-surfaces-check PASS |
| AC-06 Exclusions | checked | `ProductRename.Surface.Tests.ps1` X1 to X7 and X-4 rows; `Invoke-ProductRename.Apply.Tests.ps1` "leaves X1 to X7 paths unwritten and unmoved", X-4 rows; `Invoke-ProductRenameGuard.Tests.ps1` X-4 rows |
| AC-07 Issue state | checked | `ProductRename.Surface.Tests.ps1` resolution cases; `Invoke-ProductRename.Tests.ps1` lookup cases |
| AC-08 Folder table | checked | `ProductRename.Report.Tests.ps1` folder rows; `Invoke-ProductRename.Tests.ps1` "lists the .dev/active folders with and without -Surface" |
| AC-09 Report format | checked | `ProductRename.Report.Tests.ps1`; `Invoke-ProductRename.Tests.ps1` "records zero store writes and zero git mv" |
| AC-10 CLI contract | checked | `Invoke-ProductRename.Tests.ps1` parameter rules and exit codes 2 to 7 |
| AC-11 Apply | checked | `Invoke-ProductRename.Tests.ps1` dirty tree exit 5; `Invoke-ProductRename.Apply.Tests.ps1` deepest-first moves, deferred unit, failing move exit 6 with applied lines |
| AC-12 Reference scope | checked | `Invoke-ProductRename.Apply.Tests.ps1` reference scope and X-3 rows; advisory rows in `ProductRename.Report.Tests.ps1` |
| AC-13 Guard modes | checked | `Invoke-ProductRenameGuard.Tests.ps1` modes context |
| AC-14 Markers | checked | `Invoke-ProductRenameGuard.Tests.ps1` exit 2 cases; `ProductRename.Surface.Tests.ps1` marker cases |
| AC-15 No product rename | checked | this file's scope section; `ProductRename.RepoGate.Tests.ps1` R6 and R10 |
| AC-16 CI wiring | checked | `ProductRenameGuardWorkflow.Tests.ps1`; WG02 passes with the post-change count 13 (decision TG-D28 in evidence/other/task-check.P3-T1.2026-12-06T07-11.md: the base already had 12 jobs besides the gate after issue #1247); tier check OK; four brief copies byte-identical and `Invoke-HarnessGeneration.ps1 -Check` no drift (evidence/other/task-check.P3-T2.2026-12-06T07-16.md) |
| AC-17 Coverage | checked | evidence/qa-gates/coverage-comparison.2026-12-06T07-42.md (lowest file 96.82%) |
| AC-18 Guard job success on the integration PR | unchecked, pending integration CI (`child_ci: integration_only`) | none yet |
| AC-19 Qualified spans | checked | `ProductRename.Mapping.Tests.ps1` X-5 cases; `Invoke-ProductRenameGuard.Tests.ps1` X-5 cases |
| US-01 to US-09 | checked | the spec criteria they name above |
| US-10 | unchecked, pending integration CI | none yet |
