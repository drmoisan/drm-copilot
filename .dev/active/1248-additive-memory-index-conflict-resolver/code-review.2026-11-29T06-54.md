# Code Review: Additive Memory Index Conflict Resolver (#1248), re-audit after remediation cycle 1

- Branch: `feature/additive-memory-index-conflict-resolver-1248`
- Base: `main`, merge base `839a6b2066485d419a3c3be507712f0914bbede3`
- Reviewed head: `d9e66cd4fcb12ac986917c91db022ce21023d250` (pull request #1258)
- Review date: 2026-11-29

## Executive Summary

The full branch diff was reviewed against the merge base. The feature commit `bfd11869b` is unchanged since the previous review (`code-review.2026-11-29T06-30.md`), whose observations on the resolver, the git seam, the VS Code adapter, and the wiring skills stand. The remediation commit `d9e66cd4f` closes F1.

The cleanup-merged-worktrees additive index pass now distinguishes two failure outcomes of `cherry-pick --continue`. When `git -C <consolidation root> diff --cached --quiet HEAD` exits 0 (the union added nothing), the session runs `cherry-pick --skip` and continues with the branch's `SKIPPED-BRANCH` commits. Any other non-zero exit runs `cherry-pick --abort` and keeps the `CONFLICT` record. The former "Otherwise" sentence now names its condition explicitly, with unchanged meaning. Both skill copies share one blob id, and the wiring test pins both new commands.

The reviewer verified the fix against real git, not only the text. After a genuine add/add conflict on `MEMORY.md` with the union equal to ours, `--continue` exited 1, `diff --cached --quiet HEAD` exited 0, `--skip` exited 0 and cleared `CHERRY_PICK_HEAD`, and the following cherry-pick exited 0. When `--continue` failed because a `commit-msg` hook rejected the commit, `diff --cached --quiet HEAD` exited 1, so the abort path applies, and `--abort` left a clean tree. The merge-based passes in the orchestrate and parallel-orchestrate skills do not have this gap, because a merge commit whose tree equals `HEAD` is still created.

No blocking finding remains. Typed-Python review: the remediation changes no Python file; the branch's only Python change is one tuple entry in an existing contract test, typed through its module constants.

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Info (resolved) | `.claude/skills/cleanup-merged-worktrees/SKILL.md` and its bundle copy | `## End-to-End Workflow` step 3, "Additive index pass (issue #1248)" | F1 from the previous review is closed: the empty cherry-pick outcome now leads to `cherry-pick --skip` and continuation, and every other non-zero `--continue` exit leads to `--abort` with the `CONFLICT` record kept. | None. | The documented sequence leaves no in-progress cherry-pick for the reachable input F1 described. | Reviewer probes `probe3.sh` and `probe-skip.sh` (session scratch); blob `15ad37a1a` for both copies. |
| Low | `extensions/drm-copilot/test/packaging/additive-index-wiring.test.ts` | `checkCleanup` token list | The two new pins check that the commands appear, not the condition that links them (`diff --cached --quiet HEAD` exits 0 before `--skip`). A later edit that reordered or detached the condition would still pass. | Optional: pin the phrase `(the union added nothing)` or the full sentence fragment if this paragraph is edited again. Non-blocking. | The existing AC-49 case pins tokens in the same style; the inputs file asked for these two tokens. | Reviewer read of `checkCleanup`; `grep -cF` shows both tokens absent at `bfd11869b`, so the pins do detect removal of the fix. |
| Low | `.claude/skills/cleanup-merged-worktrees/SKILL.md` | step 3 paragraph, line wrap | One re-wrapped line (`` `git -C <consolidation root> cherry-pick --abort` and keeps the `CONFLICT` record. When `refused` or `untouched` is ``) is longer than the paragraph's other lines. | Optional: re-wrap on the next edit. Non-blocking. | Cosmetic; Markdown renders the paragraph identically and the CI documentation validation job passed at this head. | Reviewer read of lines 186 to 195 at head. |
| Low | `.claude/skills/cleanup-merged-worktrees/SKILL.md` | front matter `allowed-tools` | Carried from the previous review: the pass's `git -C <root> cherry-pick ...` and `git -C <root> diff ...` forms, now including `--skip` and `diff --cached --quiet HEAD`, are not pre-approved and prompt for permission. | Consider adding `Bash(git -C * cherry-pick *)` and `Bash(git -C * diff *)` in a later change. Non-blocking. | Pre-approval is a convenience; the commands run after a prompt. | Reviewer read of the front matter at head. |
| Low | `extensions/drm-copilot/src/mcp-handlers/additive-index-handlers.ts` | input parse | Carried from the previous review: the handler parses its input with `resolvePushDownIntegrationToolInput`, a parser named for another feature. | Extract a shared `workspace_root`-only parser when either tool's input changes. Non-blocking. | Cross-feature coupling through a name that does not describe this caller. | Reviewer read of the handler at head. |
| Info | `extensions/drm-copilot/src/mcp-tools.ts` | `inferWorkspaceRoot` | Carried from the previous review: an empty or non-string `workspace_root` now yields `ok: false` for all repo-automation tools instead of a thrown protocol error. | Mention it in the release notes. | Aligns empty and non-string values with the existing missing-value contract. | `evidence/other/task-check.P4-T5-fix-ac-38.2026-11-29T05-58.md`. |

## Positive Observations

- The remediation is limited to the named paragraph, its byte-identical bundle copy, and two test tokens, as the light path requires; no production file, acceptance criterion, or interface changed.
- The `--skip` branch is gated on a git-observable condition (`diff --cached --quiet HEAD`) rather than on parsing the text of the `--continue` error.
- The previous "Otherwise" sentence now states its condition, so the three outcomes (success, empty, other failure) and the refusal case are each named.
- The light task check records Prettier, ESLint, `tsc`, three test selections, the generator check, and blob ids, all with exit 0.

## File Size Advisory

No covered file in the branch diff is at or above 700 logical lines. Largest: `extensions/drm-copilot/jest.config.cjs` 692, `test/lib/additive-index/resolve-additive-index-conflicts.test.ts` 544, `src/repo-automation-service.ts` 541; the edited `test/packaging/additive-index-wiring.test.ts` is 430.

## Verdict

PASS. F1 is closed and verified by real-git probes; the remaining findings are non-blocking.
