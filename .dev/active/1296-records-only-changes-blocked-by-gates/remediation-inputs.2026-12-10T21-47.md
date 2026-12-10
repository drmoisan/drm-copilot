# Remediation Inputs - Issue 1296 (reaudit of cycle 1)

Timestamp: 2026-12-10T21-47
Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: full
Remediation-Mode: proportionate
Issue: 1296
Base: main
Merge-Base: 4e7371dab7f2d80679d39648acda0c3d49e981bf
Reviewed-Head: 9561e6358cd0ab1491da00488a012a509807951d
Author: feature-review

Review artifacts: policy-audit.2026-12-10T21-47.md, code-review.2026-12-10T21-47.md, and feature-audit.2026-12-10T21-47.md.

The path is `full` because the fix changes a hook decision (a zero-byte checkpoint moves from allow to deny), which the light path excludes. The change itself is small.

## Finding D1: the model-routing records leg reads a zero-byte checkpoint as absent

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the correction is one function in a branch file, its bundle copy, and test rows; it needs no external dependency and no owner decision.
Finding-Scope: contained

- File: `.claude/hooks/enforce-model-routing-receipt-records.ps1`, function `Get-ModelRoutingRecordsOnlyFileText` (line 49), and the byte-identical copy under `extensions/drm-harness/resources/claude-customizations/.claude/hooks/`.
- Criteria: AC-10 and AC-7 of spec.md.
- Cause: `Get-Content -Raw` emits nothing for a zero-byte file, and `[string]` of an empty result is `$null`. The function documents `$null` as "does not exist", and both callers rely on that meaning.
- Effect 1: with a zero-byte `artifacts/orchestration/orchestrator-state.json` at the worktree root and a records-only diff, the shipped gate allows `Agent(pr-author)`. The base gate denies it. A file that holds one space gives `RECORDS_ONLY_DELEGATION_CHECKPOINT_PRESENT`.
- Effect 2: a zero-byte checkpoint in another live worktree is skipped, so a follow-up in a finished folder is allowed. The preimplementation receipt leg gives `RECORDS_ONLY_FOLDER_OPEN` for the same state.
- Reproduction: in a clone with no checkpoint, commit one file under `.dev/potential/` on branch `records/probe`, create a zero-byte root checkpoint, and send the gate an `Agent` payload for `pr-author` with the lines `branch: records/probe` and `base: main`.

Required:

1. `Get-ModelRoutingRecordsOnlyFileText` returns an empty string for an existing empty file and `$null` only for an absent file. A read error still throws.
2. Test rows in `tests/scripts/claude-hooks/enforce-model-routing-receipt.RecordsLeg.Tests.ps1`: the reader over a present file whose read emits nothing; a root checkpoint with empty text, giving CHECKPOINT_PRESENT; and another live worktree whose checkpoint text is empty, giving FOLDER_OPEN. A row that only injects an empty string through the reader mock does not reproduce the defect, so the first row must exercise the function itself. Tests create no temporary file.
3. The bundle copy is byte-identical, and the existing mocks of the function in the model-routing suites stay.
4. AC-7 and AC-10 in spec.md return to unmarked until the fix is verified, and are marked again afterward.

## Optional items for the same cycle

- CR-5: the `## Records-Only Legs (issue #1296)` section of the orchestrator-state rule source, the "Records-only legs (#1296)" bullet of the execution-environment brief, and precondition 2 of the pr-author delegation section list the admitted records without the R5 research notes. An edit must stay outside the regions recorded by ledger entry 0017 and go through the generator.
- CR-6 and CR-7 need no change.

## Closed from the previous cycle

C1, C2, C3, C4, CR-1, and CR-2 are resolved. CI run 48651095841 passed at the reviewed head, which also closes F1 of the first review.
