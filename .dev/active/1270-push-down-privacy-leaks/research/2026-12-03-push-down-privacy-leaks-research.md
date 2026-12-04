# Research: push-down-privacy-leaks (Issue #1270)

- Issue: #1270
- Branch: bug/push-down-privacy-leaks-1270
- Research scope: items 1 to 8 of `issue.md`, the regression guard, and the generator and contract-test touchpoints.
- Method: Read, Grep, and Glob over the worktree. No command was run; facts that need `git ls-files` or `git show` are marked for the orchestrator to confirm.
- Personal data: this artifact names no user, home path, or address. Paths of the form `C:\Users\<user>\...` are placeholders.

## Summary of Recommendations

| Item | Recommendation |
|---|---|
| 1 | Remove `permissions.additionalDirectories` from `.claude/settings.json` and its bundle copy; remove the matching `claude:permission:additionalDirectories` entry from `config/harness-parity-matrix.json`. Do not derive at install time. |
| 2 | Replace the two `worktree_path` examples with `<repo-root>/.claude/worktrees/agent-0f1c2d` and `<repo-root>/.claude/worktrees/agent-91ee43`; reword the `TestCadenceDiagnostic.psm1` comment so it names no `/home/<account>/` literal; replace real home paths and the owner's given name in test files and fixtures with synthetic values. |
| 3 | Default author `repository owner`; optional `author` override parameter on both MCP tools, the VS Code command path, and the PowerShell script; remove the `git config user.name` and `USERNAME` lookups. No repository-level setting. |
| 4 | Change `renderPushDownSummary` (single renderer shared by all three publishers) to write `repo_root: "<bundle-root>"` and `destination_root: "."`; change `exclusionReportPayload` to write the destination-relative manifest path. |
| 5 | Option B: the atomic plan contract resolves the three templates only through `resolve_policy_audit_template_asset`; add that tool to the `atomic-executor` tool list. |
| 6 | `config/orchestration-routing.json` `model_budget.fable_policy` is the single authority for the default; reword the five "default `disabled`" statements; `epic-plan` (preparation) and `epic-orchestrate` (execution) children always receive the resolved marker line. |
| 7 | One PowerShell scanner module plus a `RepoGate` Pester test for CI, one TypeScript guard called from `applyPushDownPlan` for all publishers, both pinned to one pattern file and one synthetic vector corpus. |
| 8 | (a) Implement as documentation only: the gate already admits the Write of an extension-less root file, and the existing small route supplies the checkpoint for staging. (b) Reasoned deferral: the cleanup-manifest branch already sanctions such removals, and a new allow leg can remove a concurrent session's clean, zero-commit worktree. |

## Item 1: `permissions.additionalDirectories` in pushed-down `.claude/settings.json`

Current state (verified):

- Source: `.claude/settings.json`, `permissions.additionalDirectories`, one entry: an absolute Windows path under the user's home directory ending in `repos\drm-copilot\.claude\skills\execute-hard-lock`.
- Bundle copy: `extensions/drm-copilot/resources/claude-customizations/.claude/settings.json`, identical entry.
- Publisher code: no code under `extensions/drm-copilot/src/lib/push-down/` names `settings.json` or `permissions`; the Claude layer copies the file as payload text (`buildClaudeLayer` in `claude-customizations.ts`, `passthroughRewrite`). Nothing rewrites the key.
- Generator: `.claude/settings.json` is not a generated target (`config/harness-parity-matrix.json` entry `claude:permission:additionalDirectories` has disposition `native`).
- Tests asserting the literal: none. `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py` lists `.claude/settings.json` as a distributable path whose bundle text must equal the source, so source and bundle must change together.
- Inventory coupling: `scripts/harness/HarnessInventory.psm1` emits one `claude` `permission` feature per `permissions` sub-property of `.claude/settings.json`. Removing the key without removing the matrix entry makes `config/harness-parity-matrix.json` hold an orphan, which `tests/scripts/harness/HarnessParityMatrix.RepoGate.Tests.ps1` reports (orphan rule exercised in `tests/scripts/harness/HarnessParityMatrix.Tests.ps1`).

Recommendation: remove.

- The entry points at the repository's own `.claude/skills/execute-hard-lock` folder. In a destination, a derived value would point inside the destination's project directory, which Claude Code already reads, so a derived entry adds nothing.
- In this repository the entry is a committed absolute home path, which the owner constraint forbids in any committed file.
- Remove the key from both copies, and remove the `claude:permission:additionalDirectories` object from `config/harness-parity-matrix.json` in the same change.
- Rejected alternative: derive at install time. It adds a settings merge to the Claude publisher (today there is none), a new TypeScript code path with its own coverage, and produces a redundant value.

## Item 2: Absolute user-home paths

Search patterns used: drive-letter paths under `Users` (any separator, case-insensitive), `/Users/<letter>`, `/home/<letter>`; cross-checked by a literal case-insensitive search for `Users\`, `Users/`, and `/home/`.

### Push-down surfaces and their bundles

| File | Finding | Generated? | Source of truth |
|---|---|---|---|
| `.claude/settings.json` | `additionalDirectories` entry (item 1) | No (native) | itself |
| `extensions/drm-copilot/resources/claude-customizations/.claude/settings.json` | same | bundle copy | `.claude/settings.json` |
| `.claude/skills/cleanup-merged-worktrees/SKILL.md` | two `worktree_path` values in the manifest example JSON | No (no `.agents` copy, no substitutions file) | itself |
| `extensions/drm-copilot/resources/claude-customizations/.claude/skills/cleanup-merged-worktrees/SKILL.md` | same | bundle copy | `.claude/skills/cleanup-merged-worktrees/SKILL.md` |
| `.claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1` | comment in the JUnit path routing function names a Linux runner workspace under `/home/runner/work/` | No | itself (four copies kept equal by hand) |
| `.agents/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1` | same | No | same |
| `extensions/drm-copilot/resources/claude-customizations/.claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1` | same | bundle copy | same |
| `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1` | same | bundle copy | same |

- `.codex/`, `.github/`, `AGENTS.md`, `.mcp.json`, `extensions/drm-copilot/resources/customizations/`, `resources/ci-workflows/`, and `resources/claude-dir-customizations/` hold no home path. The literal cross-check also matched URL paths such as `https://api.example.com/users/${id}` in `.github/agents/expert-react-frontend-engineer.agent.md`, prose "users/groups", and the regex literals of `preserve_scan_host_tokens` in `.claude/skills/cleanup-merged-worktrees/scripts/cleanup_worktrees_preserve_lib.sh`; none is a home path, and the guard patterns in item 7 do not match them.
- `TestCadenceDiagnostic.psm1`: the regex on the next line, `'^(?:[A-Za-z]:)?/(?:a|home/runner/work)/...'`, holds no `/home/` substring (the text is `|home/`), so only the comment needs rewording, for example "Linux `/home/<runner>/work/<repo>/<repo>/`". The runner account is not personal data, but rewording avoids an allowlist entry. The test `tests/scripts/claude-skills/test-execution-policy/TestCadenceDiagnostic.Tests.ps1` does not pin the comment. The four copies must stay equal; the file is listed in `tests/scripts/claude-runtime/data/runtime-tier-ledger.json` (ledger entry 0016 `## Files Changed`), which records paths only, not hashes.
- `cleanup-merged-worktrees/SKILL.md`: `tests/scripts/claude-hooks/cleanup-merged-worktrees.SkillText.Tests.ps1` pins skill text but not the example paths. The skill is not in `PINNED_FROZEN_SURFACE_HASHES`.
- Other mentions of the owner's handle in pushed files are the published npm package scope of the MCP server (`.codex/config.toml`, `.mcp.json`, `scripts/harness-generation/sources/mcp-servers.json`, bundles) and the VS Code publisher id in `package.json`. They are published identifiers, not home paths, and must stay; the guard does not match them because they are neither paths nor the `git config user.name` value (that value contains a space).

### Emails and the git user name in push-down surfaces

- No email address is present under `.claude`, `.agents`, `.codex`, `.github`, or `extensions/drm-copilot/resources/` (regex `[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}`).
- The `git config user.name` value appears in `extensions/drm-copilot/resources/powershell/PoshQC/PoshQC.psd1` (module manifest `Author`, `CompanyName`, `Copyright`) and its repository copy `scripts/powershell/PoshQC/PoshQC.psd1`, and in the three `LICENSE` files. `resources/powershell/` is extension runtime content, not push-down payload: the harness reads only `resources/<ecosystem bundle>` and `resources/ci-workflows` (`ECOSYSTEM_BUNDLE_DIRECTORIES` in `push-down-ecosystem-registry.ts`, `CI_BUNDLE_DIRECTORY` in `push-down-ci-workflows.ts`). Decision (autonomous mode): leave the copyright and manifest authorship unchanged; they are deliberate attribution and are outside the guard scope.

### Tests and fixtures (not pushed down; owner constraint applies)

- Real home path of the owner in a test command string: `tests/scripts/claude-hooks/enforce-epic-merge-gate.Authorization.Tests.ps1`, `tests/scripts/claude-hooks/enforce-epic-merge-gate.TriggerScoping.Tests.ps1`, `tests/scripts/claude-hooks/hook-command-parser.AcceptanceCases.Tests.ps1`, `tests/scripts/claude-hooks/hook-command-invocation.Tests.ps1`, `tests/scripts/codex-hooks/enforce-epic-merge-gate-trigger-scoping.Tests.ps1`, `tests/scripts/codex-hooks/hook-command-invocation.Tests.ps1`. Each holds one `cd <home path>\repos\<repo>-wt\<stamp> && gh pr merge --merge 688` string; replace the account segment with `example`. The assertions are on the PR number, so the change is behavior-neutral.
- The owner's given name as a synthetic account: `extensions/drm-copilot/test/command-runtime.test.ts` (`/home/<given name>` and `C:/Users/<given name>`), and an `<given name>@example.test` address in `extensions/drm-copilot/test/fixtures/collect_commit_context.no_staged.fixture.txt` and `collect_commit_context.staged.fixture.txt`.
- The `git config user.name` value as a commit author: the two `collect_commit_context.*.fixture.txt` files above; `tests/fixtures/cleanup_worktrees/expected/report.residual_unique_doc.out`; `tests/fixtures/cleanup_worktrees/scenarios/*/rev-list.*.out` (seven files); `tests/shell/test_cleanup_worktrees_classification.bats`; `tests/scripts/dev_tools/test_new_active_feature_folder_part3.py`. Replace with a synthetic author such as `Example Author`; each consumer compares fixture text with fixture text, so the replacement must be applied consistently within each fixture set.
- All other test and fixture paths found (`C:/Users/Example`, `/home/example`, `/home/u`, `C:/Users/operator`, `/home/runner`, `C:/Users/dev`, `exampleaccount`) are synthetic and need no change.
- Unknown tracking status (orchestrator to confirm with `git ls-files`): `testResults.xml` at the repository root (17 home-path occurrences) and `virtual/debug-artifacts*/` (conversion reports naming the hard-lock path). `.gitignore` names neither. If tracked, delete them or replace the content; if untracked, no action.
- Out of scope by policy: `.dev/` evidence files that record the owner's home path. Evidence is append-only and must not be edited; they are not push-down payload.

## Item 3: Potential-entry author

Current state (verified):

- `new_potential_bug_entry` (in-process TypeScript): `extensions/drm-copilot/src/lib/new-potential-bug-entry.ts` (`renderContent` replaces `- Author: name`; `defaultGitConfigLookup`; `defaultEnvLookup`; `getAuthor` reads `user.name`, then `USERNAME`, then `Unknown`; `createBugEntry` takes `authorProvider`), wired by `extensions/drm-copilot/src/lib/new-potential-bug-entry-service-call.ts` (`newPotentialBugEntryServiceCall`), called from `RepoAutomationService.newPotentialBugEntry` in `src/repo-automation-service.ts`.
- `new_potential_entry` (PowerShell child process): `RepoAutomationService.newPotentialEntry` runs the bundled `extensions/drm-copilot/resources/templates/new-potential-entry.ps1` with `-ShortName`, `-TemplateRoot`, and optionally `-DevelopmentDocsRoot`. The script's `Get-AuthorName` reads `git config user.name`, then `USERNAME`, then `Unknown`; `Convert-TemplateContent` replaces `- Author: name` and `<name>`. Repository copy: `scripts/dev-tools/new-potential-entry.ps1`, kept equal by `tests/scripts/dev-tools/new-potential-entry.CopyParity.Tests.ps1`.
- Python CLI used by `.vscode/tasks.json`: `scripts/dev_tools/new_potential_bug_entry.py` (`get_author`, `default_git_config_lookup`).
- MCP schemas: `new_potential_entry` and `new_potential_bug_entry` in both `src/mcp-tool-definitions.ts` and `src/mcp-repo-automation-tool-definitions.ts` (`workspace_root`, `short_name`, `additionalProperties: false`); input parsing in `src/mcp-tool-inputs.ts`; handler `src/mcp-handlers/feature-entry-handlers.ts`; dispatch in `src/mcp-tools.ts`; VS Code commands in `src/repo-automation-command-registration-feature-workflows.ts`; service contract `src/repo-automation-service-contract.ts`.
- The `packages/mcp-server` package has no implementation of these tools; it serves the extension's tool set.
- Templates carrying `- Author: name`: `extensions/drm-copilot/resources/feature-templates/potential/template.md`, `extensions/drm-copilot/resources/feature-templates/bug/potential_bug.md`, `.dev/potential/template.md`, `.dev/templates/bug/potential_bug.md`. The placeholders stay; only the substituted value changes.

Recommendation:

- Default: the literal `repository owner` in all three implementations (TypeScript `getAuthor` replaced by a pure `resolveAuthor(override?: string): string`; PowerShell `Get-AuthorName -Author`; Python `get_author`). Remove the `user.name` and `USERNAME` lookups; `defaultGitConfigLookup` loses its only caller and is removed with its tests.
- Override: optional `author` string property on both MCP tool schemas (both definition files), parsed in `mcp-tool-inputs.ts`, threaded through the service contract, the service call, and `-Author` on the PowerShell script. Validation: trimmed, non-empty, single line (no CR or LF), and no `<`/`>`; an invalid value is an input error, not a silent fallback.
- Repository-level setting: rejected. It needs a new key in `config/orchestration-routing.json` (a routing file) or a new config file, read in three languages; the parameter satisfies the owner's "or".
- Tests to update: `extensions/drm-copilot/test/lib/new-potential-bug-entry.test.ts`, `test/lib/new-potential-bug-entry-service-call.test.ts`, `test/extension.new-potential-bug-entry-inprocess.test.ts`, `test/mcp-repo-automation-tool-definitions.test.ts`, `test/mcp-server.test.ts` and `test/mcp-server-test-service.ts` (schema and dispatch), `test/repo-automation-dispatch.test.ts`, `test/extension.workflow-commands.test.ts` (argv for `newPotentialEntry`); `tests/scripts/dev-tools/new-potential-entry.Tests.ps1`, `new-potential-entry.EntryGuards.Tests.ps1`, `new-potential-entry.TemplateRoot.Tests.ps1`, `new-potential-entry.CopyParity.Tests.ps1`; `tests/scripts/dev_tools/test_new_potential_bug_entry.py`. All tests use synthetic override values (for example `Example Author`).
- The `newPotentialEntry` argv comment (D-P4) keeps the default argv byte-identical when no override is passed; pass `-Author` only when an override is supplied.

## Item 4: Push-down records

Record shape (verified): `PushDownSummaryPayload` in `extensions/drm-copilot/src/lib/push-down/copilot-customizations-engine.ts`, rendered by `renderPushDownSummary` and written by `writeSummaryArtifact` to `<artifactRoot>/<artifactDirectory>/push-down-<yyyyMMddTHHmmssZ>.json`. Keys: `repo_root`, `destination_root`, `started_at`, `finished_at`, `created_count`, `overwritten_count`, `rewritten_reference_count`, `placeholder_rewrite_count`, `unmatched_references`, `files[]` (`relative_path`, `destination_status`, counts, `unmatched_references`, optional `action`). The Claude publisher appends `exclusions` through `appendExclusionsToArtifact` and `exclusionReportPayload` in `claude-exclusion-filter.ts`.

Where absolute paths are written:

- `repo_root`: `PushDownSummary.repoRoot`. Through the MCP tools (`push-down-service-call.ts` calls `pushDownHarness`), `runPushDownPipeline` receives `repoRoot: bundleRoot(lastEcosystem)`, the absolute bundle folder under the installed extension (`push-down-harness.ts`), which lies under the user's home directory.
- `destination_root`: the absolute destination workspace path.
- `exclusions.manifest_path`: `report.manifestPath`, built as `<destinationRoot>/<EXCLUSION_MANIFEST_RELATIVE_PATH>` in `claude-exclusion-filter.ts`.
- `files[].relative_path` is already relative.
- Artifact directory per publisher: `artifacts/claude-customizations` (`claude-customizations.ts`), `artifacts/codex-and-agents-customizations` (`codex-agents-customizations.ts`), `artifacts/copilot-customizations` (`copilot-customizations-engine.ts`); `applyPushDownPlan` in `push-down-apply.ts` falls back to `artifacts/push-down`. The harness passes `artifactRoot: options.destinationRoot`, so records land in the destination. The Claude `.gitignore` merge (`claude-gitignore-merge.ts`) adds no `artifacts` rule, so a destination can commit these records.
- Single choke point: all three publishers (`pushDownCustomizations` in `claude-customizations.ts`, `codex-agents-customizations.ts`, `copilot-customizations.ts`) and `pushDownHarness` reach `applyPushDownPlan`, which calls `writeSummaryArtifact`.

Readers and validators:

- No production code reads a `push-down-*.json` record. `detect_push_down_integration` and `validate_push_down_integration` (`src/lib/push-down-integration/integration-detect.ts`, `integration-validate.ts`, `integration-validate-artifacts.ts`, `integration-ecosystems.ts`) read `.push-down-manifest.json` (`push-down-destination-manifest.ts`, file keys are relative, no roots) and `.push-down-integration-needed.json` (`integration-items.ts`, relative paths validated by `describeInvalidRelativePath`). Neither file holds an absolute path.
- The Python reference CLIs (`scripts/dev_tools/push_down_copilot_customizations.py` and the Claude and Codex CLIs that use it) render the same keys, write under this repository's gitignored `/artifacts`, and are not reachable from the extension. Leave them unchanged; their tests (`tests/scripts/dev_tools/test_push_down_*`) assert Python output only.
- TypeScript tests touching the record: `extensions/drm-copilot/test/lib/push-down/copilot-customizations.test.ts` (`renderPushDownSummary` key set and per-file names; key set unchanged by the recommendation), `claude-exclusion-filter.test.ts` (`exclusionReportPayload` keys and a relative `manifest_path`), `push-down-harness.test.ts`, `push-down-service-call.test.ts`, `claude-customizations.test.ts`, `codex-agents-customizations.test.ts`, `copilot-customizations-engine.test.ts`, `claude-layer.test.ts`, `push-down-shared-layer.test.ts`, `test/repo-automation-service.push-down-claude.test.ts`. Each must be checked for value assertions on `repo_root`, `destination_root`, or `manifest_path` and updated with the reason.

Placeholder design:

- Keep the key set and types, so `copilot-customizations.test.ts` key-set assertions and any external consumer keep parsing.
- `repo_root`: the constant `"<bundle-root>"` (exported as `RECORD_BUNDLE_ROOT_PLACEHOLDER`). One constant for every publisher; the ecosystem is already implied by the artifact directory.
- `destination_root`: the constant `"."`, because the record lives in the destination.
- `exclusions.manifest_path`: `EXCLUSION_MANIFEST_RELATIVE_PATH`.
- Change only the renderers (`renderPushDownSummary`, `exclusionReportPayload`); the in-memory `PushDownSummary` keeps absolute roots, because it is returned to the MCP caller and never written.

## Item 5: Policy audit templates in plans

Current state (verified):

- The four `atomic-plan-contract` copies (`.claude/skills/atomic-plan-contract/SKILL.md`, `.agents/skills/atomic-plan-contract/SKILL.md`, and the two bundle copies) state under "Final-phase self-review" that the task walks the templates "under `.dev/templates/policy_audit/`". The skill is not generated (no substitutions file).
- `tests/scripts/dev_tools/test_single_pass_preflight_contracts.py` pins the literal `` `.dev/templates/policy_audit/` `` in every contract copy.
- `resolve_policy_audit_template_asset`: TypeScript `resolvePolicyAuditTemplateAssetResult` in `src/repo-automation-service-workflows.ts`, `resolveBundledPolicyAuditTemplateAsset` and `copyBundledPolicyAuditTemplateAsset` in `src/policy-audit-template-assets.ts`, selectors `template`, `agents`, `code-review-template`, `feature-audit-template` (`POLICY_AUDIT_TEMPLATE_ASSET_SELECTORS` in `src/workflow-command-arguments.ts`), bundled files under `extensions/drm-copilot/resources/templates/policy_audit/`. The tool is already used by `policy-audit-template-usage` and `feature-review-workflow` (all copies), enabled for Codex in `.codex/config.toml`, and named in `scripts/harness-generation/sources/mcp-servers.json`.
- `atomic-executor`, which runs the self-review task, does not have the tool: its `tools:` list (generated from `scripts/harness-generation/sources/agents/atomic-executor.json`) holds the four `run_poshqc_*` tools and `validate_orchestration_artifacts` only.
- Push-down never writes `.dev/templates/`; feature templates are served from `resources/feature-templates` by the MCP tools, so template delivery through MCP is the established pattern.

Comparison:

- Option A, publish templates with push-down: a new delivered tree (four files) in one or both ecosystem bundles, pack-manifest entries, completeness and dependency-closure tests, destination-manifest ownership and conflict handling for edited templates, a third copy to keep in sync with `.dev/templates/policy_audit/` and `resources/templates/policy_audit/`, and a fixed `.dev/` path that is wrong for destinations whose development-docs root is `docs/features`.
- Option B, resolve only through the MCP tool: edit one sentence in four contract copies, update `test_single_pass_preflight_contracts.py`, add `mcp__drm-copilot__resolve_policy_audit_template_asset` to `atomic-executor` (source `scripts/harness-generation/sources/agents/atomic-executor.json`, regenerated `.claude/agents/atomic-executor.md`, its Codex variants and bundle copies), and update the `## Tool Routes by Agent` bullet of the `execution-environment` brief in its four copies.

Recommendation: Option B. Wording for the contract: the self-review task resolves the policy-audit, code-review, and feature-audit templates through `resolve_policy_audit_template_asset` (selectors `template`, `code-review-template`, `feature-audit-template`) and reads each returned `bundledSourcePath`; the self-review artifact records the selector names, never the returned absolute path. Also check `tests/scripts/claude-runtime/planning-contract-wording.Tests.ps1`, `less-evidence-contract.Tests.ps1`, `parallel-gate-wording.Tests.ps1`, and `test-cadence-wording.Tests.ps1` for phrases near the changed sentence; the template files they pin (`.dev/templates/policy_audit/*`, `resources/templates/policy_audit/*`) are unchanged. The Copilot files `.github/agents/staged-review.agent.md`, `.github/agents/epic-review.agent.md`, and `.github/prompts/review-epic.prompt.md` also cite `.dev/templates/policy_audit/`; they are review surfaces, not the plan contract, and are out of scope.

## Item 6: `fable_policy` default

Statements of the default (verified):

| File | Statement | Generated? |
|---|---|---|
| `config/orchestration-routing.json` (`model_budget.fable_policy`) | `"available"` | no; bundle copies `extensions/drm-copilot/resources/config/orchestration-routing.json` and `resources/claude-customizations/config/orchestration-routing.json` |
| `.claude/skills/orchestrate/SKILL.md`, `## Model Selection` step 1 | "default `disabled`" | no |
| `.claude/skills/epic-orchestrate/SKILL.md`, `## Model Selection` | "Default `fable_policy` is `disabled` when the marker is absent" | no; hash-pinned in `PINNED_FROZEN_SURFACE_HASHES` |
| `.claude/skills/parallel-orchestrate/SKILL.md`, `## Model Selection` | "is `disabled` when the marker is absent" | no |
| `.claude/skills/parallel-plan/SKILL.md`, `## Preparation Fan-Out` area | "The default is `disabled` when the marker is absent" | no |
| `.claude/rules/orchestrator-state.md` | "defaulting to `disabled`" | yes, from `scripts/harness-generation/sources/rules/orchestrator-state.md` |

- No code default exists: `Resolve-DelegationModel` in `.claude/lib/model-routing/ModelRouting.psm1` takes a mandatory `-FablePolicy`; `resolve_delegation_model` in `scripts/dev_tools/resolve_delegation_model.py` takes a required argument; the validators (`scripts/dev_tools/_orchestrator_state_model_routing.py`, `_parallel_planner_state_routing.py`, `.claude/lib/orchestrator-state/OrchestratorStateModelReceipts.psm1`, `extensions/drm-copilot/src/lib/validate/parallel-planner-state-routing.ts`) check the enum and the clamp only. `tests/scripts/claude-lib/model-routing/ModelRouting.Parity.Tests.ps1` pins the `disabled` literal, not the configured value.
- Codex: no `.agents/` or `.codex/` file mentions `fable_policy`; Codex routing uses exact model slugs (`codex-model-routing`). Not applicable.
- `.claude/agents/epic-planner.md`, `.claude/agents/epic-orchestrator.md`, `.claude/skills/epic-run/SKILL.md`, and `.claude/agents/parallel-planner.md` do not mention `fable_policy`.

Delegation prompts to child orchestrators today:

- `epic-plan` preparation children: the literal preparation-mode kickoff line in `## Preparation-Mode Child Delegation` (`Preparation mode: true. route_id: preparation. ...`). No model-budget marker, so each child falls back to the skill default `disabled`. The Claude text comes from `scripts/harness-generation/sources/skills/epic-plan.substitutions.json` applied to `.agents/skills/epic-plan/SKILL.md`.
- `epic-orchestrate` execution children: `## Model Selection` says the prompt appends `model_budget.fable_policy: <disabled|available|preferred>.` but does not say where the value comes from. `.claude/agents/epic-orchestrator.md` `## Delegation Model` cites the epic-mode kickoff line only.
- `parallel-orchestrate`: the kickoff list in `## Parallel-Mode Kickoff Parameter` (item 5 is the marker line) and `## Model Selection`. `parallel-plan` appends the marker to its kickoff artifact.

These explain the observed receipts: preparation children (no marker) recorded `disabled`, while a coordinator that read the configuration recorded `available`.

Minimal consistent change:

1. Each of the five statements becomes: when the marker is absent, the value is `model_budget.fable_policy` in `config/orchestration-routing.json`, which is the single authority for the default. `orchestrate` step 1 states this explicitly (owner request).
2. `epic-plan`: append `model_budget.fable_policy: <value>.` to the preparation kickoff line, where `<value>` is the owner-specified value or else the configured value, through the substitutions file (Claude only).
3. `epic-orchestrate` `## Model Selection` and `.claude/agents/epic-orchestrator.md` `## Delegation Model` (source `scripts/harness-generation/sources/agents/epic-orchestrator.md`): every child prompt carries the resolved line; the coordinator never omits it.
4. Same sentence in `parallel-orchestrate` and `parallel-plan`.
5. Add a wording contract test (Pester, `tests/scripts/claude-runtime/`) that fails on "default `disabled`" wording in any of these files and their bundles and requires the config-authority sentence.

`Test-PreparationModeDelegation` uses `Contains` on its two markers, so an appended marker does not change classification.

## Item 7: Privacy regression guard

Existing structure (verified):

- Host-token precedent: `preserve_scan_host_tokens` in `.claude/skills/cleanup-merged-worktrees/scripts/cleanup_worktrees_preserve_lib.sh`, pattern set `cleanup-wt-host-tokens-v1`, ids HT1 (drive-letter `users`), HT2 (WSL `/mnt/<d>/users/`), HT3 (`/home/<name>`), HT4 (8.3 short names), HT5 (email), HT6 (`%USERPROFILE%`-style variables). Bash, scoped to memory consolidation; not reusable from PowerShell or TypeScript.
- `Invoke-PoshQCLeakScan` (PoshQC) scans Pester files for leaked test state; it is unrelated to personal data and should not be extended.
- Repository gates as Pester tests: `tests/scripts/ci/FileSizePolicy.RepoGate.Tests.ps1` (imports `scripts/ci/FileSizeBaseline.psm1`), `tests/scripts/harness/HarnessParityMatrix.RepoGate.Tests.ps1`. They run in the existing `poshqc / PowerShell QC shard <n>` jobs with no workflow change and are assigned to a shard automatically.
- Constant-to-config parity precedent: `ModelRouting.psm1` hard-codes literals that `ModelRouting.Parity.Tests.ps1` pins to `config/orchestration-routing.json`.
- Publisher write path: `applyPushDownPlan` in `push-down-apply.ts` iterates `plan.entries` (`PlannedEntry` with `kind: "payload"` and `payloadText`, or `kind: "delivery"`) before any write, then writes the destination manifest and the record.

Recommended design:

- Pattern authority: `config/push-down-privacy-patterns.json` (`schema_version` 1; `patterns[]` with `id`, `source`, `flags`; `allow[]` for the noreply rule). Patterns use the common ECMAScript and .NET subset.
- CI: `scripts/ci/PushDownPrivacyScan.psm1` with pure `Find-PushDownPrivacyFinding -Text -RelativePath -GitUserName -Pattern` and a file-enumeration seam, and `tests/scripts/ci/PushDownPrivacy.RepoGate.Tests.ps1` that scans the push-down payload roots `extensions/drm-copilot/resources/claude-customizations`, `codex-and-agents-customizations`, `customizations`, `ci-workflows`, and `claude-dir-customizations` and expects zero findings. The bundle-equals-source contract tests carry the result back to `.claude`, `.agents`, `.codex`, and `.github`. The repository gate scans only the static patterns; it does not read `git config` (a test must not read machine configuration, and the value is unset on GitHub runners).
- Publishers: `extensions/drm-copilot/src/lib/push-down/push-down-privacy-guard.ts` with pure `findPrivacyFindings(text, relativePath, gitUserName)` and `assertNoPrivacyFindings`, called at the start of `applyPushDownPlan` over every payload entry's `payloadText`, and over the rendered record and manifest text before they are written. A finding throws before any write, naming the relative path and pattern id only (never the matched text). The `git config user.name` value comes from an optional `gitUserName` provider on the options, defaulted in `push-down-service-call.ts` through the existing `CommandRunner` pattern (`defaultGitConfigLookup` shape). Dry runs report findings as errors as well.
- Parity: the TypeScript module holds the pattern constants; a Jest test pins them to `config/push-down-privacy-patterns.json` (read from the repository at test time). A shared synthetic corpus `tests/fixtures/push-down-privacy/vectors.json` (`text`, `gitUserName`, expected ids) is run by both the Jest test and a Pester unit test, so both implementations agree on every vector.

Detection requirements:

| Id | Requirement | Pattern rule |
|---|---|---|
| PD1 | Windows drive-letter path under the Users folder, either separator | `[A-Za-z]:` then one or more `\` or `/`, then `Users` (case-insensitive), one or more separators, then a segment whose first character is a letter or digit. A placeholder segment such as `<user>` does not match. |
| PD2 | macOS `/Users/<name>/` | `/Users/` (case-sensitive), then a segment starting with a letter or digit and ending at `/`. Case-sensitive so that URL paths such as `/users/${id}` do not match. |
| PD3 | Linux `/home/<name>/` | `/home/`, a segment starting with a letter or digit, then `/`. |
| PD4 | Email other than a noreply address | `[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}`; allowed when the local part or the domain contains `noreply` (case-insensitive). |
| PD5 | The `git config user.name` value | Case-insensitive literal match of the trimmed value; skipped when the value is empty or unset. Publisher leg only. |

- Self-match check: the pattern file and both modules hold regex source text (character classes follow each literal prefix), so neither matches its own patterns; the vectors file lives under `tests/` and is never pushed down.
- Allowlist: none at the start. All current findings are removed at the source (items 1 and 2). A later allowlist, if needed, follows `config/poshqc-leak-allowlist.json` (each entry has a reason; a stale entry fails).
- Rejected: a new `ci.yml` job (needs `CI Required Gate` `needs:` and brief updates), a step in `poshqc / PowerShell QC static` (changes a fact the brief states), and a bash scanner (not callable from TypeScript publishers).

## Item 8: Gate evaluations

### (a) Small-change route for one non-code root file

- `Test-ImplementationPath` in `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` (Codex twin in `.codex/hooks/`) treats only paths ending in `.py`, `.ps1`, `.psm1`, `.ts`, `.tsx`, `.js`, `.jsx`, `.cs`, `.json`, `.yml`, or `.yaml` as implementation paths. A Write of `LICENSE` is therefore not gated.
- `git add` and `git commit` are always classified (`Test-ImplementationCommand`, index 0) and need `Test-OrchestrationReady`: `issue-num`, `feature-folder` under an active area, `route_id` (or `path_selected`), and `lifecycle_ready` true. The existing small route (`config/orchestration-routing.json` `routes.small`) run through `orchestrate` after promotion produces exactly that checkpoint.
- The bookkeeping leg cannot cover a root file: `bookkeeping_roots` entries must match `^[A-Za-z0-9._/-]+/$` (directories). The release allowance (`.claude/release-commit-allowance.json`) could list `LICENSE`, but it is release-scoped and this repository must not commit that file (`tests/scripts/claude-hooks/hook-release-allowance-context.Parity.Tests.ps1`).
- Assessment: implement-small-and-safe as documentation only. Add a short subsection to `.claude/skills/orchestrate/SKILL.md` (and its bundle copy) stating: promote an issue, run the small route so the checkpoint becomes ready, write the file, stage and commit it, and open the pull request through `pr-author`. No gate code changes and no gate is weakened. Risk: none to enforcement; the only risk is wording drift, which the four-copy contract tests already watch for the touched files.

### (b) `git worktree remove` for an unrecorded worktree

- Gates: `.claude/hooks/enforce-parallel-worktree-removal-gate.ps1` (`Get-ParallelWorktreeRemovalTargetDenial`: parallel allow, epic allow, planner branch from `enforce-worktree-removal-gate-planner.ps1`, then the cleanup-manifest branch through `Test-CleanupWorktreeManifestAuthorizesRemoval`, then deny) and `.claude/hooks/enforce-epic-worktree-removal-gate.ps1` (with `enforce-epic-worktree-removal-gate-resolution.ps1`). Codex has only the epic gate and the planner twin (`.codex/hooks/enforce-epic-worktree-removal-gate.ps1`, `enforce-epic-worktree-removal-gate-planner.ps1`, `hook-planner-worktree-removal.ps1`); there is no Codex parallel removal gate.
- A sanctioned route already exists: `cleanup-merged-worktrees` writes `artifacts/orchestration/cleanup-worktrees-manifest.json`, and the manifest branch allows a target that no checkpoint records.
- Risks of a new allow leg:
  - A concurrent session's freshly created worktree (including an isolated `.claude/worktrees/agent-*` worktree) is clean and has no commits beyond its base, so it meets the proposed condition while in active use. `git worktree remove` without `--force` refuses only a dirty or locked worktree.
  - "No checkpoint references it" can only be decided by reading `artifacts/` under every live worktree, because `artifacts/` is gitignored; a reference held in another session's memory or in an unwritten checkpoint is invisible.
  - "No commits beyond base" needs a base ref; a stale or missing `origin/<base>` produces a false "zero".
  - The two gates would need the same leg, and Codex has no parallel twin, so the runtimes would diverge.
- Assessment: reasoned deferral. Document in the `cleanup-merged-worktrees` skill that unrecorded worktrees are removed through its manifest route.

## Generator and Contract-Test Touchpoints

Generated outputs (edit the source, run `scripts/harness-generation/Invoke-HarnessGeneration.ps1`, then `-Check`; `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1` pins them):

- `.claude/rules/orchestrator-state.md` and its bundle copy, from `scripts/harness-generation/sources/rules/orchestrator-state.md` (item 6).
- `.claude/skills/epic-plan/SKILL.md` and its bundle copy, from `.agents/skills/epic-plan/SKILL.md` plus `scripts/harness-generation/sources/skills/epic-plan.substitutions.json` (item 6).
- `.claude/agents/epic-orchestrator.md`, Codex variants, and bundle copies, from `scripts/harness-generation/sources/agents/epic-orchestrator.md`/`.json` (item 6); then the `scripts/dev_tools/generate_codex_agent_variants.py --check` run.
- `.claude/agents/atomic-executor.md`, Codex variants, and bundle copies, from `scripts/harness-generation/sources/agents/atomic-executor.json` (item 5).

Hand-maintained mirrors (source and bundle edited together): `.claude/settings.json`; `cleanup-merged-worktrees/SKILL.md`; the four `TestCadenceDiagnostic.psm1` copies; the four `atomic-plan-contract` copies; `orchestrate`, `epic-orchestrate`, `parallel-orchestrate`, `parallel-plan` skills; `.claude/agents/parallel-orchestrator.md` (no change needed); the four `execution-environment` copies (item 5 tool route); `resources/templates/new-potential-entry.ps1` with `scripts/dev-tools/new-potential-entry.ps1`.

Contract tests to run: `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py`, `test_push_down_claude_pack_manifest_completeness.py`, `test_push_down_codex_and_agents_pack_manifest_completeness.py`, `test_push_down_pack_manifest_dependency_closure.py` (new `scripts/ci/` module is not manifested, so no change), `parallel_orchestrator_surface_expectations.py` (`PINNED_FROZEN_SURFACE_HASHES`: update the hashes of `.claude/agents/epic-orchestrator.md` and `.claude/skills/epic-orchestrate/SKILL.md`), `test_single_pass_preflight_contracts.py`, `tests/scripts/harness/HarnessParityMatrix.RepoGate.Tests.ps1`, `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`, `tests/scripts/dev-tools/new-potential-entry.CopyParity.Tests.ps1`, `extensions/drm-copilot/test/lib/push-down/push-down-bundle-manifest-completeness.test.ts`, the brief wording suites (`planning-contract-wording`, `test-cadence-wording`, `runtime-tier-wording`, `parallel-gate-wording`, and the parity suites that pin `## Hook Execution Context` and other sections of the four brief copies).

## Numeric Derivation Evidence

- Numeric spec.md acceptance criterion: the push-down payload holds 4 files with an absolute user-home path before the change and 0 after it.
- Complete Family: claude-customizations, codex-and-agents-customizations, customizations, ci-workflows, claude-dir-customizations
- Exhaustive Search Scope: the entire extensions/drm-copilot/resources payload tree of the repository worktree (all five push-down bundle folders), with the source surfaces .claude, .agents, .codex, .github checked as the bundle counterparts
- Inclusion Rules: a file under one of the five bundle folders whose text contains a drive-letter path under the Users folder, a /Users/<name> path, or a /home/<name> path
- Exclusion Rules: URL paths, prose containing the word users, regex source text whose character after the literal prefix is a bracket, published package or publisher identifiers
- Primary Search Strategy or Query Expression: Grep regex `(?i)[a-z]:[\\/]{1,2}Users[\\/]{1,2}|/Users/[A-Za-z]|/home/[A-Za-z]` over claude-customizations, codex-and-agents-customizations, customizations, ci-workflows, claude-dir-customizations (bundle folders under extensions/drm-copilot/resources), then file listing
- Primary Member Set: resources/claude-customizations/.claude/settings.json, resources/claude-customizations/.claude/skills/cleanup-merged-worktrees/SKILL.md, resources/claude-customizations/.claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1, resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1
- Primary Count: 4
- Cross-check Search Strategy or Query Expression: case-insensitive literal Grep `Users\\|Users/|/home/` over the whole extensions/drm-copilot/resources tree covering claude-customizations, codex-and-agents-customizations, customizations, ci-workflows, claude-dir-customizations, with each hit classified by hand against the inclusion and exclusion rules
- Cross-check Member Set: resources/claude-customizations/.claude/settings.json, resources/claude-customizations/.claude/skills/cleanup-merged-worktrees/SKILL.md, resources/claude-customizations/.claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1, resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1
- Cross-check Count: 4
- Member-set Comparison: the normalized primary and cross-check member sets are equal; the cross-check's extra hits (URL paths in a Copilot agent, prose in an instruction and two feature templates, and the regex literals in `cleanup_worktrees_preserve_lib.sh`) are excluded by the exclusion rules.

## Test Strategy

- Unit (Jest, `extensions/drm-copilot/test/lib/push-down/`): `push-down-privacy-guard.test.ts` (PD1 to PD5 positive and negative, noreply allowed, placeholder segments allowed, empty user name skipped, finding message names path and id only); `push-down-apply` test that a finding throws before any write through an in-memory filesystem; `renderPushDownSummary` and `exclusionReportPayload` placeholder values; corpus test over `tests/fixtures/push-down-privacy/vectors.json`; pattern-to-config parity test.
- Unit (Pester): `tests/scripts/ci/PushDownPrivacyScan.Tests.ps1` (pure function over the same vectors), `tests/scripts/ci/PushDownPrivacy.RepoGate.Tests.ps1` (zero findings), the item 6 wording contract test, and updated `new-potential-entry` suites.
- Potential entries: default `repository owner`, override honored, invalid override rejected, no `git` call (assert the runner receives no `git config` call).
- Settings: a contract assertion that neither `.claude/settings.json` copy has `permissions.additionalDirectories`.
- All values in tests are synthetic (`Example Author`, `C:/Users/example`, `/home/example/`, `someone@example.invalid`, `noreply@example.invalid`).
- Cadence: full suites only at the Phase 0 baseline and the final QA loop; task checks run their selections through the launcher; all gates are parallel runs.
- New TypeScript production file needs its own `coverageThreshold` entry in `extensions/drm-copilot/jest.config.cjs`; new PowerShell module is in the PoshQC coverage population by derivation.

## Pre-Mortem

- Review checklists: a reviewer can fail the change for an incomplete mirror set or a hand-edited generated file. Mitigation: the plan lists every generated target with its source and runs the generator and `-Check`; each hand-maintained mirror is edited in the same task as its source.
- Coverage: the new TypeScript guard and the new PowerShell module start at no coverage, and removing `getAuthor` and `defaultGitConfigLookup` changes covered lines in `new-potential-bug-entry.ts`. Mitigation: per-file `coverageThreshold` entry for the new TypeScript file, vector-driven unit tests for both modules, and per-file comparison with the Phase 0 baseline for changed files.
- Mirror parity: `test_push_down_*_resource_contracts.py`, `HarnessGeneration.RepoGate.Tests.ps1`, `PINNED_FROZEN_SURFACE_HASHES`, `new-potential-entry.CopyParity.Tests.ps1`, the `HarnessParityMatrix` repo gate, and the four-copy `execution-environment` brief (the `atomic-executor` tool route changes in item 5) all fail on a missed copy. Mitigation: one brief-update task covering all four copies, hash refresh for the two pinned epic surfaces, and removal of the parity-matrix entry in the same task as the settings change.
- File size: `copilot-customizations-engine.ts`, `push-down-apply.ts`, `new-potential-bug-entry.ts`, and the `orchestrate` and `parallel-orchestrate` skills grow slightly. Mitigation: guard logic goes into a new module; Markdown is exempt; no production file approaches 800 lines from these edits.
- Test isolation: a repository gate that reads `git config user.name` or gitignored state passes or fails by machine. Mitigation: the repository gate scans static patterns over tracked bundle folders only; the user-name leg is tested through an injected provider; no temporary files; no test reads `artifacts/`.
- CI-only behavior: drive-letter fixtures fail path joins on Linux, `.gitattributes` normalizes line endings, and the Linux hook-suite job is case-sensitive. Mitigation: vectors are plain strings matched as text (never joined as paths); the repo gate uses `Join-Path` and forward-slash relative paths; it lives under `tests/scripts/ci/`, not the Linux hook-suite folders.
- Evidence: the guard or a test failure message could print the matched personal value into evidence, and evidence is append-only. Mitigation: findings report relative path and pattern id only; evidence records repository-relative paths and the token `SCRATCH`; existing `.dev/` evidence that holds home paths is not edited.

## Automation Feasibility

No human interaction is required. Every change is a file edit, a generator run, or a test run available to the orchestrator and executor routes in the `execution-environment` brief. Two facts need orchestrator confirmation through `git ls-files` (tracking of `testResults.xml` and `virtual/`); the decision for either outcome is stated in item 2. The item 8(b) deferral and the item 3 rejection of a repository-level setting are recorded decisions under autonomous mode, not open questions.
