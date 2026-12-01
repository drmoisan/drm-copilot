# additive-memory-index-conflict-resolver (Issue #1248)

- Date captured: 2026-11-28
- Author: Dan Moisan
- Status: Promoted -> .dev/active/1248-additive-memory-index-conflict-resolver/ (Issue #1248)

- Issue: #1248
- Issue URL: https://github.com/drmoisan/drm-copilot/issues/1248
- Last Updated: 2026-11-29
- Work Mode: full-feature

## Problem / Why

Owner instruction, 2026-11-28: "There are almost always merge conflicts during a parallel orchestration. Most of the time, these are memories that are additive in nature. But because of the indexing system, they conflict. Please write a short script as an independent orchestration that will resolve these types of conflicts."

Each memory is its own file, but every new memory also appends one pointer line to its directory's `MEMORY.md` index. Two branches that each add a memory append adjacent lines at the end of the same index, and git reports a content conflict although neither side removed or changed anything. The cleanup-worktrees research (#396) already named `.claude/agent-memory/*/MEMORY.md` as the conflict hot spot. The existing resolver `.claude/lib/project-file-merge/Resolve-MergeableConflict.ps1` (#643) covers only .NET project files.

## Proposed Behavior

Owner instruction, 2026-11-28 (follow-up): "Ensure that this script is written in typescript and wired into a command."

- The resolver is written in TypeScript in the extension (`extensions/drm-copilot/src/lib/`), with pure union logic separate from a single git seam. It is wired into a VS Code command, `drmCopilotExtension.resolveAdditiveIndexConflicts`, declared in `extensions/drm-copilot/package.json`, following the pattern of `drmCopilotExtension.collectPrContext`. Decision (autonomous, recorded): the same library function is also exposed as the MCP tool `resolve_additive_index_conflicts` with an explicit `workspace_root`, as `collect_pr_context` is, because orchestrator agents cannot invoke a VS Code command; the orchestration wiring below calls the MCP tool.
- It runs inside a worktree with a merge, rebase, or cherry-pick in progress.
- It lists the unmerged paths. For each path that matches the additive-index globs (default `**/MEMORY.md`, configured in `config/blast-radius.json` as `additive_index_paths`), it reads the base, ours, and theirs stages and writes the union: the base lines, then the lines each side added, in the order ours then theirs, with duplicate pointer lines removed (same link target counts as a duplicate).
- It refuses a path, and leaves it conflicted, when either side deleted or changed a base line; that is not an additive conflict. Non-matching conflicted paths are left alone and reported.
- Line endings and a UTF-8 byte-order mark are preserved, as the #643 resolver does.
- It stages each resolved path with `git add`, creates no commit, and prints one JSON object listing resolved, refused, and untouched paths. Exit 0 for both verdicts; non-zero only for an unexpected error.
- Wiring: the main-sync merge step of the orchestrate skill and the parallel-orchestrator merge step call the MCP tool after a conflicted merge, before any manual resolution, and the cleanup-worktrees preserve path calls it on a conflicted cherry-pick of an index. All edits go through the harness sources and `Invoke-HarnessGeneration.ps1`.

## Acceptance Criteria (early draft)

- [ ] Two branches that each append different lines to one `MEMORY.md` merge with no manual step; both lines are present once.
- [ ] Both sides adding the same pointer produces one line.
- [ ] A side that deleted or edited a base line is refused and left conflicted.
- [ ] Conflicted files outside the configured globs are untouched and reported.
- [ ] CRLF and BOM are preserved.
- [ ] The orchestrate main-sync step, the parallel-orchestrator merge step, and the cleanup-worktrees preserve step call the script; generated surfaces and bundle copies are regenerated.

## Constraints & Risks

- TypeScript (extension command and MCP tool surface); no new Python and no new PowerShell script. Pure union logic in one module, git access through one injectable seam; Jest tests use no temporary files. File-size tiers apply.
- Parallel-only test runs; evidence append-only; no absolute paths in artifacts.
- The script never resolves a conflict that is not purely additive.

## Test Conditions to Consider

- [ ] Base absent (both sides created the index).
- [ ] Ours-only and theirs-only additions; interleaved additions.
- [ ] Rebase and cherry-pick stage semantics (ours and theirs swap meaning; union order must still be deterministic).

## Next Step

- [ ] Promote to GitHub issue (feature request template)
