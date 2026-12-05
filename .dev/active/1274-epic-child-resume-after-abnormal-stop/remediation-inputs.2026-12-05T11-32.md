# Remediation Inputs — Issue 1274 (initial review)

Timestamp: 2026-12-05T11-32
Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: full
Issue: 1274
Base: main
Merge-Base: e06d47f8309d8756d4ecae5523040ad90c0eeaa0
Reviewed-Head: a94909c044f5320408a20f75f502600042e66fb7
Source review artifacts:
- `.dev/active/1274-epic-child-resume-after-abnormal-stop/policy-audit.2026-12-05T11-32.md`
- `.dev/active/1274-epic-child-resume-after-abnormal-stop/code-review.2026-12-05T11-32.md`
- `.dev/active/1274-epic-child-resume-after-abnormal-stop/feature-audit.2026-12-05T11-32.md`

## Disposition

Format, lint, the full Pester gate, the pytest suite, coverage (repo-wide 96.98%; new files 100%, 100%, 100%, 94.12%), file size, evidence locations, privacy, generator parity, and bundle parity pass. The gate step-aside and the recovery leg behave as specified in real-process probes, and three mutants were killed. Four findings require a fix before PR authoring.

The path is full: finding R1 changes the RL-6 and CR-8 contract (the receipt and the admitted add operand set), and finding R3 edits `quality-tiers.yml`, a file outside the branch diff.

## Finding R1 (code review F1)

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the module, the gate leg, and their suites are on this branch, the git behavior is reproducible in a scratch repository, and the contract change is confined to this issue's own receipt and leg, so no external party or owner decision is needed.
Finding-Scope: design

- Location: `.claude/lib/child-recovery/ChildWorktreeRecovery.psm1` (`Get-ChildRecoveryPathList`, `Format-ChildRecoveryCommand`, `New-ChildRecoveryReceipt`) and `.claude/hooks/enforce-orchestration-preimplementation-gate-child-recovery.ps1` (`Get-OrchestrationChildRecoveryShapeFailure`, add branch), with bundle copies.
- Observed: for a staged deletion (`D  path`) or a staged rename or copy (`R  old -> new`), the deleted or renamed-from path exists in neither the index nor the working tree. The printed `git -C <W> add -- <paths>` exits 128 with `fatal: pathspec '<path>' did not match any files` and stages nothing. RL-6 admits only the full receipt path set, so the add that git accepts is denied with `CHILD_RECOVERY_PATHS_MISMATCH`. Reproduced with the real entry point and the real gate, and in a throwaway repository.
- Required: the receipt carries the full path set (bound by `paths_sha256` and compared with the staged index by RL-8) and the add operand set, which excludes every path whose index status is already final (index column `D`, and the source path of an index-column `R` or `C`). `Format-ChildRecoveryCommand` prints the add operand set; RL-6 compares the add operands with it. When the add operand set is empty, the plan prints no add line and the commit line is admitted on the index binding alone. Update the spec rules CR-4, CR-6, CR-8, and RL-6 and the receipt schema in Technical specifications accordingly, the skill's receipt description, and the execution-environment brief bullet if it names the operand rule. Add module rows and gate rows for a porcelain text with `D  old`, `R  old -> new`, ` D unstaged`, and ` M modified`, and record a real-git check that the printed add exits 0 and the commit is admitted by the real gate.

## Finding R2 (code review F2)

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the formatter and its suite are on this branch, and the real gate already admits the quoted form, so the change needs no external dependency or owner input.
Finding-Scope: contained

- Location: `.claude/lib/child-recovery/ChildWorktreeRecovery.psm1`, `Format-ChildRecoveryCommand`, with its bundle copy.
- Observed: the `-C` value and the `-F` path are interpolated unquoted; a worktree or coordinator root containing a space produces commands that pass the wrong arguments to git.
- Required: single-quote the `-C` value in all three lines and the `-F` path, with the `'\''` escaping used for the operands. Add a module row with a root containing a space asserting the quoted text, and a gate row admitting the quoted `-C` and `-F` forms.

## Finding R3 (code review F3)

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the classification file is in this repository and the entry follows the existing pattern for `.claude/lib` folders; the check runs locally.
Finding-Scope: contained

- Location: `quality-tiers.yml`.
- Observed: `poetry run python -m scripts.dev_tools.check_quality_tiers --repo-root <worktree>` prints `QT008: discovered project '.claude/lib/child-recovery' has no entry` and exits 1; the CI quality-checks workflow runs the same check.
- Required: add `- path: ".claude/lib/child-recovery"` with `tier: T3` and the rationale used by the neighbouring `.claude/lib` entries, and record a run of the check with exit 0 under `evidence/qa-gates/`.

## Finding R4 (code review F4)

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the skill text and its contract suite are on this branch, and the required wording is fixed by rule CR-10 of the spec.
Finding-Scope: contained

- Location: `.claude/skills/child-worktree-recovery/SKILL.md`, `## After the Commit`, first bullet, with its bundle copy.
- Observed: the bullet says to copy a superseded checkpoint to `artifacts/orchestration/handoff/`; CR-10 and the `epic-run` section say move.
- Required: change "copy it to" to "move it to"; extend the skill-contract row for the skill to require the move wording.

## Suggested Remediation Order

1. Finding R1 in `.claude/lib/child-recovery/ChildWorktreeRecovery.psm1` and `.claude/hooks/enforce-orchestration-preimplementation-gate-child-recovery.ps1` with bundle copies, the spec rules and receipt schema, the skill, and the suites; record the real-git check.
2. Finding R2 in `Format-ChildRecoveryCommand` with bundle copy and suite rows.
3. Finding R3 in `quality-tiers.yml`; record the tier check.
4. Finding R4 in the `child-worktree-recovery` skill and its bundle copy; extend the skill-contract suite.
5. Run the PowerShell static loop over the changed files, the parallel Pester selection of the child-recovery, bound-child, scenario, and skill-contract suites, the generator checks, and re-check the CR-6 to CR-8 and Resume procedure items in `spec.md` after verification.

## Non-remediation notes

- Info: with a branch label, a record whose branch is checked out in no worktree resolves as not derivable instead of falling back to issue-only lookup (SH-2 behavior).
- Info: the parity-matrix entry for the new skill carries `owner_child` and `decision_ref` values copied from a neighbouring entry.
- Info: the new gate calls run without a local `try`, as every other gate function does.
- Pending-CI: three criteria are verified and checked off by the item's orchestrator at S9.
- The reviewer changed CR-6 to CR-8 and Resume procedure in `spec.md` from checked to unchecked (uncommitted); commit them with the remediation.
- These notes do not gate the PR.

## Context Package

- Canonical primary context: `artifacts/pr_context.summary.txt` (generated at the reviewed head).
- Canonical baseline appendix: `artifacts/pr_context.appendix.txt`.
