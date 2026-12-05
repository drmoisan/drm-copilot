# Preflight Fixes

Timestamp: 2026-12-05T03-07
Plan: .dev/active/1273-agent-memory-commit-points/plan.2026-12-04T07-33.md
Round: confirming preflight after the one permitted planner revision
Signal: PREFLIGHT: REVISIONS REQUIRED (substantive defects returned separately)

## Fix 1

- Location: [P0-T1]
- Defect class: evidence completeness (missing baseline step for a final-loop comparison)
- Before: "TypeScript lint and type check of `extensions/drm-copilot`"
- After: "TypeScript format check, lint, and type check of `extensions/drm-copilot`"
- Reason: P7-T1 runs the TypeScript format check and requires zero findings beyond the P0-T1 baseline; without a format step in P0-T1 that comparison has no baseline input. The asserted condition is unchanged.

## Fix 2

- Location: [P4-T1]
- Defect class: citation completeness (existing-test disposition reason incomplete)
- Change: the disposition of `test_cleanup_worktrees_dirt_guard_registry.bats` now also states that its INVARIANT-1 scan reads the dirt library itself and finds no new guard-shaped line, because the new lines carry no arithmetic comparison against a numeric literal (its `GUARD_RE` shape).
- Reason: the prior reason ("their scenarios hold no memory path") does not cover INVARIANT-1, which scans library lines rather than scenarios. The task already states that no marker is added; the added text names the consequence. No assertion changes.

## Fix 3

- Location: [P5-T2]
- Defect class: citation correction (substitution entry description)
- Change: the parenthetical now states that one entry, whose `find` begins `## Integration Branch`, spans the source sections `## Integration Branch`, `## Integration Commit Form`, and `## Fan-In`, and that its `replace` text renders `## Fan-In to the Integration Branch`; the second entry is named by its `find` prefix `The baseline artifact shape is authoritative.`
- Reason: `scripts/harness-generation/sources/skills/epic-plan.substitutions.json` holds no separate `## Fan-In` entry; the earlier wording described one entry as two. The edit set is unchanged.

## Fix 4

- Location: [P7-T6]
- Defect class: validator-blind defect (merge-base diff against HEAD passes vacuously or fails on uncommitted work)
- Change: the mechanical diffs now compare the merge base of `origin/main` and `HEAD` with the working tree (`git diff <merge base>`), each name check is paired with `git status --porcelain --untracked-files=all`, and the AC-41 privacy scan also reads the full text of untracked files.
- Reason: no plan task commits, so `git diff origin/main...HEAD` sees none of the implementation: the AC-05 numstat row would fail and the AC-15, AC-23, AC-32, AC-33, and AC-41 rows would pass without observing the change set. The asserted values are unchanged. The separate row "`git status --porcelain` is empty after the last commit" is not changed here and is returned as a substantive defect.

## Fix 5

- Location: [P7-T7]
- Defect class: validator-blind defect (same cause as Fix 4)
- Change: the self-review walks the branch diff from the merge base compared with the working tree, plus untracked files.
- Reason: with no executor commit, a merge-base-to-HEAD diff omits the implementation. The asserted outcome is unchanged.
