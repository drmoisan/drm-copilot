# Code Review: agent-memory-commit-points (#1273)

**Review Date:** 2026-12-05
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1273-agent-memory-commit-points`
**Feature Folder Selection Rule:** named by the caller; matches issue #1273 and the branch name
**Base Branch:** `main` (merge base `8d1e71ce3b8ef7c72499f36fe3d6b798c3b37fda`)
**Head Branch:** `bug/agent-memory-commit-points-1273` at `5e1916f67954d76d48cc445d2b89823bed481950`
**Review Type:** Second re-audit after remediation cycle 2 (light)

---

## Executive Summary

I read the cycle 2 commits in full: `b1dbf6bb7` (the key list in `AgentMemoryCommit.psm1`, its bundle copy, and the new test row) and `5e1916f67` (task-check and remediation-selection records, the `spec.md` check-offs of AC-12 and AC-15, and the light task box). The rest of the branch is unchanged since the previous re-audit and was re-checked mechanically: generator drift, Codex variants, bundle byte identity, tier classification, evidence locations, file sizes, protected #1272 files, added-line privacy scan, and `git merge-tree` against `origin/main`.

Verification of finding R3:

- Fixed. `$script:AgentMemoryPatternEntryKey` is now `id`, `kind`, `source`, `flags`, `description`, `normalization`, which equals the entry key inventory of the canonical `config/push-down-privacy-patterns.json`. Root and bundle copies share SHA-256 `c2e584704ef9a26def1befbd46a243dc8ce56dd63d93528a8d5648c5ceacb939`.
- Reviewer Pester selection at the head (the same 28 files as the previous re-audit, parallel launcher, 8 workers): 2940 testcases, 0 failures. The AC-15 parity row, the new accepting row, and the unchanged `extra` refusal row pass. Fresh merged reports were written.
- Reviewer real-process pointer probes with the head's canonical file: clean note exit 0 with `pattern_source` `baseline+config/push-down-privacy-patterns.json`; a note holding the scratch repository's synthetic `user.name` exits 3 with `PD5` and no matched text, which shows the pointed file's `git-user-name` entry is applied; the file with an added `extra` key exits 2, which shows the closed key set still refuses other keys.

**Top 3 risks:**
1. F3 (Minor, carried): a git start failure yields exit 0 with an empty clean result instead of exit 1. No note is staged in that case.
2. F2 (Info, carried): the `git-user-name` match (trim, ordinal ignore-case) differs from the PD5 normalization documented by #1272 for some non-ASCII names.
3. The closed entry-key set will refuse the canonical file again if a future change adds another entry key there; the AC-15 parity row will detect that in CI, as it did for R3.

**PR readiness recommendation:** **Go.** AC-42 is checked off at S9 after CI.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Minor | `.claude/lib/agent-memory/Invoke-AgentMemoryCommitCheck.ps1` | `Invoke-AgentMemoryGitProcess` and `Invoke-AgentMemoryCommitCheckCore` | F3 (carried): when `git` cannot be started, the check prints `{"mode":"tracked","paths":[],...,"result":"clean"}` and exits 0; the help text states that a git failure exits 1. | Return exit 1 when the start seam throws or returns no process, with a row whose fake `-StartProcess` throws. | Fail-fast error handling (`general-code-change.md`). No privacy impact: an empty `paths` list stages nothing. Not taken in cycle 2 because the file is outside the light cycle's two files. | Previous re-audit probe with `PATH` set to a nonexistent directory; the file is unchanged since then. |
| Info | `.claude/lib/agent-memory/AgentMemoryCommit.psm1` | `Find-AgentMemoryPrivacyFinding`, `git-user-name` branch | F2 (carried): the user-name match trims with `String.Trim()` and compares with `OrdinalIgnoreCase`; PD5's `normalization` text documents a fixed strip set, NFC with a pinned skip set, and pinned lowering. Results agree for ASCII names. | None required; AC-12 requires the `git-user-name` kind, not PD5 normalization parity. | Consistency between the two privacy guards. | Code read; reviewer probe with an ASCII synthetic name: PD5 found, exit 3. |
| Info | `.claude/hooks/validate-agent-memory-committed.ps1` | default `$GitInvoker` | F4 (carried): a non-ASCII memory path is shown mis-decoded in the `AGENT_MEMORY_UNCOMMITTED` message under a Bash-launched `pwsh`; the block decision depends on the count only. | None required. | Display only. | Code read. |
| Info | `.claude/hooks/validate-agent-memory-committed.ps1` and `.claude/lib/agent-memory/AgentMemoryCommit.psm1` | `Get-AgentMemoryStopPath`, `ConvertFrom-AgentMemoryStatusRecord` | F5 (carried): two porcelain parsers with the same rules. | Optional consolidation. | Reusability. | Code read. |

No covered file is at or above 700 logical lines (largest `enforce-epic-merge-gate-review.ps1`, 699 lines in four copies), so no Warning row. No covered file exceeds 800 lines and `config/file-size-baseline.json` is not in the diff.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- The fix is the smallest change that restores parity: one value added to one constant; the bundle copy is byte-identical.
- The refusal of other unknown entry keys is unchanged and still tested (`rejects an unknown pattern key`, key `extra`) and still enforced in a real process (probe exit 2).
- The new row uses an in-memory JSON string with a `git-user-name` entry and asserts both validity and the parsed id list, so it fails against the pre-fix key list (the previous re-audit observed exactly that rejection for the canonical file).

#### API and safety notes

- F3: start failure exit code (Minor, carried).
- No export, parameter, exit code, or output format changed in cycle 2.

#### Error handling and logging

- Exit codes 0, 1, 2, 3 match the help text and the brief, except the start-failure path (F3).

### Bash implementation audit

- No bash file changed after the first review.

### Python, TypeScript, and C# implementation audit

- Python: no production change; no new `.py` file (one modified test expectations module from the original implementation).
- TypeScript: no production change; `push-down-privacy-guard.ts` and the additive-index resolver are not in the diff.
- C#: N/A - no C# file in the branch diff.

---

## Test Quality Audit

The cycle 2 row is deterministic, in-memory, and discriminating. The parity row reads the live canonical file read-only, which is its stated purpose, and it is the row that detected R3. The reviewer re-ran the full branch Pester selection at the head rather than only the agent-memory files, so the #1272 suites and the gate suites were exercised against the final tree.

### Reviewed test and QA artifacts

- `tests/scripts/claude-lib/agent-memory/AgentMemoryCommit.Tests.ps1` (new row at the `ConvertFrom-AgentMemoryPatternText (spec AC-14)` Describe).
- `evidence/other/task-check.R2-P0-T1.2026-12-05T13-18.md`, `evidence/qa-gates/remediation-selection.R2.2026-12-05T13-20.md`, and the reviewer record `evidence/qa-gates/review-pester-selection.R2.2026-12-05T13-34.md`.

### Quality assessment prompts

- **Determinism:** no file, process, or clock in the new row.
- **Isolation:** one scenario.
- **Speed:** selection 221.14 s over 8 workers.
- **Diagnostics:** `-Because $result.Detail` names the rejected key if the row fails.
- **Discrimination against real shapes:** the pointer probes exercise the shipped entry point against the real canonical file.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | ✅ PASS | Added-line scan found no key, token, or password literal. |
| No personal data, user names, home paths, or destination-specific names in committed files | ✅ PASS | Scan of 4005 added non-`.dev` lines: no match; `.dev` records carry only the `Owner:` handle and issue URL per repository convention. |
| No general gate bypass; exemptions lexical, declared-root, refusal-tested | ✅ PASS | No hook file changed in cycles 1 or 2; the first review's base-against-head probe stands; the bookkeeping, classification, and epic fan-in refusal rows pass in the reviewer selection at the head. |
| Gate change minimal and local | ✅ PASS | Each `enforce-orchestration-preimplementation-gate.ps1` copy has numstat 1/1; `git merge-tree --write-tree origin/main HEAD` exits 0. |
| Issue #1272 files untouched | ✅ PASS | `PushDownPrivacyScan.psm1`, `config/push-down-privacy-patterns.json`, `push-down-privacy-guard.ts`, `.gitignore` not in the diff. |
| Privacy scan accepts the canonical pattern file | ✅ PASS | AC-15 parity row passes; pointer probe exit 0 clean and exit 3 PD5. |
| Unknown entry keys other than `normalization` still refused | ✅ PASS | Test row and probe (exit 2). |
| Generated files equal their sources; bundle copies equal roots | ✅ PASS | Generator `-Check` no drift; Codex variant `--check` exit 0; 49 byte-identical bundle pairs. |
| No new Python | ✅ PASS | No added `.py` file. |

---

## Research Log

No external research was required. The canonical entry key inventory was read from `config/push-down-privacy-patterns.json` at the head.

---

## Verdict

Pass. Cycle 2 fixed R3 with a one-value change in the module and its bundle copy plus one test row; the reviewer Pester selection at the head is green and the real-process probes confirm the pointed pattern file is applied and other unknown keys are still refused. The remaining items are one Minor and three Info notes, none blocking.
