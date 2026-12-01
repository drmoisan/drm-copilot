# Research: Additive Memory-Index Conflict Resolver (Issue #1248)

- Issue: #1248
- Branch: `feature/additive-memory-index-conflict-resolver-1248`
- Timestamp: 2026-11-29T01-19 (UTC, read from an external clock service; the researcher has no shell)
- Inputs read: `.dev/active/1248-additive-memory-index-conflict-resolver/issue.md`, `spec.md`, `plan.2026-11-28T19-59.md` (template only), and the files cited below.
- Tool limits: `task-researcher` cannot run `git` or `gh`. Facts that need a live git run are marked **[confirm]** for the orchestrator or executor.

## 1. Summary of Findings That Change the Draft Spec

1. **`config/blast-radius.json` is a costly place for a new key.** Adding `additive_index_paths` to the committed file fails the key-partition gates unless it is also added to the bundled copy and classified in `BYTE_EQUAL_KEYS` (`tests/scripts/dev_tools/blast_radius_parity_test_support.py`, consumed by `test_every_top_level_key_is_classified_and_shared_by_both_copies` in `tests/scripts/dev_tools/test_blast_radius_config_parity.py` and its Pester mirror `tests/scripts/claude-lib/blast-radius/BlastRadius.KeyPartition.Tests.ps1`). The push-down derivation also drops unknown keys: `CARRIED_KEYS` and the literal `document` in `deriveDestinationModuleMap` (`extensions/drm-copilot/src/lib/push-down/claude-blast-radius-derive-core.ts`) and the Python twin `scripts/dev_tools/push_down_claude_blast_radius_derive_core.py`. The rule text `parallel-orchestration.md` ("Only `version`, `over_breadth_fraction`, ... are byte-equal") would also change. Recommendation: the resolver **reads** an optional `additive_index_paths` key and defaults to `["**/MEMORY.md"]`. This change does **not** add the key to either committed copy. A destination can set the key through `config/blast-radius.local.json`, because overlay-only keys are appended (`composeBlastRadiusOverlay` header, `claude-blast-radius-overlay.ts`).
2. **In this repository, `.claude/agent-memory` is gitignored** (`.gitignore`, `# Local Tooling` block). The worktree contains no `.claude/agent-memory/` directory, so those indexes are untracked here. The tracked `MEMORY.md` files are two bundle copies (`extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/{orchestrator,epic-orchestrator}/MEMORY.md`) and about 16 test fixtures under `tests/fixtures/cleanup_worktrees/preserve/`. The conflicts the issue describes therefore arise in destination repositories that track agent memory, and in the bundle copies. The default glob `**/MEMORY.md` also matches the fixtures. The additive-only refusal limits the risk, because a fixture conflict is resolved only when both sides purely appended.
3. **The three wiring targets are not generated from harness sources.** In `config/harness-parity-matrix.json`, `claude:skill:orchestrate` is `native`, and `claude:skill:parallel-orchestrate` and `claude:skill:cleanup-merged-worktrees` are `shared`, but their `.agents/skills/` targets do not exist (Glob found only `.claude/` and bundle copies). `.claude/agents/parallel-orchestrator.md` is `native`. These files are hand-edited together with their byte-identical bundle copies under `extensions/drm-copilot/resources/claude-customizations/`. Only the brief (`.agents/skills/execution-environment/SKILL.md` source) and `.codex/config.toml` (`scripts/harness-generation/sources/mcp-servers.json` source) go through `Invoke-HarnessGeneration.ps1`. The issue's sentence "All edits go through the harness sources" is accurate only for those two files.
4. **`CommandRunner` cannot carry blob bytes.** `SubprocessRunner.run` (`extensions/drm-copilot/src/lib/subprocess-runner.ts`) decodes stdout as UTF-8 and strips every trailing `\n` (`stripTrailingNewlines`). That loses the final-newline state of a stage blob and turns invalid UTF-8 into U+FFFD. The blob read needs a byte-returning adapter.
5. **The #643 resolver would mis-handle a set with no remaining conflicts.** `Invoke-MergeableConflictResolution` returns `result: resolved` with an empty `resolved` list when `git diff --name-only --diff-filter=U` is empty. Step (c) of the parallel skill would then run `dotnet tool restore`, `dotnet csharpier check`, and `dotnet build` in a repository that may have no .NET. The wiring must skip the #643 call and the dotnet steps when the additive pass leaves no unmerged path.
6. **The repository runs Claude Code with `defaultPermissionMode: "bypassPermissions"`** (`.claude/settings.json`), so no `permissions.allow` edit is needed for the new MCP tool. `.claude/agents/orchestrator.md` already grants `mcp__drm-copilot__.*`. `.claude/agents/parallel-orchestrator.md` lists MCP tools individually, so it needs one new `tools:` entry.

## 2. Current State (Questions 1-4, 6, 7)

### 2.1 VS Code command pattern (Q1)

- Declaration: `extensions/drm-copilot/package.json` `contributes.commands` has entry `{ "command": "drmCopilotExtension.collectPrContext", "title": "drm-copilot: Collect PR Context" }`. `activationEvents` is `["onStartupFinished"]` only. There is no `menus` block and no per-command activation event. A new command needs one `contributes.commands` entry and nothing else in the manifest.
- Registration: `registerCollectPrContextCommand` in `src/repo-automation-command-registration-admin.ts` calls `vscode.commands.registerCommand` and delegates to `options.service.collectPrContext({ workspaceRoot: getWorkspaceRoot(), invocationId: commandId, ... })`. The functions are aggregated by `registerRepoAutomationAdminCommands`, then `registerRepoAutomationCommands` (`src/repo-automation-command-registration.ts`), then `activate` (`src/extension.ts`, `repoAutomationDisposables`). A standalone-file precedent is `registerSubagentTreeCommand` (`src/subagent-tree-command.ts`), which `extension.ts` registers directly.
- Recommended files: a new `src/additive-index-command-registration.ts` exporting `registerResolveAdditiveIndexConflictsCommand(options: RepoAutomationCommandRegistrationOptions)`, added to the array in `registerRepoAutomationCommands` (21 lines today). This avoids growing `repo-automation-command-registration-admin.ts` (439 lines) and `extension.ts` (448 lines).
- Command-list pins: none. A search of `extensions/drm-copilot/test` for `contributes.commands` and `registerCommand` call counts found only `manifest.contributes.mcpServerDefinitionProviders` in `test/packaging/discovery-resources.test.ts`. Command tests are per-command (`test/extension.workflow-commands.test.ts`, `activateAndGetHandler`). `README.md` `## VS Code Commands` lists commands, and no test reads the README.
- Codex conversion: the generic rule in `src/lib/codex-native-converter/rewrites-rules.ts` (`/\bdrmCopilotExtension\.([A-Za-z0-9_]+)\b/g` with `camelOrPascalToSnake`) maps `drmCopilotExtension.resolveAdditiveIndexConflicts` to `mcp__drmCopilotExtension__resolve_additive_index_conflicts`, which matches the proposed tool name. No rule change is needed. `src/lib/push-down/reference-rewrites.ts` `buildRewriteCatalog` maps script references only and is unaffected.

### 2.2 MCP tool pattern (Q2)

- Tool names: `REPO_AUTOMATION_TOOLS` in `src/repo-automation-tool-names.ts` (52 names today).
- Definitions are kept on two surfaces. `REPO_AUTOMATION_TOOL_DEFINITIONS` (`src/mcp-repo-automation-tool-definitions.ts`) is what `listRepoAutomationTools` returns. `toolDefinitions` (`src/mcp-tool-definitions.ts`) is read by parity tests. Both end with `...PUSH_DOWN_INTEGRATION_TOOL_DEFINITIONS, ...DISCOVERY_TOOL_DEFINITIONS`. The #1051 precedent is one exported constant (`src/mcp-push-down-integration-tool-definitions.ts`) spread into both surfaces.
- Dispatch: `dispatchRepoAutomationTool` (`src/mcp-tools.ts`) uses a `switch` with one `case` per name and catches into `toFailureToolResult` (`ok: false`). `RepoAutomationMcpToolResult` carries `ok`, `tool`, `workspace_root`, `summary`, and optional domain envelopes. #1051 added `integration`; this feature would add `additive_index`.
- Handler model: `handlePushDownIntegrationTool` (`src/mcp-handlers/push-down-integration-handlers.ts`) resolves input, calls an **optional** service method, and throws a coded `..._UNAVAILABLE` error when the method is absent. Optional methods (`detectPushDownIntegration?` in `src/repo-automation-service-contract.ts`) avoid editing about 12 full service mocks (for example `test/mcp-server-test-service.ts` `createMockService`).
- `workspace_root` validation: `resolvePushDownIntegrationToolInput` (`src/mcp-tool-inputs-push-down-integration.ts`) uses `asToolArgumentObject`, rejects any extra property, and calls `normalizeWorkspaceRoot` (`src/workflow-command-arguments.ts`), which requires a non-empty string with no `process.cwd()` fallback. `directoryRoot` (`src/repo-automation-service-push-down-integration.ts`) then checks that the root is a directory. The schema uses `workspaceRootProperty` (`src/mcp-push-down-schema-properties.ts`), `required: ["workspace_root"]`, and `additionalProperties: false`.
- `collect_pr_context` itself: `handleCollectPrContext` (`src/mcp-handlers/collect-context-handlers.ts`) calls `service.collectPrContext`, which `collectPrContextServiceCall` (`src/lib/pr-context/pr-context-service-call.ts`) implements over the injected `CommandRunner` and `FileSystem`. Its result goes through `toMcpToolResult`.
- `packages/mcp-server`: contains no TypeScript source. `packages/mcp-server/esbuild-mcp-server.cjs` bundles `../../extensions/drm-copilot/src/mcp-server.ts` and shims `vscode` as `{}`. No change is needed there, but the library and handler modules must not import `vscode` at run time.
- Pins of the tool-name set and tool count:
  - `test/mcp-discovery-authority-tool-definitions.test.ts` "advertises all nineteen discovery tools in union order": `REPO_AUTOMATION_TOOLS.slice(indexOf("validate_discovery_artifacts"))` must equal the discovery definitions, and `expect(REPO_AUTOMATION_TOOLS).toHaveLength(52)`. The new name must be inserted **before** `validate_discovery_artifacts`, and 52 becomes 53.
  - `test/mcp-server-test-service.ts` `EXPECTED_REPO_AUTOMATION_TOOL_NAMES`: a 52-entry literal (its comment says "51", which is stale) used by `test/mcp-server.test.ts`. Insert the name after `validate_push_down_integration` and correct the comment to 53.
  - `test/mcp-repo-automation-tool-definitions.test.ts`: "defines one schema entry for every advertised repo automation tool" (order equality) and the `workspace_root` required contract (every definition requires `workspace_root`).
  - `test/mcp-discovery-tool-definitions.test.ts`: `toolDefinitions` names equal `REPO_AUTOMATION_TOOLS`.
  - `test/mcp-handlers/push-down-integration-handlers.test.ts`: the two push-down names follow `validate_docs_artifacts`. Placing the new name after them keeps this test passing.
  - `test/packaging/discovery-resources.test.ts`: advertised tools equal `REPO_AUTOMATION_TOOLS`. This comparison is dynamic, so no edit is needed.
  - `tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py`: `EXPECTED_DRM_COPILOT_TOOLS` (22 names) must equal the `.codex/config.toml` `enabled_tools`, and `APPROVED_DRM_COPILOT_TOOLS` must equal the approval table. This applies only if the tool is enabled for Codex.
  - `test/packaging/push-down-integration-exposure.test.ts`: the two push-down names follow `validate_orchestration_artifacts` in the bundled Codex config and follow `transition_prepared_orchestration` in the adapter skill. Appending after them is safe.

### 2.3 Git seams and repository JSON config (Q3)

- `CommandRunner` / `SubprocessRunner` (`src/lib/subprocess-runner.ts`) take `run(args, { cwd, allowError, maxBuffer })` and return string stdout and stderr with trailing newlines stripped.
- `MigrationGit` / `createMigrationGit(runner, cwd)` (`src/lib/development-docs-migration/migration-git.ts`) is the domain-interface-over-runner precedent: `-z` listings with `MIGRATION_GIT_MAX_BUFFER` (256 MiB), and `allowError` with an explicit code check. Tests use a fake runner (`test/lib/development-docs-migration/migration-git.test.ts`).
- Raw `child_process` callers exist in `pr-context-branches.ts`, `remove-worktrees-runner.ts`, `command-runtime.ts`, `discovery-runtime.ts`, and `lib/potential-to-issue/gh-client.ts`. Tests mock `node:child_process` with `jest.mock` (22 test files, for example `test/lib/subprocess-runner.test.ts`). No architecture rule restricts which files may import `child_process`; the search found no `.dependency-cruiser.cjs` in `extensions/drm-copilot/`.
- Config readers: `config/blast-radius.json` is a single JSON object (keys `version`, `shared_surfaces`, `shared_surface_globs`, `mandate_reads`, `mergeable_paths`, `conflict_tolerance`, `write_intent_extraction`, `path_roots`, `modules`, `over_breadth_fraction`). Readers: Python (`compute_blast_radius.py`, `_blast_radius_*.py`, `parallel_drift_*.py`, `push_down_claude_*`), PowerShell (`.claude/lib/blast-radius/*.psm1`, `Resolve-MergeableConflict.ps1`, `Invoke-ParallelDriftDetection.ps1`, `Invoke-ParallelAdmission.ps1`), and TypeScript (`claude-blast-radius-derive-core.ts`, `claude-blast-radius-overlay.ts`, `claude-customizations.ts`, `claude-routing-merge.ts`).
- Unknown-key behavior: a search for config-level unknown-key rejection found only radius-record checks (`compute_blast_radius.py` "blast radius dict has unexpected keys", `BlastRadiusValidation.psm1` "blast radius record has unexpected keys"). Those checks govern radius records, not the config. A reader of an optional key is therefore tolerated. The key-partition tests (section 1, item 1) are what reject a committed new key.

### 2.4 Glob matching (Q4)

- `extensions/drm-copilot/package.json` `dependencies` holds only `@modelcontextprotocol/sdk`. `minimatch` appears only under `overrides` (a transitive development pin) and must not be imported at run time.
- Reuse `compileGlob` (`src/lib/file-system.ts`). It supports `**/`, `*`, and `?`, is anchored and case-sensitive, and matches dot segments (`GLOB_MATCHES_DOT_ENTRIES`). `compileGlob("**/MEMORY.md")` yields `^(?:.*/)?MEMORY\.md$`, which matches both a root `MEMORY.md` and nested ones. Match against the POSIX path relative to the worktree top level.

### 2.5 The #643 resolver (Q6)

- `.claude/lib/project-file-merge/Resolve-MergeableConflict.ps1`:
  - BOM: `Read-ConflictedFile` detects the three bytes `EF BB BF` (`$script:ByteOrderMark`), strips the decoded U+FEFF, and `Write-MergedFile` restores it.
  - Line endings: lines are split with `$script:LinePattern = '[^\r\n]*(?:\r\n|\n|\r)'`, each line keeps its own terminator, and a final unterminated line is kept.
  - Decoding: strict UTF-8 (`UTF8Encoding($false, $true)`). A decode failure escalates.
  - Staging: none. No commit. Output is one compressed JSON object `{ result: "resolved"|"escalate", resolved: [{ path, entries_added_from_ours, entries_added_from_theirs, version_resolutions }], escalate_paths: [] }`. Exit 0 for both verdicts.
  - Set semantics: all-or-nothing. A conflicted path outside `mergeable_paths` escalates the whole set, so a `MEMORY.md` conflict next to a `.csproj` conflict escalates today.
- Call site: `.claude/skills/parallel-orchestrate/SKILL.md` `## Per-Item Merge-Conflict Handling`, steps (a) to (d). The tool is granted by `.claude/agents/parallel-orchestrator.md` `tools:` entry `"Bash(pwsh -NoProfile -File .claude/lib/project-file-merge/Resolve-MergeableConflict.ps1*)"`.
- Interaction: once the new tool stages a resolved index, that path leaves `--diff-filter=U`. The #643 resolver then sees only the remaining paths. This is why the new tool must run **before** the #643 call.

### 2.6 MEMORY.md index format (Q7)

- Observed shapes:
  - `.claude/agent-memory/task-researcher/MEMORY.md` (main checkout, untracked): a `# Title` heading, a blank line, then `- [title](file.md) — hook` lines. It contains two entries with the same title and different targets (`project_blast_radius_489.md` and `project_blast_radius_false_edges_489.md`).
  - Bundle index `resources/claude-customizations/.claude/agent-memory/orchestrator/MEMORY.md`: YAML frontmatter (`---` ... `---`), a blank line, then pointer lines.
  - Fixture `tests/fixtures/cleanup_worktrees/preserve/index-duplicate/.../MEMORY.md`: `# Memory Index`, blank, pointer.
  - The user auto-memory index uses the same pointer shape, with `—` or ` - ` before the hook.
- Link-target extraction (pure, per line without its terminator): match `^\s*[-*+]\s+\[(?:[^\]\\]|\\.)*\]\(\s*<?([^)\s>]+)>?(?:\s+"[^"]*")?\s*\)`. Normalize the capture by converting `\` to `/`, removing a leading `./`, and comparing ordinally (case-sensitive). Keep any `#fragment` as part of the target. A line that does not match is a non-pointer line (heading, blank, frontmatter, prose).
- Dedupe rule: dedupe only **added** lines. A theirs-added pointer is dropped when its normalized target equals the target of any line already in the output (base, or ours-added). A theirs-added non-blank non-pointer line is dropped when the identical text (without terminator) is already in the output. Blank lines are never deduped. Lines within one side are never deduped (a side's own content is not altered). Same-title pointers with different targets are kept, as the task-researcher index shows they must be.

## 3. Git Stage Semantics (Q5)

- Listing: use `git ls-files -u -z`, not `git diff --name-only --diff-filter=U`. The git-ls-files documentation states that `--unmerged` "forces --stage", that the output is `[<tag> ]<mode> <object> <stage> <file>`, that `-z` gives "\0 line termination on output and do not quote filenames", and that "For an unmerged path ... the index records up to three such pairs; one from tree O in stage 1, A in stage 2, and B in stage 3" (https://git-scm.com/docs/git-ls-files). One call gives the mode, the blob id, and the stage per path. **[confirm]** The separator before `<file>` is a TAB in actual output (the documentation renders it as a space). The parser splits on the first TAB and splits the prefix on spaces.
- Reading stages: read by blob id with `git cat-file blob <oid>`. This is equivalent to `git show :N:<path>` but avoids path quoting, and it is read as raw bytes (section 1, item 4). #643 uses `git show :1:/:2:/:3:<path>`.
- Conflict shapes from the stages present:
  - 1, 2, 3: content conflict. Candidate for union.
  - 2, 3 without 1: add/add. The base is absent.
  - 1 and 2, or 1 and 3: modify/delete or delete/modify. Refuse with `deleted_on_one_side`.
  - Any stage with a mode other than `100644`/`100755`, or stage modes that differ (symlink `120000`, gitlink `160000`): refuse with `not_regular_file`.
  - Rename conflicts appear as per-path stage sets and are handled by the rules above.
- Operation detection (informational; the resolver keys only on the unmerged entries): check `git rev-parse -q --verify REBASE_HEAD`, then `CHERRY_PICK_HEAD`, `MERGE_HEAD`, and `REVERT_HEAD`. Use the first that resolves, otherwise `none`. Unmerged entries can exist with no operation head (for example a conflicted `git stash apply`), and the resolver still works there. The git-rebase documentation states that `--show-current-patch` is "the equivalent of git show REBASE_HEAD" when rebase "is stopped because of conflicts" (https://git-scm.com/docs/git-rebase). **[confirm]** During a rebase with conflicts, `REBASE_HEAD` resolves and is checked before `CHERRY_PICK_HEAD`.
- Ours/theirs swap: git-rebase `--merge` states "the side reported as ours is the so-far rebased series, starting with <upstream>, and theirs is the working branch. In other words, the sides are swapped." The resolver orders strictly by stage number (stage 2 additions, then stage 3 additions). The output is therefore deterministic for a given index. In a merge the item's own lines come first. In a rebase the upstream lines come first. The result reports `operation` so the caller can see which order applied.
- Staging: `git add -- <path>` with the working directory at the worktree top level (`git rev-parse --show-toplevel`). The index entry collapses to stage 0. **[confirm]** Paths from `ls-files -u` are relative to the working directory, so every call runs at the top level.

## 4. Candidate Approaches

- **A (selected): TypeScript library in the extension.** A pure union module, one git seam interface with a production adapter, and a resolver that writes through the existing `FileSystem.writeTextFile` and stages through the seam. It is exposed as the MCP tool `resolve_additive_index_conflicts` and the command `drmCopilotExtension.resolveAdditiveIndexConflicts`, both through an optional `RepoAutomationService` method. This meets OD-1248-2 (TypeScript, wired into a command), follows the #1051 optional-method pattern, and is testable without processes or temporary files.
- Rejected alternatives:
  - Extend `Resolve-MergeableConflict.ps1`: PowerShell, which the issue constraint excludes.
  - `git merge-file --union` or a `.gitattributes` `merge=union` driver: union does not refuse a side that deleted or changed a base line, it can interleave lines, it does not dedupe by link target, and a gitattributes driver changes repository configuration in every destination.
  - Write the merged blob straight into the index with `git hash-object -w` and `git update-index --cacheinfo`: the worktree would keep its conflict markers, and `CommandRunner` has no stdin.
  - Adding `additive_index_paths` to the committed `config/blast-radius.json` copies in this change: the cost is described in section 1, item 1.

## 5. Behavior Semantics

Per path, the merge works on decoded lines that keep their terminators, using the #643 splitting rule.

1. **Classification.** A path is `untouched` (reason `not_additive_index_path`) unless it matches a configured glob.
2. **Stage validity.** Refuse on the stage-shape and mode rules in section 3.
3. **Decoding.** Decode each present stage with `TextDecoder("utf-8", { fatal: true, ignoreBOM: true })`. A failure refuses the path with `not_utf8`. The BOM is a flag per stage. The BOM flags of all present stages must be equal, otherwise refuse with `bom_changed`. The output carries that common flag.
4. **Additivity (base present).** The base lines must be an ordered subsequence of the ours lines and of the theirs lines. The match is greedy and leftmost, compares content without the terminator, and requires equal terminators. One exception: the base's final line, when it lacks a terminator, may gain one. Failure refuses the path with `ours_not_additive` or `theirs_not_additive`. A terminator change on a base line refuses with `line_ending_changed`.
5. **Union (base present).** For each gap g (before the first base line, between base lines, after the last base line), emit base line g, then the ours additions in gap g, then the theirs additions in gap g, deduped per section 2.6. When the only additions are trailing appends, this equals the spec's "base, then ours, then theirs". Interleaved additions stay in their own gap.
6. **Union (base absent, add/add).** The base is the longest common prefix of the ours and theirs lines. The ours remainder follows it, then the deduped theirs remainder. No line from either side is lost.
7. **Terminators of emitted lines.** A line that was a side's unterminated final line and is no longer last gets the file's dominant terminator: that of the base, otherwise ours, otherwise `\n`. The final line keeps the terminator state of the side whose line ends the output.
8. **Never-drop post-condition.** Every base, ours, and theirs line (content) must be present in the output, except theirs-added pointer lines deduped by target and exact duplicates. A violation refuses the path with `postcondition_failed` and indicates a defect.
9. **Write and stage.** All paths are computed first. Then each resolved path is written (BOM prefix `﻿` plus the text, through `writeTextFile`, which encodes UTF-8) and staged. A write or stage failure is an unexpected error: the tool returns `ok: false`, and already-staged paths stay staged, which is safe because each is a complete union. No commit is created.
10. **Idempotence.** A second run sees no unmerged index paths and returns empty lists.
11. **Line endings and `.gitattributes`.** Blobs carry the committed line endings (LF under `* text=auto eol=lf`). The written file is blob-derived. `git add` applies the clean filter, so the index content is the union of the blobs. A CRLF blob (committed as `-text`) keeps CRLF.
12. **Exit semantics.** The MCP result is `ok: true` for any completed run, whatever the verdicts, and `ok: false` (`isError`) for input, configuration, or git failures. The VS Code command writes the JSON to the output channel and shows an information message (a warning when anything was refused). An error shows an error message and rethrows nothing.

## 6. Requirements Mapping

| AC (issue.md) | Design element | Test |
|---|---|---|
| Two branches append different lines, both present once | Steps 4 and 5 trailing-append case; staging | union unit and resolver unit with a fake seam |
| Same pointer on both sides gives one line | dedupe by link target | union unit, including same target with a different title |
| A side deleted or edited a base line is refused and left conflicted | step 4; no write, no stage | resolver unit asserting the seam recorded no `stage` and the fake fs no write |
| Conflicted files outside the globs are untouched and reported | step 1 | resolver unit |
| CRLF and BOM preserved | steps 3, 4, and 7 | union unit with CRLF and BOM built in code |
| Wiring in orchestrate main-sync, parallel merge, cleanup cherry-pick; surfaces and bundles regenerated | section 8 | Jest text-contract test over every copy (`test/packaging/additive-index-wiring.test.ts`) |
| Seeded: base absent; ours-only, theirs-only, and interleaved additions; rebase and cherry-pick order | steps 5 and 6; stage-number order and `operation` field | union and resolver units |

## 7. Recommended Design

### 7.1 Modules (all new, TypeScript, `extensions/drm-copilot/src/`)

- `lib/additive-index/additive-index-lines.ts` (pure):
  - `decodeIndexBlob(bytes: Uint8Array): { text: string; hasBom: boolean } | null`
  - `splitIndexLines(text: string): IndexLine[]`, where `IndexLine = { content: string; terminator: "" | "\n" | "\r\n" | "\r" }`
  - `extractLinkTarget(content: string): string | null`
- `lib/additive-index/additive-index-union.ts` (pure):
  - `mergeAdditiveIndex(input: { base: DecodedStage | null; ours: DecodedStage; theirs: DecodedStage }): UnionOutcome`
  - `UnionOutcome = { kind: "resolved"; text: string; hasBom: boolean; addedFromOurs: number; addedFromTheirs: number; duplicatesDropped: number } | { kind: "refused"; reason: RefusalReason; detail: string }`
- `lib/additive-index/additive-index-git.ts` (the single git seam):

  ```ts
  export interface UnmergedEntry { readonly path: string; readonly stage: 1 | 2 | 3; readonly mode: string; readonly oid: string; }
  export type GitOperation = "merge" | "rebase" | "cherry-pick" | "revert" | "none";
  export interface AdditiveIndexGit {
    topLevel(): string;                                  // rev-parse --show-toplevel
    operation(): GitOperation;                           // rev-parse -q --verify REBASE_HEAD | CHERRY_PICK_HEAD | MERGE_HEAD | REVERT_HEAD
    listUnmerged(): ReadonlyArray<UnmergedEntry>;        // ls-files -u -z
    readBlob(oid: string): Uint8Array;                   // cat-file blob <oid>, raw bytes
    stage(path: string): void;                           // add -- <path>
  }
  export function parseUnmergedEntries(stdout: string): ReadonlyArray<UnmergedEntry>; // pure
  export function createAdditiveIndexGit(runner: CommandRunner, cwd: string, readBlobBytes?: (cwd: string, oid: string) => Uint8Array): AdditiveIndexGit;
  ```

  The default `readBlobBytes` uses `spawnSync("git", ["cat-file", "blob", oid], { cwd, shell: false, maxBuffer: 64 MiB })`, returns the `Buffer`, and throws on a non-zero or null status. Every other method uses the `CommandRunner`.
- `lib/additive-index/additive-index-config.ts`: `readAdditiveIndexGlobs(fileSystem: FileSystem, topLevel: string): ReadonlyArray<string>`. An absent file or key gives `DEFAULT_ADDITIVE_INDEX_GLOBS = ["**/MEMORY.md"]`. A present key must be a non-empty array of non-empty strings with no backslash, no leading `/`, and no `.` or `..` segment; otherwise it throws `ADDITIVE_INDEX_CONFIG_INVALID: <detail>`.
- `lib/additive-index/resolve-additive-index-conflicts.ts`: `resolveAdditiveIndexConflicts(input: { git: AdditiveIndexGit; fileSystem: FileSystem; log?: (m: string) => void }): AdditiveIndexResolution`.
- `mcp-additive-index-tool-definitions.ts`: `ADDITIVE_INDEX_TOOL_DEFINITIONS`, one definition with `workspace_root` only, `additionalProperties: false`, and annotations `{ readOnlyHint: false, destructiveHint: false, idempotentHint: true, openWorldHint: false }`. The constant is spread into both definition surfaces after `PUSH_DOWN_INTEGRATION_TOOL_DEFINITIONS`.
- `mcp-handlers/additive-index-handlers.ts`: `handleResolveAdditiveIndexConflicts(rawInput, service)` contains the input resolver (the same rules as `resolvePushDownIntegrationToolInput`), calls the optional service method or throws `ADDITIVE_INDEX_UNAVAILABLE`, and returns `{ ok: true, tool, workspace_root, summary, additive_index }`.
- `additive-index-command-registration.ts`: `registerResolveAdditiveIndexConflictsCommand(options)`.

### 7.2 Result JSON (`additive_index`)

```json
{
  "operation": "merge",
  "globs": ["**/MEMORY.md"],
  "resolved": [
    { "path": ".claude/agent-memory/orchestrator/MEMORY.md", "base_present": true,
      "added_from_ours": 1, "added_from_theirs": 2, "duplicates_dropped": 1 }
  ],
  "refused": [
    { "path": ".claude/agent-memory/x/MEMORY.md", "reason": "theirs_not_additive",
      "detail": "base line 4 is absent from stage 3" }
  ],
  "untouched": [ { "path": "src/a.ts", "reason": "not_additive_index_path" } ]
}
```

- Refusal reasons (closed set): `deleted_on_one_side`, `not_regular_file`, `not_utf8`, `bom_changed`, `line_ending_changed`, `ours_not_additive`, `theirs_not_additive`, `postcondition_failed`.
- Paths are repository-relative POSIX paths. No absolute path appears in `additive_index`. `workspace_root` keeps the existing envelope convention.
- Lists are sorted by path in code-point order (`compareCodePoint`, `src/lib/string-ordering.ts`).

### 7.3 File inventory

| File | Change |
|---|---|
| `src/lib/additive-index/additive-index-lines.ts` | new: pure decode, split, link target |
| `src/lib/additive-index/additive-index-union.ts` | new: pure merge and post-condition |
| `src/lib/additive-index/additive-index-git.ts` | new: seam, parser, production adapter |
| `src/lib/additive-index/additive-index-config.ts` | new: optional `additive_index_paths` reader |
| `src/lib/additive-index/resolve-additive-index-conflicts.ts` | new: per-path orchestration, write, stage |
| `src/mcp-additive-index-tool-definitions.ts` | new: tool definition |
| `src/mcp-handlers/additive-index-handlers.ts` | new: input resolution and handler |
| `src/additive-index-command-registration.ts` | new: VS Code command |
| `src/repo-automation-tool-names.ts` (56 lines) | insert `"resolve_additive_index_conflicts"` after `"validate_push_down_integration"` |
| `src/mcp-repo-automation-tool-definitions.ts` (438) | import and spread after the push-down integration spread |
| `src/mcp-tool-definitions.ts` (475) | same |
| `src/mcp-tools.ts` (495) | one `case` and one optional `additive_index` field; reaches about 503 lines (guidance tier, no gate) |
| `src/repo-automation-service-contract.ts` (346) | optional `resolveAdditiveIndexConflicts?(input: WorkspaceExecutionInput): Promise<AdditiveIndexResolution>` |
| `src/repo-automation-service.ts` (528) | implement with `createAdditiveIndexGit(this.runner, topLevel)` and `this.fileSystem`; check that the root is a directory; about +10 lines |
| `src/repo-automation-command-registration.ts` (21) | add the new registration to the array |
| `package.json` (269; `.json` is outside the file-size policy, whose covered extensions are listed in `Test-FileSizeCoveredPath`, `.claude/lib/file-size-policy/FileSizePolicy.psm1`) | one `contributes.commands` entry, title `drm-copilot: Resolve Additive Index Conflicts` |
| `jest.config.cjs` (689) | add `require("./jest.additive-index-coverage.json")` after the push-down require and spread it after `...pushDownCoverageThresholds`. This keeps the file under the 700 advisory tier and outside the ledger-quoted tail hunk (`.dev/engineering/process-reductions/0015-epic-child-ci-opt-out.md` quotes the last entries) |
| `jest.additive-index-coverage.json` | new: eight `{ "lines": 85, "branches": 75 }` entries |
| `test/mcp-discovery-authority-tool-definitions.test.ts` | `toHaveLength(52)` becomes 53 |
| `test/mcp-server-test-service.ts` | insert the name after `validate_push_down_integration`; comment "51" becomes "53" |
| `README.md`, `CHANGELOG.md` (extension) | list the command and the tool |
| Tests (new, mirrored) | `test/lib/additive-index/*.test.ts`, `test/mcp-additive-index-tool-definitions.test.ts`, `test/mcp-handlers/additive-index-handlers.test.ts`, `test/additive-index-command-registration.test.ts`, `test/packaging/additive-index-wiring.test.ts` |
| Wiring and exposure | section 8 |

## 8. Wiring Targets (Q8)

| Target | Authoritative file | Copies | Insertion | Pins |
|---|---|---|---|---|
| (a) Orchestrate main sync | `.claude/skills/orchestrate/SKILL.md` (native) | `extensions/drm-copilot/resources/claude-customizations/.claude/skills/orchestrate/SKILL.md` | new unnumbered paragraph at the **end** of `## Merge-Conflict Remediation`, after item 7 | `tests/scripts/claude-runtime/regeneration-path-skill-contract.Tests.ps1` (literal presence; item 2 of the section is extracted by number, so **no renumbering**); concurrent-review, light-remediation, child-ci opt-out, and test-cadence contract tests (literal presence) |
| (b) Parallel per-item merge | `.claude/skills/parallel-orchestrate/SKILL.md` | bundle copy | amend steps (b) and (c) of `## Per-Item Merge-Conflict Handling` and the "Project-file conflicts are resolved by the parent first" sentence | `RSC-PARALLEL` literals (`## Merge-Conflict Remediation`, `issue #643 resolver escalates`, `applies the regenerate path of`, `only a fallback writes the synthetic Blocking finding and consumes an attempt`) must stay |
| (b) Agent grant | `.claude/agents/parallel-orchestrator.md` (native) | bundle copy | append `"mcp__drm-copilot__resolve_additive_index_conflicts"` after `"mcp__drm-copilot__validate_orchestration_artifacts"` | none found (`parallel_orchestrator_surface_expectations.py` pins only the epic skill and epic agent) |
| (c) Cleanup consolidation cherry-pick | `.claude/skills/cleanup-merged-worktrees/SKILL.md` | bundle copy | one paragraph in step 3 of `## End-to-End Workflow` after "Conflicts are aborted and surfaced as `CONFLICT`..."; amend the "never auto-resolve cherry-pick conflicts" bullet; add the MCP tool to `allowed-tools` | `tests/scripts/claude-hooks/cleanup-merged-worktrees.SkillText.Tests.ps1` (Step3 literals `**Cleanup context.**`, `git -C <consolidation root> add -- <path>` ..., which must stay) |

- Excluded: `.claude/skills/epic-orchestrate/SKILL.md` and `.claude/agents/epic-orchestrator.md`, which `PINNED_FROZEN_SURFACE_HASHES` pins. They are not touched. The `.agents/skills/orchestrate/SKILL.md` Codex skill has no merge-conflict section, so it needs no wiring.
- Proposed text for (a), as a closing paragraph: "Additive index pass (issue #1248). After a fresh `git merge --no-commit origin/main` leaves conflicts, and before the conflicted-file list becomes a finding, the orchestrator calls `mcp__drm-copilot__resolve_additive_index_conflicts` with `workspace_root` set to the feature worktree. When its result lists no `refused` path and `git diff --name-only --diff-filter=U` is empty, it commits the merge with `git commit -F <message file>`, pushes, and re-runs S9; this consumes no remediation attempt. Otherwise the remaining conflicted paths continue through today's procedure. When the tool is unavailable (an installed extension older than the release that carries it), today's procedure runs unchanged."
- Proposed change to (b): step (b) begins "The parent first calls `mcp__drm-copilot__resolve_additive_index_conflicts` with `workspace_root` `<worktree_path>`. When no unmerged path remains, the parent skips the #643 resolver and the three dotnet commands of step (c), commits with a message listing the resolved index paths, and continues at step (d). Otherwise it then runs ...".
- Proposed text for (c): after the script reports `COMMIT|<branch>|<sha>|CONFLICT|`, the session re-runs `git -C <consolidation root> cherry-pick -x <sha>` and calls the tool with `workspace_root` set to the consolidation root. When `refused` and `untouched` are empty and no unmerged path remains, it runs `git -c core.editor=true -C <consolidation root> cherry-pick --continue`. It then cherry-picks the same branch's `SKIPPED-BRANCH` commits in order, repeating the step on each conflict. Otherwise it runs `git -C <consolidation root> cherry-pick --abort` and keeps the `CONFLICT` record. **[confirm]** `--continue` takes the original message with no editor under `core.editor=true`. No hook references `cherry-pick` (search of `.claude/hooks/`), so the preimplementation gate does not classify it.
- Harness generation: `scripts/harness-generation/sources/mcp-servers.json` `codex.enabled_tools` gets the name appended after `validate_push_down_integration`, with no `tool_approval_modes` entry (prompt approval, the #1051 precedent). Regenerate `.codex/config.toml` and its bundle copy. Update `EXPECTED_DRM_COPILOT_TOOLS` in place. `APPROVED_DRM_COPILOT_TOOLS` excludes the name.
- `.agents/skills/repo-automation-adapter/SKILL.md` (native) and its codex-and-agents bundle copy: append the name to `## Published MCP Tool Surface`. Its "There is no fallback" rule covers canonical automation, so the wiring text above states the unavailable-tool behavior explicitly.
- `config/harness-parity-matrix.json`: no new row is needed, because no new skill, agent, or rule is added.
- Pack manifests: no new bundled resource file is added (the TypeScript modules are compiled into the extension), so `pack-manifests/core.json` is unchanged.

## 9. Coverage and File Size (Q9)

- Jest: `jest.config.cjs` has per-file `coverageThreshold` entries and no `global` key. Each of the eight new production files needs `{ lines: 85, branches: 75 }`, placed in the new sibling JSON map.
- Test locations: `extensions/drm-copilot/test/` mirrors `src/`. Tests run through `node run-jest.cjs`, using the launcher of the `test-execution-policy` skill.
- Production blob reader: covered through `jest.mock("node:child_process")`, as `test/lib/subprocess-runner.test.ts` does. Do not assert a per-file floor for a module that tests replace with blanket mocks; the resolver tests use a hand-written fake `AdditiveIndexGit`, not `jest.mock` of the module.
- Current logical line counts:

| File | Lines |
|---|---|
| `mcp-tool-definitions.ts` | 475 |
| `mcp-repo-automation-tool-definitions.ts` | 438 |
| `mcp-tools.ts` | 495 |
| `repo-automation-service.ts` | 528 |
| `repo-automation-service-contract.ts` | 346 |
| `repo-automation-command-registration-admin.ts` | 439 (not edited) |
| `extension.ts` | 448 (not edited) |
| `jest.config.cjs` | 689 |
| `package.json` | 269 (exempt) |

  None is in `config/file-size-baseline.json`.

## 10. Execution-Environment Brief (Q10)

- The brief already states "Every `mcp__drm-copilot__*` tool runs the installed extension" (`## MCP Surfaces Run the Installed Extension`), so no stated fact becomes false. A bullet is still recommended, as the #1051 precedent did, naming `resolve_additive_index_conflicts`, the release lag, and the manual fallback the skills state.
- Placement: **after** the `Child-CI opt-out (#1233)` bullet, the last bullet of that section. Ledger `0015-epic-child-ci-opt-out.md` quotes the push-down integration bullet and the child-CI bullet as one contiguous `Current` fence, so an insertion between them breaks the process-reduction ledger chain test.
- Edit `.agents/skills/execution-environment/SKILL.md` (source) and run `Invoke-HarnessGeneration.ps1`. `Get-HarnessBundlePath` (`scripts/harness-generation/HarnessGeneration.psm1`) maps generated targets to bundle paths. **[confirm]** All four copies are byte-identical after generation (`-Check` and the push-down resource contract tests).

## 11. Testing Implications

- Jest only, with normal parallel workers. No temporary files: blobs are `Uint8Array` values built in code (CRLF and BOM included), the fake fs is in memory, and fixture roots are POSIX paths with no drive letters.
- Unit:
  - Lines: decode (valid, BOM, invalid UTF-8), split (all terminators, unterminated last line), link target (title with `]`, angle brackets, titles in quotes, `./` prefix, non-pointer lines).
  - Union: append on one side, on the other side, and on both; interleaved gaps; same target with a different title; base absent with frontmatter; deletion and edit refusals on each side; terminator change; BOM mismatch; post-condition.
  - Git seam: parser (stage sets, TAB separator, unusual names under `-z`); adapter call arguments through a fake runner; blob reader through a mocked `spawnSync` (status non-zero, null).
  - Config: absent, default, valid, each invalid shape.
  - Resolver: classification, per-path independence, operation reporting, no write or stage on refusal, idempotent second run.
  - Handler and definition: extra property, missing root, unavailable service, both surfaces aligned.
  - Command: output channel JSON, warning on refusal, error message.
- Text contract (Jest, read-only real tree): each wiring copy names the tool in its section, and each `.claude` copy equals its bundle copy.
- Live git behavior (TAB separator, `REBASE_HEAD`, `cherry-pick --continue` under `core.editor=true`) cannot be proven by unit tests without a repository on disk. The orchestrator can run one scratch-repository check under `SCRATCH`, outside the test tree, and record it under `evidence/other/`.

## Numeric Derivation Evidence

### Record 1: repo-automation MCP tool count (pin `toHaveLength(52)` and the 52-name expected list; becomes 53)

- Numeric spec.md acceptance criterion: the advertised drm-copilot MCP tool-name registry grows from 52 to 53 names
- Complete Family: drm-copilot MCP tool-name registry
- Exhaustive Search Scope: entire worktree source tree under `extensions/drm-copilot/src` and `extensions/drm-copilot/test`, for every declaration of the drm-copilot MCP tool-name registry
- Inclusion Rules: every string literal element of the drm-copilot MCP tool-name registry array `REPO_AUTOMATION_TOOLS`
- Exclusion Rules: tool names that appear only in prose, handler switch cases, or definition objects
- Primary Search Strategy or Query Expression: read the drm-copilot MCP tool-name registry declaration `REPO_AUTOMATION_TOOLS` in `src/repo-automation-tool-names.ts` element by element
- Primary Member Set: collect_commit_context, collect_pr_context, run_codex_native_converter, push_down_copilot_customizations, push_down_codex_and_agents_customizations, push_down_claude_customizations, new_potential_bug_entry, new_potential_entry, link_parent_child, potential_to_issue, new_active_feature_folder, run_poshqc_format, run_poshqc_analyze, run_poshqc_test, run_poshqc_analyze_autofix, run_poshqc_suite, resolve_policy_audit_template_asset, resolve_execute_hard_lock_prompt, resolve_atomic_plan_prompt, validate_orchestration_artifacts, resolve_orchestration_topology, resolve_provider_routing, transition_prepared_orchestration, render_subagent_tree, migrate_development_docs, run_docs_check, run_docs_inventory, run_docs_coverage, update_docs_ledger, generate_docs_reference, validate_docs_artifacts, detect_push_down_integration, validate_push_down_integration, validate_discovery_artifacts, run_discovery_init, run_discovery_repo_inventory, run_discovery_dotnet_analyzer, run_discovery_vsto_analyzer, run_discovery_scenario_generation, run_discovery_report, create_discovery_artifact, update_discovery_artifact, link_discovery_evidence, configure_discovery_workspace, transfer_discovery_snapshot, import_discovery_inventory, migrate_discovery_artifacts, run_discovery_doctor, read_discovery_source, prepare_discovery_agent, finalize_discovery_agent, discovery_capability_sentinel
- Primary Count: 52
- Cross-check Search Strategy or Query Expression: read the independently written test literal of the drm-copilot MCP tool-name registry, `EXPECTED_REPO_AUTOMATION_TOOL_NAMES` in `test/mcp-server-test-service.ts`, element by element
- Cross-check Member Set: collect_commit_context, collect_pr_context, run_codex_native_converter, push_down_copilot_customizations, push_down_codex_and_agents_customizations, push_down_claude_customizations, new_potential_bug_entry, new_potential_entry, link_parent_child, potential_to_issue, new_active_feature_folder, run_poshqc_format, run_poshqc_analyze, run_poshqc_test, run_poshqc_analyze_autofix, run_poshqc_suite, resolve_policy_audit_template_asset, resolve_execute_hard_lock_prompt, resolve_atomic_plan_prompt, validate_orchestration_artifacts, resolve_orchestration_topology, resolve_provider_routing, transition_prepared_orchestration, render_subagent_tree, migrate_development_docs, run_docs_check, run_docs_inventory, run_docs_coverage, update_docs_ledger, generate_docs_reference, validate_docs_artifacts, detect_push_down_integration, validate_push_down_integration, validate_discovery_artifacts, run_discovery_init, run_discovery_repo_inventory, run_discovery_dotnet_analyzer, run_discovery_vsto_analyzer, run_discovery_scenario_generation, run_discovery_report, create_discovery_artifact, update_discovery_artifact, link_discovery_evidence, configure_discovery_workspace, transfer_discovery_snapshot, import_discovery_inventory, migrate_discovery_artifacts, run_discovery_doctor, read_discovery_source, prepare_discovery_agent, finalize_discovery_agent, discovery_capability_sentinel
- Cross-check Count: 52
- Member-set Comparison: the normalized primary and cross-check member sets are identical, in the same order. After the change both hold 53 members, with `resolve_additive_index_conflicts` placed after `validate_push_down_integration`.

### Record 2: Codex `enabled_tools` (pin `EXPECTED_DRM_COPILOT_TOOLS`; becomes 23 if Codex exposure is adopted)

- Primary: `codex.enabled_tools` in `scripts/harness-generation/sources/mcp-servers.json` lists 22 names, from `collect_commit_context` to `validate_push_down_integration`.
- Cross-check: `EXPECTED_DRM_COPILOT_TOOLS` in `tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py` lists 22 names.
- Comparison: the two member sets are identical and in the same order.

## Automation Feasibility

- No step requires human interaction. Code, tests, skill text, generation, and the Python pin update are agent-executable. `defaultPermissionMode: "bypassPermissions"` in `.claude/settings.json` means the new MCP tool needs no allow-list entry and raises no prompt.
- Note (not a blocker): `mcp__drm-copilot__*` tools run the installed extension. The wiring therefore takes effect only after an extension and MCP package release carrying the tool is installed. Until then the skills' stated fallback (today's manual or #643 procedure) applies, and verification on this branch is by Jest plus the optional orchestrator-run scratch-repository check (section 11).
- Codex exposure (prompt approval) means a Codex session is asked to approve each call. That is the #1051 precedent and does not affect Claude orchestrations.

## Pre-Mortem

- Review checklists: a reviewer can flag a missing per-file coverage entry, the two tool-count pins, the stale "51" comment, an unlisted tool in `README.md`, or wording that weakens the "never auto-resolve" invariant without scoping it to the tool. Mitigation: the plan names each pin edit, the README and CHANGELOG entries, and the exact amended cleanup bullet.
- Coverage: eight new production files fail the per-file gate if any lacks its threshold entry or if a module is covered only through blanket mocks. Mitigation: one entry per file in `jest.additive-index-coverage.json`. Pure modules are tested directly, the resolver through a hand-written fake seam, and the blob reader through a mocked `spawnSync`. Figures come from the single Jest coverage run compared with the `Phase 0 baseline`.
- Mirror parity: hand-edited `.claude` skills and agents drift from their bundle copies (`test_push_down_claude_resource_contracts.py`). `.codex/config.toml` drifts from `mcp-servers.json` (`HarnessGeneration.RepoGate.Tests.ps1`). The brief's four copies diverge. Mitigation: per-file tasks that copy each edit byte-identically, run `Invoke-HarnessGeneration.ps1` then `-Check`, update `EXPECTED_DRM_COPILOT_TOOLS` in place, and add the brief bullet after the child-CI bullet (outside the ledger 0015 fence).
- File size: `mcp-tools.ts` (495) crosses 500 (guidance only), and `jest.config.cjs` (689) would cross the 700 advisory tier if entries were added inline. Mitigation: a sibling JSON map, minimal edits to `mcp-tools.ts`, and all logic in new modules, each under 300 lines.
- Test isolation: a `jest.mock("node:child_process")` leak, or a test that writes files, breaks independence. Mitigation: mocks are module-scoped to the blob-reader test file, there are no temporary files, and an in-memory `FileSystem` fake is used.
- CI-only behavior: Windows `path.join` backslashes break glob matching on POSIX-relative paths, drive-letter fixtures fail on Linux, and committed CRLF fixtures are normalized by `eol=lf`. Mitigation: convert every path with `toPosixPath`, use POSIX virtual roots, and build CRLF and BOM bytes in code. The extension tests run on `ubuntu-latest` and `windows-latest`.
- Evidence: an artifact that records an absolute worktree path or the installed-MCP path, or overwrites earlier evidence, fails review. Mitigation: evidence is append-only, uses UTC write-time stamps and repository-relative paths, and records scratch locations as `SCRATCH`. The live MCP run is unavailable before release, so no evidence claims it.

## Open Questions with Recommended Defaults (autonomous)

- OQ-1: Configuration in `config/blast-radius.json`. Default: optional read only; no committed key in this change (section 1, item 1).
- OQ-2: Codex exposure. Default: enable with prompt approval, and list the tool in `repo-automation-adapter`.
- OQ-3: Positional gap union versus append-only order. Default: positional (section 5, step 5), which equals the spec order for the append case.

OWNER-DIRECTIVE-DECISION: OD-1248-1 | scope_narrowing | honored | - | The research is limited to a resolver for purely additive index conflicts that runs inside an orchestration and refuses any non-additive conflict.
OWNER-DIRECTIVE-DECISION: OD-1248-2 | scope_narrowing | honored | - | The recommended design is TypeScript only in the extension, wired into the VS Code command drmCopilotExtension.resolveAdditiveIndexConflicts and the matching MCP tool.
