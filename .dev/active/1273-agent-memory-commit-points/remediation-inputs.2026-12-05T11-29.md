# Remediation Inputs — Issue 1273 (initial review)

Timestamp: 2026-12-05T11-29
Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: full
Remediation-Mode: proportionate
Issue: 1273
Base: main
Merge-Base: e06d47f8309d8756d4ecae5523040ad90c0eeaa0
Reviewed-Head: 0f3d15325890d25efeda62f8481f52e55d034768
Source review artifacts:
- `.dev/active/1273-agent-memory-commit-points/policy-audit.2026-12-05T11-29.md`
- `.dev/active/1273-agent-memory-commit-points/code-review.2026-12-05T11-29.md`
- `.dev/active/1273-agent-memory-commit-points/feature-audit.2026-12-05T11-29.md`

## Disposition

Format, lint, type, the four full test runs, per-file and repo-wide coverage, file size, generation drift, bundle identity, evidence locations, the privacy scan of the diff, and the gate-exemption probes pass. Two findings require a fix before PR authoring.

The path is full: finding R1 is fixed in `quality-tiers.yml`, which is outside the branch diff, its tests, and its mirrors. Both findings are autonomous and contained, so the cycle is proportionate in the sense of the remediation handoff (no spec acceptance criterion or public interface changes); the orchestrator delegates the plan to `atomic-planner` per R1 of the orchestrate skill.

## Finding R1 (code review F1)

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the missing entry is one stanza in a repository file, its format is shown by the sibling `.claude/lib` entries, and the check runs locally with the main checkout's environment, so no external party or owner decision is involved.
Finding-Scope: contained

- Location: `quality-tiers.yml`, project list.
- Observed: `poetry -C <main checkout> run python -m scripts.dev_tools.check_quality_tiers --repo-root <worktree>` exits 1 with `QT008: discovered project '.claude/lib/agent-memory' has no entry`. The same command against the main checkout prints `quality-tiers: OK (38 entries, 38 discovered projects)`. CI runs the check in `.github/workflows/_quality-checks.yml`.
- Required: add an entry `path: ".claude/lib/agent-memory"`, `tier: T3`, with a rationale in the style of the sibling `.claude/lib/*` entries (runtime library shipped in the `.claude` bundle: agent memory commit check and privacy scan). Re-run `check_quality_tiers --repo-root <worktree>` and record exit 0 under `evidence/qa-gates/`. Check whether a bundle copy or a test pins the tier entry count and update it in the same commit if one does.
- Verification: `check_quality_tiers` exit 0; the pytest selection that names `quality_tiers` passes through the launcher.

## Finding R2 (code review F2)

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the entry point and its tests are on this branch, the decoding behavior reproduces locally in a scratch repository with synthetic content, and the fix needs no external dependency or owner input.
Finding-Scope: contained

- Location: `.claude/lib/agent-memory/Invoke-AgentMemoryCommitCheck.ps1`, the default `$InvokeGit` seam (lines 39 to 43) and the scan loop (lines 100 to 106); bundle copy under `extensions/drm-copilot/resources/claude-customizations/`.
- Observed: under a Bash-launched `pwsh`, `[Console]::OutputEncoding` is `ibm437`, so git's UTF-8 `status -z` output for a note named `café.md` decodes to a different string; `& $Read` returns `$null`, the loop continues, and the check exits 0 with `result: clean` and the path in `paths`, although the note holds an email address. With UTF-8 output encoding set, the same note yields `AGENT_MEMORY_PRIVACY_FINDING: .claude/agent-memory/ex/café.md HT5` and exit 3.
- Required:
  1. The default git seam decodes git output as UTF-8 regardless of the console code page, and restores any process-wide setting it changes.
  2. A listed path whose porcelain status is not a deletion and whose read returns no text makes the check exit 1 with `AGENT_MEMORY_CHECK_FAILED: <relative path> could not be read.` and no JSON; a deletion entry is still skipped. This needs the status code per path, so the parser either returns status codes or the entry point reads them alongside the paths.
  3. Tests in `tests/scripts/claude-lib/agent-memory/Invoke-AgentMemoryCommitCheck.Tests.ps1` (and module tests if the parser changes): a non-ASCII note name through the seams is scanned and reported; an unreadable non-deleted path exits 1; a deleted path is skipped. No temporary files.
  4. A real-process probe from a Bash-launched `pwsh` against a scratch repository holding a non-ASCII-named note with the synthetic value `user@example.invalid`, recorded under `evidence/qa-gates/` with `EXIT_CODE: 3` and the finding line, and no host path.
  5. Keep the bundle copy byte-identical, keep the new-file line coverage at or above 85%, and re-check AC-12 and AC-13 in `spec.md` after verification.

## Do Not Do

- Do not change `.gitignore`, `scripts/ci/PushDownPrivacyScan.psm1`, `config/push-down-privacy-patterns.json`, `push-down-privacy-guard.ts`, or either gate file.
- Do not weaken the HT1 to HT6 baseline or add a general allow path to any hook.
- Do not add Python files; run tests through the parallel launcher only; create no temporary files in tests.
- Evidence is append-only; do not edit or delete earlier evidence records.

## Non-remediation notes

- Minor (code review F3): the CHANGELOG sentence "commits it instead of discarding it" misdescribes the cleanup disposition (relocate through preserve mode, then clear the worktree copy after verification). Correct it in the same cycle; it does not gate the PR.
- Info (F4): the memory clear verifies content at the memory home rather than a preserve manifest record.
- Info (F5): the porcelain parser is duplicated between the module and the stop hook and reads only the index column for rename records.
- Info (F6): the HT5 baseline has no noreply allow rule; no-reply trailer addresses in a note halt the commit point.
- Info (F7): `evidence/other/probe-gate-check.2026-12-05T11-07.md` records `Command: none`.
- Pending-CI: AC-42 is checked off by the item's orchestrator at S9 after the CI Required Gate is green on the final head.
- The reviewer changed AC-12 and AC-13 in `spec.md` from checked to unchecked (uncommitted); commit that change with the remediation records.
- The remediation plan target is authored by `atomic-planner` at R1 as `remediation-plan.<timestamp>.md` in the feature folder; this review creates no plan file.

## Context Package

- Canonical primary context: `artifacts/pr_context.summary.txt` (generated at the reviewed head).
- Canonical baseline appendix: `artifacts/pr_context.appendix.txt`.
