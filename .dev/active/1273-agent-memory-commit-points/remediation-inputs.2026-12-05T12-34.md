# Remediation Inputs — Issue 1273 (re-audit after remediation cycle 1)

Timestamp: 2026-12-05T12-34
Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: light
Remediation-Mode: light
Issue: 1273
Base: main
Merge-Base: 8d1e71ce3b8ef7c72499f36fe3d6b798c3b37fda
Reviewed-Head: f30b8d5361f504e855c7ac17be56d2a689ce3fe8
Source review artifacts:
- `.dev/active/1273-agent-memory-commit-points/policy-audit.2026-12-05T12-34.md`
- `.dev/active/1273-agent-memory-commit-points/code-review.2026-12-05T12-34.md`
- `.dev/active/1273-agent-memory-commit-points/feature-audit.2026-12-05T12-34.md`

## Disposition

The first-review findings R1 (tier entry) and R2 (UTF-8 decoding and fail-closed read) and the release-note correction F3 are fixed and verified by reviewer runs and real-process probes. One new finding requires a fix before PR authoring. It comes from the interaction of the branch with the second `origin/main` merge (`f30b8d536`), which brought issue #1272's addition of the `normalization` key to `config/push-down-privacy-patterns.json`.

The path is light: one finding, autonomous and contained; the fix touches one constant in a branch file, its bundle copy, and its test file; it changes no spec acceptance criterion text, hook decision, or orchestration validator, and it restores the pattern-file parity that AC-15 already requires. This cycle is opened by a review, and cycle 1 was not light.

## Finding R3 (code review F1)

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the parser constant, its bundle copy, and its tests are on this branch; the failure reproduces locally in the branch's own Pester suite and in a scratch checkout with synthetic content; no external party, CI result, or owner decision is needed.
Finding-Scope: contained

- Location: `.claude/lib/agent-memory/AgentMemoryCommit.psm1`, `$script:AgentMemoryPatternEntryKey` (line 36); bundle copy `extensions/drm-copilot/resources/claude-customizations/.claude/lib/agent-memory/AgentMemoryCommit.psm1`; test file `tests/scripts/claude-lib/agent-memory/AgentMemoryCommit.Tests.ps1`.
- Observed: the entry key allowlist is `id`, `kind`, `source`, `flags`, `description`. Commit `1eef84d19` (#1272) added `normalization` to PD5 of `config/push-down-privacy-patterns.json`. At the head, the AC-15 parity row (`AgentMemoryCommit.Tests.ps1:303`) fails with `Expected $true, because patterns entry 4 has the unknown key 'normalization', but got $false` (reviewer selection: 2939 testcases, 1 failure; `evidence/qa-gates/review-pester-selection.R1.2026-12-05T12-48.md`). A scratch checkout whose `config/agent-memory.json` points at the head's canonical file exits 2 with `AGENT_MEMORY_PRIVACY_CONFIG_INVALID: patterns entry 4 has the unknown key 'normalization'.`; with the file from `7f44f99d6` it exits 0 and applies the file. `normalization` is the only key of the canonical file outside the parser's three key sets.
- Required:
  1. Add `'normalization'` to `$script:AgentMemoryPatternEntryKey` in the root module; copy the bundle file byte for byte (equal SHA-256).
  2. Add one row to `AgentMemoryCommit.Tests.ps1` that parses a pattern file whose `git-user-name` entry carries a `normalization` string and expects `Valid` true with the entry's id; keep the existing unknown `extra` entry key refusal row unchanged. In-memory text only; no temporary files.
  3. Run the agent-memory Pester files, `validate-agent-memory-committed.Tests.ps1`, and `test_push_down_claude_resource_contracts.py` through the launcher (parallel), then the branch Pester selection used by this review (the 28 files in `review-pester-selection.R1.2026-12-05T12-48.md`) at the new head with coverage, and record both under `evidence/` as new append-only files. The AC-15 parity row passes; `AgentMemoryCommit.psm1` stays at 100% of lines.
  4. Re-check AC-12 and AC-15 in `spec.md` after verification; AC-42 stays for S9.
- Verification: the parity row passes at the new head; the pointer probe against the current canonical file exits 0 with `pattern_source` `baseline+config/push-down-privacy-patterns.json`.

## Light Fix Tasks

- [x] [P0-T1] `.claude/lib/agent-memory/AgentMemoryCommit.psm1` and its bundle copy, finding R3: add `normalization` to `$script:AgentMemoryPatternEntryKey`, add the accepting row to `tests/scripts/claude-lib/agent-memory/AgentMemoryCommit.Tests.ps1`, run the selection at the new head, and re-check AC-12 and AC-15.

## Do Not Do

- Do not change `scripts/ci/PushDownPrivacyScan.psm1`, `config/push-down-privacy-patterns.json`, `push-down-privacy-guard.ts`, `.gitignore`, or either `enforce-orchestration-preimplementation-gate.ps1` file.
- Do not relax the unknown-key refusal for any other key, and do not weaken the HT1 to HT6 baseline or add an allow path to any hook.
- Do not add Python files; run tests through the parallel launcher only; create no temporary files in tests.
- Evidence is append-only; do not edit or delete earlier evidence records or review artifacts.

## Non-remediation notes

- Minor (code review F3): when `git` cannot be started, the commit check exits 0 with an empty clean result instead of exit 1. No note is staged in that case. Present since the first review head. Optional in this cycle: return exit 1 when the start seam throws or returns no process, with a row whose fake `-StartProcess` throws; if taken, it stays inside the same two files and their test file.
- Info (code review F2): the `git-user-name` match (trim, ordinal ignore-case) differs from the PD5 normalization documented by #1272; not required by AC-12.
- Info (code review F4): the stop hook shows a non-ASCII memory path mis-decoded in its message; the block decision is unaffected.
- Info (code review F5): two porcelain parsers (module and stop hook).
- Pending-CI: AC-42 is checked off by the item's orchestrator at S9 after the CI Required Gate is green on the final head.
- The reviewer changed AC-12 and AC-15 in `spec.md` from checked to unchecked (uncommitted); commit that change with the remediation records.
- The reviewer added `evidence/qa-gates/review-pester-selection.R1.2026-12-05T12-48.md` (uncommitted); commit it with the review records.
- A light review creates no remediation plan target.

## Context Package

- Canonical primary context: `artifacts/pr_context.summary.txt` (generated at the reviewed head).
- Canonical baseline appendix: `artifacts/pr_context.appendix.txt`.
