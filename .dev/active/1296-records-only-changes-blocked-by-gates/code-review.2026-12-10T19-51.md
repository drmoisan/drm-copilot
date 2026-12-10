# Code Review: records-only changes blocked by gates (#1296)

- Base: `origin/main` at merge base `4e7371dab7f2d80679d39648acda0c3d49e981bf`
- Head: `c622404267e2a65a3b315f648962cf474dfa3b02` (PR #1300)
- Reviewer: feature-review agent, 2026-12-10 (UTC)
- Sources: `git diff 4e7371dab..HEAD`, `artifacts/pr_context.summary.txt` and `artifacts/pr_context.appendix.txt` (generated at the head), spec.md, plan.2026-12-10T10-42.md, the feature evidence, a reviewer Pester run, and in-process probes

## Executive Summary

The change is additive and narrowly scoped. A pure classifier defines the record classes R1 to R5 and the finished-folder proof; the gate legs gather git facts through bounded, injectable readers and admit a call only when every entry of the computed change is a record. The legs sit after the existing legs, never throw, and decline when a checkpoint file exists at the resolved root. The `--admin` rejection removes an admission and adds none. No blocking code defect was found. Four non-blocking observations follow.

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocking (awaiting_ci) | PR #1300 CI | poshqc shards, Linux hook suites, Python jobs | F1: repository-wide PowerShell coverage and the full Pester and pytest suites at the head come only from CI, which was pending. Final QA ran targeted under OD-4. | Wait for the CI full run at the head; no code change. | Recorded owner waiver; not a defect. | final-pester.2026-12-10T19-30.md; `gh pr checks 1300` |
| Minor | `.agents/skills/feature-promotion-lifecycle/SKILL.md` (and generated copies) | `## Committing Promotion Records`, first paragraph | CR-1: the admitted set lists R1 to R4 but omits R5 (`.md` files under `.dev/research/` or `docs/research/`, add or modify), which the classifier admits. | Optional: add R5 to the list. | Documentation completeness; behavior is spec-conformant. | hook-records-only-context.ps1 line 129 |
| Minor | `.claude/skills/orchestrate/SKILL.md` (and twins) | `## Review Verdict Status`, item 5 | CR-2: RecordsPr is still described as "only `.dev/` records (not templates) and `.claude/agent-memory/` paths". After the delegation, RecordsPr admits only the lexical classes R1 to R5, so `.dev/backlog.md`, `.dev/epics/**`, and non-listed extensions under feature folders are now refused. | Optional: describe RecordsPr as the R1 to R5 lexical classes. | Narrowing is spec-intended (spec `#### Data flow`, Review verdict); the text is less precise than the code. | ReviewVerdictEligibility.psm1 `Test-ReviewVerdictRecordsPrPath` |
| Minor | `.claude/lib/review-verdict/ReviewVerdictEligibility.psm1` | `$script:PromotionBranchPattern` | CR-3: PromotionPr still requires a `feature/` or `bug/` branch ending in a number, while the records route recommends `records/<yyyy-MM-dd>-<slug>`. A records-route promotion PR is therefore not PromotionPr-eligible. | Optional follow-up within this item or later: decide whether PromotionPr should accept `records/` branches. | Not a gate for merge: the `main` ruleset requires only `CI Required Gate`, and no workflow reads `review/verdict`. The spec keeps branch and base rules unchanged. | `gh api repos/.../rules/branches/main`; spec line 255 |
| Info | `.dev/active/1296-.../evidence/qa-gates/self-review.2026-12-10T19-36.md` | line 103 | CR-4: states the plain-path check rejects control-character paths; `Test-RecordsOnlyPlainPath` does not test control characters. | None required; evidence is append-only. | A control character cannot move a path out of its class prefix, so the check is not needed for safety. | hook-records-only-context.ps1 lines 67-72 |
| Info | `.claude/hooks/hook-records-only-context.ps1` | R2 rule in `Get-RecordsOnlyChangeDecision` | A new folder (R2) is not checked against open live checkpoints; only follow-ups (R3) are. A checkpoint-free worktree can add `.md` files to a folder that another live run is creating and has not merged. | None required. | Matches spec D-1296-5 and D-1296-8; records only, no code path. | lines 320-324 |

## Implementation Audit

### Python implementation audit (if applicable)

#### What changed well

No Python file changed. The push-down contract and manifest tests run unchanged and pass.

#### Typing and API notes

Not applicable.

#### Error handling and logging

Not applicable.

### TypeScript implementation audit (if applicable)

#### What changed well

No TypeScript file changed.

#### Type safety and maintainability

Not applicable.

#### Error handling and logging

Not applicable.

### PowerShell implementation audit (if applicable)

#### What changed well

- `hook-records-only-context.ps1` is pure: every git fact, listing, and checkpoint text arrives as an argument or a scriptblock. Plain-path validation rejects backslashes, glob characters, empty, `.`, and `..` segments, leading `/`, and drive letters before any class test. Comparisons are ordinal and case-sensitive.
- The preimplementation leg combines a lexical prefilter (only `git [-C <abs>] add|commit` segments whose named paths lie under record roots) with the existing `Get-EpicFanInAllowance` shape model, then judges the real entry set from the staged index and one operand expansion. Directory operands are therefore safe: each expanded file is classified with its status.
- Path-limited commits judge only the operands' entries, which matches git's `--only` semantics; pathless commits judge the whole staged index; an add judges the whole index plus the expansion.
- The model-routing leg requires exactly one `branch:` line, `base: main`, HEAD equal to the label, no checkpoint, and a records-only `origin/main...HEAD` diff.
- Review-verdict now has one records definition (the shared classifier); the old `$script:PotentialRoot`, `$script:TemplateRoot`, and `$script:ActiveFolderPattern` definitions are removed.

#### API and safety notes

- Reviewer probe (23 cases, in process, seamed readers) of `Get-OrchestrationRecordsOnlyResult`: admitted only records-only adds and commits (directory operand, pathless `-m`, path-limited with a non-record entry staged outside the operands, `--trailer` plus `-F` with `--`, memory path, receipt Write over a records-only diff). Declined: non-`.md` intake, `-f`, `-a`, `--amend`, `--no-verify`, pathspec without `--`, `$(...)` in the message, `git -c ...`, relative `-C`, chains with `rm` or `push`, `potential/template.md`, a checkpoint present, a pathless commit over a staged code file, a receipt over a mixed diff, and a receipt outside `artifacts/`.
- Multi-worktree chains (`git -C A add ... && git -C B commit ...`) are decided by the existing target resolver, which returns Ambiguous and denies before the leg runs.
- `--admin` check in M1 uses case-insensitive `-eq` and `--admin=` prefix; M1 already requires a single segment, so a chained merge cannot hide the flag in a second segment.

#### Error handling and logging

Each leg wraps its body in try/catch and returns a decline (`FOLDER_UNRESOLVED` or `STAGED_INDEX_UNREADABLE`, or an empty suffix before the prefilter); reader exceptions are mapped per spec. Dot-sources are guarded with `Add-HookDependencyFailure`; the module-scope dot-source in ReviewVerdictEligibility.psm1 stops the import on failure under `$ErrorActionPreference = 'Stop'`.

### C# implementation audit (if applicable)

#### What changed well

No C# file changed.

#### Type safety and API notes

Not applicable.

#### Error handling and logging

Not applicable.

## Test Quality Audit

### Reviewed test and QA artifacts

- evidence/regression-testing/fail-before.2026-12-10T17-23.md (nine rows failing before the fix) and pass-after.2026-12-10T19-02.md (the same nine rows passing)
- evidence/qa-gates/phase-gate.P1 to P4, final-static-powershell, final-pester, final-pytest, coverage-comparison, self-review
- Reviewer Pester run over 13 suites: 569 tests, 0 failures, 0 errors
- Diffs of the eleven existing suites: one not-applicable mock line each, no expected-text edit

### Quality assessment prompts

- Discrimination: the fail-before rows were run against the pre-fix code and failed for the stated reason; the reviewer's probe independently confirmed the deny side for each command class.
- The existing suites mock the new legs out; that keeps their expected texts unchanged and avoids real git processes. Real interaction of the legs with the gates is covered by the gate-level rows in the RecordsLeg suites.
- The parity suites pin four-copy identity, manifest listings, and the 500-line Codex bound.

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No non-record path newly admitted | PASS | Every admitted entry must pass `Get-RecordsOnlyPathClass` with an allowed status; probe cases with code, template, and non-`.md` intake paths declined |
| No checkpoint-present case newly admitted | PASS | Preimplementation leg returns not-applicable when the checkpoint reader returns text (including an empty file) or the path is blank; model-routing leg runs only when the gate found no checkpoint and re-checks the file (`CHECKPOINT_PRESENT`) |
| No `--admin` merge newly admitted | PASS | The change only adds a refusal in M1; the shape check and other legs are unchanged |
| Unmodelled git options declined | PASS | `Get-EpicFanInShapeDetail` accepts only `-m`, `--message`, `-F`, `--file`, `--trailer` with values and `--`-separated operands |
| Existing leg order and suffix order unchanged | PASS | Records leg inserted after bookkeeping; release-receipt suffix still precedes the #1201 suffix; `release-pull-request.Parity.Tests.ps1` passes in the union run |
| No Python invocation, no network call | PASS | Reviewer search; git calls only through `Invoke-DocsOnlyGitExe` defaults |

## Research Log

- Read `Resolve-OrchestrationGateTarget`, `Get-EpicFanInAllowance`, and `Get-EpicFanInShapeDetail` to confirm how the leg's command model and root resolution behave for chains and options.
- Ran `git ls-files -z -t --others --exclude-standard --modified --deleted` in a scratch repository to confirm the tag letters the parser maps.
- Confirmed live item checkpoints use the key `feature-folder` and the parallel checkpoint uses `feature_folder`, matching `Test-RecordsOnlyFolderOpen`.
- Confirmed the `main` ruleset requires only `CI Required Gate`.

## Verdict

AWAITING_CI. No code defect; F1 closes when the full CI suites pass at the head. CR-1 to CR-3 are optional.
