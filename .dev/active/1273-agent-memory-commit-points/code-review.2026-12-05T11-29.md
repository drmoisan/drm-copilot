# Code Review: agent-memory-commit-points (#1273)

**Review Date:** 2026-12-05
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1273-agent-memory-commit-points`
**Feature Folder Selection Rule:** named by the caller; matches issue #1273 and the branch name
**Base Branch:** `main` (merge base `e06d47f8309d8756d4ecae5523040ad90c0eeaa0`)
**Head Branch:** `bug/agent-memory-commit-points-1273` at `0f3d15325890d25efeda62f8481f52e55d034768`
**Review Type:** Initial review

---

## Executive Summary

I read every production hunk: the gate helpers, bookkeeping, and gate files (Claude and Codex), the three diff-scope classifiers, the planner-removal detail, the new module, entry point, and stop hook in full, the cleanup dirt and memory libraries, the settings registration, the parity matrix and pack-manifest entries, the generated rule source, and the CHANGELOG entry. I read the new and changed test files for the gate rows, the module, the entry point, the hook, and the bats cases, and all evidence under `evidence/`. Static and test results are read from the recorded evidence.

The gate exemption is narrow and lexical. A reviewer probe dot-sourced `Test-ImplementationCommand` from the `main` checkout and from the branch and classified 25 command shapes: only `git add -- <memory path>`, `git -C <abs> add -- <memory path>`, and `git commit -m '<msg>' -- <memory path>` change from classified to unclassified. Pathless commit, `-a`, `--amend`, `-F`, a production operand, the bare root, `..`, a sibling root (`.claude/agent-memoryx/`), a case variant (`.Claude/`), a chained `&&` or `;` segment, `-f`, `-A`, `-c`, a pathspec magic operand, a glob, an interpolation, a pipe, a redirection, `--chmod`, and `--no-verify` all stay classified. No hook gains an allow path outside classification; the diff-scope classifiers admit only paths strictly longer than `.claude/agent-memory/`.

Real-process probes of the commit check and the stop hook in a scratch repository confirmed ignored mode, tracked-mode JSON, exit 3 with path and pattern id only, the `git-user-name` pointer pattern, the block with `AGENT_MEMORY_UNCOMMITTED`, and the `stop_hook_active` allow. One probe found a defect (F2).

**Top 3 risks:**
1. F1: `check_quality_tiers` fails with QT008 for the new `.claude/lib/agent-memory` folder, so the CI quality job fails and AC-42 cannot pass.
2. F2: a memory note with a non-ASCII file name is listed for staging but not scanned, and the check reports `clean`, so a privacy finding in that note reaches a commit.
3. F3: the release note tells destination operators that cleanup "commits" memory-only dirt, while it relocates and then discards the worktree copy.

**PR readiness recommendation:** **No-Go** until F1 and F2 are fixed; both are autonomous.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocking | `quality-tiers.yml` | project list (`.claude/lib/*` entries) | F1: the branch adds the project folder `.claude/lib/agent-memory` (two files) without a tier entry. `check_quality_tiers` discovers every `.claude/lib/<name>` folder as a project and fails with `QT008: discovered project '.claude/lib/agent-memory' has no entry`. CI runs this check in `.github/workflows/_quality-checks.yml` (lines 101 and 184). | Add `- path: ".claude/lib/agent-memory"` with `tier: T3` and a rationale in the style of the sibling `.claude/lib/*` entries; re-run `check_quality_tiers` and record the result under `evidence/qa-gates/`. | Tier classification is a required contract check when `quality-tiers.yml` exists (`.claude/rules/quality-tiers.md`); AC-42 requires the full toolchain loop to pass. | Reviewer run: `poetry -C <main checkout> run python -m scripts.dev_tools.check_quality_tiers --repo-root <worktree>` exit 1 with the QT008 line; the same command with `--repo-root <main checkout>` prints `quality-tiers: OK (38 entries, 38 discovered projects)`. |
| Blocking | `.claude/lib/agent-memory/Invoke-AgentMemoryCommitCheck.ps1` | default `$InvokeGit` seam (lines 39 to 43) and the scan loop (lines 100 to 106) | F2: the default seam reads `git status --porcelain=v1 -z` through PowerShell native output decoding, which uses `[Console]::OutputEncoding`. Under a Bash-launched `pwsh` that encoding is `ibm437`, so a UTF-8 note name such as `café.md` decodes to a different string. `& $Read (Join-Path $Root $path)` then returns `$null`, the loop `continue`s, no finding is raised, and the check exits 0 with `result: clean` while the path stays in `paths`. The `continue` was meant for deleted entries but also absorbs read failures. | Decode git output as UTF-8 in the default seam (for example set `[Console]::OutputEncoding` to UTF-8 without BOM for the call and restore it, or start git through a process seam with `StandardOutputEncoding` UTF-8). Fail closed: when a listed path whose status is not a deletion cannot be read, exit 1 with `AGENT_MEMORY_CHECK_FAILED: <relative path> could not be read`. Add a case with a non-ASCII note name through the seams, and a real-process probe under a Bash-launched `pwsh` recorded under `evidence/qa-gates/`. | The spec data flow step 3 scans every listed file before staging, AC-12 says the baseline always applies, and AC-13 requires exit 3 on a finding; the general code change policy forbids silently ignored errors. A coordinator in a ready item worktree can stage the reported path. | Reviewer probe in a scratch repository: a note `.claude/agent-memory/ex/café.md` containing an email address. `pwsh -NoProfile -File Invoke-AgentMemoryCommitCheck.ps1 -WorktreeRoot <scratch>` printed `{"mode":"tracked","paths":[".claude/agent-memory/ex/café.md"],"scan":{"pattern_source":"baseline","result":"clean"}}` and exited 0; `[Console]::OutputEncoding.WebName` was `ibm437`. The same call after setting UTF-8 output encoding printed `AGENT_MEMORY_PRIVACY_FINDING: .claude/agent-memory/ex/café.md HT5` and exited 3. |
| Minor | `extensions/drm-copilot/CHANGELOG.md` | `[Unreleased]` / `### Added`, issue #1273 entry | F3: the sentence "`cleanup-worktrees` classifies memory-only dirt as `AGENT_MEMORY` and commits it instead of discarding it" does not match D-5 or the code: preserve mode relocates the notes to the memory home, and apply mode then clears the worktree copy (`reset --hard`, `clean -fd`) after `clear_agent_memory_dirt` verifies the content at the home. | Reword to state that cleanup relocates memory-only dirt to the memory home through preserve mode and clears the worktree copy only after the relocated content is verified there. | Destination operators act on the release note; the current wording suggests the notes are committed by cleanup. Non-blocking; fix in the same cycle as F1 and F2. | Diff read of `cleanup_worktrees_memory_lib.sh` and `clear_disposable_dirt`; bats case "notes verified at the memory home are cleared with reset then clean". |
| Info | `.claude/skills/cleanup-merged-worktrees/scripts/cleanup_worktrees_memory_lib.sh` | `clear_agent_memory_dirt` | F4: AC-20 and AC-21 speak of a "verified preserve record"; the code verifies the relocated content directly (byte equality for notes, line presence for `MEMORY.md`) at the memory home and does not read a preserve manifest record. A note placed at the home by any route passes. | None required; content verification is at least as strong for loss prevention. Optionally state the rule in the cleanup skill as content verification. | Wording difference only; the no-loss property holds. | Code read; bats `home-verified`, `home-changed`, `home-index-missing`, `home-absent` cases. |
| Info | `.claude/hooks/validate-agent-memory-committed.ps1` and `.claude/lib/agent-memory/AgentMemoryCommit.psm1` | `Get-AgentMemoryStopPath`, `ConvertFrom-AgentMemoryStatusText` | F5: the two functions implement the same porcelain `-z` parser twice. Both skip the source path only when the index column is `R` or `C`, so a worktree-column rename record (possible with intent-to-add entries) would misparse. | Optionally have the hook import the module's parser, or keep one shared helper, and consider the second status column for `R` and `C`. | Reusability principle; low practical impact. | Code read. |
| Info | `.claude/lib/agent-memory/AgentMemoryCommit.psm1` | `$script:AgentMemoryBaselineSource` HT5 | F6: the baseline email pattern has no `noreply` allow rule, so a note that quotes a no-reply trailer address halts the commit point. | None required; this matches D-7 (baseline equals `cleanup-wt-host-tokens-v1`). Consider documenting the halt cause in the rule text. | Possible false-positive halts. | Code read; spec D-7. |
| Info | `.dev/active/1273-agent-memory-commit-points/evidence/other/probe-gate-check.2026-12-05T11-07.md` | whole file | F7: the evidence file records `Command: none` and the single line `probe`. | None; kept under the append-only rule and disclosed in `coverage-comparison.2026-12-05T11-07.md`. | Evidence hygiene. | File read. |

No covered file is at or above 700 logical lines (largest `enforce-epic-merge-gate-review.ps1`, 699 lines in four copies, unchanged by the branch), so no Warning row.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- The gate change is the one existing index-0 line in each gate file (numstat 1 added, 1 removed in all four copies); new logic lives in the helpers and bookkeeping files, which stay byte-identical across `.claude/hooks/`, `.codex/hooks/`, and both bundle copies.
- `Test-ExemptOrchestrationOperand` admits an additional-tree operand only after the existing ASCII allowlist, rooted-path, and `..` checks, and only when the operand is strictly longer than the tree. `Get-OrchestrationBookkeepingDeclaredRoot` returns an empty list for an invalid or unreadable configuration, so an invalid file never widens the exemption. Configured roots must end with `/`, which prevents a prefix match on a sibling folder.
- `-F` keeps today's decision: it is unclassified by neither predicate change and is admitted only by the existing issue #1160 leg on a single-feature branch, as at the merge base.
- The module is pure; the entry point holds the process and file reads behind three scriptblock seams; findings carry only path and pattern id.
- The stop hook fails closed on dependency-load failure and validator errors and allows with a stderr line when git fails, as specified.

#### API and safety notes

- F2: default seam decoding and the silent `continue`.
- The stop hook resolves the worktree with `Resolve-SubagentStopTargetWorktree`; a payload `cwd` that is not a registered worktree of the session repository resolves to the session root (observed in a probe), which matches the shared resolver contract.

#### Error handling and logging

- Exit codes 0, 1, 2, 3 and the stop-hook reason codes match the spec.
- F2 is the one path where a failure is absorbed.

### Bash implementation audit

- `classify_dirt_entry` returns `AGENT_MEMORY` by path only for `.claude/agent-memory/?*`; mixed dirt counts memory entries as unique, so a plain clear never deletes a note.
- `clear_disposable_dirt` treats `MEMORY_ONLY` as clearable only when the memory library is sourced and every entry verifies; every other shape prints the existing `REFUSED-UNIQUE` line.

### Python, TypeScript, and C# implementation audit

- Python: one test expectations module (two re-baselined digests). No production Python; no new `.py` file.
- TypeScript: one Jest case; `extensions/drm-copilot/src/lib/additive-index/` unchanged.
- C#: N/A - no C# file in the branch diff.

---

## Test Quality Audit

The new suites are deterministic and row-driven, and the gate rows cover every refusal shape the spec names. The reviewer's base-against-head classification probe matched every row's expected value. The gap is the non-ASCII note name: every module and entry-point case uses ASCII names through injected seams, so the default seam's decoding is never exercised (F2).

### Reviewed test and QA artifacts

- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-bookkeeping.Tests.ps1`, `.Classification.Cases.ps1`, `.Classification.Tests.ps1`, `.EpicFanIn.Tests.ps1`, and the Codex twins.
- `tests/scripts/claude-lib/agent-memory/AgentMemoryCommit.Tests.ps1`, `Invoke-AgentMemoryCommitCheck.Tests.ps1`; `tests/scripts/claude-hooks/validate-agent-memory-committed.Tests.ps1`.
- `tests/scripts/claude-hooks/enforce-pr-author-skill.Cleanup.Tests.ps1` (recorded scope deviation; the fixture mocks the docs-only check to deny for memory diffs so the cleanup rows still reach the cleanup leg, and a docs-only diff still runs the real check).
- `tests/shell/test_cleanup_worktrees_dirt_agent_memory.bats` and the changed bats files; fixtures under `tests/fixtures/cleanup_worktrees/` (checked in, synthetic names).
- `evidence/qa-gates/final-qc-*`, `coverage-comparison`, `mechanical-checks`, `self-review`; `evidence/regression-testing/fail-before.P1-T2.2026-12-05T04-42.md`.

### Quality assessment prompts

- **Determinism:** seams for git, files, and output; bats stub-git.
- **Isolation:** one shape per row.
- **Speed:** no sleeps.
- **Diagnostics:** row ids in `-Because`.
- **Discrimination against real shapes:** confirmed for the gate rows by the base-against-head probe; absent for non-ASCII note names (F2).

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | ✅ PASS | Added-line scan found no key, token, password, or private-key literal. |
| No personal data, user names, home paths, or destination-specific names in committed files | ✅ PASS | Scan of 6168 added lines: only `user@example.invalid` and synthetic paths; the `Owner:` handle and issue URL follow the repository convention. |
| No general gate bypass; exemptions lexical, declared-root, refusal-tested | ✅ PASS | Base-against-head probe over 25 shapes; refusal rows ME-11 to ME-21 in the Claude and Codex suites. |
| Gate change minimal and local | ✅ PASS | One line per gate file; no conflict with `bug/epic-child-resume-1274` in `git merge-tree`. |
| Issue #1272 files untouched | ✅ PASS | `PushDownPrivacyScan.psm1`, `push-down-privacy-patterns.json`, `push-down-privacy-guard.ts`, `.gitignore` not in the diff; no conflict with `bug/privacy-followups-1272`. |
| Privacy scan never prints matched text | ✅ PASS | Real-process probe: findings print path and pattern id only. |
| Privacy scan covers every listed note | ❌ FAIL | F2. |
| Generated files equal their sources; bundle copies equal roots | ✅ PASS | Generator `-Check` no drift; 49 byte-identical bundle pairs. |
| No new Python | ✅ PASS | No added `.py` file. |

---

## Research Log

No external research was required. The console code page of a Bash-launched `pwsh` was observed directly (`ibm437`), as recorded in the reviewer reference memory for stdin and output decoding.

---

## Verdict

Remediation required. The enforcement design meets D-4: the exemption is classification-time, lexical, limited to the declared root, and refusal-tested; the diff-scope classifiers, cleanup disposition, procedure text, mirrors, and generation are consistent. F1 blocks CI, and F2 lets an unscanned note pass the privacy check. Both fixes are small; F1 touches a file outside the branch diff.
