# Code Review: Additive Memory Index Conflict Resolver (#1248)

- Branch: `feature/additive-memory-index-conflict-resolver-1248`
- Base: `main`, merge base `839a6b2066485d419a3c3be507712f0914bbede3`
- Reviewed head: `bfd11869bcce7ab5e32e3f74ccda88bd46f1b627` (pull request #1258)
- Review date: 2026-11-29

## Executive Summary

The resolver is small, well separated, and thoroughly tested. Pure modules (`additive-index-lines.ts`, `additive-index-union.ts`, `additive-index-config.ts`, `additive-index-scm-context-key.ts`, `additive-index-command-target.ts`) carry the logic; one git seam (`additive-index-git.ts`) and one VS Code adapter (`additive-index-scm-context.ts`) carry the I/O. The resolver computes every path before any write, refuses every non-additive change through an ordered-subsequence check and a never-drop post-condition, preserves BOM and line terminators, and stages without committing. The reviewer bundled the branch resolver with the real `SubprocessRunner` and `RealFileSystem` and ran it against scratch git repositories: merge with a non-index conflict and a path containing a space, rebase with CRLF and BOM, a non-additive edit, a run from a subdirectory, and a second idempotent run all behaved as specified.

One blocking finding: the cleanup-merged-worktrees additive index pass does not handle an empty cherry-pick. When the union equals `HEAD` because every theirs-added line was a duplicate, `git cherry-pick --continue` exits 1 ("The previous cherry-pick is now empty") and leaves the cherry-pick in progress; the skill then directs further cherry-picks, which fail. The remaining findings are non-blocking.

Typed-Python review: the only Python change is one tuple entry in `tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py` (and the same name in the derived approval tuple). It is typed through the existing module constants; no finding.

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Medium (Blocking) | `.claude/skills/cleanup-merged-worktrees/SKILL.md` and `extensions/drm-copilot/resources/claude-customizations/.claude/skills/cleanup-merged-worktrees/SKILL.md` | `## End-to-End Workflow` step 3, paragraph "Additive index pass (issue #1248)" | F1: the pass runs `git -c core.editor=true -C <consolidation root> cherry-pick --continue` after a clean resolver result, but a union that adds nothing from theirs (every theirs-added line dropped as a duplicate) leaves the index equal to `HEAD`; `cherry-pick --continue` then exits 1 with "The previous cherry-pick is now empty" and the cherry-pick stays in progress. The paragraph gives no instruction for that exit, and its next instruction (cherry-pick the branch's `SKIPPED-BRANCH` commits) fails while a cherry-pick is in progress. | State that when `cherry-pick --continue` exits non-zero and `git -C <consolidation root> diff --cached --quiet HEAD` reports no staged change, the session runs `git -C <consolidation root> cherry-pick --skip` and records the commit as equivalent, then continues with the `SKIPPED-BRANCH` commits; any other non-zero exit runs `cherry-pick --abort` and keeps the `CONFLICT` record. Apply the same text to the bundle copy and add a pin for the new sentence in `extensions/drm-copilot/test/packaging/additive-index-wiring.test.ts`. | US-3 promises that a purely additive conflicted cherry-pick is completed; the documented procedure leaves the consolidation worktree in an in-progress state for a reachable input (a pointer added on both sides with different titles, or a commit whose pointer the consolidation branch already holds). | Reviewer probe `probe4.sh` (session scratch): cherry-pick add/add of `.claude/agent-memory/a/MEMORY.md`; resolver returned `resolved` with `added_from_theirs: 0`, `duplicates_dropped: 1`; `cherry-pick --continue` exit 1; `git status` "all conflicts fixed ... nothing to commit". |
| Low | `.claude/skills/cleanup-merged-worktrees/SKILL.md` | front matter `allowed-tools` | The new pass uses `git -C <root> cherry-pick ...` and `git -C <root> diff --name-only --diff-filter=U`; neither form matches the listed `Bash(git diff *)` or any cherry-pick entry, so each command prompts for permission. | Consider adding `Bash(git -C * cherry-pick *)` and `Bash(git -C * diff *)` in a later change, or note in the paragraph that these commands are not pre-approved. Non-blocking. | Pre-approval is a convenience; the commands still run after a prompt. | Reviewer read of the front matter at head. |
| Low | `extensions/drm-copilot/src/mcp-handlers/additive-index-handlers.ts` | `handleResolveAdditiveIndexConflicts`, input parse | The handler parses its input with `resolvePushDownIntegrationToolInput`, a parser named for another feature. The shapes are identical today, but a later change to the push-down integration input would change this tool's contract. | When either tool's input changes, extract a shared `workspace_root`-only parser. Non-blocking. | Cross-feature coupling through a name that does not describe this caller. | Reviewer read of the handler at head. |
| Info | `extensions/drm-copilot/src/mcp-tools.ts` | `inferWorkspaceRoot` | The AC-38 fix makes the failure-envelope root fall back to `process.cwd()` when `normalizeWorkspaceRoot` throws. The value is used only for the envelope's `workspace_root` field (line 495); handlers parse their own input inside the `try` block, so an empty or non-string `workspace_root` now yields `ok: false` for all repo-automation tools instead of a thrown protocol error. | None required. The behavior change is shared by all tools and is recorded in `evidence/other/task-check.P4-T5-fix-ac-38.2026-11-29T05-58.md`; mention it in the release notes. | The change aligns empty and non-string values with the existing missing-value contract. | Reviewer trace of `workspaceRoot` uses in `dispatchRepoAutomationTool`. |
| Info | `extensions/drm-copilot/src/lib/additive-index/additive-index-union.ts` | `mergeAdditiveIndex`, `collectDuplicateKeys` | The duplicate keys hold the base lines and the ours additions of every gap, so a theirs line in an early gap is dropped when ours adds the same target in a later gap. The spec's clarification ("only the theirs-added line is dropped") permits this, and the output still holds exactly one copy. | None. | Recorded so a later reader of "already in the output" does not read it as strictly positional. | Spec `### Clarifications of existing rules`, AC-62. |
| Info | `extensions/drm-copilot/src/lib/additive-index/resolve-additive-index-conflicts.ts` | write step | The resolved text is written from blob content, so under `core.autocrlf=true` a working-tree file that had CRLF receives the index's LF form; `git add` normalizes and the index is correct. | None. | Working-tree line endings are restored on the next checkout; the index entry is what the merge commits. | Reviewer probe case 4 (autocrlf warnings, correct staged content). |

## Positive Observations

- The never-drop post-condition counts every line content per side, so a defect in the gap logic refuses a path instead of losing a pointer.
- `listUnmerged` parses `-z` records on the first TAB; the probe confirmed a path with a space (`dir x/MEMORY.md`) resolves and stages.
- Rebase order is stage-number order, and the probe confirmed upstream lines precede the replayed commit's lines during a rebase, as the spec states.
- The tracker publishes `setContext` only on a value change and never without a Git API, so the shared activation harness runs unchanged.
- Configuration is read at the git top level before any blob read; the subdirectory probe resolved the top level correctly.

## File Size Advisory

No covered file in the branch diff is at or above 700 logical lines. Largest: `extensions/drm-copilot/jest.config.cjs` 692, `test/lib/additive-index/resolve-additive-index-conflicts.test.ts` 544, `src/repo-automation-service.ts` 541.

## Verdict

Remediation required for F1 (one blocking finding, autonomous, contained). The non-blocking findings may be addressed later.
