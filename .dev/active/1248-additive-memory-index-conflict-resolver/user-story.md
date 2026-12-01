# `additive-memory-index-conflict-resolver` — User Story

- Issue: #1248
- Owner: drmoisan
- Status: Draft
- Last Updated: 2026-11-29
- Spec: `.dev/active/1248-additive-memory-index-conflict-resolver/spec.md`

## Story Statement

- US-1: As an orchestrator agent merging `origin/main` into a feature worktree, I want purely additive `MEMORY.md` index conflicts resolved and staged by one MCP tool call, so that a memory-only conflict does not become a review finding or consume a remediation attempt.
- US-2: As a parallel-orchestrator merging an item branch, I want additive index conflicts resolved before the #643 project-file resolver runs, so that an index conflict next to other conflicts no longer escalates the whole set and an index-only conflict needs no dotnet steps.
- US-3: As a session running cleanup-merged-worktrees, I want a conflicted cherry-pick of an index to be completed when the conflict is purely additive, so that preserved memories are consolidated without a manual resolution.
- US-4: As a repository owner, I want every conflict that is not purely additive to be refused and left conflicted with a stated reason, so that no deleted or edited line is ever silently merged.
- US-5: As a developer in VS Code, I want a command that runs the same resolver on the current workspace and shows the result, so that I can resolve index conflicts by hand with the same rules.
- US-6: As a developer in VS Code with a conflicted merge, rebase, or cherry-pick, I want the resolver offered in the Source Control view, on the merge-changes group context menu and in the view title bar, only while a Git repository has unmerged paths, so that I can run it on the repository I am looking at without opening the Command Palette.

## Problem / Why

Owner instruction, 2026-11-28: "There are almost always merge conflicts during a parallel orchestration. Most of the time, these are memories that are additive in nature. But because of the indexing system, they conflict. Please write a short script as an independent orchestration that will resolve these types of conflicts."

Owner instruction, 2026-11-28 (follow-up): "Ensure that this script is written in typescript and wired into a command."

Owner directive OD-1248-3 (as relayed by the coordinator): register the resolver command in the Source Control view, in addition to the Command Palette, on the merge-conflicts resource group context menu and in the Source Control view title bar, both shown only for the Git provider and only while a merge, rebase, or cherry-pick with unmerged paths is in progress. Command Palette title: "drm-copilot: Resolve Additive Index Conflicts".

Each memory is its own file, but every new memory also appends one pointer line to its directory's `MEMORY.md` index. Two branches that each add a memory append adjacent lines to the same index, and git reports a content conflict although neither side removed or changed anything. The existing resolver `.claude/lib/project-file-merge/Resolve-MergeableConflict.ps1` (#643) covers only .NET project files.

## Personas & Scenarios

- Persona: orchestrator agent (single-feature run)
  - Runs the S9 main sync with `git merge --no-commit origin/main` in the feature worktree.
  - Cares about reaching a green CI gate without spending remediation attempts on mechanical conflicts.
  - Constraint: calls MCP tools only; cannot invoke a VS Code command.
- Persona: parallel-orchestrator
  - Merges several item branches in sequence; each merged item adds memories.
  - Cares about not escalating to a remediation cycle for index-only conflicts.
- Persona: repository owner
  - Reviews merged history and memory indexes.
  - Cares that no memory pointer is lost and that no non-additive change is auto-resolved.
- Persona: developer in VS Code
  - Resolves a conflicted merge or rebase locally.
  - Works from the Source Control view, which may list more than one repository.
- Scenario: main sync with two memory additions
  - The orchestrator merges `origin/main`; git reports `.claude/agent-memory/orchestrator/MEMORY.md` conflicted because both sides appended a pointer.
  - The orchestrator calls `mcp__drm-copilot__resolve_additive_index_conflicts` with `workspace_root` set to the feature worktree.
  - The result lists the index under `resolved`, `refused` is empty, and no unmerged path remains.
  - The orchestrator commits the merge, pushes, and re-runs S9 without consuming a remediation attempt.
- Scenario: a non-additive edit
  - One side rewrote an existing pointer line. The tool lists the path under `refused` with `ours_not_additive` or `theirs_not_additive` and leaves it conflicted.
  - The orchestrator continues with today's procedure for the remaining conflicted paths.
- Scenario: tool not yet installed
  - The installed extension predates the release that carries the tool. The skills state that today's procedure runs unchanged.
- Scenario: resolving from the Source Control view
  - A local merge stops with `MEMORY.md` conflicts. The Source Control view shows the merge-changes group, and the title bar shows the resolve action because the repository has unmerged paths.
  - The developer right-clicks the merge-changes group and selects the resolve command. The resolver runs on the repository that owns the group, stages the resolved index files, and shows the JSON result; the output channel holds the same result.
  - After the last unmerged path is resolved, the title-bar action is no longer shown.
- Scenario: Git extension unavailable
  - The built-in Git extension is disabled. No Source Control entry is shown, the extension activates without error, and the command remains available from the Command Palette on the workspace root.

## Acceptance Criteria

Each criterion maps to the spec acceptance criteria named in parentheses.

### US-1, US-4: resolver behavior

- [x] Two branches that each append a different pointer line to one `MEMORY.md` produce a staged union in which both lines are present once, in the order base, ours, theirs (spec AC-1, AC-30).
- [x] Additions on only one side, and interleaved additions on both sides, are each kept in their own gap with ours additions before theirs additions (spec AC-2, AC-3, AC-4).
- [x] When both sides created the index (base absent), the union keeps the common prefix and every remaining line from both sides (spec AC-5).
- [x] Both sides adding a pointer with the same link target produces one line, even when the titles differ (spec AC-6, AC-7).
- [x] A side that deleted or edited a base line is refused and left conflicted, with no write and no staging (spec AC-8, AC-9, AC-29).
- [x] A path deleted on one side, a non-regular file, invalid UTF-8, a BOM change, a line-ending change, and a post-condition failure are each refused with their stated reason (spec AC-10, AC-11, AC-14, AC-26, AC-27, AC-28).
- [x] CRLF line endings and a UTF-8 BOM are preserved (spec AC-12, AC-13).
- [x] Conflicted files outside the configured globs are untouched and reported (spec AC-25).
- [x] The operation (merge, rebase, cherry-pick) is reported, and the union order is deterministic by stage number (spec AC-20, AC-32).
- [x] The resolver stages resolved paths without creating a commit, and a second run is a no-op (spec AC-30, AC-33).
- [x] The JSON result has the stated shape with repository-relative POSIX paths sorted by code point (spec AC-34, AC-35).
- [x] The glob list defaults to `**/MEMORY.md`, can be set through the optional `additive_index_paths` key, and an invalid value fails with `ADDITIVE_INDEX_CONFIG_INVALID` (spec AC-22, AC-23, AC-24).
- [x] Link targets that differ only in letter case or by a `#fragment` are treated as different, and only lines added by theirs are ever dropped as duplicates; ours-added lines and base lines, including base lines that share a target, are always kept (spec AC-61, AC-62).
- [x] The configuration is read at the git top level, configured globs replace the default and are reported in `globs`, and an invalid configuration stops the run before any file is read, written, or staged (spec AC-63, AC-64).

### US-1, US-2, US-3: orchestration wiring

- [x] The MCP tool `resolve_additive_index_conflicts` requires `workspace_root`, rejects extra properties, and returns the `additive_index` result (spec AC-37, AC-38, AC-39, AC-40, AC-41).
- [x] The orchestrate main-sync step, the parallel-orchestrate per-item merge step, and the cleanup-merged-worktrees cherry-pick step call the tool before any manual resolution and state the fallback when the tool is unavailable (spec AC-47, AC-48, AC-49, AC-50).
- [x] Each hand-edited wiring file is byte-identical to its bundle copy, generated surfaces are regenerated, and the generator check reports no drift (spec AC-51, AC-52, AC-54).
- [x] The tool is exposed to Codex with prompt approval and listed in the repo-automation-adapter skill (spec AC-45, AC-46).
- [x] Epic surfaces pinned by `PINNED_FROZEN_SURFACE_HASHES` are unchanged (spec AC-53).

### US-5: VS Code command

- [x] The command `drmCopilotExtension.resolveAdditiveIndexConflicts` is declared and registered, writes the JSON result to the output channel, shows a warning when any path is refused, and shows an error message without rethrowing on failure (spec AC-42, AC-43, AC-44).

### US-6: Source Control placements

- [x] The merge-changes group context menu and the Source Control title bar each offer the command, only for the Git provider, with the exact `when` clauses stated in the spec, and the Command Palette title is exactly `drm-copilot: Resolve Additive Index Conflicts` (spec AC-65, AC-66, AC-67).
- [x] The title-bar entry appears while any Git repository has unmerged paths and disappears when they are resolved, a repository is closed, or no Git API is available (spec AC-68, AC-69).
- [x] A menu invocation runs the resolver on the repository that owns the clicked group or title bar, falls back to the selected repository and then the workspace root, and shows the JSON result as a message and in the output channel (spec AC-70, AC-71).
- [x] The new modules meet the per-file coverage thresholds, the extension entry point and the activation test harness are unchanged, and the README and CHANGELOG describe the Source Control placements (spec AC-72, AC-73, AC-74).

### Quality

- [x] The resolver is TypeScript only, each new production file meets 85% line and 75% branch coverage in Jest, tests use no temporary files and run in parallel, and file-size tiers are met (spec AC-55, AC-56, AC-57, AC-58, AC-59).
- [x] The pull request states that installed MCP clients receive the tool only after an extension release that carries it (spec AC-60).

## Non-Goals

- Adding `additive_index_paths` to the committed `config/blast-radius.json` or its bundled copy.
- Editing epic surfaces pinned by `PINNED_FROZEN_SURFACE_HASHES`.
- Live verification of the MCP tool through the installed extension before a release.
- Resolving any conflict that is not purely additive, or changing the #643 resolver.
- Source Control entries for SCM providers other than the built-in Git extension, or on individual conflicted resources.
