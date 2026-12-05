# Self-Review, Remediation Cycle 1 (issue #1274)

Task: [P1-T11] of `remediation-plan.2026-12-05T11-32.md`
Timestamp (UTC, read from the clock at write): 2026-12-05T13-37
Branch: bug/epic-child-resume-1274
Head: 24f852afb
Diff scope: `git diff <BASE>`, `<BASE>` = `git merge-base origin/main HEAD` = `e06d47f8309d8756d4ecae5523040ad90c0eeaa0`. Cycle paths: `git diff --name-only 6e68fab6f HEAD` (the commit that cleared preflight, to the gate head) and `git status --porcelain` (empty).

Templates were resolved only through `resolve_policy_audit_template_asset` with the selectors `template` (policy audit), `code-review-template` (code review), and `feature-audit-template` (feature audit), read in place, and not copied into the worktree. Each checklist item has one row.

## Evidence Read

- Remediation baseline: `evidence/remediation-baseline/powershell-static.2026-12-05T12-23.md`, `evidence/remediation-baseline/repository-checks.2026-12-05T12-25.md`.
- Task checks: `evidence/other/task-check.P1-T1.2026-12-05T12-27.md` to `task-check.P1-T8.2026-12-05T13-14.md`.
- [P1-T8]: `evidence/qa-gates/quality-tiers-check.2026-12-05T13-14.md`.
- [P1-T9]: `evidence/qa-gates/real-git-recovery-check.2026-12-05T13-16.md`.
- [P1-T10]: `evidence/qa-gates/remediation-gate.2026-12-05T13-33.md`.
- Main plan coverage: `evidence/qa-gates/pester-coverage-comparison.2026-12-05T10-54.md`.

## Scope Confirmation

| Item | Status | Evidence |
|---|---|---|
| Cycle paths hold no out-of-scope path of `## Terms and Standing Rules` | PASS | The 26 cycle paths include none of `.claude/skills/epic-orchestrate/SKILL.md`, `.claude/agents/epic-orchestrator.md`, `.claude/hooks/hook-epic-fan-in.ps1`, `.claude/hooks/enforce-orchestration-preimplementation-gate-targets.ps1`, any `.codex/hooks/` file, `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1`, `.claude/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1`, `.claude/lib/child-recovery/Invoke-ChildWorktreeRecovery.ps1`, `config/file-size-baseline.json`, any generated file (harness `-Check` and Codex `--check` report no drift), or the execution-environment brief. |
| No `.py` file | PASS | 0 `.py` files in the `<BASE>` diff and in the cycle paths. |
| Working tree clean | PASS | `git status --porcelain` empty. |
| Cycle paths | PASS | Production: `ChildWorktreeRecovery.psm1`, `enforce-orchestration-preimplementation-gate-child-recovery.ps1`, `child-worktree-recovery/SKILL.md`, each with its bundle copy; `quality-tiers.yml`; tests: the module, gate, scenario, and skill contract suites; `spec.md`, the remediation plan, and evidence files. |

## Policy Audit (selector `template`)

### Summary Table and Coverage Evidence Checklist

| Item | Status | Evidence |
|---|---|---|
| Python row | N/A | No Python file changed; the pytest union passed (67 passed) in [P1-T10]. |
| PowerShell row | PASS | 26 files, 0 drift, 0 PSScriptAnalyzer findings; Pester union 2061 passed, 0 failed; both changed production files at 100% line coverage. |
| Bash row | N/A | No bash file changed. |
| JSON / YAML row | PASS | `quality-tiers.yml` parses; the tier check exits 0 ([P1-T8], [P1-T10]). |
| PowerShell baseline coverage artifact | PASS | Orchestration `Phase 0 baseline` `evidence/baseline/pester-baseline.2026-12-05T04-11.md`, cited in the remediation baseline; both changed production files are new on the branch and have no baseline figure. |
| PowerShell post-change coverage artifact | PASS | `evidence/qa-gates/remediation-gate.2026-12-05T13-33.md` (selection run, per-file evidence). |
| TypeScript artifacts | N/A | No TypeScript file in the `<BASE>` diff. |
| Per-language comparison summary | PASS | Per-file figures beside the main plan's final figures in the remediation gate artifact. |

### 1. General Unit Test Policy

| Item | Status | Evidence |
|---|---|---|
| 1.1 Independence | PASS | New rows build their seams per It (`Set-RecoverySeam`, `Set-ScenarioSeam`); the union ran in 8 parallel shards with 0 failures. |
| 1.1 Isolation | PASS | Each new row targets one function or one leg decision (`Get-ChildRecoveryPathList`, `Format-ChildRecoveryCommand`, `Read-OrchestrationChildRecoveryReceipt`, the add and commit branches). |
| 1.1 Fast execution | PASS | No wall-clock wait; in-memory seams only. |
| 1.1 Determinism | PASS | Fixed clock seams and synthetic `/`-rooted roots; porcelain text is literal. |
| 1.1 Readability | PASS | Arrange/Act/Assert comments; descriptive It names with `-Because` reasons. |
| 1.2 Baseline coverage documented | PASS | Remediation baseline cites the `Phase 0 baseline` (96.96% line). |
| 1.2 No coverage regression | PASS | Both changed production files stay at 100% (main plan final: 100% each). |
| 1.2 Changed files meet thresholds | PASS | 147/147 and 94/94 lines, 100% each (>= 85%). |
| 1.2 New code coverage at least 90% | PASS | 147 of 147 and 94 of 94 added executable lines in the `<BASE>` diff, 100%. |
| 1.2 Comprehensive coverage | PASS | Every CR-4/CR-5 set rule has a failing row (pre-mortem); every RL-2 `add_paths` rule has a row. |
| 1.2 Positive flows | PASS | 'splits' cases, quoted-form gate rows, the scenario row for a mixed porcelain set. |
| 1.2 Negative flows | PASS | RECEIPT_INVALID rows (absent, string, foreign path, duplicate) and PATHS_MISMATCH rows (full set, empty `add_paths`). |
| 1.2 Edge cases | PASS | Empty add set (no add line, commit on the staged-index binding alone), a rename or copy source that is also untracked, an apostrophe in a root, a space in a root. |
| 1.2 Error handling | PASS | Fail-closed codes; the leg reports why it does not apply. |
| 1.2 Concurrency | N/A | Single-threaded hook and script. |
| 1.2 State transitions | PASS | The scenario row composes plan, add decision, and commit decision; [P1-T9] executes them against real git. |
| 1.3 Clear failure messages | PASS | `-Because` on each new assertion. |
| 1.3 Arrange-Act-Assert | PASS | Section comments in every new It. |
| 1.3 Document intent | PASS | It names state the scenario and expected outcome. |
| 1.4 Avoid external dependencies | PASS | No git process or file in unit rows; the real-git proof is an executor-time step in scratch repositories outside the worktree. |
| 1.4 Use mocks or stubs | PASS | Only I/O seams are mocked (receipt read, staged index, HEAD branch, worktree listing). |
| 1.4 Environment stability | PASS | No test creates a file; the Linux hook rules (synthetic roots, `Join-Path`, exact case) are followed. |
| 1.5 Pre-submission review | PASS | This document. |

### 2. General Code Change Policy

| Item | Status | Evidence |
|---|---|---|
| 2.1 Clarify the objective | PASS | Findings R1 to R4 of `remediation-inputs.2026-12-05T11-32.md`. |
| 2.1 Read existing change plans | PASS | Main plan and `spec.md` read; `spec.md` updated in [P1-T1]. |
| 2.1 Document the plan | PASS | Remediation plan with per-task commits. |
| 2.2 Simplicity first | PASS | One extra set in the path list, one quoting helper, one validation helper. |
| 2.2 Reusability | PASS | `ConvertTo-ChildRecoveryShellQuoted` is shared by operands, `-C`, and `-F`. |
| 2.2 Extensibility | PASS | `-Porcelain` parameter of the scenario helper and the root parameters of the gate-suite helpers default to the existing values. |
| 2.2 Separation of concerns | PASS | Pure set building in the module; receipt validation in the leg. |
| 2.3 Cohesive modules | PASS | No new file. |
| 2.3 At or below the 800-line hard limit | PASS | Module 430, leg 268, module suite 498, gate suite 460, scenario suite 213, contract suite 270 logical lines; none reaches 700. |
| 2.3 Public vs internal | PASS | The quoting helper and the `add_paths` validator are internal. |
| 2.3 No circular dependencies | PASS | Unchanged dependency direction. |
| 2.4 Descriptive names | PASS | Verb-noun names with component prefix. |
| 2.4 Docs | PASS | Help blocks updated (CR-4, CR-6, CR-8, RL-2, RL-6). |
| 2.4 Comment why | PASS | RD1 copy-source rule commented in the module. |
| 2.5 Formatting | PASS | 0 drift ([P1-T10]). |
| 2.5 Linting | PASS | 0 PSScriptAnalyzer findings; leak scan 0 failures. |
| 2.5 Type checking | N/A | PowerShell; Pyright 0 errors repository-wide. |
| 2.5 Testing | PASS | Pester union 2061 passed; pytest union 67 passed. |
| 2.5 Full toolchain loop | PASS | One clean pass in [P1-T10]. |
| 2.5 Explicit reporting | PASS | Commands, exit codes, and counts in each artifact. |
| 2.6 Summarize changes | PASS | Commit messages per task. |
| 2.6 Design choices explained | PASS | RD1 to RD8 in the plan; `spec.md` rules. |
| 2.6 Update supporting documents | PASS | Skill and both bundle copies; `spec.md`; `quality-tiers.yml`. |
| 2.6 Provide next steps | PASS | CI-dependent criteria stay pending for S9. |

### 3B. PowerShell Code Change Policy

| Item | Status | Evidence |
|---|---|---|
| Formatting with Invoke-Formatter | PASS | 0 drift. |
| Linting with PSScriptAnalyzer | PASS | 0 findings. |
| Fix all findings | PASS | None raised. |
| PowerShell 5.1 and 7.6+ compatible | N/A | The repository rule requires PowerShell 7+. |
| Advanced functions | PASS | `[CmdletBinding()]` and `[OutputType()]` on the new helpers. |
| Parameter validation | PASS | `-AddPath` is `Mandatory` with `[AllowEmptyCollection()]`; `-Path` of `Format-ChildRecoveryCommand` accepts an empty collection. |
| Avoid global state | PASS | No new script or global state. |
| Error handling | PASS | `CHILD_RECOVERY_RECEIPT_INVALID` and `CHILD_RECOVERY_PATHS_MISMATCH` fail closed. |
| Cohesive and at or below 800 lines | PASS | See 2.3. |
| Approved verbs | PASS | `ConvertTo`, `Test`, `Get`, `Format`, `New`, `Read`. |
| Comment why | PASS | See 2.4. |
| Steps 1 to 4 and rerun loop | PASS | Per task and at the gate. |

### 3A, 3C, 3D

| Item | Status | Evidence |
|---|---|---|
| Section 3A (Python) | N/A | No Python file changed. |
| Section 3C (Bash) | N/A | No committed bash file changed; the real-git script lives under `SCRATCH`. |
| 3D JSON | N/A | No JSON file changed in the cycle. |

### 4B. PowerShell Unit Test Policy

| Item | Status | Evidence |
|---|---|---|
| Use Pester v6.x | PASS | The launcher's Pester. |
| Use PoshQC configuration | PASS | `Invoke-PoshQCParallelTest` through the launcher. |
| PowerShell 5.1 and 7.6+ compatible | N/A | PowerShell 7 per the repository rule. |
| Focused unit tests | PASS | See 1.1. |
| Test behavior over implementation | PASS | Assertions on sets, printed lines, decisions, and codes. |
| Mocking used sparingly | PASS | I/O seams only. |
| Organization | PASS | Existing mirrored suites extended. |
| File naming | PASS | `*.Tests.ps1`. |
| Describe/Context/It structure | PASS | New Context 'a receipt with a staged deletion and a rename' in the gate suite. |
| Logical grouping | PASS | By function and rule id. |
| Docstrings/comments | PASS | Comments on the seams and the closure-free head mock. |
| Use PoshQC test command / no alternative runners | PASS | Launcher `pester` suite, parallel only. |
| Section 4A (Python) | N/A | No Python test changed. |

### 5 to 10

| Item | Status | Evidence |
|---|---|---|
| 5 Test coverage detail | PASS | Per-file table in the remediation gate artifact. |
| 6 Test execution metrics | PASS | Pester union wall-clock 491.65s (8 workers); pytest union 4.10s. |
| 7 Code quality checks | PASS | Harness `-Check`, Codex `--check`, tier check, leak scan, all exit 0. |
| CI cross-check | N/A | CI runs at S9. |
| 8 Gaps and exceptions | PASS | RD7 (an `AD` or `RD` entry) is a recorded fail-closed limit outside the findings. No skipped or removed tests. |
| 9 Summary of changes | PASS | See Scope Confirmation. |
| 10 Compliance verdict | PASS | Compliant for the local scope. |

## Code Review (selector `code-review-template`)

### Findings

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Info | `enforce-orchestration-preimplementation-gate-child-recovery.Tests.ps1` | head-branch mock | A `GetNewClosure()` mock body did not bind the mocked `$WorktreeRoot`; the mock is built with `[scriptblock]::Create` and the root is escaped for single quotes. | None; resolved in [P1-T3]. | Pester mock parameter binding. | `task-check.P1-T3.2026-12-05T12-43.md` |
| Info | `SCRATCH/issue-1274-real-git-check.sh` | add-line check | The first run's glob `*staged-gone*` matched the legitimate operand `src/unstaged-gone.ps1`; the check now matches quoted operands. | None; resolved before the recorded run. | Script check only; product behaviour was the same in both runs. | `real-git-recovery-check.2026-12-05T13-16.md` |
| Info | gate | full-set add deny reason | The deny reason starts with the epic-scope `target-mixed` text and then appends the leg's `CHILD_RECOVERY_PATHS_MISMATCH` code. | None. | The leg appends its code to the unchanged deny text by design. | [P1-T9] step 4 |

### Implementation Audit (PowerShell)

| Item | Status | Evidence |
|---|---|---|
| What changed well | PASS | The add operand set excludes paths git cannot add (staged deletion, rename source); [P1-T9] shows the raw full-set add exits 128 and the printed add exits 0. |
| API and safety notes | PASS | The commit stays bound to a staged index equal to the full `paths`; `paths_sha256` still covers `paths`. |
| Error handling and logging | PASS | New failures use the existing codes. |
| Python, TypeScript, and C# audits | N/A | Out of scope. |

### Test Quality Audit

| Item | Status | Evidence |
|---|---|---|
| Reviewed test and QA artifacts | PASS | Listed under Evidence Read. |
| Quality assessment prompts | PASS | [P1-T7] recorded fail-before for the four `SKILL-ARCHIVE`/`SKILL-NOCOPY` rows. |

### Security and Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Leak scan 0 failures; `PushDownPrivacy.RepoGate.Tests.ps1` passes. |
| No unsafe subprocess or command construction | PASS | `-C` and `-F` values and operands are single-quoted with `'\''` escaping; [P1-T9] executes them against roots containing spaces. |
| Input validation at boundaries | PASS | RL-2 `add_paths` validation (array, non-empty strings, members of `paths`, no duplicates). |
| Error handling remains explicit | PASS | Fail-closed codes. |
| Configuration and path handling is safe | PASS | No absolute path in the receipt or in committed tests; evidence replaces host paths with `SCRATCH`. |

### Verdict

PASS. No Blocker or Major finding.

## Feature Audit (selector `feature-audit-template`)

| # | Criterion | Status | Evidence |
|---|---|---|---|
| 1 | R1: add operand set (CR-4, CR-5, CR-6, RL-2, RL-6, RL-8) | PASS | Module 'splits' and scan rows ([P1-T2]); gate `add_paths` rows ([P1-T4]); scenario row ([P1-T5]); real git ([P1-T9]). |
| 2 | R2: quoted `-C` and `-F` (CR-8) | PASS | Module quoting rows ([P1-T3]); gate quoted-form rows ([P1-T3]); real git with spaces in both roots ([P1-T9]). |
| 3 | R3: `quality-tiers.yml` entry | PASS | Tier check exit 0, no `QT008` ([P1-T8], [P1-T10]). |
| 4 | R4: move wording | PASS | `SKILL-ARCHIVE` and `SKILL-NOCOPY` rows, fail-before then pass ([P1-T7]); union pass ([P1-T10]). |
| 5 | Skill procedure and receipt text | PASS | `SKILL-PROCEDURE` and `SKILL-RECEIPT` rows ([P1-T6]). |
| 6 | Bundle parity | PASS | `git hash-object` equal per task; `test_push_down_claude_resource_contracts.py` passes. |
| 7 | Reopened criteria | PASS | [P1-T12] checks off the CR-6 to CR-8 criterion and the Resume procedure criterion in `spec.md`, citing this cycle's evidence; Pending-CI criteria stay unchecked for S9. |

## Result

No FAIL row. [P1-T12] checks off the two reopened criteria.
