# Feature Audit: push-down-privacy-leaks (#1270)

**Audit Date:** 2026-12-04
**Feature Folder:** `.dev/active/1270-push-down-privacy-leaks`
**Base Branch:** `main`
**Head Branch:** `bug/push-down-privacy-leaks-1270`
**Work Mode:** `full-bug`
**Audit Type:** Initial acceptance review

---

## Scope and Baseline

- **Base branch:** `main` (commit `fe64e5d91cbd607ea7a3610a8a7486f61946447a`; `origin/main` has not moved since the branch point)
- **Head branch/commit:** `bug/push-down-privacy-leaks-1270` (commit `b959cefa5abcc175be2071725b1637f7ba6594a5`)
- **Merge base:** `fe64e5d91cbd607ea7a3610a8a7486f61946447a`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt` (Head SHA equals the reviewed head)
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt`
  - Feature evidence: `.dev/active/1270-push-down-privacy-leaks/evidence/` (baseline, other, qa-gates)
  - Additional evidence: reviewer re-runs of the generator `-Check`, the evidence-location validator, a privacy scan of added lines, byte comparisons of mirrors, pinned-hash recomputation, and one root Jest coverage run
- **Feature folder used:** `.dev/active/1270-push-down-privacy-leaks`
- **Requirements source:** `spec.md` only
- **Work mode resolution note:** `issue.md` carries `- Work Mode: full-bug`, so `spec.md` is the only acceptance-criteria source.
- **Scope note:** the full branch diff against the merge base; no caller narrowing was detected. AC-31 and AC-38 are CI-dependent and are evaluated as pending-CI.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `.dev/active/1270-push-down-privacy-leaks/spec.md` — only source (39 checkbox items under `## Acceptance Criteria`)

### Acceptance criteria

The verbatim text of each criterion is in `spec.md`; the labels below are faithful abbreviations.

1. AC-1: neither settings copy contains `permissions.additionalDirectories`.
2. AC-2: the parity matrix has no `claude:permission:additionalDirectories` entry and reports no orphan or missing entry.
3. AC-3: both `cleanup-merged-worktrees` copies use the two `<repo-root>/.claude/worktrees/agent-...` placeholder values.
4. AC-4: the four `TestCadenceDiagnostic.psm1` copies hold no PD3 match; behavior unchanged.
5. AC-5: payload files with a home path: 4 before, 0 after.
6. AC-6: the listed tests and fixtures contain only synthetic names, addresses, and authors; consuming suites pass unchanged in assertions.
7. AC-7: the follow-up record names `testResults.xml` and `virtual/` with tracking status; neither path modified.
8. AC-8: TypeScript `new_potential_bug_entry` default author `repository owner`; no `git config` and no `USERNAME` read.
9. AC-9: both `new-potential-entry.ps1` copies default to `repository owner` without invoking git; copies equal.
10. AC-10: the Python bug-entry script writes `repository owner` with no `git config` lookup.
11. AC-11: both MCP tool schemas in both definition files declare an optional string `author`; `additionalProperties: false` kept.
12. AC-12: a padded override is trimmed and written through the handler, contract, service call, and VS Code path.
13. AC-13: empty, whitespace-only, CR/LF, or angle-bracket overrides are rejected by the MCP parser and the PowerShell script; no file created; value not echoed.
14. AC-14: `-Author <value>` is passed only for an override; default argv byte-identical.
15. AC-15: `renderPushDownSummary` writes `repo_root` `"<bundle-root>"` and `destination_root` `"."`, key set unchanged.
16. AC-16: `exclusionReportPayload` writes `manifest_path` equal to `EXCLUSION_MANIFEST_RELATIVE_PATH`.
17. AC-17: records written for each publisher hold no absolute path; the in-memory summary keeps absolute roots.
18. AC-18: the four `atomic-plan-contract` copies resolve templates only through `resolve_policy_audit_template_asset` with the three selectors and record selector names.
19. AC-19: `atomic-executor` lists `mcp__drm-copilot__resolve_policy_audit_template_asset`, generated from its source.
20. AC-20: the four `execution-environment` briefs name the tool in the `atomic-executor` bullet; brief suites pass.
21. AC-21: the four skills, the generated rule, and bundle copies state the configured value as the single authority; no fixed default.
22. AC-22: the `epic-plan` kickoff line ends with `model_budget.fable_policy: <value>.`; preparation-mode classification unchanged.
23. AC-23: epic and parallel surfaces state that every child prompt carries the resolved marker line.
24. AC-24: `PINNED_FROZEN_SURFACE_HASHES` holds the two refreshed hashes; no other pin changes.
25. AC-25: the pattern file has `schema_version` 1, PD1 to PD5, and one PD4 `noreply` allow rule.
26. AC-26: `Find-PushDownPrivacyFinding` returns the expected ids for every corpus vector.
27. AC-27: `findPrivacyFindings` matches the PowerShell scanner on every vector; constants equal the config file.
28. AC-28: `applyPushDownPlan` throws before any write for each publisher; message lists path and id without matched text.
29. AC-29: PD5 uses the injected provider; empty, unset, or throwing provider skips PD5.
30. AC-30: the guard over the real text of the five payload roots reports zero findings.
31. AC-31: the repository gate runs in the existing PowerShell QC shards with no workflow change and no `git config` read (CI-dependent).
32. AC-32: the guard has a per-file `coverageThreshold` entry; both new production modules meet the thresholds.
33. AC-33: `orchestrate` and its bundle copy contain the one-root-file subsection; no hook or gate file changes.
34. AC-34: `cleanup-merged-worktrees` and its bundle copy state the cleanup-manifest route for unrecorded worktrees.
35. AC-35: the 8(b) deferral record states the decision and its four reasons.
36. AC-36: generator `-Check`, Codex variant `--check`, and `HarnessGeneration.RepoGate.Tests.ps1` pass.
37. AC-37: the six bundle contract tests pass.
38. AC-38: the full seven-stage toolchain passes in one clean pass with no changed-line coverage regression (CI-dependent for stage 7).
39. AC-39: no added or changed file contains a real name, personal email, or home path; evidence records relative paths only.

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | AC-1 settings key absent | PASS | Both settings files byte-equal; `additionalDirectories` count 0 in each; RepoGate `.claude/settings.json permissions` cases passed in the final Pester run | `cmp` of the two settings files; `grep -c additionalDirectories` | Contract test passed in final pytest |
| 2 | AC-2 parity matrix entry removed | PASS | Diff removes the 15-line entry; `HarnessParityMatrix.RepoGate.Tests.ps1` inside the final Pester run, 0 failures | `git diff` of `config/harness-parity-matrix.json` | |
| 3 | AC-3 placeholder worktree paths | PASS | Lines 528 and 538 hold the two placeholder values; bundle copy byte-equal; wording suite passed | `grep -n worktree_path` on the skill | |
| 4 | AC-4 TestCadenceDiagnostic PD3-free | PASS | Comment-only change in four copies; copies byte-equal to their bundles; line coverage 98.21% unchanged; RepoGate zero findings | `cmp` of copies | Behavior suite passed in final Pester |
| 5 | AC-5 payload home-path files 4 to 0 | PASS | `privacy-inventory-baseline.2026-12-04T02-52.md` lists 4 relative paths; RepoGate zero PD1 to PD4 findings at the head; Jest real-payload test passed | `PushDownPrivacy.RepoGate.Tests.ps1` | |
| 6 | AC-6 synthetic values in tests and fixtures | PASS | Reviewer scan: configured git user name 0 matches over all added lines; account segments in the listed files are `example`; consuming suites passed in the final runs and task checks | Case-insensitive fixed-string search of added lines (value not recorded) | Assertions changed only in replaced literals |
| 7 | AC-7 follow-up record | PASS | `follow-up-tracked-artifacts.md` present with tracking status (1 and 16 paths); `testResults.xml` and `virtual/` absent from `git diff --name-only` | `git diff --name-only fe64e5d91..HEAD` | |
| 8 | AC-8 TypeScript default author, no git | PASS | `resolveAuthor` returns `DEFAULT_AUTHOR`; service-call test asserts `recordedArgs` equals an empty array | Code read; final Jest | |
| 9 | AC-9 PowerShell default author, no git | PASS | `Get-AuthorName` returns `repository owner` without lookups; AST test asserts no `git` command; template copies byte-equal; CopyParity suite passed | `cmp` of the two copies | AST check instead of a git mock, per the mocking rule |
| 10 | AC-10 Python default author | PASS | `get_author()` returns the constant; `default_git_config_lookup` removed; test passed | final pytest | |
| 11 | AC-11 MCP schemas optional author | PASS | Both definition files add `author: { type: "string" }` to both tools; `required` and `additionalProperties: false` unchanged; tests passed | Code read | |
| 12 | AC-12 trimmed override end to end | PASS | `validateAuthorOverride` trims; handler, contract, service, service call, and VS Code invocation forward `author`; dispatch and in-process tests passed | Code read; final Jest | |
| 13 | AC-13 invalid override rejected | PASS | TypeScript and PowerShell reject the four classes with rule-only messages; EntryGuards asserts no `Copy-Item`, `Set-Content`, or `New-Item` call and no echo | Code read; final Jest and Pester | |
| 14 | AC-14 argv only with override | PASS | `newPotentialEntry` appends `-Author` only when `input.author` is defined; workflow-commands test passed | Code read | |
| 15 | AC-15 record placeholders | PASS | `renderPushDownSummary` writes the constant and `"."`; key set unchanged | Code read; final Jest | |
| 16 | AC-16 relative manifest path | PASS | `manifest_path: EXCLUSION_MANIFEST_RELATIVE_PATH` | Code read | |
| 17 | AC-17 per-publisher records relative | PASS | Tests in harness, claude, codex, and copilot-engine suites scan written records with the guard patterns and compare roots; final Jest passed | Code read of test additions | |
| 18 | AC-18 plan contract template route | PASS | Four copies byte-equal in pairs; the sentence names the tool and three selectors and no longer names the repository folder as read location; preflight-contract literal updated | `cmp`; diff read | |
| 19 | AC-19 executor tool list | PASS | `atomic-executor.json` source change; generated `.claude/agents/atomic-executor.md` lists the tool; generator `-Check` no drift | Reviewer `Invoke-HarnessGeneration.ps1 -Check` | |
| 20 | AC-20 brief tool route | PASS | Four brief copies byte-equal; bullet names the tool; brief suites passed in final Pester and pytest | `cmp` | |
| 21 | AC-21 single-authority wording | PASS | Reviewer search for the forbidden default phrasings outside `.dev`: matches only in the wording test's forbidden list; wording suite passed | Grep over the head | |
| 22 | AC-22 epic-plan kickoff marker | PASS | Kickoff line ends with `model_budget.fable_policy: <value>.` via `epic-plan.substitutions.json`; preparation-mode suites passed | Diff read | |
| 23 | AC-23 child prompt marker | PASS | Epic skill `## Model Selection`, epic-orchestrator `## Delegation Model`, parallel skills carry the sentence | Diff read | |
| 24 | AC-24 pinned hashes | PASS | Reviewer SHA-256 of the two files equals the two new pins; diff changes only those two values | `sha256sum` of both files | |
| 25 | AC-25 pattern file | PASS | `schema_version` 1, PD1 to PD5 with specified kinds, one `noreply` allow rule; schema test and Jest pin passed | File read | |
| 26 | AC-26 PowerShell corpus | PASS | 21 vectors including each separator form, lower-case paths, placeholders, noreply local part and domain, empty name | Test read; final Pester | |
| 27 | AC-27 TypeScript corpus parity | PASS | Jest iterates the same corpus with identical expected ids; constants pinned to the config | Test read; final Jest | |
| 28 | AC-28 throw before any write | PASS | Guard call precedes `WriteIfChangedFileSystem`; tests assert `writtenPaths` length unchanged, no destination file, no manifest, message without matched text | Code and test read | |
| 29 | AC-29 PD5 provider | PASS | Provider value fails; empty, unset, throwing provider skip; apply-level provider-throw case writes the payload | Test read | |
| 30 | AC-30 real payload zero findings | PASS | Jest test over the five roots through `ReadThroughPushDownFileSystem`; reviewer count of the configured user name over the roots: 0 | Test read | |
| 31 | AC-31 gate in existing shards, no workflow change | UNVERIFIED | Local parts verified: no `.github/workflows` path in the diff; the gate file has no `git config` call; gate passed in the final local Pester run | `git diff --name-only fe64e5d91..HEAD -- .github/workflows` (empty) | Pending-CI; checked off by the orchestrator at S9 |
| 32 | AC-32 threshold entry and module coverage | PASS | Entry in `jest.push-down-coverage.json`, spread into `coverageThreshold` of `jest.config.cjs`; guard 100% lines, 93.93% branches; scanner 100% lines | final Jest and Pester; reviewer root report | Placement recorded in the plan |
| 33 | AC-33 one-root-file subsection | PASS | Subsection at line 473 with the five steps; bundle byte-equal; no `.claude/hooks` or `.codex/hooks` path in the diff | `git diff --name-only` filtered to hook folders (empty) | |
| 34 | AC-34 cleanup-manifest sentence | PASS | Sentence added at line 489; both removal gates read `cleanup-worktrees-manifest.json`; SkillText suite passed | Grep of the hooks | |
| 35 | AC-35 8(b) deferral record | PASS | Record states the decision and the four reasons plus revisit conditions | File read | |
| 36 | AC-36 generators and repo gate | PASS | Reviewer `-Check`: no drift; Codex `--check` exit 0 and RepoGate pass recorded in `privacy-review.2026-12-04T05-28.md` | Reviewer re-run | |
| 37 | AC-37 bundle contract tests | PASS | Five pytest contract files and the Jest manifest-completeness test passed in the final runs | final pytest and Jest | |
| 38 | AC-38 full toolchain clean pass | UNVERIFIED | Local stages 1 to 6 clean in all three languages; no changed-line regression; one location-induced baseline Jest failure; stage 7 runs in CI | Final-QC artifacts | Pending-CI; checked off by the orchestrator at S9 |
| 39 | AC-39 no personal data in the branch | PASS | Reviewer scan of 4762 added lines: PD1 to PD3 matches carry `example` or the hosted-runner and synthetic test accounts in the research artifact; PD4 matches all `example.invalid` or noreply; configured git user name, its tokens, git email, and local home-account segment: 0 each; no untracked file | Reviewer privacy script (values read at run time, not recorded) | |

---

## Summary

**Overall Feature Readiness:** PASS

**Criteria summary:**
- **PASS:** 37 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 2 criteria (AC-31 and AC-38, pending-CI)
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. None. AC-31 and AC-38 depend only on the PR CI run and are not blocking.

**Recommended follow-up verification steps:**

1. Open the pull request, confirm the PowerShell QC shards run `PushDownPrivacy.RepoGate.Tests.ps1` and the full CI is green at the head, then check off AC-31 and AC-38 at S9.
2. Confirm in CI that `orchestration-handoff-materializer-production.test.ts` passes, which proves the local failure is location-induced.

---

## Acceptance Criteria Check-off

Per the acceptance-criteria tracking rules:
- Criteria evaluated as **PASS** may be checked off in the authoritative source file(s) if they are represented as markdown checkboxes and are not already checked.
- Criteria evaluated as **PARTIAL**, **FAIL**, or **UNVERIFIED** must remain unchecked.

### AC Status Summary

- Source: `.dev/active/1270-push-down-privacy-leaks/spec.md`
- Total AC items: 39
- Checked off (delivered): 37
- Remaining (unchecked): 2
- Items remaining: AC-31 (repository gate in the existing PowerShell QC shards, pending CI) and AC-38 (full seven-stage toolchain clean pass, pending CI).

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `.dev/active/1270-push-down-privacy-leaks/spec.md` | 39 | 37 | 2 | Checkbox-backed |

No source-file checkbox change was made by this review: the 37 PASS items were already checked by the executor, and the two pending-CI items stay unchecked for the orchestrator at S9.
