# Code Review: push-down-privacy-leaks (#1270)

**Review Date:** 2026-12-04
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1270-push-down-privacy-leaks`
**Feature Folder Selection Rule:** named by the caller; matches issue #1270 and the branch name
**Base Branch:** `main` (merge base `fe64e5d91cbd607ea7a3610a8a7486f61946447a`)
**Head Branch:** `bug/push-down-privacy-leaks-1270` at `b959cefa5abcc175be2071725b1637f7ba6594a5`
**Review Type:** Initial review

---

## Executive Summary

The branch removes personal and machine-specific data from the push-down payload and adds a two-layer regression guard. The diff spans 171 files: 16 TypeScript production files, 7 PowerShell production files (two new-potential-entry copies, four TestCadenceDiagnostic.psm1 copies, one new scanner module), 1 Python production file, generator sources and regenerated outputs, bundle mirrors, tests and fixtures, and the feature folder. I read every production hunk, the new guard and scanner in full, the new and changed test files for the guard, author, and record paths, and the final-QC, baseline, and self-review evidence. Implementation quality is high: the guard is pure, runs before the first write, never repeats a matched value, and both runtimes are pinned to one pattern file and one vector corpus.

**What changed:**
- Item 1: `permissions.additionalDirectories` removed from `.claude/settings.json`, its bundle copy, and `config/harness-parity-matrix.json`.
- Item 2: `<repo-root>/.claude/worktrees/agent-0f1c2d` and `agent-91ee43` replace the two `worktree_path` examples; the `TestCadenceDiagnostic.psm1` comment is reworded in four copies; tests and fixtures use the synthetic `example`, `someone@example.invalid`, and `Example Author`.
- Item 3: `resolveAuthor`, `Get-AuthorName -Author`, and Python `get_author` return `repository owner` unless an override is supplied; `validateAuthorOverride` trims and rejects empty, multi-line, and angle-bracketed values without echoing them; the MCP schemas, MCP parsers, VS Code invocations, and service pass the override through.
- Item 4: `renderPushDownSummary` writes `repo_root: "<bundle-root>"` and `destination_root: "."`; `exclusionReportPayload` writes `EXCLUSION_MANIFEST_RELATIVE_PATH`.
- Item 5: the self-review step resolves templates only through `resolve_policy_audit_template_asset`; `atomic-executor` gains the tool through its generator source; the brief names it.
- Item 6: five statements reworded so `model_budget.fable_policy` in `config/orchestration-routing.json` is the single authority; child prompts carry the resolved marker; two frozen digests refreshed.
- Item 7: `config/push-down-privacy-patterns.json`, `scripts/ci/PushDownPrivacyScan.psm1`, `PushDownPrivacy.RepoGate.Tests.ps1`, `push-down-privacy-guard.ts` called from `applyPushDownPlan`, and `tests/fixtures/push-down-privacy/vectors.json`.
- Item 8: the `### Adding One Non-Code Root File` subsection in `orchestrate`, one cleanup-manifest sentence in `cleanup-merged-worktrees`, and the 8(b) deferral record.

**Top 3 risks:**
1. PD5 parity between runtimes rests on ASCII inputs: TypeScript uses `trim()` and `toLowerCase().includes`, PowerShell uses `.Trim()` and `OrdinalIgnoreCase`; the whitespace and case-folding sets differ for some non-ASCII characters, and the corpus has no non-ASCII vector. The repository gate does not use PD5, so the effect is limited to the publisher guard.
2. The repository gate enumerates the filesystem under the payload roots, not `git ls-files`, so a local untracked or ignored file under a payload root would be scanned. CI sees tracked files only, so CI behavior is unaffected.
3. The extension-root Jest suite carries one location-induced failure in any worktree whose path contains the word "push"; it passes in CI, but it will recur locally for this worktree name.

**PR readiness recommendation:** **Go** — no Blocker or Major finding; AC-31 and AC-38 wait only for the PR CI run.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Minor | `tests/scripts/ci/PushDownPrivacy.RepoGate.Tests.ps1` | lines 9-15, 30 | The header says the suite "reads tracked files only", but `Get-PushDownPrivacyFileList` enumerates the filesystem with `Get-ChildItem -Force`, so untracked or ignored files under a payload root are also scanned locally. | Either reword the header to "files under the payload roots" or source the list from `git ls-files` in a later change. | Documentation accuracy; a local stray file could cause a local-only red that CI does not show. | Read of the test and of `scripts/ci/PushDownPrivacyScan.psm1` `Get-PushDownPrivacyFileList`. |
| Info | `extensions/drm-copilot/src/lib/push-down/push-down-privacy-guard.ts`, `scripts/ci/PushDownPrivacyScan.psm1` | `findPrivacyFindings`; `Find-PushDownPrivacyFinding` | PD5 normalization differs between runtimes for non-ASCII whitespace and case folding; the shared corpus is ASCII-only. | Add a non-ASCII PD5 vector when the corpus is next extended. | Parity is verified for the specified synthetic values; edge characters are untested. | Code read; `tests/fixtures/push-down-privacy/vectors.json` (21 vectors). |
| Info | `extensions/drm-copilot/test/lib/validate/orchestration-handoff-materializer-production.test.ts` | line 330 | Pre-existing failure: the word-boundary pattern for push matches the worktree folder name inside the recorded `git -C` argument. Not in the branch diff; CI on the merge base concluded success. | None for this branch. | Baseline, location-induced; would pass in CI. | Reviewer root Jest run (received string is the `rev-parse --show-toplevel` call under the worktree folder); `gh run list` on main at `fe64e5d91`: success. |
| Info | `tests/scripts/dev-tools/new-potential-entry.Tests.ps1` | lines 113-130 | AC-9 names "a git mock asserted not called"; the test instead asserts by AST that the script holds no `git` command, because the PowerShell rule forbids mocking executables. | None. | The AST check is a stronger static guarantee and complies with the mocking rule. | Test read. |
| Info | `extensions/drm-copilot/jest.push-down-coverage.json` | new last entry | The per-file `coverageThreshold` entry for the guard is placed in the push-down threshold map that `jest.config.cjs` spreads into `coverageThreshold`, as the plan states. | None. | Equivalent effect; keeps `jest.config.cjs` (697 lines) below the 700-line advisory tier. | `jest.config.cjs` line 42; plan P2-T4. |
| Info | `extensions/drm-copilot/src/workflow-command-arguments.ts` | `validateAuthorOverride` | Trimming precedes the CR/LF check, so leading or trailing line breaks are removed silently and only interior breaks are rejected. | None. | Matches the spec's normalization order. | Code read; spec `#### Data flow and validation changes`. |
| Info | `.dev/active/1270-push-down-privacy-leaks/research/2026-12-03-push-down-privacy-leaks-research.md` | path inventory | Three PD1 to PD3 matches name the hosted-runner account and two synthetic test accounts already used by tracked tests. | None. | Not personal data; the file is outside the payload. | Reviewer privacy scan of added lines. |
| Info | `.dev/active/1270-push-down-privacy-leaks/evidence/qa-gates/self-review.2026-12-04T05-30.md` | header | The self-review read the templates from the repository path; the plan records this as the P5-T8 exception because the running executor gains the resolver tool only after merge. | None. | Recorded, bounded exception. | Self-review header; plan. |

No Blocker or Major findings. No covered file is at or above 700 logical lines, so no Warning row.

---

## Implementation Audit

### Python implementation audit

#### What changed well

- `get_author()` now returns the constant `DEFAULT_AUTHOR`; the subprocess lookup `default_git_config_lookup` and its `# noqa: S603` are gone. `default_env_lookup` stays because the editor-launch path still uses it.

#### Typing and API notes

- The public signature of `get_author` loses its two injectable parameters; the only in-repo caller and its tests were updated. No new public Python API surface was added, and no new Python file exists, consistent with the owner directive.

#### Error handling and logging

- No new error path.

### TypeScript implementation audit

#### What changed well

- `applyPushDownPlan` scans every `kind: "payload"` entry before constructing `WriteIfChangedFileSystem`, so no write precedes the check for all three publishers and `pushDownHarness`. Delivery entries are filtered out by `entry.kind`, as specified.
- `assertNoPrivacyFindings` builds its message from relative path and pattern id only. `readGitUserName` and `resolveGitUserName` fail closed to "skip PD5" on a non-zero exit, empty output, or a throw.
- `PushDownServiceDeps.runner` was made required during the QA restart, removing three never-taken spread branches; the service always supplies `this.runner`.
- The written record changes only `repo_root`, `destination_root`, and `manifest_path`; the returned in-memory summary keeps absolute roots.
- The `newPotentialEntry` argv appends `-Author <value>` only when an override is present, keeping the default argv byte-identical.

#### Type safety and maintainability

- `exactOptionalPropertyTypes`-style conditional spreads are used consistently. No `any`, no new suppression. `PRIVACY_PATTERNS` is `ReadonlyArray` and pinned to the JSON file by a Jest test.

#### Error handling and logging

- Author validation errors name the field and the rule, never the value; MCP parsing rejects invalid input before the service runs.

### PowerShell implementation audit

#### What changed well

- `Find-PushDownPrivacyFinding` returns objects with `RelativePath` and `PatternId` only. `Get-PushDownPrivacyFileList` takes a `ListChildItem` seam, includes dot-entries through `-Force`, and sorts ordinally.
- `Get-AuthorName` no longer reads git or the environment; the script resolves the author before the first `Copy-Item`, so an invalid override aborts with no file written.

#### API and safety notes

- Advanced functions with `OutputType`; approved verbs; no `Invoke-Expression`; no executable call in the scanner. The scanner functions are pure and need no `ShouldProcess`.

#### Error handling and logging

- Pattern-file errors are terminating with messages that name the pattern id, not file content.

---

## Test Quality Audit

The guard and author changes are covered by discriminating tests: the apply tests check `fs.writtenPaths` length and absence of the destination file and manifest after the throw, which would fail if the guard ran after any write. The service-call test was strengthened from "only git was called" to "no runner call at all". Removed assertions belong to removed behavior (git and `USERNAME` lookups, real-name literals) and each has a replacement. The added test lines create no temporary file.

### Reviewed test and QA artifacts

- `extensions/drm-copilot/test/lib/push-down/push-down-privacy-guard.test.ts` — constants pinned to the config file, 21 corpus vectors, PD5 provider cases, message content, runner cases, real payload scan.
- `extensions/drm-copilot/test/lib/push-down/push-down-apply.test.ts` — guard before any write for each publisher layer, PD5 provider, delivery exemption.
- `tests/scripts/ci/PushDownPrivacyScan.Tests.ps1` and `PushDownPrivacy.RepoGate.Tests.ps1` — the same corpus in PowerShell; the zero-finding gate over five roots; `additionalDirectories` absence in both settings copies.
- `tests/scripts/dev-tools/new-potential-entry.EntryGuards.Tests.ps1` — invalid `-Author` aborts with no `Copy-Item`, `Set-Content`, or `New-Item` call and no echo.
- `tests/scripts/claude-runtime/fable-policy-authority-wording.Tests.ps1` and `push-down-privacy-wording.Tests.ps1` — wording contracts for items 5, 6, and 8.
- `.dev/active/1270-push-down-privacy-leaks/evidence/qa-gates/coverage-comparison.2026-12-04T05-27.md` — no per-file or repo-wide drop; new modules at 100% lines.

### Quality assessment prompts

- **Determinism:** injected runners, providers, clocks, and in-memory filesystems.
- **Isolation:** one behavior per case.
- **Speed:** new suites complete in seconds.
- **Diagnostics:** failures name relative paths and pattern ids.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | ✅ PASS | No credential or token added. |
| No personal data in the diff | ✅ PASS | PD1 to PD4 over 4762 added lines: only synthetic, runner, or noreply values; configured git user name, its tokens, git email, and local home-account segment: 0 matches each. |
| No unsafe subprocess or command construction | ✅ PASS | `git config user.name` runs through the `CommandRunner` argv form; `-Author` is passed as one argv element. |
| Input validation at boundaries | ✅ PASS | Author validated in the MCP parser, the VS Code invocation, the library, and the PowerShell script. |
| Error handling remains explicit | ✅ PASS | Guard throws one error before any write; validation errors are specific. |
| Configuration / path handling is safe | ✅ PASS | Records hold placeholders; the gate uses forward-slash relative paths. |
| Generated files changed through sources | ✅ PASS | Reviewer re-ran `Invoke-HarnessGeneration.ps1 -Check`: no drift; 15 source surfaces byte-equal to their bundle copies. |
| No gate or hook changed | ✅ PASS | No path under `.claude/hooks`, `.codex/hooks`, or `.github/workflows` in the diff. |

---

## Research Log

No external research was required. The repository research artifact `research/2026-12-03-push-down-privacy-leaks-research.md` was read for the baseline inventory of four payload files.

---

## Verdict

The change is ready for the normal PR flow. All eight issue items are implemented as specified, the guard ordering and message invariants are enforced and tested, generated outputs and mirrors are consistent, and coverage rose in every language. The one Minor finding is a documentation mismatch in a test header and does not affect CI behavior. AC-31 and AC-38 remain pending the PR CI run.
