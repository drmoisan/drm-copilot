# Code Review: epic-child-resume-after-abnormal-stop (#1274)

**Review Date:** 2026-12-05
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1274-epic-child-resume-after-abnormal-stop`
**Feature Folder Selection Rule:** named by the caller; matches issue #1274 and the branch name
**Base Branch:** `main` (merge base `8d1e71ce3b8ef7c72499f36fe3d6b798c3b37fda`, equal to the `origin/main` tip after a fetch)
**Head Branch:** `bug/epic-child-resume-1274` at `4070144ac711e11bcb3a642bfd5d4e3cd96747b3`
**Review Type:** Re-audit at review cycle 1 exit (prior review `code-review.2026-12-05T11-32.md`, findings F1 to F4, inputs R1 to R4)

---

## Executive Summary

The head is the remediation head `4d2e26737` plus a merge of `origin/main` that brings in issue #1272 (push-down privacy scan changes) and other main-line changes. The merge is clean and neutral for this branch: the 137 paths it changes and the 114 paths of the branch diff do not overlap, so every branch file at the head is byte-identical to the remediation head.

All four prior findings are fixed, verified independently against the code, the suites, real git, and the real gate:

- F1 (R1, staged deletion and rename source in the add operands): `Get-ChildRecoveryPathList` now returns `Paths` (full set) and `AddPaths`; an index-column `D` path and the source of an index-column `R` join the full set only, and the copy source joins neither. The receipt carries `paths` and `add_paths`; the gate leg requires `add_paths` to be a duplicate-free array of members of `paths` (RL-2), compares the add operands with `add_paths` (RL-6), and keeps the staged-index binding to `paths` (RL-8). A reviewer real-git probe (independent of the executor's) recovered a recreated rename source (`R  src/new.ps1 <- src/old.ps1` plus `?? src/old.ps1`): the gate allowed the printed add and commit, both exited 0, and the child porcelain was empty afterwards. Two reviewer mutants (staged deletion forced into the add set; rename source forced into the add set) and one leg mutant (add compared with `paths`) were each killed.
- F2 (R2, unquoted `-C` and `-F`): `Format-ChildRecoveryCommand` quotes the `-C` value of all three lines and the `-F` path through `ConvertTo-ChildRecoveryShellQuoted`. Reviewer probe with roots `coord x` and `child 42`: the printed commands ran and were admitted. A mutant removing the `-C` quoting was killed.
- F3 (R3, tier entry): `quality-tiers.yml` classifies `.claude/lib/child-recovery` as T3; the reviewer's `check_quality_tiers` run at the head printed `quality-tiers: OK (39 entries, 39 discovered projects)`, exit 0.
- F4 (R4, copy versus move): the skill's `## After the Commit` bullet now says "move it to", consistent with CR-10 and `epic-run`; the `SKILL-ARCHIVE` and `SKILL-NOCOPY` contract rows assert it in both copies.

After the merge, the reviewer's launcher Pester selection (the two #1272 privacy suites plus the ten branch suites) ran 513 cases with 0 failures; `PushDownPrivacy.RepoGate.Tests.ps1`, which scans the five pushed-down payload roots with the merged scan, reports zero findings, so the new bundle files pass the #1272 scan.

The review found no blocking finding. It records one Minor documentation finding about two fail-closed limits that the skill does not state (N1), and one Info finding about a pre-existing tokenizer property of the gate (N2) that is outside this branch.

**Top 3 risks:**
1. N1: an operator whose child holds a path containing an apostrophe (or `$` or a backtick) gets a `CHILD_RECOVERY_PATHS_MISMATCH` or `CHILD_RECOVERY_COMMAND_SHAPE` denial for every add, and the skill does not say that this state needs a manual route.
2. N2 (pre-existing): `Read-CommandLineSegment` splits a `'\''` sequence incorrectly, so a `git -C` add or commit whose quoted root contains an apostrophe is not classified as staging and is allowed by the gate on `main` and on this branch. The recovery commands for such a root run, but not through the recovery leg.
3. The gate change applies to isolated subagents only after merge (hooks run the default branch's copies); branch behavior is proven by Pester and by real-process probes, not by a live isolated run.

**PR readiness recommendation:** **Go** for PR authoring. The three CI-dependent criteria remain for S9.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Minor | `.claude/skills/child-worktree-recovery/SKILL.md` and its bundle copy | `## Receipt and Gate Leg` | N1: two fail-closed limits are not stated in the skill. (a) A path whose name contains an apostrophe is printed as `'it'\''s'`; the gate tokenizer reads that operand as `it\s`, so the leg denies the add with `CHILD_RECOVERY_PATHS_MISMATCH`; a path containing `$` or a backtick fails `Test-CommandLineTokenLiteral` and is denied with `CHILD_RECOVERY_COMMAND_SHAPE`. No gated add exists for such a path. (b) An `AD` or `RD` entry (added or renamed in the index, deleted in the worktree) stays in both sets; its add removes the path from the index, so RL-8 denies the commit with `CHILD_RECOVERY_INDEX_MISMATCH`; running the script again produces a receipt that recovers. Limit (b) is recorded as RD7 in the remediation plan and the self-review only. | Add a short limits paragraph to `## Receipt and Gate Leg` naming both states, the denial code each produces, and the operator action (run the script again for (b); rename the path or commit outside the leg for (a)). Non-blocking. | Both states fail closed: the gate denies and no unintended staging or commit is admitted. The skill is the operator-facing contract, and the plan record is not. | Reviewer real-git probe (issue 45, `?? src/it's.ps1`): printed add denied `CHILD_RECOVERY_PATHS_MISMATCH`. Issue 44 (`AD src/x.ps1`, ` M src/a.ps1`): printed add allowed and exit 0, printed commit denied `CHILD_RECOVERY_INDEX_MISMATCH`. Tokenizer output of `Read-CommandLineSegment` for the issue 45 add: `[src/it\s.ps1]`. |
| Info | `.claude/hooks/hook-command-invocation.ps1` (not changed by this branch) | `Read-CommandLineSegment` | N2: a `'\''` sequence inside a single-quoted word is tokenized as `\s` and splits the following text into one token (`git -C 'r/child'\''s 43' add -- 'src/a.ps1'` yields `[git] [-C] [r/child\s] [43 add -- src/a.ps1]`). The gate then does not classify the command as staging and allows it. The same allow occurs with the `main` gate (`C:/.../drm-copilot` checkout) for an arbitrary operand. | Track as a separate issue against the shared tokenizer; it is pre-existing, outside this branch's Scope & Non-Goals, and a fix changes gate decisions for every rule. For this branch, the effect is that a child root containing an apostrophe is recovered through that allow rather than through the leg. | Pre-existing gate classification property; not introduced by this branch. | Reviewer real-process gate runs from a scratch coordinator: branch gate and `main` gate both returned `allow` for `git -C '<SCRATCH>/real/child'\''s 43' add -- 'src/b.ps1'` (operand outside any receipt); control `git -C '<SCRATCH>/real/child 44' add -- 'src/b.ps1'` denied `target-mixed` by both. |
| Info | `.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1` | `Resolve-OrchestratorOutputOwnerPassDownChild` | Carried from the prior review: with a branch label, a record whose `branch_name` is checked out in no registered worktree resolves as not derivable instead of falling back to the issue-only lookup. | None required. | SH-2 chose branch-plus-issue resolution. | Prior review; file unchanged since. |
| Info | `config/harness-parity-matrix.json` | `claude:skill:child-worktree-recovery` | Carried: `decision_ref` points at the #1028 spec. | Optionally point it at the #1274 spec. | Traceability. | Prior review; file unchanged since. |

No covered file in the branch diff is at or above 700 logical lines (largest: `enforce-orchestration-preimplementation-gate.ps1` 501, unchanged from the base; `ChildWorktreeRecovery.Tests.ps1` 498; `enforce-orchestration-preimplementation-gate-child-recovery.Tests.ps1` 460; `ChildWorktreeRecovery.psm1` 430), so no Warning row. `config/file-size-baseline.json` is not in the diff.

---

## Implementation Audit

### PowerShell implementation audit

#### Remediation verification (R1 to R4)

- R1: `Get-ChildRecoveryPathList` builds one member record per porcelain field with `Full`, `Add`, and `Absent` flags; `$entryFinal` is true only for index column `D`; the second field of an `R`/`C` entry (the source, confirmed by real git to follow the destination) joins `Add` only when the index column is not `R` and not `C`. `Deleted` is the set of absent paths minus any path another entry shows present, so a recreated rename source is scanned. `New-ChildRecoveryReceipt` writes `add_paths` directly after `paths`, and `paths_sha256` still binds `paths`. `Format-ChildRecoveryCommand` receives `AddPaths` and omits the add line when it is empty. In the leg, `Test-OrchestrationChildRecoveryAddPathList` is called after the schema check and before the branch check, the add branch compares operands with `add_paths`, and the commit branch compares the `--no-renames` staged index with `paths`.
- R2: one quoting helper for the `-C` value, the `-F` path, and the operands. The leg already accepted the quoted forms (tokens are unquoted before comparison), so no hook decision changed.
- R3: one three-line YAML entry after `.claude/lib/blast-radius`.
- R4: one word changed in both skill copies.

#### What changed well

- The receipt contract change is additive and fail-closed: a receipt without `add_paths` is invalid, and pre-change receipts expire within the 60-minute window.
- The empty `add_paths` case is explicit in the formatter, the leg, the skill, and the spec (RD4).
- No production file outside the four cycle files changed in the remediation (`git diff a94909c044f5..4d2e26737`).

#### API and safety notes

- RL-9 lets any caller use the leg; the receipt remains the control, as the spec and the skill state.
- N1 and N2 above.

#### Error handling and logging

- New failure detail `add_paths is not a duplicate-free array of receipt paths` under the existing `CHILD_RECOVERY_RECEIPT_INVALID` code; the RL-10 suffix format is unchanged.

### Python, TypeScript, and C# implementation audit

N/A - no file in these languages is in the branch diff. The merge brings TypeScript and PowerShell files of issue #1272 into the head, but they equal `origin/main` and are not part of the branch diff.

---

## Test Quality Audit

The new rows assert one rule each with in-memory seams and synthetic roots. Discrimination was checked with reviewer mutants applied in a sparse scratch clone of the head and run through the parallel launcher (see the policy audit section 5 for the killing rows):

- M1: the add branch compares operands with `paths` instead of `add_paths`: killed.
- M2: an index-column `D` path joins the add set: killed.
- M3: the `-C` value is printed unquoted: killed.
- M4: the `add_paths` validity check is removed: killed.
- M5: the source of an index-column `R` joins the add set: killed.

### Reviewed test and QA artifacts

- `tests/scripts/claude-lib/child-recovery/ChildWorktreeRecovery.Tests.ps1` — 'splits <Label> into the full and add sets' (ten cases), 'does not scan a staged deletion or a rename source', 'scans a rename source that is also an untracked path', 'quotes the -C value and the -F path for <Label>', 'writes add_paths and prints the add line with the add operands only', 'prints no add line when every path is already staged as final'.
- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-child-recovery.Tests.ps1` — 'denies a receipt whose add_paths is <Label> with CHILD_RECOVERY_RECEIPT_INVALID' (four discriminating fixtures), the staged-deletion and rename add and commit rows, the empty `add_paths` rows, and 'allows the quoted <Form> printed for roots containing a space'.
- `tests/scripts/claude-hooks/interrupted-child-scenario.Tests.ps1` — the five-entry recovery row.
- `tests/scripts/claude-runtime/child-worktree-resume-recovery-skill-contract.Tests.ps1` — `SKILL-PROCEDURE`, `SKILL-RECEIPT`, `SKILL-ARCHIVE`, `SKILL-NOCOPY`.
- `evidence/qa-gates/real-git-recovery-check.2026-12-05T13-16.md`, `remediation-gate.2026-12-05T13-33.md`, `quality-tiers-check.2026-12-05T13-14.md`, `self-review.2026-12-05T13-37.md`, and the reviewer's `review-pester-selection.2026-12-05T13-50.md`.

### Quality assessment prompts

- **Determinism:** every git, file, transcript, listing, and clock seam is mocked; no row creates a file.
- **Isolation:** one rule per case; the `add_paths` fixtures each fail exactly one validity rule.
- **Speed:** no real waits.
- **Diagnostics:** exact deny text and code assertions.
- **Discrimination against real shapes:** the printed commands are now proven against real git and the real gate for staged deletions, renames, unstaged deletions, modifications, untracked files, spaced roots (executor and reviewer), and a recreated rename source (reviewer). No row covers an apostrophe in a path operand or an `AD` entry; both fail closed (N1).

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No general gate bypass | ✅ PASS | Step-aside and leg unchanged except the `add_paths` rules; refusal rows per conjunct; mutants killed. |
| Fail closed on unresolved identity | ✅ PASS | Unchanged since the prior review. |
| Receipt-bound recovery leg admits only the exact commands | ✅ PASS | Add bound to `add_paths`, commit bound to `paths` through the staged index; full-set add denied `CHILD_RECOVERY_PATHS_MISMATCH` (executor real-git step 4). |
| Recovery commands runnable in reachable states | ✅ PASS | Staged deletion, rename, unstaged deletion, modification, untracked, recreated rename source, and spaced roots recovered with real git. Fail-closed exceptions (apostrophe operand, `AD`/`RD`) recorded as N1. |
| No personal data or absolute paths in committed files | ✅ PASS | Merged #1272 repo gate: zero findings across the five payload roots; receipt and message file hold relative paths only. |
| Generated files not hand-edited; bundle parity | ✅ PASS | 24 changed harness files byte-identical to their bundle copies (reviewer `cmp`); generator checks clean in the remediation gate. |
| Tier classification of new projects | ✅ PASS | `check_quality_tiers` exit 0 at the head (reviewer run). |
| Procedure text consistent | ✅ PASS | Move wording in the skill, `epic-run`, and CR-10. |
| Overlap with #1273 additive only | ✅ PASS | No excluded file in the diff; gate file numstat `1 1`. |
| Merge of `origin/main` neutral for branch files | ✅ PASS | The merge's 137 paths and the branch's 114 paths do not intersect. |
| No new Python | ✅ PASS | No `.py` file in the branch diff. |

---

## Research Log

No external research was required. git porcelain field order and pathspec behavior were verified in scratch repositories; the gate tokenizer behavior was verified by calling `Read-CommandLineSegment` on the printed commands.

---

## Verdict

PASS. F1 to F4 are fixed and verified. N1 (Minor) and N2 (Info, pre-existing) are non-blocking. The three CI-dependent criteria are pending CI.
