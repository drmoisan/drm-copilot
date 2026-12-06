# Code Review: epic-child-resume-after-abnormal-stop (#1274)

**Review Date:** 2026-12-05
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1274-epic-child-resume-after-abnormal-stop`
**Feature Folder Selection Rule:** named by the caller; matches issue #1274 and the branch name
**Base Branch:** `main` (merge base `e06d47f8309d8756d4ecae5523040ad90c0eeaa0`)
**Head Branch:** `bug/epic-child-resume-1274` at `a94909c044f5320408a20f75f502600042e66fb7`
**Review Type:** Initial review

---

## Executive Summary

The branch fixes the epic child resume defect with two narrow additions to the Claude preimplementation gate's epic-scope decision and a coordinator recovery tool. On a `target-mixed` verdict only, `Get-OrchestrationEpicBoundChildAdmission` admits a subagent whose delegation prompt (read from its transcript) carries exactly one `branch:` label and one canonical issue line matching one non-terminal `features[]` record whose branch is the HEAD of the single live worktree that holds every target; the decision then returns `$null` and the single-feature path decides against that worktree's own checkpoint. For a Bash leg not admitted that way, `Get-OrchestrationChildRecoveryResult` admits only the exact add and commit of a fresh, clean, HEAD-bound receipt written by `Invoke-ChildWorktreeRecovery.ps1`. The executor gains per-task commits during S5, the stop hook passes the record branch, and the progress report renders `gate_denial`.

The gate design holds against the review focus. There is no general bypass: every conjunct is required, every refusal returns today's verdict and deny text, the transcript is read only after the verdict and `agent_id` checks, and an unreadable transcript, a missing HEAD branch, a duplicate branch record, or a terminal status refuses. A dependency load failure of either new file is recorded through `Add-HookDependencyFailure`, which makes the whole gate deny. Real-process probes against a scratch coordinator on `epic/s-integration` and a child worktree on `feature/c-42`, with a real subagent transcript at `<session>/subagents/agent-<id>.jsonl` (the layout confirmed on this host), reproduced: unbound Edit denied `target-mixed`; Edit with a non-matching `agent_id` denied with the same text; bound Edit allowed; printed add allowed; add with a missing path denied with `Child recovery leg not applied: CHILD_RECOVERY_PATHS_MISMATCH`.

The probes found two defects in the recovery command output and two in surrounding artifacts:

- F1: when the child worktree has a staged deletion or a staged rename, the printed `git -C <W> add -- <paths>` exits 128 with `fatal: pathspec '<path>' did not match any files` and stages nothing, because the deleted or renamed-from path exists in neither the index nor the working tree. RL-6 admits only that exact operand set, so no admitted add can complete the recovery.
- F2: `Format-ChildRecoveryCommand` interpolates the worktree root and the message-file path without quotes. When either path contains a space, the printed commands split into wrong arguments; the gate admits the correctly quoted form, so only the printed text is wrong, but the skill instructs running the commands unchanged.
- F3: the new project folder `.claude/lib/child-recovery` has no `quality-tiers.yml` entry; `check_quality_tiers` reports `QT008` and exits 1 at the head (exit 0 on `main`), so CI tier classification fails.
- F4: the new skill says to copy a superseded checkpoint to `artifacts/orchestration/handoff/`; CR-10 and the `epic-run` text say move. A copy leaves the duplicate checkpoint that causes the issue-only ambiguity of Actual f.

**Top 3 risks:**
1. F1: a child stopped after a `git mv` or `git rm` (both common in refactoring tasks) cannot be recovered through the gated path, and the owner is back to typing git commands by hand, which is the behavior the issue reports.
2. F3: CI fails on the first run of the PR.
3. The gate change runs on isolated subagents only after merge (hooks run the default branch's copies); branch behavior is proven by Pester and by the reviewer's real-process probes, not by a live isolated run.

**PR readiness recommendation:** **No-Go** until F1 to F4 are fixed; all four are autonomous. F1 changes the RL-6 and CR-8 contract and is design scope.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocking | `.claude/lib/child-recovery/ChildWorktreeRecovery.psm1`; `.claude/hooks/enforce-orchestration-preimplementation-gate-child-recovery.ps1` | `Get-ChildRecoveryPathList` and `Format-ChildRecoveryCommand` (receipt `paths` used as add operands); `Get-OrchestrationChildRecoveryShapeFailure` add branch (RL-6) | F1: CR-4 lists the deleted path of a staged deletion (`D `) and both paths of a staged rename (`R `), and CR-8 prints all receipt paths as add operands. git rejects a pathspec that matches neither the index nor the working tree, so the add exits 128 and stages nothing. RL-6 requires the operand set to equal the receipt paths, so the subset that git would accept is denied with `CHILD_RECOVERY_PATHS_MISMATCH`. RL-8 then requires the staged index to equal the receipt paths, which already includes the staged deletion. | Split the receipt into the full staged-set binding and the add operand list: record the paths whose index status is already final (index column `D`, and the source of an index-column `R` or `C`) as already staged and exclude them from the printed add operands; have RL-6 compare the add operands with the receipt paths minus those entries, and keep RL-8 comparing the staged index with the full path set. Add a module row and a gate row for a porcelain text with `D  old`, `R  old -> new`, and ` D unstaged`, and a real-git evidence record showing the printed add exits 0 and the commit is admitted. | The spec's Expected behavior requires a defined, gated way to commit a child's finished work; CR-8's commands must be runnable. Changes the RL-6 and CR-8 contract, so design scope. | Reviewer real-process probe: child with ` M src/a.ps1`, `D  src/b.ps1` (`git rm`), `?? src/new file.ps1`; printed add returned `fatal: pathspec 'src/b.ps1' did not match any files`; the commit probe then denied with `CHILD_RECOVERY_INDEX_MISMATCH`. Throwaway repo: `git add -- a.txt b.txt c.txt d.txt` and `git add -A -- ...` with `D  b.txt` and `R  c.txt -> d.txt` both exit 128; an unstaged deletion alone (` D a.txt`) exits 0. |
| Blocking | `.claude/lib/child-recovery/ChildWorktreeRecovery.psm1` | `Format-ChildRecoveryCommand` | F2: the `-C` value and the `-F` path are interpolated unquoted. A worktree root or coordinator root containing a space (for example a Windows profile folder with a space) produces commands that pass the wrong arguments to git. | Single-quote the `-C` value in all three lines and the `-F` path, with the same `'\''` escaping used for the operands. Add a row with a root containing a space that asserts the quoted form, and extend a gate row to admit the quoted `-C` and `-F` forms the formatter now prints. | The skill says "Run the three commands unchanged"; the command output is the user-facing contract of CR-8. The gate already admits the quoted form, so no hook decision changes. | Reviewer probe with child root `.../probe/child dir`: printed `git -C .../probe/child dir add -- ...`; the real gate returned allow, which indicates the split command is not classified as staging; git would receive `.../probe/child` as the `-C` value and `dir` as the subcommand. The quoted form `git -C '.../probe/child dir' add -- ...` was admitted by the real gate. |
| Blocking | `quality-tiers.yml` | missing entry | F3: rule R4 of the tier contract discovers every `.claude/lib/<name>` folder; `.claude/lib/child-recovery` has no entry. | Add `- path: ".claude/lib/child-recovery"`, `tier: T3`, rationale "Runtime library shipped in the `.claude` bundle", matching the neighbouring entries, and record a `check_quality_tiers` run with exit 0. | `quality-tiers.md`: when `quality-tiers.yml` exists, every project must be classified; `_quality-checks.yml` runs the check in CI. | `env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.check_quality_tiers --repo-root <worktree>`: `QT008: discovered project '.claude/lib/child-recovery' has no entry`, exit 1; same command on the main checkout, exit 0. |
| Blocking | `.claude/skills/child-worktree-recovery/SKILL.md` and its bundle copy | `## After the Commit`, first bullet | F4: "Archive a superseded child checkpoint ...: copy it to `artifacts/orchestration/handoff/...`". CR-10 states the skill instructs moving it, and `epic-run` says move. | Change "copy it to" to "move it to" and keep the rest of the bullet; extend the skill-contract row to require the move wording. | Inconsistent procedure text across two skills that the same operator follows; a copy leaves the duplicate checkpoint that the archival step exists to remove. | Diff read of both skills; spec CR-10. |
| Info | `.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1` | `Resolve-OrchestratorOutputOwnerPassDownChild` | With a branch label, a record whose `branch_name` is checked out in no registered worktree now resolves as not derivable instead of falling back to the issue-only lookup. | None required; SH-2 chose branch-plus-issue resolution, and archival covers stale worktrees. | Behavior change for a mismatched record only. | `HookTargetWorktree.psm1` branch source read. |
| Info | `config/harness-parity-matrix.json` | `claude:skill:child-worktree-recovery` | `owner_child: 3` and `decision_ref: "#1028:spec.md#owner-decisions"` are copied from the neighbouring entry and do not refer to issue #1274. | Optionally point `decision_ref` at the #1274 spec. | Traceability. | Diff read. |
| Info | `.claude/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1` | step-aside and leg calls | The new calls run without a local `try`; a script-terminating error inside them would end the hook process with a non-blocking exit, as for every other function of the gate. The new code uses guarded reads and no `throw`. | None required for this change. | Pre-existing gate property, not introduced here. | Code read. |

No covered file is at or above 700 logical lines (largest 501, unchanged from the base), so no Warning row.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- `Get-OrchestrationBoundChildCandidate` checks for a non-terminal record before listing worktrees, rejects a target outside every registered root, a target in the session root, and a second worktree, and requires exactly one `features[]` entry for W's HEAD branch. The prompt regex anchors `branch:` at line start, so `integration_branch:` does not count.
- The recovery leg requires a single literal segment (`Read-CommandLineSegment`, no delimiter, no live substitution, every token literal), `-C` equal to W after normalization with no backslash, and for a commit exactly `-F <file>`, `--file <file>`, or `--file=<file>` naming the receipt message file at the session root. `--amend`, `-a`, `-m`, `--no-verify`, a pathspec, `-c` before the subcommand, and an environment prefix all fail the token shape.
- The receipt binds the branch, HEAD, path hash, scan result, and a 60-minute window; the real-process receipt held no absolute path.
- `ChildWorktreeRecovery.psm1` performs no I/O outside its four seams; the entry point holds only seam binding, output, and exit code.
- The `-Envelope` parameter is optional and the gate file change is one line in place.

#### API and safety notes

- F1 and F2: the printed commands are the contract the gate leg admits; two reachable states make them non-runnable.
- RL-9 lets any caller use the leg; the receipt is the control, as the spec and the skill state.

#### Error handling and logging

- Refusals emit no new text (BC-7); leg failures append one suffix with a `CHILD_RECOVERY_*` code (RL-10).
- The entry point maps an unexpected exception to exit 1 with `CHILD_RECOVERY_UNEXPECTED`.

### Python, TypeScript, and C# implementation audit

N/A - no file in these languages is in the branch diff.

---

## Test Quality Audit

The suites are deterministic and isolated, cover one rule per row, and use synthetic roots and in-memory text. Three reviewer mutants, each applied in a scratch clone and run through the parallel launcher, were each killed by the intended row: removing the prompt-branch comparison (`refuses with Failure head-branch-mismatch`), removing the staged-index binding (`denies an index mismatch with CHILD_RECOVERY_INDEX_MISMATCH`), and dropping the second rename path (the rename and copy rows). The gap is that the printed commands are asserted as strings only; no row composes the porcelain states of F1 or a root with a space (F2) with the command's real effect.

### Reviewed test and QA artifacts

- `tests/scripts/claude-hooks/hook-epic-bound-child.Tests.ps1` — one row per Failure value.
- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.BoundChild.Tests.ps1` — gate composition, BC-6 to BC-8, parallel root.
- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-child-recovery.Tests.ps1` — every RL code.
- `tests/scripts/claude-lib/child-recovery/ChildWorktreeRecovery.Tests.ps1` and `Invoke-ChildWorktreeRecovery.Tests.ps1` — CR rows and exit codes.
- `tests/scripts/claude-hooks/interrupted-child-scenario.Tests.ps1` — the composed scenario.
- `tests/scripts/claude-runtime/child-worktree-resume-recovery-skill-contract.Tests.ps1` — wording, brief identity, token check.
- `evidence/qa-gates/pester-final.2026-12-05T10-54.md`, `pester-coverage-comparison.2026-12-05T10-54.md`, `self-review.2026-12-05T11-02.md`.

### Quality assessment prompts

- **Determinism:** every process, file, transcript, and clock seam is mocked.
- **Isolation:** one rule per case.
- **Speed:** no real waits.
- **Diagnostics:** exact deny text and code assertions.
- **Discrimination against real shapes:** present for the gate (reviewer real-process probe agreed with the suites); absent for the printed commands under staged deletions, renames, and spaced roots (F1, F2).

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No general gate bypass | ✅ PASS | Step-aside only on `target-mixed` with `agent_id`, prompt binding, one live worktree, and one open record; refusal rows per conjunct; real-process unbound and wrong-agent probes denied. |
| Fail closed on unresolved identity | ✅ PASS | Unreadable transcript, missing HEAD branch, duplicate record, label or issue count other than one, and terminal status each refuse; dependency load failure denies the whole gate. |
| Receipt-bound recovery leg admits only the exact commands | ✅ PASS | Shape, path set, message file, HEAD, freshness, and index checks; real-process add admitted and mismatched add denied. |
| Recovery commands runnable in reachable states | ❌ FAIL | Staged deletion or rename (F1); root with a space (F2). |
| No personal data or absolute paths in committed files | ✅ PASS | Added-line scan; the receipt and message file hold relative paths only. |
| Generated files not hand-edited; bundle parity | ✅ PASS | Generator checks clean; 24 changed harness files byte-identical to their bundle copies. |
| Tier classification of new projects | ❌ FAIL | QT008 for `.claude/lib/child-recovery` (F3). |
| Procedure text consistent | ❌ FAIL | Copy versus move of a superseded checkpoint (F4). |
| Overlap with #1273 additive only | ✅ PASS | No excluded file changed; orchestrate additions appended in one hunk; gate file `1 1` numstat. |
| No new Python | ✅ PASS | No `.py` file in the diff. |

---

## Research Log

No external research was required. The nested-subagent transcript layout `<session>/subagents/agent-<agent_id>.jsonl` was confirmed by listing transcripts on this host; git's pathspec behavior was verified in a throwaway repository.

---

## Verdict

Remediation required. The gate step-aside, the recovery leg, the stop-hook resolution, the progress-report rendering, the executor paragraph, and the mirrors meet the spec. F1 and F2 make the recovery commands non-runnable in reachable states, F3 fails CI tier classification, and F4 contradicts CR-10. All four are autonomous; F1 is design scope because it changes the RL-6 and CR-8 contract.
