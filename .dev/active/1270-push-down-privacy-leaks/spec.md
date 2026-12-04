# push-down-privacy-leaks (Spec)

- **Issue:** #1270
- **Parent (optional):** none
- **Owner:** repository owner
- **Last Updated:** 2026-12-03
- **Status:** Draft
- **Version:** 1.0
- **Work Mode:** full-bug (this file is the only acceptance-criteria source)
- **Research:** `.dev/active/1270-push-down-privacy-leaks/research/2026-12-03-push-down-privacy-leaks-research.md`

## Context

Push-down copies machine-specific and personal data from the harness sources into destination repositories: an absolute home-directory path in the pushed-down `.claude/settings.json`, absolute home paths in skill examples, the git user name stamped by the potential-entry templates, and absolute paths in push-down records. Plans also reference policy audit templates that push-down never delivers, and the `fable_policy` default is stated inconsistently between the orchestrate skill and `config/orchestration-routing.json`.

Environment:
- OS/version: any; found in a public destination repository whose privacy scan baselines these findings as "fix in the source repository of the push-down".
- Python version: not applicable.
- Command/flags used: `push_down_claude_customizations`, `push_down_codex_and_agents_customizations`, `push_down_copilot_customizations`, `new_potential_entry`, `new_potential_bug_entry`.
- Data source or fixture: the bundles under `extensions/drm-copilot/resources/`.

Impact / Severity:
- [ ] Blocker
- [x] High
- [ ] Medium
- [ ] Low

## Repro & Evidence

Steps to Reproduce:
1. Push down the Claude customizations into a destination repository.
2. Inspect the destination `.claude/settings.json` `permissions.additionalDirectories`, `.claude/skills/cleanup-merged-worktrees/SKILL.md` `worktree_path` examples, and `artifacts/claude-customizations/push-down-*.json`.
3. Create a potential entry with `new_potential_entry` or `new_potential_bug_entry` and read its `- Author:` line.

Expected:
No file written into a destination contains an absolute path under a user home directory, a personal email address, or the author's git user name. Records use repository-relative paths and a placeholder for the source bundle root.

Actual:
1. Pushed-down `.claude/settings.json` holds an `additionalDirectories` entry of the form `c:\Users\<user>\repos\drm-copilot\.claude\skills\execute-hard-lock`.
2. `.claude/skills/cleanup-merged-worktrees/SKILL.md` has two `worktree_path` examples of the form `C:/Users/<user>/repos/drm-copilot/.claude/worktrees/agent-...`; `test-execution-policy/scripts/TestCadenceDiagnostic.psm1` names a `/home/<account>/` path in a comment.
3. The potential-entry templates write `- Author: <git config user.name>`, which flows into issue bodies and committed feature documents.
4. Push-down records under `artifacts/<publisher>-customizations/push-down-*.json` store absolute source and destination paths that include the user's home directory.
5. Atomic plans read `.dev/templates/policy_audit/` in their final self-review task, but push-down does not create that folder in a destination.
6. The orchestrate skill gives `disabled` as the `fable_policy` default when a delegation carries no marker, while `config/orchestration-routing.json` says `available`; child orchestrators of one epic wrote routing receipts with different values.

Logs / Screenshots:
- Snippet: not attached; the defects are visible in the source files listed above. Evidence artifacts for this fix must not quote personal values.

Measured baseline (research `## Numeric Derivation Evidence`, two independent searches with equal member sets): 4 files in the push-down payload tree contain an absolute user-home path:
- `extensions/drm-copilot/resources/claude-customizations/.claude/settings.json`
- `extensions/drm-copilot/resources/claude-customizations/.claude/skills/cleanup-merged-worktrees/SKILL.md`
- `extensions/drm-copilot/resources/claude-customizations/.claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1`
- `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1`

## Scope & Non-Goals

- In scope:
  - Items 1 to 6 of `issue.md` (settings entry, home paths, potential-entry author, record paths, policy-audit template resolution, `fable_policy` authority).
  - Item 7: the privacy regression guard (CI repository gate and publisher guard).
  - Item 8: (a) documentation of the small-change route for one non-code root file; (b) a recorded deferral and a documentation sentence for unrecorded-worktree removal.
  - Replacement of real home paths, the owner's given name, and the git user name in the tests and fixtures listed under `### Files/modules to change`.
  - Source files, their bundle copies under `extensions/drm-copilot/resources/`, generator sources, and regenerated outputs.
- Out of scope / non-goals:
  - `testResults.xml` and `virtual/` (tracked, not push-down payload): recorded as a follow-up in the feature folder; not edited by this fix.
  - `.dev/` evidence files that already record a home path: evidence is append-only and is not edited.
  - The Python reference push-down CLIs (`scripts/dev_tools/push_down_*_customizations.py`) and their record shape.
  - The license files and the PoshQC module manifest attribution (`extensions/drm-copilot/resources/powershell/PoshQC/PoshQC.psd1`, `scripts/powershell/PoshQC/PoshQC.psd1`): deliberate attribution outside the push-down payload.
  - Published identifiers (the npm package scope of the MCP server and the VS Code publisher id).
  - Copilot review surfaces that cite `.dev/templates/policy_audit/` (`.github/agents/staged-review.agent.md`, `.github/agents/epic-review.agent.md`, `.github/prompts/review-epic.prompt.md`).
  - Any change to gate or hook code for item 8.
  - Dry-run push-down output (no files are written in a dry run).
- Explicitly excluded systems, integrations, or datasets:
  - No repository-level author setting; no install-time derivation of `additionalDirectories`; no new CI workflow job; no new Python file.

## Root Cause Analysis

- Item 1: `.claude/settings.json` carries a hand-added `permissions.additionalDirectories` entry pointing at this repository's own skill folder by absolute path. The Claude publisher copies the file as payload text, so the entry reaches every destination.
- Item 2: two documentation examples and one code comment were written with literal paths from the authoring machine. No check scans payload text for home paths.
- Item 3: the three potential-entry implementations (TypeScript `getAuthor`, PowerShell `Get-AuthorName`, Python `get_author`) read `git config user.name`, then `USERNAME`, and substitute the value into the template.
- Item 4: `renderPushDownSummary` writes `PushDownSummary.repoRoot` (the absolute bundle folder under the installed extension) and `destinationRoot` (the absolute destination path); `exclusionReportPayload` writes `<destinationRoot>/.push-down-exclusions`. All three publishers reach these renderers through `applyPushDownPlan`.
- Item 5: the `atomic-plan-contract` self-review step names the repository path `.dev/templates/policy_audit/`, which exists only in this repository; `atomic-executor` lacks the MCP tool that serves the bundled templates.
- Item 6: five documents state a hard default of `disabled`, and child delegation prompts omit the marker, so each child falls back to the document default instead of the configured value `model_budget.fable_policy`.
- Item 7: no CI check or publisher check scans payload text for personal data before it is pushed down.
- Item 8: (a) the route exists in the gate logic but is not documented; (b) a sanctioned removal route exists through the cleanup manifest, and a new allow leg would admit removal of a concurrent session's clean, zero-commit worktree.

## Proposed Fix

### Design summary (what changes where):

| Item | Change |
|---|---|
| 1 | Remove `permissions.additionalDirectories` from `.claude/settings.json` and its bundle copy; remove the `claude:permission:additionalDirectories` entry from `config/harness-parity-matrix.json`. |
| 2 | Replace the two `worktree_path` examples with `<repo-root>/.claude/worktrees/agent-0f1c2d` and `<repo-root>/.claude/worktrees/agent-91ee43`; reword the `TestCadenceDiagnostic.psm1` comment in its four copies so it holds no `/home/<letter-or-digit>` literal (for example `/home/<runner>/work/<repo>/<repo>/`); replace real values in the listed tests and fixtures with synthetic values. |
| 3 | Default author `repository owner` in all three implementations; optional validated `author` override on both MCP tools, the VS Code command path, and the PowerShell script (`-Author`); remove the `user.name` and `USERNAME` lookups. |
| 4 | `renderPushDownSummary` writes `repo_root: "<bundle-root>"` (exported constant `RECORD_BUNDLE_ROOT_PLACEHOLDER`) and `destination_root: "."`; `exclusionReportPayload` writes `manifest_path` as `EXCLUSION_MANIFEST_RELATIVE_PATH`. |
| 5 | Option B: the plan contract resolves the three templates only through `resolve_policy_audit_template_asset`; `atomic-executor` gains the tool; the `execution-environment` brief tool route is updated. |
| 6 | `config/orchestration-routing.json` `model_budget.fable_policy` is the single authority for the default; five statements reworded; epic and parallel child prompts always carry the resolved marker line. |
| 7 | `config/push-down-privacy-patterns.json`; PowerShell scanner and Pester repository gate; TypeScript guard in `applyPushDownPlan`; one shared synthetic vector corpus. |
| 8 | (a) `orchestrate` skill subsection; (b) deferral record in the feature folder and one sentence in `cleanup-merged-worktrees`. |

### Boundaries and invariants to preserve:

- No committed file, test, fixture, example, or evidence artifact produced by this fix contains a real name, email address, or home path. Synthetic values only: `Example Author`, `C:/Users/example`, `/home/example/`, `someone@example.invalid`, `noreply@example.invalid`.
- Generated files change only through `scripts/harness-generation/sources/` and `scripts/harness-generation/Invoke-HarnessGeneration.ps1`; `-Check` reports no drift.
- Bundle copies stay byte-identical to their sources where the resource contract and parity tests require it.
- The push-down record key set and value types are unchanged; only two string values and one path value change.
- The in-memory `PushDownSummary` returned to the MCP caller keeps absolute roots; only the written record changes.
- The `newPotentialEntry` argv is byte-identical to the current argv when no override is supplied.
- No gate or hook is weakened; item 8 changes documentation only.
- A privacy finding message names the relative path and pattern id only, never the matched text.

### Dependencies or blocked work:

- None. All changes are file edits, generator runs, and test runs in this repository.

### Implementation strategy (what changes, not sequencing):

#### Files/modules to change:

Item 1:
- `.claude/settings.json`, `extensions/drm-copilot/resources/claude-customizations/.claude/settings.json`, `config/harness-parity-matrix.json`.

Item 2:
- `.claude/skills/cleanup-merged-worktrees/SKILL.md` and its bundle copy.
- `TestCadenceDiagnostic.psm1` in `.claude/skills/test-execution-policy/scripts/`, `.agents/skills/test-execution-policy/scripts/`, and their two bundle copies.
- Test command strings (account segment becomes `example`): `tests/scripts/claude-hooks/enforce-epic-merge-gate.Authorization.Tests.ps1`, `tests/scripts/claude-hooks/enforce-epic-merge-gate.TriggerScoping.Tests.ps1`, `tests/scripts/claude-hooks/hook-command-parser.AcceptanceCases.Tests.ps1`, `tests/scripts/claude-hooks/hook-command-invocation.Tests.ps1`, `tests/scripts/codex-hooks/enforce-epic-merge-gate-trigger-scoping.Tests.ps1`, `tests/scripts/codex-hooks/hook-command-invocation.Tests.ps1`.
- Owner's given name as an account or address (becomes `example` / `someone@example.invalid`): `extensions/drm-copilot/test/command-runtime.test.ts`, `extensions/drm-copilot/test/fixtures/collect_commit_context.no_staged.fixture.txt`, `extensions/drm-copilot/test/fixtures/collect_commit_context.staged.fixture.txt`.
- Git user name as a commit author (becomes `Example Author`, applied consistently within each fixture set): the two `collect_commit_context.*.fixture.txt` files; `tests/fixtures/cleanup_worktrees/expected/report.residual_unique_doc.out`; the seven `tests/fixtures/cleanup_worktrees/scenarios/*/rev-list.*.out` files; `tests/shell/test_cleanup_worktrees_classification.bats`; `tests/scripts/dev_tools/test_new_active_feature_folder_part3.py`.

Item 3:
- `extensions/drm-copilot/src/lib/new-potential-bug-entry.ts`, `src/lib/new-potential-bug-entry-service-call.ts`, `src/repo-automation-service.ts`, `src/repo-automation-service-contract.ts`, `src/mcp-tool-definitions.ts`, `src/mcp-repo-automation-tool-definitions.ts`, `src/mcp-tool-inputs.ts`, `src/mcp-handlers/feature-entry-handlers.ts`, `src/mcp-tools.ts` (if dispatch changes), `src/repo-automation-command-registration-feature-workflows.ts`.
- `extensions/drm-copilot/resources/templates/new-potential-entry.ps1` and `scripts/dev-tools/new-potential-entry.ps1`.
- `scripts/dev_tools/new_potential_bug_entry.py` (default only; existing file).

Item 4:
- `extensions/drm-copilot/src/lib/push-down/copilot-customizations-engine.ts` (`renderPushDownSummary`, new exported constant), `extensions/drm-copilot/src/lib/push-down/claude-exclusion-filter.ts` (`exclusionReportPayload`).

Item 5:
- `atomic-plan-contract/SKILL.md` in `.claude/skills/`, `.agents/skills/`, and the two bundle copies.
- `scripts/harness-generation/sources/agents/atomic-executor.json` and its regenerated outputs (`.claude/agents/atomic-executor.md`, Codex variants, bundle copies).
- The `## Tool Routes by Agent` bullet for `atomic-executor` in the four `execution-environment` brief copies.
- `tests/scripts/dev_tools/test_single_pass_preflight_contracts.py` (literal update in an existing test).

Item 6:
- `.claude/skills/orchestrate/SKILL.md`, `.claude/skills/epic-orchestrate/SKILL.md`, `.claude/skills/parallel-orchestrate/SKILL.md`, `.claude/skills/parallel-plan/SKILL.md`, and their bundle copies.
- `scripts/harness-generation/sources/rules/orchestrator-state.md` (regenerates `.claude/rules/orchestrator-state.md` and its bundle copy).
- `scripts/harness-generation/sources/skills/epic-plan.substitutions.json` (regenerates `.claude/skills/epic-plan/SKILL.md` and its bundle copy).
- `scripts/harness-generation/sources/agents/epic-orchestrator.md` (regenerates `.claude/agents/epic-orchestrator.md`, Codex variants, bundle copies).
- `PINNED_FROZEN_SURFACE_HASHES` in `parallel_orchestrator_surface_expectations.py` for `.claude/agents/epic-orchestrator.md` and `.claude/skills/epic-orchestrate/SKILL.md` (hash values only).

Item 7 (new files):
- `config/push-down-privacy-patterns.json`
- `scripts/ci/PushDownPrivacyScan.psm1`
- `tests/scripts/ci/PushDownPrivacyScan.Tests.ps1`
- `tests/scripts/ci/PushDownPrivacy.RepoGate.Tests.ps1`
- `extensions/drm-copilot/src/lib/push-down/push-down-privacy-guard.ts`
- `extensions/drm-copilot/test/lib/push-down/push-down-privacy-guard.test.ts`
- `tests/fixtures/push-down-privacy/vectors.json`
- Changed: `extensions/drm-copilot/src/lib/push-down/push-down-apply.ts` (guard call, `gitUserName` option), `src/lib/push-down/push-down-service-call.ts` (default provider), `extensions/drm-copilot/jest.config.cjs` (per-file `coverageThreshold` entry for the new module).

Item 8:
- `.claude/skills/orchestrate/SKILL.md` and its bundle copy (subsection).
- `.claude/skills/cleanup-merged-worktrees/SKILL.md` and its bundle copy (one sentence).
- `.dev/active/1270-push-down-privacy-leaks/item-8b-worktree-removal-deferral.md` (deferral record).
- `.dev/active/1270-push-down-privacy-leaks/follow-up-tracked-artifacts.md` (follow-up record for `testResults.xml` and `virtual/`).

New wording tests:
- `tests/scripts/claude-runtime/fable-policy-authority-wording.Tests.ps1` (item 6).
- `tests/scripts/claude-runtime/push-down-privacy-wording.Tests.ps1` (items 5 and 8).

#### Functions/classes/CLI commands impacted:

- TypeScript: `getAuthor` replaced by pure `resolveAuthor(override?: string): string`; `defaultGitConfigLookup` and `defaultEnvLookup` removed with their tests when no caller remains; `createBugEntry`; `newPotentialBugEntryServiceCall`; `RepoAutomationService.newPotentialBugEntry` and `newPotentialEntry`; MCP tools `new_potential_entry` and `new_potential_bug_entry`; `renderPushDownSummary`; `exclusionReportPayload`; `applyPushDownPlan`; new `findPrivacyFindings(text, relativePath, gitUserName)` and `assertNoPrivacyFindings(entries, gitUserName)`.
- PowerShell: `Get-AuthorName` (gains `-Author`, loses lookups); script parameter `-Author`; new `Find-PushDownPrivacyFinding -Text -RelativePath -GitUserName -Pattern` and a file-enumeration function in `PushDownPrivacyScan.psm1`.
- Python: `get_author` in `scripts/dev_tools/new_potential_bug_entry.py` returns `repository owner`; `default_git_config_lookup` removed when no caller remains.

#### Data flow and validation changes:

Author override (item 3):
- Accepted input: an optional string `author`.
- Normalization: leading and trailing whitespace is trimmed before validation and use.
- Valid when, after trimming: non-empty; contains no CR or LF; contains no `<` and no `>`.
- Invalid value: an input error returned to the caller (MCP input error; PowerShell terminating error with non-zero exit). There is no silent fallback to the default.
- Absent value (property omitted): the author is `repository owner`.
- The VS Code command forwards an `author` argument to the service only when the caller supplies one; the PowerShell child process receives `-Author <value>` only when an override is supplied.
- No implementation reads `git config user.name` or the `USERNAME` environment variable.

Record rendering (item 4):
- Written `repo_root` is `"<bundle-root>"` for every publisher.
- Written `destination_root` is `"."`.
- Written `exclusions.manifest_path` is `".push-down-exclusions"` (`EXCLUSION_MANIFEST_RELATIVE_PATH`).
- All other keys and values are unchanged; `files[].relative_path` stays relative.

Privacy guard (item 7):
- Pattern file `config/push-down-privacy-patterns.json`: `schema_version: 1`; `patterns[]` entries `{ "id", "kind", "source", "flags", "description" }`, where `kind` is `regex` (PD1 to PD4, with `source` and `flags`) or `git-user-name` (PD5, no `source`); `allow[]` entries `{ "pattern_id": "PD4", "rule": "noreply", "reason" }`. Pattern sources use the common ECMAScript and .NET regex subset.
- PD1: drive letter `[A-Za-z]:`, one or more `\` or `/`, `Users` (case-insensitive), one or more separators, then a segment whose first character is a letter or digit. A placeholder segment beginning with `<` does not match.
- PD2: `/Users/` (case-sensitive), a segment starting with a letter or digit, then `/`. `/users/${id}` does not match.
- PD3: `/home/`, a segment starting with a letter or digit, then `/`. `/home/<runner>/` does not match.
- PD4: `[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}`; allowed when the local part or the domain contains `noreply` (case-insensitive).
- PD5: case-insensitive literal match of the trimmed `git config user.name` value; skipped when the value is empty, unset, or the provider fails. Publisher guard only; the repository gate does not read machine configuration.
- Publisher guard: `applyPushDownPlan` calls `assertNoPrivacyFindings` over every `kind: "payload"` entry (its `payloadText` and its relative path) before the first write, for all three publishers and `pushDownHarness`. `kind: "delivery"` entries are not scanned because their merged output contains destination-owned content; their bundle side is covered by the repository gate.
- `PushDownApplyOptions` gains an optional `gitUserName?: () => string | undefined` provider; `push-down-service-call.ts` supplies the default through the existing `CommandRunner` pattern; tests inject the provider.
- Repository gate: `PushDownPrivacy.RepoGate.Tests.ps1` loads the pattern file, enumerates every file under the five payload roots (`extensions/drm-copilot/resources/claude-customizations`, `codex-and-agents-customizations`, `customizations`, `ci-workflows`, `claude-dir-customizations`), applies PD1 to PD4, and expects zero findings. It runs in the existing PowerShell QC shards; no workflow file changes.
- Shared corpus `tests/fixtures/push-down-privacy/vectors.json`: entries `{ "name", "text", "gitUserName", "expected_ids" }` with synthetic values only; consumed by both the Jest and the Pester unit tests.

#### Error handling and logging updates:

- Publisher guard failure throws one error before any write. The message lists each finding as `<relative path> (<pattern id>)` and contains no matched text.
- `Find-PushDownPrivacyFinding` returns objects with `RelativePath` and `PatternId` only.
- Author override validation errors name the parameter and the violated rule, not the supplied value.
- Repository gate failure output names relative paths and pattern ids only.

#### Rollback/feature-flag considerations (if applicable):

- No feature flag. Each item reverts independently by reverting its files and rerunning the generator. A false-positive guard finding is resolved by changing the payload text; an allowlist, if ever needed, follows the `config/poshqc-leak-allowlist.json` shape (reason per entry, stale entry fails) and is not added by this fix.

### Technical specifications (interfaces/contracts):

#### Inputs/outputs and formats:

- MCP `new_potential_entry` and `new_potential_bug_entry` input schemas (both definition files): `workspace_root`, `short_name`, optional `author` (string); `additionalProperties: false` unchanged.
- PowerShell `new-potential-entry.ps1`: optional `[string] $Author`.
- Record JSON: key set unchanged; values as stated under item 4.
- Privacy finding: `{ relativePath, patternId }` (TypeScript), `[pscustomobject] @{ RelativePath; PatternId }` (PowerShell).

#### Required configuration keys and defaults:

- `config/push-down-privacy-patterns.json` (new, `schema_version` 1, ids PD1 to PD5, one PD4 `noreply` allow rule).
- `config/orchestration-routing.json` `model_budget.fable_policy`: unchanged value; becomes the documented single authority for the default.
- `config/harness-parity-matrix.json`: `claude:permission:additionalDirectories` removed.
- `extensions/drm-copilot/jest.config.cjs`: `coverageThreshold` entry for `src/lib/push-down/push-down-privacy-guard.ts`.

#### Backward-compatibility expectations:

- MCP schemas gain an optional property; existing callers are unaffected.
- The potential-entry `- Author:` value changes from the git user name to `repository owner`; this is the intended behavior change.
- Record consumers that parse keys keep working; consumers that used `repo_root` or `destination_root` as absolute paths would receive placeholders (no in-repository consumer exists per research).
- Destinations that already hold `permissions.additionalDirectories` keep their local copy until their next push-down overwrites `.claude/settings.json` under the existing ownership rules.

#### Performance constraints (latency/throughput/memory):

- The publisher guard performs one linear regex pass per payload entry. No latency budget is set; the existing push-down tests must not exceed their current runtime tier.

## Assumptions, Constraints, Dependencies

- Assumptions: the research inventory is complete for the five payload roots (verified by two independent searches); `testResults.xml` and `virtual/` tracking status is confirmed by the orchestrator through `git ls-files` and is recorded in the follow-up record either way.
- Constraints: no personal data in any committed file; no new Python file; parallel-only test runs; full suite only at the Phase 0 baseline and the final QA loop; evidence append-only with clock timestamps; no absolute paths in artifacts; no hook bypass; autonomous mode.
- External dependencies: none.

## Data / API / Config Impact

- User-facing or API changes: optional `author` on two MCP tools, one VS Code command argument, one PowerShell parameter; default author text changes.
- Data or migration considerations: none; existing records and potential entries are not rewritten.
- Logging/telemetry updates: guard error message format as specified; no telemetry.
- Compatibility notes: new configuration file; one parity-matrix entry removed; generated outputs regenerated.

## Test Strategy

Seeded from issue:

- [x] Unit coverage areas: the privacy guard (synthetic home paths, emails, user names; noreply allowed), push-down record path shape, potential-entry author default and override, settings bundle content.
- [x] Integration scenario to retest: a push-down into a scratch destination produces no guard finding; generator `-Check` reports no drift.

- Regression tests to add or update: as named in each acceptance criterion below.
- Unit tests: Jest (`extensions/drm-copilot/test/`), Pester (`tests/scripts/`), and the existing Python test files listed under item 3 and item 5 (no new Python file).
- Edge cases and negative scenarios: placeholder path segments, lower-case `/users/` URL paths, regex source text, `noreply` local part and domain, empty and unset git user name, provider failure, author values that are whitespace-only, multi-line, or contain `<`/`>`.
- Error handling and logging verification: finding messages and validation errors are asserted not to contain the matched or supplied value.
- Coverage impact and targets: new TypeScript module and new PowerShell module meet the repository line and branch thresholds; changed lines do not lose coverage relative to the Phase 0 baseline.
- Toolchain commands: the seven-stage loop per language in scope (format, lint, type check, architecture, unit, contract, integration in CI), parallel runs only.
- The scratch-destination integration scenario is satisfied without temporary files: the publisher guard is run over the real bundle text through an in-memory filesystem.
- Manual validation steps: none required.

## Acceptance Criteria

Item 1: settings entry

- [x] AC-1: Neither `.claude/settings.json` nor `extensions/drm-copilot/resources/claude-customizations/.claude/settings.json` contains a `permissions.additionalDirectories` key. Verified by an `It` block in `tests/scripts/ci/PushDownPrivacy.RepoGate.Tests.ps1` that parses both files and asserts the key is absent, and by `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py` (bundle equals source).
- [x] AC-2: `config/harness-parity-matrix.json` contains no `claude:permission:additionalDirectories` entry, and the parity matrix reports no orphan or missing entry. Verified by `tests/scripts/harness/HarnessParityMatrix.RepoGate.Tests.ps1`.

Item 2: home paths and personal values

- [x] AC-3: `.claude/skills/cleanup-merged-worktrees/SKILL.md` and its bundle copy use exactly `<repo-root>/.claude/worktrees/agent-0f1c2d` and `<repo-root>/.claude/worktrees/agent-91ee43` as the two `worktree_path` example values. Verified by `tests/scripts/ci/PushDownPrivacy.RepoGate.Tests.ps1` (zero findings) and an assertion in `tests/scripts/claude-runtime/push-down-privacy-wording.Tests.ps1` that both copies contain both placeholder values.
- [x] AC-4: The four `TestCadenceDiagnostic.psm1` copies contain no PD3 match, and their behavior is unchanged. Verified by `tests/scripts/ci/PushDownPrivacy.RepoGate.Tests.ps1` (bundle copies), the resource contract tests (bundle equals source), and `tests/scripts/claude-skills/test-execution-policy/TestCadenceDiagnostic.Tests.ps1` (passes unchanged).
- [x] AC-5: The push-down payload tree holds 4 files with an absolute user-home path before the change (the research member set, recorded in the Phase 0 baseline evidence by count and relative path) and 0 after it. Verified by `tests/scripts/ci/PushDownPrivacy.RepoGate.Tests.ps1`, which asserts zero PD1 to PD4 findings across all five payload roots.
- [x] AC-6: The six hook test files, `command-runtime.test.ts`, the two `collect_commit_context.*.fixture.txt` files, `report.residual_unique_doc.out`, the seven `rev-list.*.out` scenario files, `test_cleanup_worktrees_classification.bats`, and `test_new_active_feature_folder_part3.py` contain only synthetic account names, addresses, and authors (`example`, `someone@example.invalid`, `Example Author`), and every consuming test passes unchanged in its assertions. Verified by a recorded review check (a PD1 to PD4 search over the listed files returns only synthetic segments, and a case-insensitive search for the configured git user name returns zero matches; the evidence records counts and relative paths only) and by the targeted runs of each consuming suite.
- [x] AC-7: `.dev/active/1270-push-down-privacy-leaks/follow-up-tracked-artifacts.md` records `testResults.xml` and `virtual/` as an out-of-scope follow-up with their `git ls-files` tracking status, and neither path is modified by this branch. Verified by review check (file present; `git diff --name-only main...HEAD` lists neither path).

Item 3: potential-entry author

- [x] AC-8: With no override, `new_potential_bug_entry` writes `- Author: repository owner`, and no `git config` command and no `USERNAME` read occurs. Verified by `extensions/drm-copilot/test/lib/new-potential-bug-entry.test.ts` and `test/lib/new-potential-bug-entry-service-call.test.ts` (injected runner records no `git config` call).
- [x] AC-9: With no override, `new-potential-entry.ps1` (both copies) writes `- Author: repository owner` without invoking `git`, and the two copies stay equal. Verified by `tests/scripts/dev-tools/new-potential-entry.Tests.ps1` (a `git` mock asserted not called) and `tests/scripts/dev-tools/new-potential-entry.CopyParity.Tests.ps1`.
- [x] AC-10: `scripts/dev_tools/new_potential_bug_entry.py` writes `- Author: repository owner` and performs no `git config` lookup. Verified by `tests/scripts/dev_tools/test_new_potential_bug_entry.py`.
- [x] AC-11: Both MCP tool schemas in both `src/mcp-tool-definitions.ts` and `src/mcp-repo-automation-tool-definitions.ts` declare an optional string `author` property with `additionalProperties: false` retained. Verified by `extensions/drm-copilot/test/mcp-repo-automation-tool-definitions.test.ts` and `test/mcp-server.test.ts`.
- [x] AC-12: A valid override (for example `  Example Author  `) is trimmed and written as `- Author: Example Author` through the MCP handler, the service contract, the service call, and the VS Code command path. Verified by `extensions/drm-copilot/test/lib/new-potential-bug-entry.test.ts`, `test/repo-automation-dispatch.test.ts`, and `test/extension.new-potential-bug-entry-inprocess.test.ts`.
- [x] AC-13: An override that is empty or whitespace-only, contains CR or LF, or contains `<` or `>` is rejected as an input error by the MCP input parser and by the PowerShell script, no file is created, and the error text does not contain the supplied value. Verified by `extensions/drm-copilot/test/mcp-server.test.ts` (or the `mcp-tool-inputs` test that covers the parser) and `tests/scripts/dev-tools/new-potential-entry.EntryGuards.Tests.ps1`.
- [x] AC-14: `newPotentialEntry` passes `-Author <value>` to the PowerShell child process only when an override is supplied; without one, the argv is byte-identical to the pre-change argv. Verified by `extensions/drm-copilot/test/extension.workflow-commands.test.ts`.

Item 4: record paths

- [x] AC-15: `renderPushDownSummary` writes `repo_root` equal to `RECORD_BUNDLE_ROOT_PLACEHOLDER` (`"<bundle-root>"`) and `destination_root` equal to `"."`, with the key set unchanged. Verified by `extensions/drm-copilot/test/lib/push-down/copilot-customizations.test.ts`.
- [x] AC-16: `exclusionReportPayload` writes `manifest_path` equal to `EXCLUSION_MANIFEST_RELATIVE_PATH`. Verified by `extensions/drm-copilot/test/lib/push-down/claude-exclusion-filter.test.ts`.
- [x] AC-17: A record written by `applyPushDownPlan` for each of the three publishers contains no absolute path (no PD1 to PD3 match and no value equal to the destination or bundle root), while the returned in-memory summary keeps the absolute `repoRoot` and `destinationRoot`. Verified by tests in `push-down-harness.test.ts`, `claude-customizations.test.ts`, `codex-agents-customizations.test.ts`, and `copilot-customizations-engine.test.ts` using an in-memory filesystem; any existing value assertion on these keys is updated with the reason recorded in the task evidence.

Item 5: policy audit templates

- [x] AC-18: The four `atomic-plan-contract` copies state that the self-review task resolves the policy-audit, code-review, and feature-audit templates only through `resolve_policy_audit_template_asset` with selectors `template`, `code-review-template`, and `feature-audit-template`, and records the selector names, never a returned absolute path; none of the four copies names `.dev/templates/policy_audit/` as the read location. Verified by `tests/scripts/dev_tools/test_single_pass_preflight_contracts.py` (updated literal) and `tests/scripts/claude-runtime/push-down-privacy-wording.Tests.ps1`.
- [x] AC-19: `atomic-executor` lists `mcp__drm-copilot__resolve_policy_audit_template_asset` in its generated tool list, produced from `scripts/harness-generation/sources/agents/atomic-executor.json`. Verified by `tests/scripts/claude-runtime/push-down-privacy-wording.Tests.ps1` (tool present in `.claude/agents/atomic-executor.md`) and `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`.
- [x] AC-20: The `## Tool Routes by Agent` bullet for `atomic-executor` names the tool in all four `execution-environment` brief copies, and the brief parity and wording suites pass. Verified by `tests/scripts/claude-runtime/push-down-privacy-wording.Tests.ps1` and the existing brief parity suites.

Item 6: `fable_policy` authority

- [x] AC-21: The `orchestrate`, `epic-orchestrate`, `parallel-orchestrate`, and `parallel-plan` skills, the generated `.claude/rules/orchestrator-state.md`, and all their bundle copies state that, when the marker is absent, the value is `model_budget.fable_policy` in `config/orchestration-routing.json`, the single authority for the default, and none states a fixed default value. Verified by `tests/scripts/claude-runtime/fable-policy-authority-wording.Tests.ps1`, which fails on "default `disabled`" or "is `disabled` when the marker is absent" wording and requires the authority sentence in every listed file.
- [x] AC-22: The `epic-plan` preparation-mode kickoff line (generated from `epic-plan.substitutions.json`) ends with `model_budget.fable_policy: <value>.`, where `<value>` is the owner-specified value or else the configured value, and preparation-mode classification is unchanged. Verified by `tests/scripts/claude-runtime/fable-policy-authority-wording.Tests.ps1` and the existing `Test-PreparationModeDelegation` tests.
- [x] AC-23: `epic-orchestrate` `## Model Selection`, `.claude/agents/epic-orchestrator.md` `## Delegation Model`, `parallel-orchestrate`, and `parallel-plan` state that every child delegation prompt carries the resolved `model_budget.fable_policy: <value>.` line and that the coordinator never omits it. Verified by `tests/scripts/claude-runtime/fable-policy-authority-wording.Tests.ps1`.
- [x] AC-24: `PINNED_FROZEN_SURFACE_HASHES` holds the refreshed hashes of `.claude/agents/epic-orchestrator.md` and `.claude/skills/epic-orchestrate/SKILL.md`, and no other pinned hash changes. Verified by the test suite that consumes `parallel_orchestrator_surface_expectations.py`.

Item 7: privacy regression guard

- [x] AC-25: `config/push-down-privacy-patterns.json` exists with `schema_version` 1, pattern ids PD1 to PD5 with the kinds and rules of this spec, and one PD4 `noreply` allow rule. Verified by `tests/scripts/ci/PushDownPrivacyScan.Tests.ps1` (schema assertions) and the Jest pattern-to-config parity test in `push-down-privacy-guard.test.ts`.
- [x] AC-26: `Find-PushDownPrivacyFinding` returns the expected pattern ids for every vector in `tests/fixtures/push-down-privacy/vectors.json`, including PD1 with each separator form, lower-case `/users/` not matching PD2, placeholder segments (`<user>`, `<runner>`) not matching, `noreply` local part and domain allowed, and PD5 skipped for an empty user name. Verified by `tests/scripts/ci/PushDownPrivacyScan.Tests.ps1`.
- [x] AC-27: `findPrivacyFindings` returns the same pattern ids as the PowerShell scanner for every vector in the shared corpus, and its pattern constants equal `config/push-down-privacy-patterns.json`. Verified by `extensions/drm-copilot/test/lib/push-down/push-down-privacy-guard.test.ts`.
- [x] AC-28: `applyPushDownPlan` throws before any write when a payload entry has a finding, for each of the three publishers; the in-memory filesystem shows no file written; the error lists `<relative path> (<pattern id>)` and does not contain the matched text. Verified by `extensions/drm-copilot/test/lib/push-down/push-down-privacy-guard.test.ts` and the publisher tests through an in-memory filesystem.
- [x] AC-29: PD5 uses the injected `gitUserName` provider: a payload containing the synthetic provider value fails; an empty value, an unset value, or a throwing provider skips PD5 without error. Verified by `extensions/drm-copilot/test/lib/push-down/push-down-privacy-guard.test.ts`.
- [x] AC-30: The publisher guard run over the real text of all five payload roots, read through an in-memory filesystem with an empty git user name, reports zero findings. Verified by a test in `extensions/drm-copilot/test/lib/push-down/push-down-privacy-guard.test.ts`.
- [ ] AC-31: `tests/scripts/ci/PushDownPrivacy.RepoGate.Tests.ps1` runs in the existing PowerShell QC shards with no change to any file under `.github/workflows/`, and it reads no `git config` value. Verified by review check (`git diff --name-only main...HEAD -- .github/workflows` is empty; the test file contains no `git config` call) and the CI run on the pull request.
- [x] AC-32: `push-down-privacy-guard.ts` has a per-file `coverageThreshold` entry in `extensions/drm-copilot/jest.config.cjs`, and both new production modules meet the repository line and branch coverage thresholds (line only for PowerShell). Verified by the final QA coverage run.

Item 8: gate evaluations

- [x] AC-33: `.claude/skills/orchestrate/SKILL.md` and its bundle copy contain a subsection for adding one non-code root file (for example `LICENSE`) that states the steps: promote an issue, run the existing small route until the checkpoint is ready, write the file, stage and commit it, and open the pull request through `pr-author`; no hook or gate file changes. Verified by `tests/scripts/claude-runtime/push-down-privacy-wording.Tests.ps1` and a review check that `git diff --name-only main...HEAD -- .claude/hooks .codex/hooks` is empty.
- [x] AC-34: `.claude/skills/cleanup-merged-worktrees/SKILL.md` and its bundle copy state that a worktree that no epic or parallel checkpoint recorded is removed through the skill's cleanup-manifest route. Verified by `tests/scripts/claude-runtime/push-down-privacy-wording.Tests.ps1` and `tests/scripts/claude-hooks/cleanup-merged-worktrees.SkillText.Tests.ps1` (passes).
- [x] AC-35: `.dev/active/1270-push-down-privacy-leaks/item-8b-worktree-removal-deferral.md` records the deferral decision and its four reasons (concurrent clean zero-commit worktree, invisible checkpoint references, base-ref staleness, runtime divergence). Verified by review check (file present with the four reasons).

Generators, mirrors, and toolchain

- [x] AC-36: `scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` reports no drift, `scripts/dev_tools/generate_codex_agent_variants.py --check` passes, and `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1` passes. Verified by those commands in the final QA loop.
- [x] AC-37: The bundle contract tests pass: `test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py`, `test_push_down_claude_pack_manifest_completeness.py`, `test_push_down_codex_and_agents_pack_manifest_completeness.py`, `test_push_down_pack_manifest_dependency_closure.py`, and `extensions/drm-copilot/test/lib/push-down/push-down-bundle-manifest-completeness.test.ts`. Verified by the final QA loop.
- [ ] AC-38: The full seven-stage toolchain passes in one clean pass for TypeScript, PowerShell, and the touched Python tests, with parallel test runs only, the full suite run only at the Phase 0 baseline and the final QA loop, and no coverage regression on changed lines against the Phase 0 baseline. Verified by the final QA evidence under `.dev/active/1270-push-down-privacy-leaks/evidence/`.
- [x] AC-39: No file added or changed by this branch, including evidence, contains a real name, personal email address, or home path; evidence records repository-relative paths only. Verified by a review check that runs the PD1 to PD4 patterns over `git diff main...HEAD` added lines (only synthetic segments match) and a case-insensitive search of the same lines for the configured git user name (zero matches; the evidence records the count only).

## Risks & Mitigations

- Missed mirror copy or hand-edited generated file: every generated target is changed through its source and checked with `-Check`; hand-maintained mirrors are edited in the same task as their source; contract and parity tests fail on a missed copy.
- Fixture consistency: author replacements are applied to whole fixture sets so text-to-text comparisons stay equal.
- Personal values leaking into evidence: findings and validation errors never print the matched or supplied value; evidence records counts and relative paths.
- Machine-dependent tests: the repository gate reads tracked files and static patterns only; PD5 is tested through an injected provider.
- CI-only differences: vectors are matched as text and never joined as paths; the repository gate uses forward-slash relative paths.
- File size: the guard is a new module; Markdown is exempt; no production file approaches 800 lines.

## Rollout & Follow-up

- Release/rollout steps: merge through a pull request; destinations receive the fix on their next push-down after the extension payload is rebuilt and reinstalled.
- Post-fix monitoring or clean-up tasks: `testResults.xml` and `virtual/` follow-up recorded in `follow-up-tracked-artifacts.md`; item 8(b) deferral recorded in `item-8b-worktree-removal-deferral.md`.
- Links: issue #1270 (https://github.com/drmoisan/drm-copilot/issues/1270); research `research/2026-12-03-push-down-privacy-leaks-research.md`.
