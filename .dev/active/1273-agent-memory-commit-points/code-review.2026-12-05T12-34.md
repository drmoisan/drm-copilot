# Code Review: agent-memory-commit-points (#1273)

**Review Date:** 2026-12-05
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1273-agent-memory-commit-points`
**Feature Folder Selection Rule:** named by the caller; matches issue #1273 and the branch name
**Base Branch:** `main` (merge base `8d1e71ce3b8ef7c72499f36fe3d6b798c3b37fda`)
**Head Branch:** `bug/agent-memory-commit-points-1273` at `f30b8d5361f504e855c7ac17be56d2a689ce3fe8`
**Review Type:** Re-audit after remediation cycle 1

---

## Executive Summary

I read the cycle 1 commit `7f44f99d6` in full (`quality-tiers.yml`, `AgentMemoryCommit.psm1`, `Invoke-AgentMemoryCommitCheck.ps1`, both bundle copies, the brief bullet, the CHANGELOG sentence, and the two test files), the remediation plan, every cycle 1 evidence record, and the second merge `f30b8d536`. Unchanged parts of the branch were re-checked mechanically (numstat equality across the old and new bases, bundle identity, generator drift, gate numstat, privacy scan, file sizes) rather than re-read line by line.

Verification of the first-review findings:

- R1 (tier entry): fixed. Reviewer `check_quality_tiers --repo-root <worktree>`: `quality-tiers: OK (39 entries, 39 discovered projects)`, exit 0. The cycle 1 evidence `evidence/qa-gates/quality-tiers.R1.2026-12-05T11-59.md` records the same output and exit 0.
- R2 (decoding and fail-closed read): fixed. The default git seam starts `git` through `ProcessStartInfo` with `StandardOutputEncoding` UTF-8 without BOM, `UseShellExecute` false, both streams redirected, stderr drained asynchronously, and disposal in `finally`; no process-wide setting changes. Reviewer probes from a Bash-launched `pwsh` with the default `ibm437` console (not forced): `café.md` holding a synthetic address prints `AGENT_MEMORY_PRIVACY_FINDING: .claude/agent-memory/ex/café.md HT5` (byte 0x82 for é in code page 437) and exits 3; a committed note deleted in the worktree is listed and skipped, exit 0; a note held open with `FileShare.None` prints `AGENT_MEMORY_CHECK_FAILED: .claude/agent-memory/ex/note.md could not be read.` and exits 1. The cycle 1 probe record `evidence/qa-gates/probe-non-ascii-note.R1.2026-12-05T12-10.md` shows `EXIT_CODE: 3`, the finding line, no stdout, and no host path; the fail-before record shows exit 0 with the mis-decoded name.
- F3 (release note): fixed; the sentence now states relocate through preserve mode and clear after verification.

**Top 3 risks:**
1. F1: the merged #1272 change added the `normalization` key to PD5 in `config/push-down-privacy-patterns.json`; the branch's pattern parser rejects it, so the AC-15 parity case fails at the head (CI Pester fails) and a pointer to the canonical file halts every commit point with exit 2.
2. F3: a git start failure (git not on `PATH`) yields exit 0 with `{"mode":"tracked","paths":[],...,"result":"clean"}` instead of exit 1. No note is staged in that case, so nothing leaks, but the documented exit contract is not met. Pre-existing since the first review head.
3. F2: the agent memory `git-user-name` match (trim, ordinal ignore-case) differs from the PD5 normalization now documented in the canonical file (strip set, NFC, pinned lowering). Results can differ for non-ASCII user names.

**PR readiness recommendation:** **No-Go** until F1 is fixed; the fix is one key in one allowlist plus a test row.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocking | `.claude/lib/agent-memory/AgentMemoryCommit.psm1` (and its bundle copy) | `$script:AgentMemoryPatternEntryKey` (line 36), used by `ConvertFrom-AgentMemoryPatternEntry` | F1: the entry key allowlist is `id`, `kind`, `source`, `flags`, `description`. Commit `1eef84d19` (#1272, on `origin/main`, merged into the branch by `f30b8d536`) added `normalization` to pattern PD5 of `config/push-down-privacy-patterns.json`. `ConvertFrom-AgentMemoryPatternText` now returns `Valid = $false` with `patterns entry 4 has the unknown key 'normalization'` for the repository's own canonical file, while `ConvertFrom-PushDownPrivacyPatternText` ignores keys it does not read. | Add `'normalization'` to `$script:AgentMemoryPatternEntryKey` in the root module and copy the bundle file byte for byte. Add a row in `AgentMemoryCommit.Tests.ps1` that parses a `git-user-name` entry carrying a `normalization` string and expects `Valid` true; keep the existing `extra` key refusal row. Re-run the agent-memory Pester files and the branch selection at the new head. | AC-15 requires the parity case on this repository's file to pass; AC-12 requires a pointed valid pattern file to be applied; AC-42 requires the unit stage green. The canonical file is the pattern file the destination statement tells operators to point at. | Reviewer Pester selection at the head (`evidence/qa-gates/review-pester-selection.R1.2026-12-05T12-48.md`): 2939 testcases, 1 failure at `AgentMemoryCommit.Tests.ps1:303` with the message above. Reviewer probe: a scratch checkout whose `config/agent-memory.json` points at a copy of the head's canonical file prints `AGENT_MEMORY_PRIVACY_CONFIG_INVALID: patterns entry 4 has the unknown key 'normalization'.` and exits 2; the same checkout with the file from `7f44f99d6` exits 0 with `pattern_source` `baseline+config/push-down-privacy-patterns.json`. Key inventory of the canonical file: top `schema_version, patterns, allow`; entry `id, kind, source, flags, description, normalization`; allow `pattern_id, rule, reason`, so `normalization` is the only missing key. |
| Info | `.claude/lib/agent-memory/AgentMemoryCommit.psm1` | `Find-AgentMemoryPrivacyFinding`, `git-user-name` branch | F2: the user-name match trims with `String.Trim()` and compares with `OrdinalIgnoreCase`. The canonical PD5 entry now documents a different normalization (a fixed strip set, NFC with a pinned skip set, and pinned per-code-point lowering). For ASCII names the results agree; for some non-ASCII names they can differ. | None required for this branch; the spec (AC-12) requires the `git-user-name` kind, not PD5 normalization parity. Consider stating the difference in the rule text or a follow-up that reuses the #1272 normalization. | Consistency between the two privacy guards. | Code read; `config/push-down-privacy-patterns.json` PD5 `normalization` text. |
| Minor | `.claude/lib/agent-memory/Invoke-AgentMemoryCommitCheck.ps1` | `Invoke-AgentMemoryGitProcess` and `Invoke-AgentMemoryCommitCheckCore` | F3: when `git` cannot be started, `[System.Diagnostics.Process]::Start` throws inside the start seam, `$process` is null, the property reads raise non-terminating errors, `[int]$null` reads as exit code 0, and the check prints `{"mode":"tracked","paths":[],"scan":{"pattern_source":"baseline","result":"clean"}}` and exits 0. The help text states that a git failure exits 1. | When the start seam returns no process or throws, return `ExitCode` 1 (for example wrap the start in `try`/`catch` and return a failed result), and add a row where the fake `-StartProcess` throws. | Fail-fast error handling (`general-code-change.md`). No privacy impact: an empty `paths` list stages nothing. Pre-existing: the first-review head behaves the same (reviewer probe of the `f19948e21` entry point with git absent: exit 0, same JSON). | Reviewer probe with `PATH` set to a nonexistent directory: `MethodInvocationException` at line 50, `PropertyNotFoundException` at lines 84, 102, 107, 112, then the JSON above and exit 0. |
| Info | `.claude/hooks/validate-agent-memory-committed.ps1` | default `$GitInvoker` (line 47) | F4: the stop hook still reads git output through PowerShell native decoding, so under a Bash-launched `pwsh` a non-ASCII memory path is shown mis-decoded in the `AGENT_MEMORY_UNCOMMITTED` message. The block decision depends only on the count and is unaffected. | None required. | Display only. | Code read; the hook reads no note content. |
| Info | `.claude/hooks/validate-agent-memory-committed.ps1` and `.claude/lib/agent-memory/AgentMemoryCommit.psm1` | `Get-AgentMemoryStopPath`, `ConvertFrom-AgentMemoryStatusRecord` | F5 (carried from the first review): two porcelain parsers with the same rules. | Optional consolidation. | Reusability. | Code read. |

No covered file is at or above 700 logical lines (largest `enforce-epic-merge-gate-review.ps1`, 699 lines in four copies, unchanged by the branch), so no Warning row.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- `ConvertFrom-AgentMemoryStatusRecord` computes `Deleted` as the conjunction over every record that names a path, so a path named by both a `D ` and a `??` record is not treated as deleted (RD2); `ConvertFrom-AgentMemoryStatusText` now delegates to it, so the two cannot drift.
- RD3 replaces any earlier finding lines with the single failure line and returns before JSON, so an unreadable note is never reported as clean. The `[string]` cast in the default `-ReadFile` keeps an empty file distinct from a missing one; a read error still yields `$null` (reviewer locked-file probe: exit 1).
- The default git seam is built in the script body from a script-scope copy of `-StartProcess`, which resolved the analyzer warning without suppressing it.
- The bundle copies of both lib files are byte-identical to their roots (SHA-256 `d964d06a...` and `7a7d31d7...`).

#### API and safety notes

- F1: closed entry-key set versus the canonical schema.
- F3: start failure exit code.

#### Error handling and logging

- Exit codes 0, 1, 2, 3 match the help text and the brief, except the start-failure path (F3).

### Bash implementation audit

- No bash file changed after the first review; `cleanup_worktrees_memory_lib.sh` and the dirt library are as reviewed then.

### Python, TypeScript, and C# implementation audit

- Python: no production change; no new `.py` file.
- TypeScript: no production change; `extensions/drm-copilot/src/lib/additive-index/` unchanged.
- C#: N/A - no C# file in the branch diff.

---

## Test Quality Audit

The R2 rows are deterministic and in-memory. The default-seam row drives the real `Invoke-AgentMemoryGitProcess` with a fake start seam and asserts the recorded `ProcessStartInfo` (file name, `-C` and root, no shell, both redirects, UTF-8 without BOM) and disposal; it would fail against the first-review entry point, which had no `-StartProcess` parameter. The decoding itself is proven by the real-process probe, which the reviewer reproduced without forcing the code page. The one failing row (AC-15 parity) fails for a real reason: it reads the live canonical file, which is its purpose.

### Reviewed test and QA artifacts

- `tests/scripts/claude-lib/agent-memory/AgentMemoryCommit.Tests.ps1` (new `ConvertFrom-AgentMemoryStatusRecord` Describe; parity row at line 303).
- `tests/scripts/claude-lib/agent-memory/Invoke-AgentMemoryCommitCheck.Tests.ps1` (non-ASCII and unreadable rows; default git seam Describe).
- `evidence/qa-gates/quality-tiers.R1.2026-12-05T11-59.md`, `probe-non-ascii-note.R1.2026-12-05T12-10.md`, `phase-gate.R1-P1.2026-12-05T12-28.md`, `self-review.2026-12-05T12-30.md`; `evidence/regression-testing/fail-before.R1-P1-T2.2026-12-05T12-00.md`; `evidence/other/ac-verification.R1.2026-12-05T12-29.md` and the seven R1-P1 task checks; `evidence/remediation-baseline/*.R1.*`.

### Quality assessment prompts

- **Determinism:** seams for git, files, output, and process start.
- **Isolation:** one scenario per row.
- **Speed:** no sleeps; the selection ran in 172.56 s over 8 workers.
- **Diagnostics:** `-Because` on encoding, disposal, and parity assertions.
- **Discrimination against real shapes:** confirmed for R2 by reviewer real-process probes; the parity row discriminated the merged schema change (F1).

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | ✅ PASS | Added-line scan found no key, token, or password literal. |
| No personal data, user names, home paths, or destination-specific names in committed files | ✅ PASS | Scan of 4520 added non-`.dev` lines and the added `.dev` lines: synthetic values only; `Owner:` handle per repository convention. |
| No general gate bypass; exemptions lexical, declared-root, refusal-tested | ✅ PASS | No hook file changed after the first review (`git diff 0f3d15325 f30b8d536 -- .claude/hooks .codex/hooks` is empty); the first review's base-against-head probe over 25 shapes stands; refusal rows pass in the reviewer selection. |
| Gate change minimal and local | ✅ PASS | One line per gate file (numstat 1/1); `git merge-tree --write-tree origin/main HEAD` exits 0. |
| Issue #1272 files untouched | ✅ PASS | Not in the branch diff. Their content change affects a branch test (F1). |
| Privacy scan reads every listed note | ✅ PASS | Reviewer probes: non-ASCII note scanned; locked note exits 1. |
| Privacy scan accepts the canonical pattern file | ❌ FAIL | F1. |
| Generated files equal their sources; bundle copies equal roots | ✅ PASS | Generator `-Check` no drift; Codex variant `--check` exit 0; 49 byte-identical bundle pairs; four brief copies share one SHA-256. |
| No new Python | ✅ PASS | No added `.py` file. |

---

## Research Log

No external research was required. The PD5 `normalization` key and its text were read from `config/push-down-privacy-patterns.json` at the head and from commit `1eef84d19`.

---

## Verdict

Remediation required. Cycle 1 fixed R1, R2, and F3 correctly, and the probes confirm the fixes in real processes. The merged #1272 schema addition exposes a closed key set in the branch's pattern parser (F1), which fails the AC-15 parity case at the head and would halt commit points that point at the canonical file. The fix is contained to one constant in the module and its bundle copy, plus one test row.
