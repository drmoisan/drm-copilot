# Feature Audit: Additive Memory Index Conflict Resolver (#1248)

## Scope and Baseline

- Base branch: `main` (resolved; equal to `origin/main` after a fetch)
- Merge base: `839a6b2066485d419a3c3be507712f0914bbede3`
- Reviewed head: `bfd11869bcce7ab5e32e3f74ccda88bd46f1b627` (pull request #1258)
- Scope: the full branch diff, 111 files (7554 insertions, 15 deletions)
- Work mode: `full-feature` (from `issue.md`); AC sources `spec.md` (AC-1 to AC-74) and `user-story.md` (26 criteria)
- Primary evidence: `artifacts/pr_context.summary.txt` and `artifacts/pr_context.appendix.txt` (generated at the reviewed head), the feature folder `evidence/`, pull request #1258 CI run 46232875526, and the reviewer's real-git probe of the bundled branch resolver
- Owner directives verified: OD-1248-1 (short script as an independent orchestration resolving additive index conflicts), OD-1248-2 (TypeScript, wired into a command), OD-1248-3 (Source Control placements and Command Palette title)

## Acceptance Criteria Inventory

| Source | Criteria | Checked before review | Checked by this review |
|---|---|---|---|
| `spec.md` `## Acceptance Criteria` | 74 (AC-1 to AC-74) | 72 | 2 (AC-60, AC-73) |
| `user-story.md` `## Acceptance Criteria` | 26 | 24 | 2 (the AC-72 to AC-74 story item, the AC-60 story item) |

## Acceptance Criteria Evaluation

### spec.md

| AC | Status | Evidence |
|---|---|---|
| AC-1 | PASS | Union test row; reviewer probe case 1 (base, ours, theirs order, each once). |
| AC-2 | PASS | Union test row (ours-only additions). |
| AC-3 | PASS | Union test row (theirs-only additions). |
| AC-4 | PASS | Union test row (additions in three gaps). |
| AC-5 | PASS | Union test row with shared frontmatter; reviewer probe case 4 (add/add, `base_present: false`). |
| AC-6 | PASS | Union test row; reviewer probe case 1 (`./two.md` with a different title dropped, `duplicates_dropped: 1`). |
| AC-7 | PASS | Union test rows (same title different targets, blank lines, within-side, exact non-pointer). |
| AC-8 | PASS | Union test rows (removed base line). |
| AC-9 | PASS | Union test rows; reviewer probe case 3 (`theirs_not_additive`, path left conflicted). |
| AC-10 | PASS | Union test rows (terminator change refused; final line gaining a terminator accepted). |
| AC-11 | PASS | Union test row (`bom_changed`). |
| AC-12 | PASS | Union test row; reviewer probe case 2 (BOM and CRLF bytes preserved, `od -c`). |
| AC-13 | PASS | Union test row (dominant terminator). |
| AC-14 | PASS | `checkNeverDropPostcondition` test with crafted output. |
| AC-15 | PASS | Lines test rows. |
| AC-16 | PASS | Lines test rows (round-trip join). |
| AC-17 | PASS | Lines test rows. |
| AC-18 | PASS | Git seam test rows; reviewer probe case 1 (`dir x/MEMORY.md` parsed and staged). |
| AC-19 | PASS | Git seam test with recording fake runner. |
| AC-20 | PASS | Git seam test rows; reviewer probes report `merge`, `rebase`, `cherry-pick`. |
| AC-21 | PASS | Git seam test with scoped `node:child_process` mock. |
| AC-22 | PASS | Config test rows. |
| AC-23 | PASS | Config test rows (eight invalid shapes and a non-object file). |
| AC-24 | PASS | Reviewer diff of both `blast-radius.json` copies against the merge base: no change; key-partition suites passed in the final Pester and pytest gates. |
| AC-25 | PASS | Resolver test row; reviewer probe case 1 (`src.txt` untouched). |
| AC-26 | PASS | Resolver test rows (`deleted_on_one_side`). |
| AC-27 | PASS | Resolver test rows (`not_regular_file`). |
| AC-28 | PASS | Resolver test row (`not_utf8`). |
| AC-29 | PASS | Resolver test row (no write and no stage for refused paths); probe case 3 path stays unmerged. |
| AC-30 | PASS | Resolver test row (writes after all computation, no commit command). |
| AC-31 | PASS | Resolver test row (one refused, one resolved). |
| AC-32 | PASS | Resolver test row (identical union across operations). |
| AC-33 | PASS | Resolver test row; reviewer probe case 1 second run (empty `resolved`). |
| AC-34 | PASS | Resolver test row (exact keys). |
| AC-35 | PASS | Resolver test row (POSIX paths, code-point order). |
| AC-36 | PASS | Resolver test row (write and stage failure). |
| AC-37 | PASS | Tool-definition test. |
| AC-38 | PASS | Handler test rows after the P4-T5 fix (`ok: false` for missing, empty, non-string, extra property; `ADDITIVE_INDEX_UNAVAILABLE`). |
| AC-39 | PASS | Handler test rows. |
| AC-40 | PASS | `REPO_AUTOMATION_TOOLS` diff (after `validate_push_down_integration`); pin `toHaveLength(53)`. |
| AC-41 | PASS | `EXPECTED_REPO_AUTOMATION_TOOL_NAMES` diff; named suites passed in the CI extension job. |
| AC-42 | PASS | `package.json` diff; registration through `registerRepoAutomationCommands`. |
| AC-43 | PASS | Command registration test rows. |
| AC-44 | PASS | Command registration test row (error message, no rethrow). |
| AC-45 | PASS | `mcp-servers.json` and `.codex/config.toml` diffs; Python contract test passed in the final gate. |
| AC-46 | PASS | Adapter skill diff in both copies; exposure test passed. |
| AC-47 | PASS | Orchestrate skill paragraph after item 7; wiring test. |
| AC-48 | PASS | Parallel-orchestrate step (b) text; wiring test. |
| AC-49 | PASS | Cleanup skill step 3 paragraph, scoped bullet, `allowed-tools` entry; wiring test and SkillText Pester suite. The text meets the criterion as written; the empty cherry-pick gap is recorded as F1 against US-3 in the code review. |
| AC-50 | PASS | Agent `tools:` diff. |
| AC-51 | PASS | Wiring test byte comparison; push-down resource contract tests. |
| AC-52 | PASS | Brief bullet in four copies; ledger chain test passed. |
| AC-53 | PASS | Reviewer diff of both epic surfaces: no change; frozen-surface test passed. |
| AC-54 | PASS | `evidence/other/harness-generation.2026-11-29T05-12.md` and `final-qc-pester-contracts.2026-11-29T06-08.md`: no drift. |
| AC-55 | PASS | 11 entries at 85 / 75; reviewer lcov parse meets each. |
| AC-56 | PASS | No added `.py` or `.ps1`; reviewer grep finds no run-time `vscode` import in library and handler modules. |
| AC-57 | PASS | Reviewer scan of new tests: no temporary file API; parallel launcher runs. |
| AC-58 | PASS | Largest covered file 692 (`jest.config.cjs`, below 700). |
| AC-59 | PASS | Final QC static and test artifacts at 06-08 UTC, all exit 0. |
| AC-60 | PASS | Pull request #1258 description line 14 and the release section state the sentence verbatim. Checked off by this review. |
| AC-61 | PASS | Union test rows (case and fragment). |
| AC-62 | PASS | Union test rows. |
| AC-63 | PASS | Resolver test row; reviewer probe case 5 (run from a subdirectory resolves the top level). |
| AC-64 | PASS | Resolver test row (no blob read, write, or stage). |
| AC-65 | PASS | Manifest test; `package.json` diff. |
| AC-66 | PASS | Manifest test; `package.json` diff. |
| AC-67 | PASS | Manifest test; no `commandPalette` entry and no `extensionDependencies`. |
| AC-68 | PASS | Tracker test rows. |
| AC-69 | PASS | Adapter test rows. |
| AC-70 | PASS | Command-target test rows. |
| AC-71 | PASS | Command registration test rows. |
| AC-72 | PASS | Three entries in `jest.additive-index-coverage.json`; 100% / 100% for each. |
| AC-73 | PASS | Reviewer diff: `src/extension.ts` and `test/extension-test-harness.ts` unchanged; CI job logs on ubuntu-latest and windows-latest show `PASS test/extension.integration.test.ts` and `PASS test/extension.test.ts` (431 suites, 6951 tests). Checked off by this review. |
| AC-74 | PASS | README and CHANGELOG diffs. |

### user-story.md

| Criterion (mapped spec ACs) | Status | Evidence |
|---|---|---|
| Two-branch append union (AC-1, AC-30) | PASS | As above; probe case 1. |
| Gap placement (AC-2 to AC-4) | PASS | As above. |
| Base absent (AC-5) | PASS | As above; probe case 4. |
| Same-target dedup (AC-6, AC-7) | PASS | As above. |
| Deleted or edited base line refused (AC-8, AC-9, AC-29) | PASS | As above; probe case 3. |
| Other refusal reasons (AC-10, AC-11, AC-14, AC-26 to AC-28) | PASS | As above. |
| CRLF and BOM preserved (AC-12, AC-13) | PASS | As above; probe case 2. |
| Non-matching paths untouched (AC-25) | PASS | As above. |
| Operation reported, deterministic order (AC-20, AC-32) | PASS | As above; probe case 2 rebase order. |
| Stage without commit, idempotent (AC-30, AC-33) | PASS | As above. |
| JSON shape (AC-34, AC-35) | PASS | As above. |
| Glob configuration (AC-22 to AC-24) | PASS | As above. |
| Clarified dedup rules (AC-61, AC-62) | PASS | As above. |
| Top-level configuration (AC-63, AC-64) | PASS | As above. |
| MCP tool (AC-37 to AC-41) | PASS | As above. |
| Wiring of three skills (AC-47 to AC-50) | PASS | Criterion text met; F1 (empty cherry-pick) is a defect in the cleanup pass recorded in the code review. |
| Mirrors and generation (AC-51, AC-52, AC-54) | PASS | As above. |
| Codex exposure (AC-45, AC-46) | PASS | As above. |
| Epic surfaces unchanged (AC-53) | PASS | As above. |
| VS Code command (AC-42 to AC-44) | PASS | As above. |
| Source Control placements (AC-65 to AC-67) | PASS | As above. |
| Title-bar key transitions (AC-68, AC-69) | PASS | As above. |
| Menu invocation target (AC-70, AC-71) | PASS | As above. |
| Coverage, unchanged entry point, docs (AC-72 to AC-74) | PASS | As above. Checked off by this review. |
| Quality (AC-55 to AC-59) | PASS | As above. |
| Release sentence in the pull request (AC-60) | PASS | As above. Checked off by this review. |

### Owner directives

| Directive | Status | Evidence |
|---|---|---|
| OD-1248-1 | PASS | One resolver for additive index conflicts, run as its own MCP call from the three conflict steps; refuses every non-additive conflict (probe case 3). |
| OD-1248-2 | PASS | All production code is TypeScript; command `drmCopilotExtension.resolveAdditiveIndexConflicts` declared and registered. |
| OD-1248-3 | PASS | `scm/resourceGroup/context` (`scmProvider == git && scmResourceGroup == merge`) and `scm/title` (`scmProvider == git && drmCopilot.additiveIndexConflictsPresent`) run the same command; Command Palette title exact. |

## Summary

All 74 spec criteria and all 26 user-story criteria evaluate PASS. The review found one blocking defect (F1) outside the literal AC text: the cleanup-merged-worktrees additive index pass has no handling for an empty cherry-pick after a successful union, which the reviewer reproduced. It affects the behavior US-3 promises and requires a light remediation cycle. Definition-of-Done item "Behavior matches acceptance criteria on `ubuntu-latest` and `windows-latest` CI" is outside the AC section; the extension jobs passed on both and the remaining CI jobs were pending at review time.

### Acceptance Criteria Status
- Source: `.dev/active/1248-additive-memory-index-conflict-resolver/spec.md`, `.dev/active/1248-additive-memory-index-conflict-resolver/user-story.md`
- Total AC items: 100 (74 in `spec.md`, 26 in `user-story.md`)
- Checked off (delivered): 100
- Remaining (unchecked): 0
- Items remaining: none

## Acceptance Criteria Check-off

- Checked off by this review in `spec.md`: AC-60, AC-73.
- Checked off by this review in `user-story.md`: "The new modules meet the per-file coverage thresholds, the extension entry point and the activation test harness are unchanged, and the README and CHANGELOG describe the Source Control placements (spec AC-72, AC-73, AC-74)." and "The pull request states that installed MCP clients receive the tool only after an extension release that carries it (spec AC-60)."
- No criterion was unchecked by this review.
