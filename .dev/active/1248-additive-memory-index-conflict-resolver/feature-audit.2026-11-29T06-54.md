# Feature Audit: Additive Memory Index Conflict Resolver (#1248), re-audit after remediation cycle 1

## Scope and Baseline

- Base branch: `main` (resolved; equal to `origin/main` after a fetch at review time)
- Merge base: `839a6b2066485d419a3c3be507712f0914bbede3`
- Reviewed head: `d9e66cd4fcb12ac986917c91db022ce21023d250` (pull request #1258)
- Scope: the full branch diff, 118 files (8275 insertions, 15 deletions) in two commits (`bfd11869b` feature, `d9e66cd4f` remediation of F1)
- Work mode: `full-feature` (from `issue.md`); AC sources `spec.md` (AC-1 to AC-74) and `user-story.md` (26 criteria)
- Primary evidence: `artifacts/pr_context.summary.txt` and `artifacts/pr_context.appendix.txt` (generated at head `d9e66cd4f`), the feature folder `evidence/`, pull request #1258 checks at head `d9e66cd4f`, the previous review set `*.2026-11-29T06-30.md` for the unchanged feature commit, and the reviewer's real-git probes of the remediated cleanup pass
- Owner directives verified: OD-1248-1, OD-1248-2, OD-1248-3

## Acceptance Criteria Inventory

| Source | Criteria | Checked before review | Checked by this review |
|---|---|---|---|
| `spec.md` `## Acceptance Criteria` | 74 (AC-1 to AC-74) | 74 | 0 |
| `user-story.md` `## Acceptance Criteria` | 26 | 26 | 0 |

## Acceptance Criteria Evaluation

The remediation commit changes no production file and no criterion text. Criteria whose evidence lies in `bfd11869b` keep the evidence recorded in `feature-audit.2026-11-29T06-30.md`; the reviewer re-measured the coverage criteria at head and re-evaluated the criteria the remediation touches (AC-49, AC-51, AC-54, AC-58, AC-59).

### spec.md

| AC | Status | Evidence |
|---|---|---|
| AC-1 | PASS | Union test row; previous reviewer probe case 1. |
| AC-2 | PASS | Union test row (ours-only additions). |
| AC-3 | PASS | Union test row (theirs-only additions). |
| AC-4 | PASS | Union test row (additions in three gaps). |
| AC-5 | PASS | Union test row with shared frontmatter; previous probe case 4. |
| AC-6 | PASS | Union test row; previous probe case 1 (`duplicates_dropped: 1`). |
| AC-7 | PASS | Union test rows. |
| AC-8 | PASS | Union test rows (removed base line). |
| AC-9 | PASS | Union test rows; previous probe case 3. |
| AC-10 | PASS | Union test rows (terminator change). |
| AC-11 | PASS | Union test row (`bom_changed`). |
| AC-12 | PASS | Union test row; previous probe case 2 (BOM and CRLF bytes preserved). |
| AC-13 | PASS | Union test row (dominant terminator). |
| AC-14 | PASS | `checkNeverDropPostcondition` test. |
| AC-15 | PASS | Lines test rows. |
| AC-16 | PASS | Lines test rows. |
| AC-17 | PASS | Lines test rows. |
| AC-18 | PASS | Git seam test rows; previous probe (path with a space). |
| AC-19 | PASS | Git seam test with recording fake runner. |
| AC-20 | PASS | Git seam test rows; previous probes report `merge`, `rebase`, `cherry-pick`. |
| AC-21 | PASS | Git seam test with scoped `node:child_process` mock. |
| AC-22 | PASS | Config test rows. |
| AC-23 | PASS | Config test rows. |
| AC-24 | PASS | Both `blast-radius.json` copies unchanged against the merge base (re-checked: the remediation commit does not touch them). |
| AC-25 | PASS | Resolver test row. |
| AC-26 | PASS | Resolver test rows. |
| AC-27 | PASS | Resolver test rows. |
| AC-28 | PASS | Resolver test row. |
| AC-29 | PASS | Resolver test row. |
| AC-30 | PASS | Resolver test row (no commit command). |
| AC-31 | PASS | Resolver test row. |
| AC-32 | PASS | Resolver test row. |
| AC-33 | PASS | Resolver test row; previous probe second run. |
| AC-34 | PASS | Resolver test row. |
| AC-35 | PASS | Resolver test row. |
| AC-36 | PASS | Resolver test row. |
| AC-37 | PASS | Tool-definition test. |
| AC-38 | PASS | Handler test rows. |
| AC-39 | PASS | Handler test rows. |
| AC-40 | PASS | `REPO_AUTOMATION_TOOLS` diff; pin `toHaveLength(53)`. |
| AC-41 | PASS | `EXPECTED_REPO_AUTOMATION_TOOL_NAMES` diff. |
| AC-42 | PASS | `package.json` diff. |
| AC-43 | PASS | Command registration test rows. |
| AC-44 | PASS | Command registration test row. |
| AC-45 | PASS | `mcp-servers.json` and `.codex/config.toml` diffs. |
| AC-46 | PASS | Adapter skill diff in both copies. |
| AC-47 | PASS | Orchestrate skill paragraph; wiring test. |
| AC-48 | PASS | Parallel-orchestrate step (b) text; wiring test. |
| AC-49 | PASS | Cleanup skill step 3 paragraph at head, now including the empty cherry-pick handling; wiring test (10 passed, with the two new pins) and SkillText Pester suite (12 passed) in the light task check; reviewer selection re-run 290 Jest tests, 0 failures. Real-git probes confirm the `--skip` and `--abort` paths. |
| AC-50 | PASS | Agent `tools:` diff. |
| AC-51 | PASS | Both cleanup skill copies share blob `15ad37a1afebef0518c513c1fa38a62f43788225`; push-down resource contract pytest 14 passed. |
| AC-52 | PASS | Brief bullet in four copies. |
| AC-53 | PASS | Both epic surfaces unchanged against the merge base (the remediation commit does not touch them). |
| AC-54 | PASS | `Invoke-HarnessGeneration.ps1 -Check` reports no drift after the remediation (light task check). |
| AC-55 | PASS | 11 entries at 85 / 75; reviewer lcov parse at head meets each. |
| AC-56 | PASS | No added `.py` or `.ps1`; no run-time `vscode` import in library and handler modules. |
| AC-57 | PASS | No temporary file API in new tests; parallel launcher runs. |
| AC-58 | PASS | Largest covered file 692 (`jest.config.cjs`); the edited wiring test is 430. |
| AC-59 | PASS | Final QC clean pass; the light task check passes Prettier, ESLint, `tsc`, and the three test selections for the remediation change. |
| AC-60 | PASS | Pull request #1258 description carries the release-lag sentence (re-read at head `d9e66cd4f`). |
| AC-61 | PASS | Union test rows. |
| AC-62 | PASS | Union test rows. |
| AC-63 | PASS | Resolver test row; previous probe case 5. |
| AC-64 | PASS | Resolver test row. |
| AC-65 | PASS | Manifest test; `package.json` diff. |
| AC-66 | PASS | Manifest test; `package.json` diff. |
| AC-67 | PASS | Manifest test. |
| AC-68 | PASS | Tracker test rows. |
| AC-69 | PASS | Adapter test rows. |
| AC-70 | PASS | Command-target test rows. |
| AC-71 | PASS | Command registration test rows. |
| AC-72 | PASS | Three entries in `jest.additive-index-coverage.json`; 100% / 100% each at head. |
| AC-73 | PASS | `src/extension.ts` and `test/extension-test-harness.ts` unchanged; the extension test jobs at head `d9e66cd4f` passed on ubuntu-latest (runs 46235188562, 46235188515, 46235188517) and windows-latest (runs 46235188515, 46235188517). |
| AC-74 | PASS | README and CHANGELOG diffs. |

### user-story.md

| Criterion (mapped spec ACs) | Status | Evidence |
|---|---|---|
| Two-branch append union (AC-1, AC-30) | PASS | As above. |
| Gap placement (AC-2 to AC-4) | PASS | As above. |
| Base absent (AC-5) | PASS | As above. |
| Same-target dedup (AC-6, AC-7) | PASS | As above. |
| Deleted or edited base line refused (AC-8, AC-9, AC-29) | PASS | As above. |
| Other refusal reasons (AC-10, AC-11, AC-14, AC-26 to AC-28) | PASS | As above. |
| CRLF and BOM preserved (AC-12, AC-13) | PASS | As above. |
| Non-matching paths untouched (AC-25) | PASS | As above. |
| Operation reported, deterministic order (AC-20, AC-32) | PASS | As above. |
| Stage without commit, idempotent (AC-30, AC-33) | PASS | As above. |
| JSON shape (AC-34, AC-35) | PASS | As above. |
| Glob configuration (AC-22 to AC-24) | PASS | As above. |
| Clarified dedup rules (AC-61, AC-62) | PASS | As above. |
| Top-level configuration (AC-63, AC-64) | PASS | As above. |
| MCP tool (AC-37 to AC-41) | PASS | As above. |
| Wiring of three skills (AC-47 to AC-50) | PASS | As above; the F1 defect against US-3 is closed by `d9e66cd4f` and verified by real-git probes. |
| Mirrors and generation (AC-51, AC-52, AC-54) | PASS | As above. |
| Codex exposure (AC-45, AC-46) | PASS | As above. |
| Epic surfaces unchanged (AC-53) | PASS | As above. |
| VS Code command (AC-42 to AC-44) | PASS | As above. |
| Source Control placements (AC-65 to AC-67) | PASS | As above. |
| Title-bar key transitions (AC-68, AC-69) | PASS | As above. |
| Menu invocation target (AC-70, AC-71) | PASS | As above. |
| Coverage, unchanged entry point, docs (AC-72 to AC-74) | PASS | As above. |
| Quality (AC-55 to AC-59) | PASS | As above. |
| Release sentence in the pull request (AC-60) | PASS | As above. |

### Owner directives

| Directive | Status | Evidence |
|---|---|---|
| OD-1248-1 | PASS | One resolver for additive index conflicts, run as its own MCP call from the three conflict steps; the cleanup pass now also completes the cherry-pick when the union adds nothing. |
| OD-1248-2 | PASS | All production code is TypeScript; command `drmCopilotExtension.resolveAdditiveIndexConflicts` declared and registered. |
| OD-1248-3 | PASS | `scm/resourceGroup/context` (`scmProvider == git && scmResourceGroup == merge`) and `scm/title` (`scmProvider == git && drmCopilot.additiveIndexConflictsPresent`) run the same command; Command Palette title exactly `drm-copilot: Resolve Additive Index Conflicts`. |

## Summary

All 74 spec criteria and all 26 user-story criteria evaluate PASS at head `d9e66cd4f`. The single blocking finding of the previous review (F1, empty cherry-pick in the cleanup-merged-worktrees additive index pass) is closed. The reviewer ran the remediated sequence against real scratch repositories: the empty-union outcome now completes through `--skip`, and the next cherry-pick succeeds. Any other `--continue` failure aborts with a clean tree. No blocking finding remains.

The Definition-of-Done item "Behavior matches acceptance criteria on `ubuntu-latest` and `windows-latest` CI" lies outside the AC section and was checked in the remediation commit. At review time the extension jobs had passed on both operating systems at head `d9e66cd4f`, and 12 other checks were still pending. The orchestrator's S9 CI green gate confirms the remaining checks.

### Acceptance Criteria Status
- Source: `.dev/active/1248-additive-memory-index-conflict-resolver/spec.md`, `.dev/active/1248-additive-memory-index-conflict-resolver/user-story.md`
- Total AC items: 100 (74 in `spec.md`, 26 in `user-story.md`)
- Checked off (delivered): 100
- Remaining (unchecked): 0
- Items remaining: none

## Acceptance Criteria Check-off

- No criterion was newly checked off by this review; all 100 were checked before it.
- No criterion was unchecked by this review.
