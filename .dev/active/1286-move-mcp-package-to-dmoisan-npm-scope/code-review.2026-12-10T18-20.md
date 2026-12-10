# Code Review: move the MCP package to the @dmoisan npm scope (#1286)

- Base: `origin/main` at merge base `aeaae31df95f9bc2d728f4801a7fda9184dbe2b1`
- Head: `c5324504eedd62c35589d899dd492f4b4667ece0` (PR #1297)
- Reviewer: feature-review agent, 2026-12-10 (UTC)
- Sources: `artifacts/pr_context.summary.txt` and `artifacts/pr_context.appendix.txt` (generated 18:02:41 UTC at the reviewed head), the branch diff, and the feature folder evidence

## Executive Summary

The code change is a set of literal package-name edits plus one validation extension. The literal edits are complete: no live file names `@danmoisan/drm-harness-mcp`, the generated MCP configurations match the generator, and the release scripts, workflows, tests, and the push-down legacy-name table agree on `@dmoisan/drm-harness-mcp`. The new rule M7 and the scope-move step of M2 in `ProductRename.Mapping.psm1` are compact, ordinal, and fully covered (221 of 221 lines), and a mapping without `scope_moves` validates as before.

The new Pester gate `OwnerRunbookStartHere.Tests.ps1` meets the spec: it extracts each `Start here` section, compares the normalized text, checks the first-section position, resolves the release runbook at the active or completed path, and covers the helper cases in memory. The reviewer confirmed the two sections are identical.

The reviewer's end-to-end reading of both runbooks in the `Start here` order (AC-22) found three conflicts in the release runbook, CR-1 to CR-3. Each is a one-sentence correction. The rename runbook has no blocking conflict; four non-blocking observations are listed.

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Major | `.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md` | `### Owner step 3`, item 6 | CR-1: "Tell the agent that step 3 is done. The agent then starts step 5." The `Start here` table starts row 4 (steps 5-9) only when row 3 (steps 3-4) is complete, and `Order and timing` says steps 3 and 4 are done before the agent starts step 5. Read in order, owner step 3 sends the agent to step 5 before step 4 is done. | Change the sentence so the agent starts step 5 after both step 3 and step 4 are reported done, for example "The agent starts step 5 after you also report step 4 done." Keep the 2-day sentence. | AC-22 requires that no instruction contradicts another instruction or the `Start here` table. | Reviewer reading; release runbook lines 16-17, 146, 236 |
| Major | `.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md` | Ordered procedure step 4, `Fallback` bullet | CR-2: "the owner performs a manual first publish of the packaged extension with an interactive publisher login, then creates the policy before the next release." `### Owner step 4` creates the policy in items 3 to 5 before the release and uses the manual upload only when the step 6 publish job fails; it ends with "Later releases use the policy." The two texts give opposite orders for creating the policy. | Rewrite the fallback to match owner step 4: the policy is created first; if the step 6 extension publish fails with an authorization error, the owner uploads the packaged extension manually, and later releases use the existing policy. | AC-22; a first-time operator would not know whether to create the policy before or after the manual upload. | Release runbook lines 97-102, 240-266 |
| Major | `.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md` | `### Owner step 2`, item 6 | CR-3: "`--tag bootstrap` labels the version so that it is not offered as the normal version." The status paragraph, ordered step 2 `Check`, item 7, and H5 all state that `latest` also points to `2.0.5-bootstrap.0`, so the placeholder is the version `npx` and `npm install` use until step 6. | Correct the sentence to state what happened: `--tag bootstrap` adds the `bootstrap` label, and because this was the first publish npm also set `latest` to the placeholder (see item 7). | AC-22; the record of a completed step must not contradict its own recorded registry state. AC-9 already replaced the analogous claim in ordered step 2. | Release runbook lines 87-91, 162-164, 205, 212 |
| Minor | `docs/drm-harness-rename-runbook.md` | Stage 2 step 1, Redirects bullet | The placeholder `<pack>` in `drmoisan/drm-copilot/.github/workflows/harness-<pack>.yml` is not in `## Placeholder Legend`. | Add `<pack>` to the legend or describe the file as "a `harness-*.yml` reusable workflow". | The legend otherwise defines every placeholder for a first-time operator. | Rename runbook lines 54-64, 144 |
| Minor | `docs/drm-harness-rename-runbook.md` | `## Ordering Table`, Stage 5 row | The Stage 5 precondition is "Stage 3 Verify passed", while row 8 of `Start here` says Stages 3-5 run in stage order and `## Purpose and Audience` says to complete the Verify of a stage before the next stage. The text predates this branch; the branch re-labelled the row "Row 8". | Change the precondition to "Row 8: Stage 4 Verify passed." | A precondition that is weaker than the stated order is not a contradiction of an action, so it is not blocking; the `Start here` rule decides it. | Rename runbook lines 21, 50, 77; base text line 43 |
| Minor | `docs/drm-harness-rename-runbook.md` | Stage 2 steps 7 and 8 | Step 7 (the owner approves the tag push) is listed before step 8, in which the agent runs release steps 5 to 7 and asks for that approval during step 6. | Optional: merge step 7 into step 8 or say "during step 8". | Readability for a first-time operator; the order of actions is correct. | Rename runbook lines 156-157 |
| Info | `.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md` | `## Token-scope findings`, `VSCE_PAT` row | Deleting `VSCE_PAT` "after the first OIDC publish succeeds" has no row in the `Start here` table. | Optional: name the release step after which it is done (step 7). | Not a conflict; the timing is stated by a condition. | Release runbook line 68 |
| Info | `scripts/product-rename/ProductRename.Mapping.psm1` | `ConvertFrom-ProductRenameScopeMove` | M7 validates shape, prefix pattern, uniqueness, and from-not-equal-to; M2 applies the first matching move only. With one declared move this is sufficient; overlapping prefixes (for example `@a/` and a longer `@a/`-prefixed scope) cannot occur because each value ends at the first `/`. | None. | Confirms the design is closed against ambiguous matches. | Diff of the module; 149 Mapping tests pass |
| Info | `tests/scripts/docs/OwnerRunbookStartHere.Tests.ps1` | whole file | The test lies under `tests/scripts/` (a PoshQC scan folder), contains no rename-mapping `from` token (guard exit 0), and uses no temporary file. | None. | Meets AC-16 placement and guard constraints. | Reviewer selection run: 12 of 12 pass; guard exit 0 |

## Implementation Audit

### Python implementation audit (if applicable)

#### What changed well

One literal in `tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py` changes to the new package name; no Python production file changed.

#### Typing and API notes

None. Pyright reports 0 errors.

#### Error handling and logging

Not affected.

### TypeScript implementation audit (if applicable)

#### What changed well

`LEGACY_NAME_TOKENS`, `RENAMED_MCP_PACKAGE`, the CLI doc comment, and the test constant change together, and the Jest parity test with the rename tool passes.

#### Type safety and maintainability

Literal edits only; no type change.

#### Error handling and logging

Not affected.

### PowerShell implementation audit (if applicable)

#### What changed well

- `ConvertFrom-ProductRenameScopeMove` uses case-sensitive operators and an ordinal `HashSet`, throws with the existing `PRODUCT_RENAME_MAPPING_INVALID:` prefix and the new label `M7`, and returns an array with the unary comma so one move is not unrolled.
- The M2 change uses `StartsWith(..., Ordinal)` and leaves every other mismatch strict.
- The four `-PackageName` defaults and the Codex pin regex in `Invoke-FullRelease.ps1` change consistently.

#### API and safety notes

The returned mapping object gains `ScopeMoves`; existing callers read named properties, so the addition is compatible.

#### Error handling and logging

Errors are thrown, not written; no silent path.

### C# implementation audit (if applicable)

#### What changed well

No C# file changed.

#### Type safety and API notes

Not applicable.

#### Error handling and logging

Not applicable.

## Test Quality Audit

### Reviewed test and QA artifacts

- `evidence/qa-gates/final-pester.2026-12-10T17-47.md`, `final-pytest.2026-12-10T17-50.md`, `final-jest-extension.2026-12-10T17-53.md`, `final-static-*.2026-12-10T17-34.md`
- `evidence/qa-gates/runbook-consistency.2026-12-10T17-56.md` and `self-review.2026-12-10T17-58.md`
- Reviewer runs: Pester selection (207 tests, 0 failures), root Jest (7392 tests, 0 failures)

### Quality assessment prompts

- The scope-move cases are negative and positive for each M7 condition and for M2 with and without the declared move.
- The identity test has a discriminating difference case (a one-character change reports `line 7 differs`) and a missing-section case.
- The executor's consistency evidence reports no findings; the reviewer's reading found CR-1 to CR-3, so that evidence understated the remaining conflicts.

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No token use in workflows | PASS | `NPM_TOKEN` and `NODE_AUTH_TOKEN` not added; workflow guard test unchanged |
| Nothing published, tagged, or deprecated | PASS | pull_request publish steps skipped; no tag on a branch commit |
| Generated files not hand-edited | PASS | Generator `-Check` exit 0 at head |

## Research Log

- Read `settings-migration.ts` and `settings-migration-plan.ts` to confirm rename Stage 1 step 8: the `[drmHarnessExtension.settingsMigration]` tag, `copied` and `failed to copy` lines, the folder-level skip message, the run-once marker per scope, and that old keys are never written.
- Compared the base text of both runbooks to confirm that CR-1 to CR-3 and the Stage 5 precondition predate this branch; AC-22 applies to the runbooks as they stand at the head.

## Verdict

REMEDIATION_REQUIRED. Three contained text corrections in the release runbook (CR-1 to CR-3) close AC-22. The code, tests, and coverage need no change.
