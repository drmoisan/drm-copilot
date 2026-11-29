# Research: drm-harness extension and MCP identity (Issue #1256)

- Issue: #1256 (child of epic #1249, `drm-harness-rename`, wave 1)
- Branch: `feature/drm-harness-extension-and-mcp-identity-1256`
- Scope: the `extension` surface row of the epic Surface Table, plus the server-key transition decision (planner decision P4).
- Method: Read, Grep, and Glob over the worktree tree; WebFetch of the VS Code API reference and `vscode.d.ts`. No shell, `git show`, or `gh` was available; items that need them are marked `ORCHESTRATOR-CONFIRM`.
- Timestamp note: the filename stamp was chosen to follow the plan stamp (`plan.2026-11-28T21-25`, America/New_York) and the epic `created_at`. This agent has no shell, so the stamp was not read from a host clock.

## 1. Current State: Extension Identity Inventory (`extensions/drm-copilot`, excluding `resources/**`)

### 1.1 Manifest (`extensions/drm-copilot/package.json`)

| Field | Value |
| --- | --- |
| `name` | `drm-copilot` |
| `displayName` | `drm-copilot` |
| `publisher` | `DanMoisan` (Marketplace id `DanMoisan.drm-copilot`) |
| `description` | names `drm-copilot workflows` |
| `repository.url`, `bugs.url`, `homepage` | `https://github.com/drmoisan/drm-copilot...` (external URLs; epic exclusion list keeps them until D3) |
| `repository.directory` | `extensions/drm-copilot` |
| `main` | `./out/extension.js` |
| `activationEvents` | `["onStartupFinished"]` only |
| `contributes.mcpServerDefinitionProviders` | one entry: id `drmCopilotMcpProvider`, label `drm-copilot Repo Automation` |
| `contributes.configuration.title` | `drm-copilot` |
| `contributes.configuration.properties` | 3 keys, prefix `drmCopilotExtension.`, no `scope` declared on any (VS Code default scope is `window`) |
| `contributes.commands` | 39 ids, all prefix `drmCopilotExtension.`, every title prefixed `drm-copilot: ` (derivation in `## Numeric Derivation Evidence`) |
| `contributes.menus`, `keybindings`, `views` | none |

Settings keys:

- `drmCopilotExtension.newClaudeWorktreeSession.preClaudeScriptPath` (string, default `.claude/hooks/pre-claude-session.ps1`)
- `drmCopilotExtension.newCodexWorktreeSession.postCodexScriptPath` (string, default `.codex/scripts/post-codex-worktree-session.ps1`)
- `drmCopilotExtension.newCodexWorktreeSession.codexExecutablePath` (string, default empty)

Settings readers in `src/`: `activate` in `src/extension.ts` calls `vscode.workspace.getConfiguration("drmCopilotExtension.newClaudeWorktreeSession").get("preClaudeScriptPath")` and `getConfiguration("drmCopilotExtension.newCodexWorktreeSession")` with `get("postCodexScriptPath")` and `get("codexExecutablePath")`. `src/runtime-detection.ts` names the `codexExecutablePath` key in three error messages. No `inspect`, `update`, `ConfigurationTarget`, `globalState`, or `workspaceState` use exists anywhere in `src/` (Grep returned zero matches).

### 1.2 Command registration and activation

Registration is per-file, not central. The entry symbol is `activate(context)` in `src/extension.ts`, which registers six ids directly and calls these registrars, then pushes every disposable into `context.subscriptions`:

| Registrar | File | Ids |
| --- | --- | --- |
| direct `vscode.commands.registerCommand` | `src/extension.ts` | helloPython, helloPowerShell, newClaudeWorktreeSession, newCodexWorktreeSession, removeSecondaryWorktrees, runPoshQCSuite |
| `registerRepoAutomationCommands` | `src/repo-automation-command-registration.ts` (delegates to `-admin.ts` and `-feature-workflows.ts`) | 7 admin + 5 feature-workflow ids |
| `registerPoshQcCommands` | `src/poshqc-command-registration.ts` | 4 PoshQC ids |
| `registerDocumentWorkflowCommands` | `src/document-workflow-commands.ts` | 3 resolve ids |
| `registerDiscoveryCommands` | `src/discovery-command-registration.ts` (uses `discovery-workspace-command-registration.ts`, `discovery-artifact-command-registration.ts`) | 13 discovery ids |
| `registerSubagentTreeCommand` | `src/subagent-tree-command.ts` (`COMMAND_ID`) | showSubagentTree |
| `registerMcpProvider` | `src/mcp-provider.ts` | MCP provider `drmCopilotMcpProvider`; `McpStdioServerDefinition` label `drmCopilotExtension` |

The alias and migration modules hook in at the end of `activate`, after all new ids are registered and before `context.subscriptions.push`. `src/extension.ts` is 449 lines.

### 1.3 Other old-name tokens inside the extension surface (rewritten by the tool, not by hand)

`src/` holds 196 occurrences of the old-name family across 45 files (Grep count). Categories that matter for this child:

- Command titles and terminal/output names: `src/command-runtime.ts` (`createOutputChannel("drm-copilot")`), `src/poshqc-terminal-output.ts`, `src/terminal-writer.ts`, registrar title constants.
- MCP identity: `src/mcp-server.ts` (`new Server({ name: "drmCopilotExtension", ... })`), `src/mcp-provider.ts`, `src/lib/validate/semantic-mcp-identity.ts` (`SERVER_ALIASES = new Set(["drm-copilot", "drm_copilot"])`, used only by its test).
- Python runtime coupling: `src/discovery-runtime.ts` (`DISCOVERY_GATEWAY_MODULE = "drm_copilot_discovery.gateway"`, `DISCOVERY_WHEEL_FILE_NAME`), pinned by `test/packaging/discovery-resources.test.ts`. These change in lock step with the python child (wave 1).
- Persisted contract identifiers (see section 9.4): `urn:drm-copilot:discovery:2.0.0:*` schema ids in eight `src/discovery-*.ts` files, `https://drm-copilot.dev/schemas/orchestration-handoff/2.0.0/schema.json` in `src/lib/validate/orchestration-handoff-contract-support.ts`, `semantic-tool:drm-copilot.*` ids in `src/lib/validate/orchestration-handoff-authority-service.ts`, and the user-state directory segment `AUTHORITY_ROOT_SEGMENT = "drm-copilot/discovery"` in `src/discovery-authority-paths.ts`.
- Converter rules: `src/lib/codex-native-converter/rewrites-rules.ts` and `rewrites.ts` match `drmCopilotExtension.*` in destination content and emit `mcp__drmCopilotExtension__*`; a Python twin exists in `scripts/dev_tools/codex_native_converter/` (python surface).
- Push-down modules (`src/lib/push-down/**`, `src/lib/push-down-integration/**`) belong to the push-down surface, including `reference-rewrites.ts`, which holds six command ids, and `push-down-ci-workflows.ts`, which holds the upper-case markers `__DRM_COPILOT_CI_JOBS__`, `__DRM_COPILOT_CI_GATE_NEEDS__`, `__DRM_COPILOT_CI_USES__`, and `__DRM_COPILOT_CI_WITH__`.

Mapping-table completeness findings for the tool child: the epic mapping table has no row for `DRM_COPILOT` (the CI markers above, and `mcp__DRM-COPILOT__` in `test/lib/validate/semantic-mcp-identity.test.ts`) or for the lower-case `drmcopilotextension`, which appears in Copilot agent `tools:` lists such as `'drmcopilotextension/*'` in `.github/agents/mentor.agent.md`. That namespace appears to be the lower-cased `McpStdioServerDefinition` label `drmCopilotExtension` (inferred from the matching spelling; not documented).

### 1.4 `packages/mcp-server`

- `package.json`: `name` `@danmoisan/drm-copilot-mcp`, `version` `2.0.1`, `bin` `{ "drm-copilot-mcp": "out/mcp-server.js" }`, `files` `out/mcp-server.js` and `resources`, plus repository, bugs, and homepage URLs.
- No `src/` or test tree. The server source is `extensions/drm-copilot/src/mcp-server.ts` (`createRepoAutomationMcpServer`). The bundle is built by `packages/mcp-server/esbuild-mcp-server.cjs` (entry `../../extensions/drm-copilot/src/mcp-server.ts`, `tsconfig` `../../extensions/drm-copilot/tsconfig.json`), and `prepack.cjs` copies `path.join(__dirname, "..", "..", "extensions", "drm-copilot", "resources")`. `tsconfig.json` extends and includes the extension folder paths.
- `README.md` names the package, the bin, the `drm-copilot` server key in a sample `mcpServers` block, and the extension folder.
- Old-name occurrences outside `package-lock.json`: 23 across 5 files (README 10, esbuild 4, package.json 6, prepack 1, tsconfig 2).
- Rename mechanics: change `name` to `@danmoisan/drm-harness-mcp` and the bin to `drm-harness-mcp` through the tool mapping. Keep a single bin entry; an old-name bin alias in the new package has no benefit, because users of `drm-copilot-mcp` keep the deprecated old package. `package-lock.json` (root `name` field) is regenerated, not edited, per the epic exclusion list. Publishing the new name and deprecating the old package belong to the release child (P5).

## 2. VS Code API Facts for the Settings Migration

Sources: `vscode.d.ts` (`WorkspaceConfiguration`, read through WebFetch) and the VS Code API reference.

- `WorkspaceConfiguration.inspect<T>(section)`: "Retrieve all information about a configuration setting. A configuration value often consists of a *default* value, a global or installation-wide value, a workspace-specific value, folder-specific value". The return fields include `globalValue` ("The global or installation-wide value."), `workspaceValue` ("The workspace-specific value."), and `workspaceFolderValue` ("The workspace-folder-specific value."), plus `defaultValue` and language-specific fields.
- `WorkspaceConfiguration.update(section, value, configurationTarget?)` throws when writing "configuration which is not registered", "window configuration to workspace folder", "configuration to workspace or workspace folder when no workspace is opened", "configuration to workspace folder when there is no workspace folder settings", and "configuration to workspace folder when `WorkspaceConfiguration` is not scoped to a resource".
- `ConfigurationTarget`: `Global` = 1, `Workspace` = 2, `WorkspaceFolder` = 3.
- `ExtensionContext.globalState`: "A memento object that stores state independent of the current opened workspace." `workspaceState`: "A memento object that stores state in the context of the currently opened workspace."

Consequences for the design:

1. Reading old keys. The renamed extension no longer declares the `drmCopilotExtension.*` keys. In practice VS Code returns user-written values for undeclared keys from `getConfiguration().inspect(...)`, because the configuration model holds every key present in the settings files. The API text neither confirms nor denies this. `ORCHESTRATOR-CONFIRM`: one manual check in an Extension Development Host. If the assumption is false, the migration finds nothing and does nothing, which is safe.
2. Old keys are never written or cleared. Because `update` throws on unregistered configuration, the migration only writes new keys and leaves the old values in `settings.json`.
3. Folder scope. All three keys have the default `window` scope, and `update` throws when writing window configuration to a workspace folder. The migration therefore writes `Global` and `Workspace` targets only, and handles folder values as follows: in a multi-root workspace (`vscode.workspace.workspaceFile !== undefined`), a `workspaceFolderValue` of an old key is reported in the output channel as not migrated (`window`-scoped). In a single-folder workspace, the folder settings file is the workspace settings file, so the `Workspace` target covers it. The new keys keep `window` scope; changing scope is a behavior change outside D1.
4. Run-once recording. Global-scope completion is recorded in `context.globalState` (key `drmHarnessExtension.settingsMigration.v1`), and workspace-scope completion in `context.workspaceState` (same key), so a second workspace opened later still migrates its own `.vscode/settings.json`. The marker matters even though the copy rule (copy only when the new key is unset) is idempotent: without it, a user who later clears a new key would have the old value copied back.
5. New extension identity. `DanMoisan.drm-harness` installs as a different extension, so the old extension's `globalState` and `workspaceState` are not visible. The migration reads settings files only.

## 3. Candidate Approaches

### 3.1 Settings migration and aliases

- Approach A (recommended): one new folder `src/legacy-identity/` with a pure data module (old-to-new command id and settings key tables), a pure migration planner (inputs: the `inspect` results per key and target, the workspace kind, and the two run-once flags; output: the update operations and report lines), a thin VS Code adapter that runs the plan through `WorkspaceConfiguration.update` and the mementos, and an alias registrar. `activate` calls one entry function at the end. Advantages: pure logic is testable without the `vscode` mock (repository separation-of-concerns rule); the old-name literals sit in one excludable folder; `src/extension.ts` grows by a few lines only.
- Approach B: inline the migration and alias loops in `src/extension.ts`. Rejected: it mixes pure planning with host calls, spreads old-name literals into a file the tool rewrites, and grows a file that already carries its own 85/75 threshold entry.

### 3.2 Old-extension conflict handling

- Decision: when `vscode.extensions.getExtension("DanMoisan.drm-copilot")` returns an extension, skip all alias registration and write one output-channel line naming the reason. The settings migration still runs, because copying values into unset new keys does not affect the old extension.
- Rationale: `commands.registerCommand` documents that "Registering a command with an existing command identifier twice will cause an error." Both extensions run in the same extension host, so registering old ids while the old extension is installed would throw during one of the two activations. Detection avoids the throw without a catch-all. A try/catch around each registration was rejected because it treats an expected condition as an exception path and would still break the old extension's activation if the new one activated first.
- Residual case: if the old extension is installed after the new one activates, the old extension's activation fails on its own ids in that session. This is accepted and documented in the extension README deprecation note, because the old listing is deprecated (D2).

### 3.3 Alias behavior

- Each of the 39 old ids is registered with a handler that starts `void vscode.window.showWarningMessage("<old id> is deprecated; use <new id>. The old id is removed in the next release.")` without awaiting it, writes one output-channel line, and returns `vscode.commands.executeCommand(newId, ...args)`, so programmatic callers receive the new command's return value.
- The aliases are not added to `contributes.commands`, so they stay out of the Command Palette and remain reachable from keybindings, tasks, and scripts. Activation stays `onStartupFinished`. An old-id invocation before startup finishes is not resolved; this limitation is accepted because the old ids were never `onCommand` activation events either.

## 4. Requirements Mapping

### 4.1 Proposed files (paths after the folder move)

New production files (hand-written; TypeScript only):

1. `extensions/drm-harness/src/legacy-identity/legacy-identity-map.ts`: `LEGACY_EXTENSION_ID`, `LEGACY_COMMAND_IDS` (39 old-to-new pairs, derived from one list of suffixes so each pair is `drmCopilotExtension.<suffix>` to `drmHarnessExtension.<suffix>`), and `LEGACY_SETTINGS_KEYS` (3 pairs).
2. `extensions/drm-harness/src/legacy-identity/settings-migration-plan.ts`: pure planner (discriminated-union operations `copy` and `skip`, with reasons `new-key-set`, `old-key-unset`, `folder-window-scope`, `already-migrated`).
3. `extensions/drm-harness/src/legacy-identity/settings-migration.ts`: adapter over `WorkspaceConfiguration.inspect`/`update` and the two mementos; records the run-once markers only after all updates for that scope succeed; an `update` rejection is logged with the key and target and leaves the marker unset, so the next activation retries.
4. `extensions/drm-harness/src/legacy-identity/command-aliases.ts`: alias registrar with the old-extension detection.

Edited hand-written files: `src/extension.ts` (one import and one call), `jest.config.cjs` (one `require` of a new map), new `jest.legacy-identity-coverage.json` (four entries at 85/75), and the extension `README.md` (a deprecation note).

### 4.2 State model

- Per scope: `pending` to `migrated` (marker written) or `pending` to `failed` (marker absent, retried on next activation).
- Per key and target: copy when the old value is defined and the new value is undefined at that target; otherwise skip with a reason. New wins when both are set.

### 4.3 Exclusion contract with the tool child (required)

The legacy-identity folder and its tests must carry old-name literals permanently. Without a permanent exclusion, a later tool run (the tool's own idempotence check, or the residual child's full run) would rewrite `drmCopilotExtension.*` to `drmHarnessExtension.*` inside the alias table. The aliases would then duplicate the new ids and make `activate` throw. Request to the tool child (unmerged, wave 0): add `extensions/drm-harness/src/legacy-identity/**` and `extensions/drm-harness/test/legacy-identity/**` to the permanent exclusion list (the P2 category) and to the guard's exclusions. `ORCHESTRATOR-CONFIRM` that the tool child's plan carries this entry before this child's plan is finalized.

## 5. MCP Server-Key Transition (Planner Decision P4)

### 5.1 Inventory

| Location | Identity | Owning surface |
| --- | --- | --- |
| `.mcp.json` (root) | key `drm-copilot`, args `-y @danmoisan/drm-copilot-mcp` | harness |
| `.codex/config.toml` | `[mcp_servers.drm-copilot]`, args pin `@danmoisan/drm-copilot-mcp@2.0.1`, per-tool tables `[mcp_servers.drm-copilot.tools.*]` | harness |
| `extensions/drm-copilot/resources/claude-dir-customizations/.mcp.json` | same as root; published to destinations by the Claude layer (`src/lib/push-down/push-down-layer.ts`, pair `.mcp.json` to `claude-dir-customizations/.mcp.json`) | harness (content), push-down (delivery) |
| `src/mcp-server.ts` | `serverInfo.name` `drmCopilotExtension` | extension |
| `src/mcp-provider.ts`, `package.json` | provider id `drmCopilotMcpProvider`, definition label `drmCopilotExtension` | extension |
| `src/lib/validate/semantic-mcp-identity.ts` | accepts transport ids `mcp__drm-copilot__*` and `mcp__drm_copilot__*` | extension |
| Hook matchers, permission rules, agent `tools:` lists | `mcp__drm-copilot__*` in `.claude/settings.json` (13), `.claude/hooks/pretooluse-dispatch.json`, hooks such as `enforce-promotion-mcp-only.ps1` and `enforce-test-execution-policy.ps1`, `.claude/agents/*.md`, `.codex/agents/*.toml`; `drmcopilotextension/*` in `.github/agents/*.agent.md` | harness (source), push-down (destination conversion) |

### 5.2 Facts that decide the question

- The tool name `mcp__<key>__<tool>` is composed by the client from its configuration key. The server's `serverInfo.name` does not take part. A server process therefore cannot answer under two keys; a second key requires a second configuration entry, which starts a second process.
- Hooks and permission rules match tool names literally. With two keys configured, every tool exists under two names. Any deny rule or hook matcher that names only one key leaves the other name unguarded. Examples: the hook that denies the MCP Pester tools while the test-suite lock is busy, and `enforce-promotion-mcp-only.ps1`.

### 5.3 Decision

- No dual answer in the server and no alias configuration entry. The transition is a configuration-level conversion performed in one step.
- Consequences for the push-down child: one conversion rewrites, in each destination, the `.mcp.json` key `drm-copilot` to `drm-harness` and its package argument, the `.codex/config.toml` `[mcp_servers.drm-copilot]` table and its tool sub-tables, every `mcp__drm-copilot__` and `mcp__drm_copilot__` hook matcher and permission rule, and agent tool lists. Destination-owned files it does not manage are reported through `.push-down-integration-needed.json` with the remaining old references. A partial conversion (key renamed, matchers not renamed) must be impossible by construction, because it would leave hooks matching a name that no longer exists.
- Consequences for the harness child: regenerate `.mcp.json`, `.codex/config.toml`, the bundle `.mcp.json`, settings permission rules, dispatcher matchers, and agent tool lists from their sources, with a test for each renamed matcher (epic leading indicator). The `.mcp.json` package argument `@danmoisan/drm-harness-mcp` does not resolve until the release child publishes it after the integration merge (P5). Between merge and publish, `npx -y @danmoisan/drm-harness-mcp` fails in this repository. The harness child decides between pointing the new key at the old package until publication and accepting the gap. The runbook child records the gap in either case.
- Consequence for this child: `src/lib/validate/semantic-mcp-identity.ts` is renamed mechanically, with no dual acceptance, because it has no production caller (Grep finds only its test).

## 6. Root and Repository References to the Extension Folder

Files in the extension surface:

| File | Reference |
| --- | --- |
| `jest.config.cjs` (root) | `testMatch` `**/extensions/drm-copilot/test/**/*.test.ts` |
| `run-node-tool.cjs` | `getToolSearchRoots`: `path.join(cwd, "extensions", "drm-copilot")` |
| `tests/unit/jest-config-resolution.test.ts` | pins the root `testMatch` pattern; fixtures also carry repository-name paths |
| root `package.json` | only `name` and `displayName` `drm-copilot`; it holds no folder reference. The Surface Table row covers only "references to the extension folder", so the tool child must assign these two fields explicitly (`ORCHESTRATOR-CONFIRM`). |
| `.vscode/launch.json` | `--extensionDevelopmentPath=${workspaceFolder}/extensions/drm-copilot` |
| `.vscode/tasks.json` | three references (version-bump task text, a `path` field, and a build task detail) |
| `.vscode/settings.json` | terminal profile name `PowerShell 7 (drm-copilot)` (a label, not a path) |
| `.github/workflows/_drm-copilot-extension-tests.yml` | file name; workflow `name:`; job id `drm-copilot-extension-tests`; job `name: drm-copilot Extension Tests (${{ matrix.os }})`; four `extensions/drm-copilot` path uses |

Build files inside the extension name no folder: `tsconfig*.json`, `.vscodeignore`, `esbuild-extension.cjs`, `esbuild-mcp-server.cjs`, the extension `jest.config.cjs`, `run-jest.cjs`, `eslint.config.mjs`, and `jest.*.json` have no `drm-copilot` match. The extension `jest.config.cjs` threshold keys are `./src/...`, relative to its root, so the move does not break them. `vsce` packaging reads the folder only through `repository.directory`.

Files outside the extension surface that name the folder, with their owning surface:

| File | Reference | Surface | Effect of the move if not updated in the same change |
| --- | --- | --- | --- |
| `config/test-execution-policy.json` | suite `jest-extension` `workingDirectory: "extensions/drm-copilot"` | residual | The local Jest gate run through the launcher fails at once, including this child's own gates. |
| `.github/workflows/ci.yml` | caller job `drm-copilot-extension-tests`, `uses: ./.github/workflows/_drm-copilot-extension-tests.yml`, `ci-required-gate.needs` | residual | A renamed reusable file breaks the `uses:` reference and therefore the whole CI workflow. |
| `scripts/ci/CiRequiredGate.psm1` | docs-only success list contains `'drm-copilot-extension-tests'` | residual | A renamed job id changes the docs-only gate decision. |
| `tests/scripts/workflows/CiChangeScopeWorkflow.Tests.ps1` | file name and job id | residual | Fails on a renamed workflow. |
| `.github/workflows/_npm-audit-gate.yml`, `tests/scripts/workflows/NpmAuditGateWorkflow.Tests.ps1` | matrix entry `extensions/drm-copilot` | residual | `npm ci` fails in the audit job; the context name changes. |
| `quality-tiers.yml` | project path `extensions/drm-copilot` | residual | The tier-classification step and its pytest tests see a missing or unclassified project. |
| `config/blast-radius.json` | four bundle and lock paths | residual | Parallel-planning overlap checks point at missing paths. |
| `.github/dependabot.yml` | `directory: "/extensions/drm-copilot"` | residual | Dependabot updates for the extension stop. |
| `.gitignore` | `extensions/drm-copilot/coverage` and four `!extensions/drm-copilot/resources/...` negations | residual | The negations stop applying. They appear to counter an ignore rule outside this file, so on a host with such a rule, new files under the moved `.agents/` and `.codex/` bundle folders may be ignored. |
| `.devcontainer/local/devcontainer.json`, `.devcontainer/post-create.sh`, `.devcontainer/lib/workspace.sh` | extension `node_modules` volume target and npm project list | residual | The dependency volume mounts at a stale path. |
| `.github/workflows/publish-extension.yml`, `publish-mcp-npm.yml`, `verify-published-releases.yml`, `scripts/powershell/Publish-DrmCopilotExtension.ps1`, `scripts/dev-tools/Invoke-MarketplacePublish.ps1`, `Invoke-FullRelease.ps1`, `Invoke-ReleaseTagPush.ps1` | paths and package name | release | Publish paths are stale until the release child. |
| `scripts/harness-generation/HarnessGeneration.psm1`, `HarnessInstructions.psm1`, `scripts/harness/HarnessInventory.psm1`, `.claude/lib/**`, `.codex/hooks/**`, generated rules and skills | bundle target paths | harness | `HarnessGeneration.RepoGate.Tests.ps1` and the bundle contract tests fail. |
| `scripts/dev_tools/push_down_*.py`, `skill_bundle_contract*.py`, `quality_tiers_contract.py`, and their tests | bundle paths | python (and harness for mirrored tests) | The pytest contract suites fail. |

`config/file-size-baseline.json` and `config/poshqc-*.json` contain no old-name token (Grep over `config/` lists only `blast-radius.json`, `harness-parity-matrix.json`, `harness-parity-matrix.schema.json`, `orchestration-handoff-registry.json`, `orchestration-handoff.schema.json`, and `test-execution-policy.json`).

Ruleset: the brief records that, after the owner's post-#1074 edit, the single required context is `CI Required Gate`. In that case, renaming the reusable workflow's job `name:` changes only non-required contexts. `ORCHESTRATOR-CONFIRM` with a read-only `gh api repos/drmoisan/drm-copilot/rulesets/15241672` call before any job rename. The brief's `## CI Shape and Required Checks` section names `drm-copilot-extension-tests / drm-copilot Extension Tests (<os>)` and `NPM Audit Gate / npm audit (extensions/drm-copilot)`. Those four byte-identical brief copies are harness-owned, and the maintenance rule requires them to change in the same change as the job rename.

## 7. Old-Name Callers Outside the Extension Surface (not edited by this child)

Grouped by owning surface. A Grep for `extensions/drm-copilot` path forms outside `extensions/`, `.dev/`, and `docs/` hit the 400-file output limit, so the lists below are representative, not exhaustive; the tool's dry-run report is the exhaustive record.

- harness: `.mcp.json`; `.codex/config.toml`; `.claude/settings.json`; `.claude/hooks/*` (matchers and bundle paths); `.claude/lib/**` (`worktree-resolution`, `docs`, `discovery-validation/DiscoveryToolRouting.psm1`); `.claude/agents/*.md`, `.codex/agents/*.toml`, `.agents/skills/**` (`mcp__drm-copilot__*`, and `drmCopilotExtension` in `.agents/skills/repo-automation-adapter/SKILL.md` and `orchestrator-workflow/SKILL.md`); `.github/agents/*.agent.md` (`drmcopilotextension/*`, `drmCopilotExtension`); `.github/instructions/*`; `scripts/harness-generation/**`; `AGENTS.md`; `config/harness-parity-matrix.json`; `extensions/*/resources/**`; mirrored tests under `tests/scripts/claude-*`, `tests/scripts/codex-*`, `tests/scripts/harness-generation/`.
- python: `scripts/dev_tools/codex_native_converter/rewrites.py` and `rewrites_detection.py` (command ids), `scripts/dev_tools/push_down_copilot_customizations_rewrites.py`, `scripts/dev_tools/push_down_claude_*.py`, `skill_bundle_contract*.py`; `tests/scripts/dev_tools/**`, including the split-segment forms `"extensions" / "drm-copilot"` in `test_push_down_claude_resource_contracts.py`, `push_down_customizations_test_support.py`, and `typescript_twin_test_support.py`.
- push-down: `extensions/drm-copilot/src/lib/push-down/**` (`reference-rewrites.ts` command ids; `push-down-ci-workflows.ts` CI file names and `DRM_COPILOT` markers; `claude-gitignore-merge.ts` block markers; `claude-customizations.ts` bundle path) and `src/lib/push-down-integration/integration-validate-artifacts.ts`, with their tests.
- release: `.github/workflows/publish-extension.yml`, `publish-mcp-npm.yml` (`@danmoisan/drm-copilot-mcp@$version`), `verify-published-releases.yml`, `tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1`, `scripts/powershell/Publish-DrmCopilotExtension.ps1`, `scripts/dev-tools/Invoke-*.ps1`, the extension `PUBLISHING.md` and `CHANGELOG.md`.
- residual: everything listed as residual in section 6, plus `README.md` (29 command-id occurrences and the `mcp__drm-copilot__` prefix), `.github/workflows/README.md`, `scripts/ci/Set-CiRequiredChecks.ps1`, `config/orchestration-handoff-registry.json`, `schemas/`, `tests/fixtures/**` (including `tests/fixtures/codex_native_converter/**`), and `.devcontainer/**`.

## 8. Test Infrastructure

- Extension tests live under `extensions/drm-copilot/test/**`, mirroring `src/` (for example `test/lib/validate/semantic-mcp-identity.test.ts`). The extension `jest.config.cjs` uses `testMatch: ["**/test/**/*.test.ts"]`, `coverageProvider: "v8"`, `collectCoverageFrom: ["src/**/*.ts", "!src/**/*.d.ts"]`, and a per-file `coverageThreshold` map with no `global` key. The map merges four sibling JSON maps (`jest.discovery-coverage.json`, `jest.docs-coverage.json`, `jest.development-docs-migration-coverage.json`, `jest.push-down-coverage.json`). The file is 689 lines, 11 below the 700-line advisory tier.
- There is no shared `vscode` mock module and no `__mocks__` directory. Each test declares an inline `jest.mock("vscode", () => ({ ... }))` factory (39 files), and `test/extension-test-harness.ts` provides the shared activation harness (`activateAndGetHandler`, `activateFreshHandlerWithPosixPathResolve`). Its `getConfiguration` mock returns an object with `get` only. Its activation contexts carry `extensionUri` and `subscriptions` only (no `globalState`, no `workspaceState`). Its `workspace` mock has no `workspaceFile`. `extensions.getExtension` returns `undefined` for every id except the two OpenAI ids, so the old-extension probe returns "absent" without change.
- Consequence: once `activate` calls the migration, every test that activates the extension must provide mementos and an `inspect`-capable configuration mock. The files that call `activate(` are `test/extension-test-harness.ts`, `extension.test.ts`, `extension.resolve-hard-lock-prompt.test.ts`, `extension.resolve-atomic-plan-prompt.test.ts`, `extension.push-down-claude-customizations.test.ts`, `extension.potential-to-issue.test.ts`, `extension.new-active-feature-folder.test.ts`, `extension.new-active-feature-folder-inprocess.test.ts`, `extension.integration.test.ts`, `extension.collect-pr-context.test.ts`, `extension.collect-pr-context-gh-resolution.test.ts`, `extension.collect-commit-context.integration.test.ts`, and `discovery-authority.test.ts`. The plan names each one with its disposition. Recommended: give the migration entry an injected dependency object, and update the harness and these contexts with in-memory mementos.
- `test/packaging/discovery-resources.test.ts` pins `drmCopilotMcpProvider` and the discovery module and wheel names; the tool sweep rewrites the literals.
- New tests: `test/legacy-identity/settings-migration-plan.test.ts` (pure: old-only, new-only, both set with new winning, each target, folder value in multi-root reported, single-folder covered by `Workspace`, already-migrated markers), `test/legacy-identity/settings-migration.test.ts` (adapter: update order, marker written only on success, update rejection leaves the marker unset), and `test/legacy-identity/command-aliases.test.ts` (every one of the 39 aliases forwards arguments and the return value and shows a warning; registration is skipped when the old extension is present). In-memory mementos and inline `vscode` factories only; no temporary files. Thresholds: a new `jest.legacy-identity-coverage.json` with the four new files at `lines: 85, branches: 75`, merged by one `require` line in `jest.config.cjs`.

## 9. Interaction with the Folder Move

### 9.1 Inside the extension surface

Nothing in the extension build names the folder (section 6). Inside the surface, the tool's token mapping rewrites the split-segment forms in `run-node-tool.cjs`, `packages/mcp-server/prepack.cjs`, `esbuild-mcp-server.cjs`, and `tsconfig.json`, because they contain the bare token `drm-copilot`.

### 9.2 Breakage window

After `git mv extensions/drm-copilot extensions/drm-harness`, more than 400 tracked files outside the extension surface still name the old path (section 7). They include the Jest launcher configuration, the CI workflow `uses:` reference, the bundle contract tests under `tests/scripts/dev_tools/` (for example `test_push_down_claude_resource_contracts.py` builds `REPO_ROOT / "extensions" / "drm-copilot" / "resources" / "claude-customizations"`), `HarnessGeneration.RepoGate.Tests.ps1`, and the tier classification. With surface-scoped sweeps only, the integration branch stays red from this child's merge (wave 1) until the harness child (wave 2) and the residual child (wave 3) land. This child's own final QA loop would also fail, beginning with its Jest gate (`config/test-execution-policy.json`).

### 9.3 Recommendation (moved-path follow-through)

- Selected: the tool child adds a moved-path follow-through rule. When a surface run performs a directory `git mv`, the same run rewrites the literal old directory path in every non-excluded tracked file, whatever its surface. The rule covers the forms `extensions/drm-copilot`, `extensions\drm-copilot`, `extensions\\drm-copilot`, and the quoted segment pair `"extensions"<sep>"drm-copilot"` (Grep found 15 files with the quoted pair outside `.dev/`). The dry-run report lists these rewrites in a separate "path follow-through" section attributed to the extension surface. Identity tokens (`drm-copilot` used as a name) stay with their owning surfaces. Result: the tree stays consistent after wave 1, and this child's full final QA can pass.
- Risk: line-level merge overlap with the python child (wave 1) in `tests/scripts/dev_tools/**`, where one line can hold both a path and a `drm_copilot` token. The planner gives the python and extension children an order inside wave 1, or accepts a conflict resolution; under `parallel-conflicts-cost-benefit`, a mechanical overlap is tolerable.
- Rejected alternatives: (B) accept a red window and record expected failures in this child's final QA, which contradicts the green-integration requirement and leaves the child unverifiable; (C) defer the `git mv` to the residual child, which contradicts the epic edges where the harness, push-down, and release children consume the renamed folder.
- Fallback if the tool child cannot add the rule: amend the Surface Table so that the files in section 6 that break immediately (`config/test-execution-policy.json`, `_npm-audit-gate.yml` and its test, `quality-tiers.yml`, `.gitignore`, `config/blast-radius.json`, `.github/dependabot.yml`) join the extension surface. The harness, python, and release path references still break until wave 2, so the fallback leaves a narrower red window.

### 9.4 Workflow file, job id, and persisted identifiers

- Reusable workflow and CI job names: recommend moving `.github/workflows/_drm-copilot-extension-tests.yml` from the extension row to the residual row, so that the file name, workflow `name:`, job id, job `name:`, the `ci.yml` caller and `needs`, `scripts/ci/CiRequiredGate.psm1`, `CiChangeScopeWorkflow.Tests.ps1`, and `.github/workflows/README.md` change together in one wave-3 change. The four path lines inside the file are covered by the follow-through in wave 1. P3 allows the tool child to move only unclaimed paths to residual, so this reassignment is an epic manifest amendment for the planner (`ORCHESTRATOR-CONFIRM`). The harness child's wave-2 sweep of the brief rewrites the CI Shape wording before the residual child renames the jobs. The residual child's plan must confirm afterwards that the brief text matches the renamed contexts.
- Persisted contract identifiers: the URNs `urn:drm-copilot:discovery:2.0.0:*`, the handoff schema URL `https://drm-copilot.dev/schemas/...`, the authority ids `semantic-tool:drm-copilot.*`, and the user-state segment `drm-copilot/discovery` are stored in destination discovery artifacts, handoff records, and user-state directories. A plain token rewrite makes existing artifacts fail validation and orphans existing authority records. Recommended decision (autonomous mode; recommended option recorded): freeze these identifiers by adding the four prefixes to the tool's exclusion list as wire and storage identifiers, and record them as permanent guard exclusions. The tool child and the python child consume this decision. If the owner later wants them renamed, that is a versioned schema change with dual acceptance in a separate item.

## 10. Size and Risk

- Hand-written production files: 4 new TypeScript files (section 4.1), 1 new JSON threshold map, and 2 edited files (`src/extension.ts`, `jest.config.cjs`), plus the extension `README.md` note. The tool-swept production files in the surface number about 50 (45 `src/` files with old-name tokens, `package.json`, `packages/mcp-server/*`, root files); the tool produces them, not the executor.
- File-size tiers: `src/extension.ts` is 449 lines, and the 2 to 4 added lines keep it below 500. `jest.config.cjs` is 689 lines; one added `require` line keeps it below 700, and new entries go into the new JSON map. New modules are expected at about 80 to 200 lines each.
- Batch budget: the PowerShell and Python caps do not apply, because this child writes TypeScript and JSON only.
- CI-dependent acceptance criteria, pending integration CI under `child_ci: integration_only`: `vsce package` producing `DanMoisan.drm-harness` from `extensions/drm-harness`, `npm pack` of `@danmoisan/drm-harness-mcp`, `drm-copilot-extension-tests` on Windows and Ubuntu, and `NPM Audit Gate` for the moved manifest. Marketplace and npm publication are out of scope (release child, P5).

## Numeric Derivation Evidence

### Claim N1: old command ids registered as aliases = 39

- Complete Family: every VS Code command id with prefix `drmCopilotExtension.` that the extension contributes and registers.
- Exhaustive Search Scope: `extensions/drm-copilot/package.json` `contributes.commands`, and every `registerCommand` id literal or `commandId:` registration literal under `extensions/drm-copilot/src/`.
- Inclusion Rules: an id in `contributes.commands`; an id literal passed to a registrar.
- Exclusion Rules: ids in error-message text (`src/runtime-detection.ts`), doc comments (`src/lib/hello-message.ts`, `src/lib/subagent-tree/quick-pick-labels.ts`), push-down rewrite data (`src/lib/push-down/reference-rewrites.ts`), converter patterns (`src/lib/codex-native-converter/**`), and the repeated `const commandId` log labels inside handlers.
- Primary Search Strategy or Query Expression: read `contributes.commands` in `package.json` and list each `"command"` value.
- Primary Member Set: helloPython, helloPowerShell, collectCommitContext, collectPrContext, newActiveFeatureFolder, potentialToIssue, newPotentialBugEntry, newPotentialEntry, linkParentChild, pushDownCopilotCustomizations, pushDownCodexAndAgentsCustomizations, pushDownClaudeCustomizations, runCodexNativeConverter, runPoshQCSuite, listMcpTools, runPoshQCFormat, runPoshQCAnalyze, runPoshQCTest, runPoshQCAnalyzeAutofix, resolvePolicyAuditTemplateAsset, resolveExecuteHardLockPrompt, resolveAtomicPlanPrompt, newClaudeWorktreeSession, newCodexWorktreeSession, removeSecondaryWorktrees, showSubagentTree, validateDiscoveryArtifacts, runDiscoveryInit, runDiscoveryRepoInventory, runDiscoveryDotnetAnalyzer, runDiscoveryVstoAnalyzer, runDiscoveryScenarioGeneration, runDiscoveryReport, runDiscoveryDoctor, configureDiscoveryWorkspace, transferDiscoverySnapshot, migrateDiscoveryArtifacts, createDiscoveryArtifact, linkDiscoveryEvidence.
- Primary Count: 39.
- Cross-check Search Strategy or Query Expression: Grep `drmCopilotExtension\.` over `extensions/drm-copilot/src`, keeping registration literals per registrar file after the exclusion rules.
- Cross-check Member Set: `src/extension.ts` 6 (helloPython, helloPowerShell, newClaudeWorktreeSession, newCodexWorktreeSession, removeSecondaryWorktrees, runPoshQCSuite); `src/repo-automation-command-registration-admin.ts` 7 (collectCommitContext, collectPrContext, pushDownCopilotCustomizations, pushDownCodexAndAgentsCustomizations, pushDownClaudeCustomizations, runCodexNativeConverter, listMcpTools); `src/repo-automation-command-registration-feature-workflows.ts` 5 (newPotentialBugEntry, newPotentialEntry, linkParentChild, potentialToIssue, newActiveFeatureFolder); `src/poshqc-command-registration.ts` 4 (runPoshQCFormat, runPoshQCAnalyze, runPoshQCTest, runPoshQCAnalyzeAutofix); `src/document-workflow-commands.ts` 3 (resolvePolicyAuditTemplateAsset, resolveExecuteHardLockPrompt, resolveAtomicPlanPrompt); `src/discovery-workspace-command-registration.ts` 10 (validateDiscoveryArtifacts, runDiscoveryInit, runDiscoveryRepoInventory, runDiscoveryDotnetAnalyzer, runDiscoveryVstoAnalyzer, runDiscoveryReport, runDiscoveryDoctor, configureDiscoveryWorkspace, transferDiscoverySnapshot, migrateDiscoveryArtifacts); `src/discovery-artifact-command-registration.ts` 3 (createDiscoveryArtifact, linkDiscoveryEvidence, runDiscoveryScenarioGeneration); `src/subagent-tree-command.ts` 1 (showSubagentTree).
- Cross-check Count: 39.
- Member-set Comparison: the normalized suffix sets are equal; every manifest id has exactly one registration site, and no registration id is missing from the manifest.

### Claim N2: settings keys migrated = 3

- Complete Family: every configuration key with prefix `drmCopilotExtension.` that the extension declares or reads.
- Exhaustive Search Scope: `contributes.configuration.properties` in `extensions/drm-copilot/package.json`, and every `getConfiguration` call under `extensions/drm-copilot/src/`.
- Inclusion Rules: a declared property key; a section-and-key pair read through `getConfiguration(...).get(...)`.
- Exclusion Rules: error-message text naming a key (`src/runtime-detection.ts`).
- Primary Search Strategy or Query Expression: read the `properties` object keys in `package.json`.
- Primary Member Set: `newClaudeWorktreeSession.preClaudeScriptPath`, `newCodexWorktreeSession.postCodexScriptPath`, `newCodexWorktreeSession.codexExecutablePath`.
- Primary Count: 3.
- Cross-check Search Strategy or Query Expression: Grep `getConfiguration` over `src/`, then read the `get<string>(...)` keys at each site in `src/extension.ts`.
- Cross-check Member Set: section `drmCopilotExtension.newClaudeWorktreeSession` with `preClaudeScriptPath`; section `drmCopilotExtension.newCodexWorktreeSession` with `postCodexScriptPath` and `codexExecutablePath`.
- Cross-check Count: 3.
- Member-set Comparison: the normalized key sets are equal.

## Testing Implications

- The unit tests in section 8 are run with Jest through the launcher `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension`. This requires the suite `workingDirectory` to name the moved folder (section 9.3), and task checks run their selections through the same launcher.
- Per-file thresholds go in the new JSON map, at 85/75 for each new file. `src/extension.ts` keeps its existing 85/75 entry, so the new call needs coverage of both the old-extension-present and old-extension-absent branches in `extension.test.ts`.
- The pure planner gets table-driven tests over the scenario matrix (positive, negative, edge, and state transitions). The adapter and registrar get mock-based tests; no blanket mock replaces the code under test.
- A focused contract test asserts that `LEGACY_COMMAND_IDS` covers every `contributes.commands` id after the rename (suffix equality), so an id added later without an alias fails the test.

## Automation Feasibility

- No human interaction is required to execute this child: the tool run, the hand-written TypeScript, the tests, and the local gates are automatable.
- Lock-file regeneration for the renamed `package.json` files (`extensions/drm-harness/package-lock.json`, `packages/mcp-server/package-lock.json`) uses `npm install --package-lock-only`, which may need registry network access but no credentials.
- Two `ORCHESTRATOR-CONFIRM` items are agent-executable: the ruleset read (`gh api`) and the tool child's acceptance of the exclusion and follow-through contracts.
- One item is a non-blocking manual check: whether `inspect` returns undeclared keys (section 2, item 1). The design is safe if the assumption is false.
- Marketplace publication, npm publication, and deprecation of the old listings are out of scope (release child, after the integration merge, P5).

## Pre-Mortem

- Review checklists: review can fail on a catch-all handler or an unawaited promise in the alias registrar. Mitigation: the plan uses old-extension detection instead of try/catch, starts the warning with the `void` operator (allowed by `no-floating-promises`), catches only `update` rejections in the adapter and logs them with key and target, and names the ESLint strict-type-checked rules in its task checks.
- Coverage: a new file without a `coverageThreshold` entry is ungated, and `jest.config.cjs` is 689 lines. Mitigation: the plan adds `jest.legacy-identity-coverage.json` with all four new files at 85/75 and one `require` line; it reads per-file figures from the single gate run; it does not assert floors on code that blanket mocks replace.
- Mirror parity: the brief's `## CI Shape and Required Checks` names the extension test contexts, and its four copies must change in the same change as any job rename. Mitigation: this child renames no CI job (section 9.4). The plan's Mirror parity bullet states that no brief fact changes in this child, except the `jest-extension` working directory if the follow-through rule lands there; in that case the brief's coverage bullet "Jest runs through `node run-jest.cjs` in `extensions/drm-copilot/`" is a harness-owned fact that the harness child updates in wave 2, and the plan records that.
- File size: `src/extension.ts` (449) and `jest.config.cjs` (689) are near tiers. Mitigation: new logic goes into new modules under `src/legacy-identity/`, `src/extension.ts` gains at most 4 lines, and thresholds go into the new JSON map.
- Test isolation: 13 test files activate the extension with contexts that lack mementos and an `inspect`-capable configuration mock. Mitigation: the plan names each file with its disposition, uses in-memory mementos and inline `vscode` factories, creates no temporary files, and resets mocks in `afterEach`.
- CI-only behavior: `vsce package` and `npm pack` are verified only in integration CI, and Linux runs are case-sensitive. Mitigation: these criteria are marked pending integration CI; fixtures use forward-slash relative paths without drive letters; the moved-path follow-through makes the reusable workflow's `npm --prefix` paths and `config/test-execution-policy.json` name `extensions/drm-harness` in the same change.
- Evidence: the folder move plus tool output is large, and evidence could record absolute paths or stale counts. Mitigation: evidence records the tool dry-run summary with repository-relative paths, uses clock-read UTC stamps and append-only files under `.dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/<kind>/`, and asserts the 39 alias and 3 key counts only through the contract test in `## Testing Implications`.

## Decisions Recorded

1. P4: no dual answer in the server and no alias configuration key. The server-key transition is one configuration-level conversion owned by the push-down child (destinations) and the harness child (this repository).
2. Aliases: all 39 old ids are forwarded with a non-modal warning and the return value is passed back. Alias registration is skipped when `DanMoisan.drm-copilot` is installed. Aliases are not added to `contributes.commands`.
3. Migration: write `Global` and `Workspace` targets only; report folder values in multi-root workspaces; never write or clear old keys; record run-once markers in `globalState` and `workspaceState`.
4. Tool contracts requested: a permanent exclusion for `src/legacy-identity/**` and its tests, a moved-path follow-through rule, `DRM_COPILOT` and `drmcopilotextension` mapping rows, and a freeze of persisted identifiers (URNs, schema URL, `semantic-tool:` ids, user-state segment).
5. Surface Table amendment requested: move `.github/workflows/_drm-copilot-extension-tests.yml` to the residual row, and assign root `package.json` `name` and `displayName` explicitly.
