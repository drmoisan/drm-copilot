# `drm-harness-rename-runbook` — User Story

- Issue: #1255
- Owner: drmoisan
- Status: Draft
- Last Updated: 2026-11-29

## Story Statement

- As the repository owner, I want a single runbook for the post-merge rename steps, so that I can rename the GitHub repository, the local folder, the Claude Code project directory, and the Codex trust entries in a safe order without losing sessions or memory.
- As the repository owner, I want each stage to carry a verification step and a rollback step, so that I can stop after any stage and restore the previous state.
- As the repository owner, I want each statement about path encoding labeled as verified locally, documented, or unknown, so that I know which statements are firm before I move files.

## Problem / Why

Owner decision D3: the owner renames the GitHub repository from `drmoisan/drm-copilot` to `drmoisan/drm-harness` after the code rename merges. Renaming the local folder changes the Claude Code per-project memory path (`~/.claude/projects/<encoded path>/memory`), so the memory directory must move with it. These steps cannot be automated by the epic and need a runbook.

## Personas & Scenarios

- Persona: repository owner and sole maintainer
  - Owns the GitHub repository and several local clones and worktrees, some under `.claude/worktrees/` and some beside the main clone.
  - Cares about keeping Claude Code memory and session history, Codex trust configuration, and working MCP tool names.
  - Constraints: the steps run in the owner's own shell and settings; no agent may perform them. The runbook may not record host paths.
  - Goals: finish the rename in one sitting with a clear stopping point after each stage.
  - Frustration to avoid: a renamed folder that silently starts a fresh memory directory, or sessions that cannot find a stale worktree.
- Scenario: post-merge rename
  - Actor: the owner, after the integration PR for epic #1249 merges.
  - Trigger: the new npm package and the new Marketplace extension are published.
  - Steps: confirm the preflight gate and take backups; install the new extension, verify, uninstall the old one, and restart sessions; rename the repository in GitHub settings and update each clone's remote; close all sessions, rename the local folder, and repair worktrees with explicit paths; derive and move the Claude Code project directory; trust the new path for Codex.
  - Decisions and obstacles: a pre-existing new project directory requires a manual merge; an unverified item requires the stated safe action; a missed worktree repair shows as `TARGET_WORKTREE_NOT_DERIVABLE`.
  - Expected outcome: `git worktree list` shows no prunable entry, `/mcp` and `codex mcp list` show `drm-harness`, earlier sessions resume from the renamed folder, and the memory index loads.

## Acceptance Criteria

- [ ] The runbook covers preflight, session cutover, the GitHub repository rename with remote updates, the local folder rename with worktree repair, the Claude Code project directory move, and the Codex trust entries, each with a verification step and a rollback step.
- [ ] The runbook contains no absolute host path and no host user name.
- [ ] The runbook contains a fact table for the Claude Code memory path encoding and the Codex equivalent, labeling each fact as verified locally, documented, or unknown, with how each verified fact was verified.
- [ ] Cross-child dependency, pending integration: the runbook path `docs/drm-harness-rename-runbook.md` is listed in the rename tool's permanent exclusion list, added by the tool child or the residual child.
- [ ] Pending integration CI: `docs-validation / Documentation Validation` is green on the integration PR. This job does not read files under `docs/`; the meaningful local checks are the tone policy and the host-path search.

## Non-Goals

- Automating any runbook step or adding a script, tool, or command.
- Editing the rename tool, the guard, or `docs/README.md`.
- Specifying the extension child's settings migration or the harness child's regenerated settings; the runbook cross-references them only.
- Editing Claude Code transcripts or `~/.claude.json` by hand.
- Performing the repository rename, which is an owner action after merge.
