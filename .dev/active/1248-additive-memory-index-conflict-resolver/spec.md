# additive-memory-index-conflict-resolver — Spec

- **Issue:** #1248
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-11-29
- **Status:** Draft
- **Version:** 0.3
- **Research:** `.dev/active/1248-additive-memory-index-conflict-resolver/research/research.2026-11-29T01-19.md`

## Overview

Owner instruction, 2026-11-28 (OD-1248-1): "There are almost always merge conflicts during a parallel orchestration. Most of the time, these are memories that are additive in nature. But because of the indexing system, they conflict. Please write a short script as an independent orchestration that will resolve these types of conflicts."

Owner instruction, 2026-11-28 (OD-1248-2): "Ensure that this script is written in typescript and wired into a command."

Owner directive OD-1248-3 (as relayed by the coordinator): register the resolver command in the Source Control view, in addition to the Command Palette: (a) the context menu of the merge-conflicts resource group (`scm/resourceGroup/context`, group id `merge` in the built-in Git extension), and (b) the Source Control view title bar (`scm/title`), both shown only for the Git provider and only while a merge, rebase, or cherry-pick with unmerged paths is in progress. Both run the same `drmCopilotExtension.resolveAdditiveIndexConflicts` command. Command Palette title: "drm-copilot: Resolve Additive Index Conflicts".

Each memory is its own file, but every new memory also appends one pointer line to its directory's `MEMORY.md` index. Two branches that each add a memory append adjacent lines to the same index, and git reports a content conflict although neither side removed or changed a line. The existing resolver `.claude/lib/project-file-merge/Resolve-MergeableConflict.ps1` (#643) covers only .NET project files and escalates the whole conflict set when any other path is conflicted.

This feature adds a TypeScript resolver in the extension that unions purely additive index conflicts, refuses every other conflict, stages each resolved path without committing, and reports one JSON result. It is exposed as the VS Code command `drmCopilotExtension.resolveAdditiveIndexConflicts` and as the MCP tool `resolve_additive_index_conflicts`, both backed by one library function. The orchestrate main-sync step, the parallel-orchestrate per-item merge step, and the cleanup-merged-worktrees cherry-pick step call the MCP tool before any manual resolution.

## Recorded Decisions (autonomous, not reopened)

1. `additive_index_paths` is an optional key read from `config/blast-radius.json`. When the key is absent, the default is `["**/MEMORY.md"]`. A destination sets the key through `config/blast-radius.local.json`, which the existing push-down overlay composition (`composeBlastRadiusOverlay`, `extensions/drm-copilot/src/lib/push-down/claude-blast-radius-overlay.ts`) appends to the composed `config/blast-radius.json`. The committed config files of this repository are not changed.
2. The tool is exposed to Codex through `scripts/harness-generation/sources/mcp-servers.json` `codex.enabled_tools` with prompt approval (no `tool_approval_modes` entry), and is listed in the `repo-automation-adapter` skill.
3. Positional gap union: base lines stay in place; each gap receives the ours additions, then the theirs additions; duplicates by link target are dropped, keeping the first occurrence. For a pure append this equals base, then ours, then theirs.
4. The orchestrate, parallel-orchestrate, and cleanup-merged-worktrees skills and the parallel-orchestrator agent are hand-edited with byte-identical bundle copies. The execution-environment brief bullet and `.codex/config.toml` are produced by `scripts/harness-generation/Invoke-HarnessGeneration.ps1`. Epic surfaces pinned by `PINNED_FROZEN_SURFACE_HASHES` are not touched. Wiring edits are short and localized.
5. Both surfaces (VS Code command and MCP tool with explicit `workspace_root`) share one library function.
6. Source Control placements (OD-1248-3): the context-menu entry uses the built-in context keys `scmProvider` and `scmResourceGroup`. The built-in Git extension renders its merge-changes group only while that group holds unmerged resources, so the group id is the unmerged-path condition for the context menu. VS Code exposes no built-in context key that reports unmerged paths for the view title bar, so the title-bar entry uses the extension-owned context key `drmCopilot.additiveIndexConflictsPresent`. The Command Palette entry stays unconditional, so the command remains available when the Git extension is absent or disabled.
7. The extension reads the built-in Git extension API (`vscode.git`, `getAPI(1)`) through a minimal locally declared interface. No `git.d.ts` is vendored, no package dependency is added, and `extensionDependencies` is not declared, so the extension still activates when the Git extension is absent or disabled.
8. The title-bar entry is placed in the `navigation` group with the codicon `$(git-merge)` declared on the command, so it is visible in the title bar without opening the overflow menu. The context-menu entry is placed in the non-inline group `drmCopilot@1`.

## Behavior

### Classification and stage validity

- The resolver reads the unmerged index entries with `git ls-files -u -z` at the worktree top level (`git rev-parse --show-toplevel`). Each entry carries path, mode, blob id, and stage.
- A path that does not match any configured glob is reported in `untouched` with reason `not_additive_index_path`, and is not read, written, or staged.
- Glob matching uses `compileGlob` (`extensions/drm-copilot/src/lib/file-system.ts`) against the repository-relative POSIX path; it is anchored, case-sensitive, and matches dot segments. `**/MEMORY.md` matches a root `MEMORY.md` and any nested `MEMORY.md`.
- Stage shapes for a matching path:
  - Stages 1, 2, and 3: base-present content conflict, candidate for union.
  - Stages 2 and 3 without 1: base-absent add/add conflict, candidate for union.
  - Stages 1 and 2 only, or 1 and 3 only: refused with `deleted_on_one_side`.
  - Any stage whose mode is not `100644` or `100755`, or stages whose modes differ: refused with `not_regular_file`.

### Decoding

- Each present stage blob is read as raw bytes (`git cat-file blob <oid>`) through a byte-returning reader, because `SubprocessRunner` strips trailing newlines and decodes lossily.
- Each blob is decoded with a fatal UTF-8 decoder. A decode failure refuses the path with `not_utf8`.
- A leading UTF-8 byte-order mark (`EF BB BF`) is a per-stage flag. When the flags of the present stages differ, the path is refused with `bom_changed`. The output carries the common flag.
- Lines are split so that each line keeps its own terminator (`\n`, `\r\n`, `\r`, or none for a final unterminated line), as the #643 resolver does.

### Additivity and union

- Base present: the base lines must be an ordered subsequence of the ours lines and of the theirs lines (greedy, leftmost, content compared without terminator, terminators required equal). The base's final line, when it lacks a terminator, may gain one.
  - A base line absent from stage 2 refuses with `ours_not_additive`; absent from stage 3 refuses with `theirs_not_additive`.
  - A base line present with a different terminator refuses with `line_ending_changed`.
- Base-present union: for each gap (before the first base line, between consecutive base lines, after the last base line), the output is the base line, then the ours additions in that gap, then the theirs additions in that gap.
- Base-absent union: the base is the longest common prefix of the ours and theirs lines; the output is that prefix, the ours remainder, then the deduplicated theirs remainder.
- Ordering is strictly by stage number (stage 2 additions before stage 3 additions). In a merge the item's own lines come first; in a rebase the upstream lines come first. The result reports `operation` so the caller can see which order applied.
- Deduplication applies only to added lines:
  - A pointer line matches `^\s*[-*+]\s+\[(?:[^\]\\]|\\.)*\]\(\s*<?([^)\s>]+)>?(?:\s+"[^"]*")?\s*\)`. Its link target is normalized by converting `\` to `/` and removing a leading `./`, compared ordinally and case-sensitively, with any `#fragment` kept.
  - A theirs-added pointer line is dropped when its normalized target equals the target of a line already in the output.
  - A theirs-added non-blank non-pointer line is dropped when identical text (without terminator) is already in the output.
  - Blank lines are never deduplicated. Lines within one side are never deduplicated. Pointer lines with the same title and different targets are kept.
- Terminators of emitted lines: a line that was a side's unterminated final line and is no longer last receives the file's dominant terminator (that of the base, otherwise ours, otherwise `\n`). The final output line keeps the terminator state of the side whose line ends the output.
- Never-drop post-condition: every base, ours, and theirs line content is present in the output, except theirs-added lines dropped by deduplication. A violation refuses the path with `postcondition_failed`.

### Write, stage, and result

- All matching paths are computed before any write. Each resolved path is then written (BOM prefix restored when the common flag is set) through `FileSystem.writeTextFile` and staged with `git add -- <path>` at the top level. A refused path is neither written nor staged and stays conflicted.
- No commit is created.
- The operation is detected informationally by checking, in order, `REBASE_HEAD`, `CHERRY_PICK_HEAD`, `MERGE_HEAD`, and `REVERT_HEAD` with `git rev-parse -q --verify`; the first that resolves names the operation, otherwise `none`. The resolver keys only on unmerged entries, so it also runs when no operation head exists.
- A second run after a resolution sees no unmerged path for the resolved files and returns empty `resolved` lists for them (idempotence).
- A write or stage failure is an unexpected error: the result is `ok: false`; paths already staged stay staged.

### Clarifications of existing rules (no new rule)

These statements restate rules already given above so that each can be mapped to a test. They add no behavior.

- Link-target comparison is ordinal and case-sensitive: after normalization (`\` to `/`, a leading `./` removed, any `#fragment` kept), two targets are equal only when their UTF-16 code units are identical. `Foo.md` and `foo.md` are different targets, and `a.md#x` and `a.md` are different targets.
- Only theirs-added lines are dropped as duplicates. An ours-added line is never dropped, including an ours-added pointer whose target equals the target of a base line. A base line is never dropped, including when two or more base lines carry the same target.
- `additive_index_paths` is read from `config/blast-radius.json` at the git top level (`git rev-parse --show-toplevel`), not at the supplied workspace root, which may be a subdirectory of the worktree. A present, valid key replaces the default `["**/MEMORY.md"]`; the globs are not merged with the default, and the result reports the globs in effect in `globs`.
- An invalid configuration fails the run with an error whose message starts with `ADDITIVE_INDEX_CONFIG_INVALID:` before any blob is read, any file is written, or any path is staged. The unmerged-entry listing and the operation detection may already have run; no index or working-tree state changes.

### Source Control integration (OD-1248-3)

- The command `drmCopilotExtension.resolveAdditiveIndexConflicts` has three entry points: the Command Palette (unconditional), the context menu of the built-in Git extension's merge-changes resource group (`scm/resourceGroup/context`), and the Source Control view title bar (`scm/title`). All three run the same command handler and the same library function.
- Context-menu entry: `when` clause `scmProvider == git && scmResourceGroup == merge`, group `drmCopilot@1`.
- Title-bar entry: `when` clause `scmProvider == git && drmCopilot.additiveIndexConflictsPresent`, group `navigation`. The command declares the icon `$(git-merge)`.
- Context key `drmCopilot.additiveIndexConflictsPresent`:
  - The key is true when at least one repository reported by the built-in Git extension API has a non-empty `state.mergeChanges` list (unmerged paths, as during a conflicted merge, rebase, or cherry-pick), and false otherwise.
  - The key is recomputed when a repository's `state.onDidChange` fires, when `onDidOpenRepository` adds a repository, and when `onDidCloseRepository` removes one; a closed repository's state subscription is disposed.
  - The key is false when no Git API is available: `vscode.extensions.getExtension("vscode.git")` returns `undefined`, the extension's activation rejects, `getAPI(1)` throws, or the `vscode.extensions` namespace is absent. No error is raised during activation in any of these cases; an initialization failure is written to the output channel.
  - The published value starts as `false` (an unset key evaluates as false in a `when` clause), and `setContext` is called through `vscode.commands.executeCommand("setContext", "drmCopilot.additiveIndexConflictsPresent", value)` only when the computed value differs from the last published value. With no Git API, no `setContext` call is made.
  - The computation and transitions live in a pure module with no `vscode` import; the `vscode` and Git extension API calls live in one adapter module behind a seam interface.
- Repository resolution for the command:
  - No arguments (Command Palette): the workspace root from `getWorkspaceRoot()`, unchanged from AC-43.
  - A first argument with a `rootUri.fsPath` string (the `SourceControl` object passed by `scm/title`): that path.
  - A first argument with a `resourceStates` array (the resource group passed by `scm/resourceGroup/context`): the root of the Git API repository that contains the first resource's `resourceUri` (`getRepository(uri).rootUri.fsPath`).
  - Menu arguments present but not resolvable by the two rules above: the root of the single Git API repository whose `ui.selected` is true (the active Source Control repository).
  - Otherwise: the workspace root from `getWorkspaceRoot()`.
  - The resolver then derives the git top level from the resolved directory as it does for every invocation.
- Result presentation for every entry point: the pretty-printed JSON result is appended to the output channel, and the compact JSON result is shown as an information message, or as a warning message when `refused` is non-empty (AC-43). A failure shows an error message without rethrowing (AC-44).

## Inputs / Outputs

- Inputs:
  - MCP tool: one argument object with exactly the property `workspace_root` (non-empty string, an existing directory). No other property is accepted.
  - VS Code command: no arguments from the Command Palette, in which case the workspace root comes from `getWorkspaceRoot()`; from a Source Control menu, the `SourceControl` object (`scm/title`) or the resource group (`scm/resourceGroup/context`) that VS Code passes, resolved as stated in `### Source Control integration (OD-1248-3)`.
  - Configuration: optional `additive_index_paths` in `config/blast-radius.json` at the worktree top level.
- Outputs:
  - MCP result envelope `{ ok, tool, workspace_root, summary, additive_index }` for a completed run; `ok: false` with an error result for input, configuration, or git failures.
  - `additive_index` object:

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

  - `operation` is one of `merge`, `rebase`, `cherry-pick`, `revert`, `none`.
  - Refusal reasons (closed set): `deleted_on_one_side`, `not_regular_file`, `not_utf8`, `bom_changed`, `line_ending_changed`, `ours_not_additive`, `theirs_not_additive`, `postcondition_failed`.
  - Every path in `additive_index` is a repository-relative POSIX path; each list is sorted by path in code-point order (`compareCodePoint`, `extensions/drm-copilot/src/lib/string-ordering.ts`).
- Config keys and defaults: `additive_index_paths`, default `["**/MEMORY.md"]`. A present key must be a non-empty array of non-empty strings with no backslash, no leading `/`, and no `.` or `..` segment; otherwise the run fails with `ADDITIVE_INDEX_CONFIG_INVALID: <detail>`. A present file that is not a JSON object fails the same way.
- Versioning: `mcp__drm-copilot__*` tools run the installed extension, so the wiring takes effect only after an extension and MCP package release carrying the tool is installed. Until then the skills state that today's procedure runs unchanged.

## API / CLI Surface

- VS Code command `drmCopilotExtension.resolveAdditiveIndexConflicts`, title `drm-copilot: Resolve Additive Index Conflicts`, declared in `extensions/drm-copilot/package.json` `contributes.commands` and registered by `registerResolveAdditiveIndexConflictsCommand` in `extensions/drm-copilot/src/additive-index-command-registration.ts`, added to `registerRepoAutomationCommands`.
  - Success: writes the JSON result to the output channel and shows an information message; shows a warning message instead when `refused` is non-empty.
  - Failure: shows an error message and does not rethrow.
  - Menus (OD-1248-3): `extensions/drm-copilot/package.json` gains a `contributes.menus` section, which it does not have today, with one `scm/resourceGroup/context` entry and one `scm/title` entry for the command, using the `when` clauses and groups stated in `### Source Control integration (OD-1248-3)`. The `contributes.commands` entry gains `"icon": "$(git-merge)"`. No `commandPalette` menu entry is added, so the command stays visible in the Command Palette.
  - Context key: `drmCopilot.additiveIndexConflictsPresent`, maintained by `registerAdditiveIndexScmContext` in `extensions/drm-copilot/src/additive-index-scm-context.ts`, whose disposable is returned with the command disposable by `registerResolveAdditiveIndexConflictsCommand`, so `extension.ts` is not edited.
- MCP tool `resolve_additive_index_conflicts`:
  - Name inserted in `REPO_AUTOMATION_TOOLS` after `validate_push_down_integration`.
  - Definition `ADDITIVE_INDEX_TOOL_DEFINITIONS` in `extensions/drm-copilot/src/mcp-additive-index-tool-definitions.ts`, spread into `REPO_AUTOMATION_TOOL_DEFINITIONS` and `toolDefinitions` after `PUSH_DOWN_INTEGRATION_TOOL_DEFINITIONS`. Schema: `workspace_root` only, `required: ["workspace_root"]`, `additionalProperties: false`. Annotations: `readOnlyHint: false`, `destructiveHint: false`, `idempotentHint: true`, `openWorldHint: false`.
  - Handler `handleResolveAdditiveIndexConflicts` in `extensions/drm-copilot/src/mcp-handlers/additive-index-handlers.ts`, dispatched by one `case` in `dispatchRepoAutomationTool`; it throws `ADDITIVE_INDEX_UNAVAILABLE` when the optional service method is absent.
  - Service: optional `resolveAdditiveIndexConflicts?(input: WorkspaceExecutionInput)` on the `RepoAutomationService` contract, implemented in `repo-automation-service.ts`.
- Codex: `resolve_additive_index_conflicts` appended to `codex.enabled_tools` after `validate_push_down_integration` in `scripts/harness-generation/sources/mcp-servers.json`, with prompt approval; `.codex/config.toml` and its bundle copy regenerated.

## Data & State

- Data transformations and invariants: the union never drops a line from any side except deduplicated theirs-added lines; it never resolves a path where a base line was deleted or changed; it never alters BOM state or line terminators of preserved lines.
- State changes: the working-tree file and the index entry of each resolved path. No commit, no ref change, no configuration change.
- Caching or persistence: none.
- Migration or backfill: none.

## Constraints & Risks

- TypeScript only in `extensions/drm-copilot/src/`; no new Python file and no new PowerShell script. Existing Python and PowerShell tests are edited only where an existing pin requires it.
- Pure union logic is separate from one injectable git seam (`AdditiveIndexGit`); the library and handler modules do not import `vscode` at run time, because `packages/mcp-server` bundles them with `vscode` shimmed.
- Jest tests use no temporary files: blobs are `Uint8Array` values built in code, the file system is an in-memory fake, and fixture roots are POSIX paths with no drive letter.
- Test runs are parallel only, through the `test-execution-policy` launcher; no serial, single-process, shuffled, or reversed runs.
- File-size tiers apply (500 guidance, 700 advisory, above 800 blocked). Coverage thresholds for the new files live in a sibling JSON map so that `jest.config.cjs` stays below the advisory tier.
- Evidence is append-only, uses repository-relative paths, and records no absolute path or host data.
- Risk: the default glob also matches test fixtures under `tests/fixtures/cleanup_worktrees/preserve/`; the additive-only refusal limits a fixture conflict to a pure append.
- Risk: live git behavior (TAB separator in `ls-files -u` output, `REBASE_HEAD` during a conflicted rebase, `cherry-pick --continue` under `core.editor=true`) is not provable in Jest; an optional scratch-repository check under `SCRATCH` may be recorded under `evidence/other/`.
- Research basis for OD-1248-3 (read in the worktree on 2026-11-29): `extensions/drm-copilot/package.json` has `activationEvents: ["onStartupFinished"]`, a `contributes` object with `mcpServerDefinitionProviders`, `configuration`, and `commands`, and no `menus` or `extensionDependencies` key. `activate` in `extensions/drm-copilot/src/extension.ts` registers commands through `registerRepoAutomationCommands` (`src/repo-automation-command-registration.ts`, options type `RepoAutomationCommandRegistrationOptions` with `context`, `output`, and `service`). No source file under `extensions/drm-copilot/src/` uses the `vscode.git` extension API, `setContext`, or an SCM context key; the only `vscode.extensions.getExtension` call reads the OpenAI Codex extension roots.
- Risk: the shared activation harness `extensions/drm-copilot/test/extension-test-harness.ts` mocks `vscode` with `commands.registerCommand` only (no `commands.executeCommand`) and an `extensions.getExtension` that returns `undefined` for `vscode.git`. The adapter therefore must not call `executeCommand` when no Git API is available, and the activation suites that use the harness must pass unchanged.
- Risk: the context-menu condition relies on the built-in Git extension hiding its merge-changes group when it is empty, and the menu argument shapes (`SourceControl` with `rootUri`, resource group with `resourceStates`) are VS Code host behavior; neither is provable in Jest. The manifest test pins the `when` clauses, and the resolution tests use plain objects of those shapes.
- Limitation: a change of the Git extension's `git.enabled` setting after activation is not observed; the key reflects the Git API obtained at activation.

## Implementation Strategy

- New production files (TypeScript, `extensions/drm-copilot/src/`):
  - `lib/additive-index/additive-index-lines.ts`: `decodeIndexBlob`, `splitIndexLines`, `extractLinkTarget` (pure).
  - `lib/additive-index/additive-index-union.ts`: `mergeAdditiveIndex` and the post-condition (pure).
  - `lib/additive-index/additive-index-git.ts`: `AdditiveIndexGit`, `parseUnmergedEntries`, `createAdditiveIndexGit` with a `spawnSync`-based raw blob reader.
  - `lib/additive-index/additive-index-config.ts`: `readAdditiveIndexGlobs`, `DEFAULT_ADDITIVE_INDEX_GLOBS`.
  - `lib/additive-index/resolve-additive-index-conflicts.ts`: `resolveAdditiveIndexConflicts`.
  - `mcp-additive-index-tool-definitions.ts`, `mcp-handlers/additive-index-handlers.ts`, `additive-index-command-registration.ts`.
  - `lib/additive-index/additive-index-scm-context-key.ts` (pure, no `vscode` import, OD-1248-3): `ADDITIVE_INDEX_CONFLICTS_CONTEXT_KEY` (`"drmCopilot.additiveIndexConflictsPresent"`), the seam interfaces `AdditiveIndexGitApiSeam` (`repositories`, `onDidOpenRepository`, `onDidCloseRepository`) and `AdditiveIndexScmRepositorySeam` (`mergeChangeCount()`, `onDidChangeState`), and `createAdditiveIndexConflictContextTracker({ gitApi, setContext })`, which returns `current()` and `dispose()`.
  - `lib/additive-index/additive-index-command-target.ts` (pure, no `vscode` import, OD-1248-3): `resolveAdditiveIndexCommandRoot(args, seam)`, where the seam supplies `repositoryRootFor(fsPath)`, `selectedRepositoryRoot()`, and `workspaceRoot()`.
  - `additive-index-scm-context.ts` (adapter, imports `vscode`, OD-1248-3): `registerAdditiveIndexScmContext(output)` and `getBuiltInGitApi()`, which read `vscode.extensions.getExtension("vscode.git")`, await `activate()` when the extension is not active, call `getAPI(1)`, and adapt `Repository.state.mergeChanges`, `state.onDidChange`, `rootUri`, `ui.selected`, and `getRepository(uri)` to the two seams through a minimal locally declared interface.
- Edited files: `repo-automation-tool-names.ts`, `mcp-repo-automation-tool-definitions.ts`, `mcp-tool-definitions.ts`, `mcp-tools.ts`, `repo-automation-service-contract.ts`, `repo-automation-service.ts`, `repo-automation-command-registration.ts`, `package.json` (the command entry with its icon, and the new `contributes.menus` section), `jest.config.cjs` (one `require` and one spread of the new `jest.additive-index-coverage.json`), extension `README.md` and `CHANGELOG.md`.
- New test files for OD-1248-3: `test/lib/additive-index/additive-index-scm-context-key.test.ts`, `test/lib/additive-index/additive-index-command-target.test.ts`, `test/additive-index-scm-context.test.ts` (its `vscode` mock scoped to that file), and `test/packaging/additive-index-scm-menus.test.ts` (read-only read of the real `extensions/drm-copilot/package.json`).
- Pin edits: `test/mcp-discovery-authority-tool-definitions.test.ts`, `test/mcp-server-test-service.ts`, `tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py`.
- Wiring edits: `.claude/skills/orchestrate/SKILL.md`, `.claude/skills/parallel-orchestrate/SKILL.md`, `.claude/skills/cleanup-merged-worktrees/SKILL.md`, `.claude/agents/parallel-orchestrator.md`, `.agents/skills/repo-automation-adapter/SKILL.md`, each with its bundle copy; `.agents/skills/execution-environment/SKILL.md` and `scripts/harness-generation/sources/mcp-servers.json` followed by generation.
- Dependency changes: none. `minimatch` is not imported at run time.
- Logging: the resolver accepts an optional `log` callback; the command writes its result to the output channel.
- Rollout and fallback: effective after the next extension and MCP package release is installed; until then each wiring paragraph states that today's procedure runs unchanged.

## Acceptance Criteria

Test names refer to Jest test files under `extensions/drm-copilot/test/` unless another path is given.

### Union behavior (`test/lib/additive-index/additive-index-union.test.ts`)

- [x] AC-1: With base present and ours appending one pointer line while theirs appends a different pointer line, `mergeAdditiveIndex` returns `resolved` text equal to the base lines, then the ours line, then the theirs line, each once.
- [x] AC-2: With base present and only ours adding lines (theirs equal to base), the result equals the ours text, with `addedFromOurs` equal to the number of ours lines added and `addedFromTheirs` equal to zero.
- [x] AC-3: With base present and only theirs adding lines (ours equal to base), the result equals the theirs text, with `addedFromOurs` equal to zero.
- [x] AC-4: With base present and both sides inserting lines in different gaps (before the first base line, between base lines, after the last base line), each addition appears in its own gap, ours additions before theirs additions within a gap, and every base line keeps its position.
- [x] AC-5: With base absent (stage 1 missing), the result is the longest common prefix of ours and theirs, then the ours remainder, then the deduplicated theirs remainder, and the case includes YAML frontmatter shared by both sides.
- [x] AC-6: A theirs-added pointer whose normalized link target equals an existing target is dropped even when its title differs, and `duplicatesDropped` counts it; the first occurrence is kept.
- [x] AC-7: Two added pointer lines with the same title and different targets are both kept; blank lines are never dropped; lines within one side are never deduplicated; an exact duplicate theirs-added non-pointer line is dropped.
- [x] AC-8: A base line removed from ours refuses with `ours_not_additive`; a base line removed from theirs refuses with `theirs_not_additive`.
- [x] AC-9: A base line whose text is edited on ours refuses with `ours_not_additive`; edited on theirs refuses with `theirs_not_additive`.
- [x] AC-10: A base line whose terminator changes on either side (for example `\r\n` to `\n`) refuses with `line_ending_changed`; a base final line without a terminator that gains one is accepted.
- [x] AC-11: Stages whose BOM flags differ refuse with `bom_changed`.
- [x] AC-12: CRLF input on all stages produces CRLF output for every emitted line, and a BOM present on all stages is present on the output, both verified with bytes built in code.
- [x] AC-13: A side's unterminated final line that is no longer last in the output receives the dominant terminator (base, otherwise ours, otherwise `\n`).
- [x] AC-14: When the post-condition check finds a missing line (driven through an exported post-condition function with a crafted output), the outcome is refused with `postcondition_failed`.

### Lines module (`test/lib/additive-index/additive-index-lines.test.ts`)

- [x] AC-15: `decodeIndexBlob` returns text and `hasBom: true` for a BOM-prefixed blob, `hasBom: false` without a BOM, and `null` for invalid UTF-8.
- [x] AC-16: `splitIndexLines` keeps `\n`, `\r\n`, `\r`, and an unterminated final line as distinct terminators, and joining the lines reproduces the input exactly.
- [x] AC-17: `extractLinkTarget` returns the normalized target for `-`, `*`, and `+` pointers, a title containing an escaped `]`, an angle-bracket target, a quoted link title, a `./` prefix, a backslash target, and a `#fragment`; it returns `null` for headings, blank lines, frontmatter, and prose.

### Git seam (`test/lib/additive-index/additive-index-git.test.ts`)

- [x] AC-18: `parseUnmergedEntries` parses `-z` output into entries with path, stage, mode, and blob id, splitting on the first TAB, and handles names containing spaces and non-ASCII characters.
- [x] AC-19: `createAdditiveIndexGit` issues `rev-parse --show-toplevel`, `ls-files -u -z`, and `add -- <path>` through the injected `CommandRunner` with the top-level directory as `cwd`, verified with a fake runner.
- [x] AC-20: `operation()` returns `rebase` when `REBASE_HEAD` resolves, `cherry-pick` when only `CHERRY_PICK_HEAD` resolves, `merge` when only `MERGE_HEAD` resolves, `revert` when only `REVERT_HEAD` resolves, and `none` otherwise, checking in that order.
- [x] AC-21: The default blob reader returns raw bytes from a mocked `spawnSync` (including a final newline and non-UTF-8 bytes unchanged) and throws on a non-zero or null status; the `node:child_process` mock is scoped to this test file.

### Configuration (`test/lib/additive-index/additive-index-config.test.ts`)

- [x] AC-22: An absent `config/blast-radius.json` and a file without `additive_index_paths` both yield `["**/MEMORY.md"]`; a valid key yields its value.
- [x] AC-23: Each invalid shape (not an array, empty array, non-string member, empty string, backslash, leading `/`, `.` segment, `..` segment) and a file that is not a JSON object throw an error whose message starts with `ADDITIVE_INDEX_CONFIG_INVALID:`.
- [x] AC-24: The committed `config/blast-radius.json` and `extensions/drm-copilot/resources/claude-customizations/config/blast-radius.json` are unchanged by this feature, and the existing key-partition tests (`tests/scripts/dev_tools/test_blast_radius_config_parity.py`, `tests/scripts/claude-lib/blast-radius/BlastRadius.KeyPartition.Tests.ps1`) pass unchanged.

### Resolver (`test/lib/additive-index/resolve-additive-index-conflicts.test.ts`, hand-written fake `AdditiveIndexGit` and in-memory `FileSystem`)

- [x] AC-25: A conflicted path that matches no glob is listed in `untouched` with reason `not_additive_index_path`, and the fake seam records no blob read, write, or stage for it.
- [x] AC-26: A matching path with stages 1 and 2 only, or 1 and 3 only, is refused with `deleted_on_one_side`.
- [x] AC-27: A matching path with a stage mode other than `100644` or `100755`, or with differing stage modes, is refused with `not_regular_file`.
- [x] AC-28: A matching path whose stage blob is invalid UTF-8 is refused with `not_utf8`.
- [x] AC-29: For every refused path, the fake file system records no write and the fake seam records no `stage` call.
- [x] AC-30: Each resolved path is written once and staged once with `stage(<path>)`, all writes and stages happen after all paths are computed, and no commit command is issued.
- [x] AC-31: One refused path does not prevent another matching path in the same run from being resolved.
- [x] AC-32: The result reports the `operation` returned by the seam for `merge`, `rebase`, and `cherry-pick`, and for the same index stages the union text is identical across operations (stage-number order).
- [x] AC-33: A second run whose seam reports no unmerged entries returns empty `resolved`, `refused`, and `untouched` lists.
- [x] AC-34: The result object has exactly the keys `operation`, `globs`, `resolved`, `refused`, and `untouched`; each `resolved` entry has exactly `path`, `base_present`, `added_from_ours`, `added_from_theirs`, and `duplicates_dropped`; each `refused` entry has exactly `path`, `reason`, and `detail`; each `untouched` entry has exactly `path` and `reason`.
- [x] AC-35: All result paths are repository-relative POSIX paths with no drive letter or leading `/`, and each list is sorted by path in code-point order.
- [x] AC-36: A write or stage failure raises an error, and paths staged before the failure remain staged in the fake seam.

### MCP surface

- [x] AC-37: `test/mcp-additive-index-tool-definitions.test.ts` verifies one definition named `resolve_additive_index_conflicts` with `workspace_root` as the only property, `required: ["workspace_root"]`, `additionalProperties: false`, and the four annotations stated in this spec, present in both `REPO_AUTOMATION_TOOL_DEFINITIONS` and `toolDefinitions`.
- [x] AC-38: `test/mcp-handlers/additive-index-handlers.test.ts` verifies that a missing `workspace_root`, an empty `workspace_root`, a non-string `workspace_root`, and any extra property each produce an `ok: false` result, and that a service without the optional method produces an error naming `ADDITIVE_INDEX_UNAVAILABLE`.
- [x] AC-39: The same handler test verifies that a successful service call returns `ok: true`, `tool: "resolve_additive_index_conflicts"`, `workspace_root`, a `summary` string, and the `additive_index` object, including when `refused` is non-empty.
- [x] AC-40: `REPO_AUTOMATION_TOOLS` contains `resolve_additive_index_conflicts` immediately after `validate_push_down_integration`, and the pin in `test/mcp-discovery-authority-tool-definitions.test.ts` changes from `toHaveLength(52)` to `toHaveLength(53)`.
- [x] AC-41: `EXPECTED_REPO_AUTOMATION_TOOL_NAMES` in `test/mcp-server-test-service.ts` contains the new name immediately after `validate_push_down_integration`, its comment states 53, and `test/mcp-server.test.ts`, `test/mcp-repo-automation-tool-definitions.test.ts`, `test/mcp-discovery-tool-definitions.test.ts`, `test/mcp-handlers/push-down-integration-handlers.test.ts`, and `test/packaging/discovery-resources.test.ts` pass.

### VS Code command (`test/additive-index-command-registration.test.ts`)

- [x] AC-42: `extensions/drm-copilot/package.json` `contributes.commands` declares `drmCopilotExtension.resolveAdditiveIndexConflicts` with title `drm-copilot: Resolve Additive Index Conflicts`, and the command is registered through `registerRepoAutomationCommands`.
- [x] AC-43: Invoking the command calls the service with the workspace root, writes the JSON result to the output channel, and shows an information message when `refused` is empty and a warning message when it is non-empty.
- [x] AC-44: When the service throws, the command shows an error message and the handler promise resolves without rethrowing.

### Codex exposure

- [x] AC-45: `scripts/harness-generation/sources/mcp-servers.json` `codex.enabled_tools` lists `resolve_additive_index_conflicts` immediately after `validate_push_down_integration` with no `tool_approval_modes` entry; `.codex/config.toml` and its bundle copy are regenerated; `EXPECTED_DRM_COPILOT_TOOLS` in `tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py` gains the same name in the same position, `APPROVED_DRM_COPILOT_TOOLS` excludes it, and `test_codex_config_files_retain_full_drm_copilot_transport` passes.
- [x] AC-46: `.agents/skills/repo-automation-adapter/SKILL.md` and its codex-and-agents bundle copy list `resolve_additive_index_conflicts` in `## Published MCP Tool Surface`, and `test/packaging/push-down-integration-exposure.test.ts` passes.

### Wiring (`test/packaging/additive-index-wiring.test.ts`, read-only text contract over the real tree)

- [x] AC-47: `.claude/skills/orchestrate/SKILL.md` ends `## Merge-Conflict Remediation` with an unnumbered paragraph that names `mcp__drm-copilot__resolve_additive_index_conflicts`, states the commit-and-re-run-S9 path when no path is refused and no unmerged path remains, and states that today's procedure runs unchanged when the tool is unavailable; the existing item numbering of that section is unchanged.
- [x] AC-48: `.claude/skills/parallel-orchestrate/SKILL.md` `## Per-Item Merge-Conflict Handling` calls the tool before the #643 resolver, skips the #643 call and the dotnet commands when no unmerged path remains, and retains the `RSC-PARALLEL` literals.
- [x] AC-49: `.claude/skills/cleanup-merged-worktrees/SKILL.md` step 3 of `## End-to-End Workflow` calls the tool after a cherry-pick `CONFLICT`, continues the cherry-pick only when `refused` and `untouched` are empty and no unmerged path remains, otherwise aborts and keeps the `CONFLICT` record; the "never auto-resolve cherry-pick conflicts" bullet is scoped to conflicts the tool does not resolve; `allowed-tools` lists the MCP tool; and `tests/scripts/claude-hooks/cleanup-merged-worktrees.SkillText.Tests.ps1` passes.
- [x] AC-50: `.claude/agents/parallel-orchestrator.md` `tools:` lists `mcp__drm-copilot__resolve_additive_index_conflicts` immediately after `mcp__drm-copilot__validate_orchestration_artifacts`.
- [x] AC-51: Each hand-edited wiring file (orchestrate, parallel-orchestrate, and cleanup-merged-worktrees skills, the parallel-orchestrator agent) is byte-identical to its copy under `extensions/drm-copilot/resources/claude-customizations/`, verified by the wiring test and by `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py`.
- [x] AC-52: The execution-environment brief has a bullet naming `resolve_additive_index_conflicts`, the release lag, and the fallback, placed after the `Child-CI opt-out (#1233)` bullet; its four copies are byte-identical; and the process-reduction ledger chain test for `.dev/engineering/process-reductions/0015-epic-child-ci-opt-out.md` passes.
- [x] AC-53: `.claude/skills/epic-orchestrate/SKILL.md` and `.claude/agents/epic-orchestrator.md` are unchanged, and the `PINNED_FROZEN_SURFACE_HASHES` check in `tests/scripts/dev_tools/test_parallel_orchestrator_surface_contracts.py` passes.
- [x] AC-54: `pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` reports no drift.

### Quality gates

- [x] AC-55: `jest.additive-index-coverage.json` holds a `{ "lines": 85, "branches": 75 }` entry for each new production file, `jest.config.cjs` requires and spreads it after the push-down coverage thresholds, and the Jest coverage run meets each per-file threshold.
- [x] AC-56: No new Python file and no new PowerShell script file is added; every new production file is TypeScript under `extensions/drm-copilot/src/`; the new library and handler modules contain no run-time `vscode` import.
- [x] AC-57: No new test creates a temporary file or directory, and the Jest suites run in the default parallel worker mode through the `test-execution-policy` launcher.
- [x] AC-58: Every new or edited production and test file is at or below 800 logical lines, and `jest.config.cjs` stays below 700 logical lines.
- [x] AC-59: The toolchain loop (format, lint, type check, architecture checks, unit tests, contract checks) completes in one clean pass for TypeScript, plus the existing Python and Pester contract tests named above.
- [x] AC-60: The pull request description states that installed MCP clients receive `resolve_additive_index_conflicts` only after an extension and MCP package release that carries it is installed.

### Clarified rules (`### Clarifications of existing rules (no new rule)`)

- [x] AC-61: In `test/lib/additive-index/additive-index-union.test.ts`, a theirs-added pointer whose normalized target differs from an existing target only in letter case (`Foo.md` against `foo.md`) is kept, and a theirs-added pointer whose target differs only by a `#fragment` (`a.md#x` against `a.md`) is kept; `duplicatesDropped` is zero in both cases.
- [x] AC-62: In the same test file, an ours-added pointer whose target equals the target of a base line is kept, two base lines that carry the same target are both kept in their positions, and in a case where ours and theirs each add a pointer with one shared target, only the theirs-added line is dropped and `addedFromOurs` counts the ours line.
- [x] AC-63: In `test/lib/additive-index/resolve-additive-index-conflicts.test.ts`, with the supplied workspace root set to a subdirectory of the top level reported by the fake seam, the configuration is read from `config/blast-radius.json` at the top level (a configuration file placed only at the subdirectory is not read), a valid configured glob list replaces the default so that a conflicted `MEMORY.md` path that matches only the default glob is listed in `untouched` with reason `not_additive_index_path`, and the result's `globs` equals the configured list.
- [x] AC-64: In the same test file, an invalid `additive_index_paths` value makes the run fail with an error whose message starts with `ADDITIVE_INDEX_CONFIG_INVALID:`, and the fake seam and the in-memory file system record no blob read, no write, and no `stage` call.

### Source Control placements (OD-1248-3)

- [x] AC-65: `test/packaging/additive-index-scm-menus.test.ts` reads `extensions/drm-copilot/package.json` and verifies that `contributes.menus["scm/resourceGroup/context"]` contains an entry with `command` `drmCopilotExtension.resolveAdditiveIndexConflicts`, `when` exactly `scmProvider == git && scmResourceGroup == merge`, and `group` `drmCopilot@1`.
- [x] AC-66: The same test verifies that `contributes.menus["scm/title"]` contains an entry with `command` `drmCopilotExtension.resolveAdditiveIndexConflicts`, `when` exactly `scmProvider == git && drmCopilot.additiveIndexConflictsPresent`, and `group` `navigation`.
- [x] AC-67: The same test verifies that the `contributes.commands` entry for `drmCopilotExtension.resolveAdditiveIndexConflicts` has `title` exactly `drm-copilot: Resolve Additive Index Conflicts` and `icon` `$(git-merge)`, that `contributes.menus` has no `commandPalette` entry for the command, and that the manifest declares no `extensionDependencies` key.
- [x] AC-68: `test/lib/additive-index/additive-index-scm-context-key.test.ts` drives `createAdditiveIndexConflictContextTracker` with a hand-written fake Git API seam and verifies these transitions: no repository yields `false`; a repository whose merge-change count becomes non-zero yields `true`; that count returning to zero yields `false`; a repository opened with a non-zero count yields `true`; closing that repository yields `false` and disposes its state subscription; with `gitApi` `undefined` the value is `false`; `setContext` is called only when the value changes, never with an unchanged value, and never when `gitApi` is `undefined`; and `dispose()` removes every subscription.
- [x] AC-69: `test/additive-index-scm-context.test.ts` verifies, with a `vscode` mock scoped to that file, that `registerAdditiveIndexScmContext` keeps the key `false`, makes no `setContext` call, and does not throw when `getExtension("vscode.git")` returns `undefined`, when `activate()` rejects, when `getAPI(1)` throws, and when the `vscode.extensions` namespace is absent, writing an output-channel line for the rejection and throw cases; and that with a fake Git API it maps `state.mergeChanges.length` to the merge-change count and publishes through `executeCommand("setContext", "drmCopilot.additiveIndexConflictsPresent", true)`.
- [x] AC-70: `test/lib/additive-index/additive-index-command-target.test.ts` verifies that `resolveAdditiveIndexCommandRoot` returns the workspace root for no arguments, the `rootUri.fsPath` of a `SourceControl`-shaped first argument, the seam's repository root for the first `resourceUri` of a resource-group-shaped first argument, the selected repository root when menu arguments are present but unresolvable (including a resource group with no resources and a resource outside every repository), and the workspace root when no repository is selected.
- [x] AC-71: `test/additive-index-command-registration.test.ts` verifies that invoking the command with a `SourceControl`-shaped argument and with a resource-group-shaped argument calls the service with the resolved repository root, appends the pretty-printed JSON result to the output channel, and shows the compact JSON result as an information message, or as a warning message when `refused` is non-empty; invoking it with no arguments still calls the service with the workspace root (AC-43 unchanged); and the registration returns the context-key disposable together with the command disposable.
- [x] AC-72: `jest.additive-index-coverage.json` holds a `{ "lines": 85, "branches": 75 }` entry for `./src/lib/additive-index/additive-index-scm-context-key.ts`, `./src/lib/additive-index/additive-index-command-target.ts`, and `./src/additive-index-scm-context.ts`, and the Jest coverage run meets each; the two pure modules contain no run-time `vscode` import.
- [x] AC-73: `extensions/drm-copilot/src/extension.ts` is unchanged, and the activation suites that use `test/extension-test-harness.ts` (including `test/extension.test.ts` and `test/extension.integration.test.ts`) pass with the harness unchanged.
- [x] AC-74: The extension `README.md` and `CHANGELOG.md` state that the command is available from the Command Palette, from the merge-changes group context menu, and from the Source Control title bar, and that the Source Control entries appear only for Git repositories with unmerged paths.

## Out of Scope

- Adding `additive_index_paths` to the committed `config/blast-radius.json` or its bundled copy, and any change to `BYTE_EQUAL_KEYS`, `CARRIED_KEYS`, or the push-down derivation.
- Any edit to epic surfaces pinned by `PINNED_FROZEN_SURFACE_HASHES` (`.claude/skills/epic-orchestrate/SKILL.md`, `.claude/agents/epic-orchestrator.md`).
- Live verification of the MCP tool through the installed extension before a release carrying it is installed; no evidence claims such a run.
- Resolving conflicts that are not purely additive, conflicts in non-matching paths, and changes to the #643 resolver.
- A `.gitattributes` union merge driver or `git merge-file --union`.
- Source Control placements for SCM providers other than the built-in Git extension, an inline icon on individual conflicted resources (`scm/resourceState/context`), and observing a change of the Git extension's enablement after activation.

## Definition of Done

- [x] Acceptance criteria documented and mapped to tests
- [x] Behavior matches acceptance criteria on `ubuntu-latest` and `windows-latest` CI
- [x] Tests added and pins updated
- [x] Edge cases and error handling covered by tests
- [x] Extension `README.md` and `CHANGELOG.md` list the command, its Source Control placements, and the tool
- [x] Toolchain pass completed (format, lint, type check, architecture, unit, contract)

## Seeded Test Conditions (from potential)

- [x] Base absent (both sides created the index). Covered by AC-5.
- [x] Ours-only and theirs-only additions; interleaved additions. Covered by AC-2, AC-3, AC-4.
- [x] Rebase and cherry-pick stage semantics (ours and theirs swap meaning; union order must still be deterministic). Covered by AC-20 and AC-32.

## Numeric Assertion Notes

- AC-40 and AC-41 (registry count 52 to 53) rest on research record 1, which has two independent enumerations of the registry with identical member sets. The prd-feature step also read `REPO_AUTOMATION_TOOLS` in `extensions/drm-copilot/src/repo-automation-tool-names.ts` and the `toHaveLength(52)` pin directly.
- The Codex `EXPECTED_DRM_COPILOT_TOOLS` count change is stated by position and membership in AC-45, not by count, because research record 2 does not carry the complete numeric derivation fields (complete family, search scope, inclusion and exclusion rules, enumerated member sets).
- AC-61 to AC-74 carry no count derived from a repository population. The files and menu entries they name are defined by this spec and are listed by name, and the activation suites in AC-73 are named as examples of the suites that import `test/extension-test-harness.ts`, not as a counted set.
