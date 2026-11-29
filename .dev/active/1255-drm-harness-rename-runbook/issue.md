# drm-harness-rename-runbook (Issue #1255)

- Date captured: 2026-11-29
- Author: epic-planner (epic #1249, drm-harness-rename)
- Status: Promoted -> .dev/active/1255-drm-harness-rename-runbook/ (Issue #1255)

- Issue: #1255
- Issue URL: https://github.com/drmoisan/drm-copilot/issues/1255
- Last Updated: 2026-11-29
- Work Mode: full-feature

## Problem / Why

Owner decision D3: the owner renames the GitHub repository from `drmoisan/drm-copilot` to `drmoisan/drm-harness` after the code rename merges. Renaming the local folder changes the Claude Code per-project memory path (`~/.claude/projects/<encoded path>/memory`), so the memory directory must move with it. These steps cannot be automated by the epic and need a runbook.

## Proposed Behavior

- A runbook document under `docs/` (path chosen by research to fit the existing docs layout) covering, in order:
  - post-merge session cutover: reinstall the `DanMoisan.drm-harness` extension, uninstall the old one, restart Claude Code and Codex sessions so the `drm-harness` MCP server key and `mcp__drm-harness__*` tool names take effect;
  - the GitHub repository rename in settings, redirect behavior, and `git remote set-url` for each clone and worktree;
  - the local folder rename, including existing worktrees under `.claude/worktrees/` (prune or repair with `git worktree repair`);
  - the Claude Code per-project memory directory move (old and new encoded directory names derived, not hard-coded to one host), and the Codex equivalent if any;
  - verification steps after each stage and a rollback note.
- The runbook uses placeholders such as `<repo-root>` and `<home>`; it never records an absolute path of this host.
- The runbook is permanently excluded from the rename guard because it must name the old repository.

## Acceptance Criteria (early draft)

- [ ] The runbook covers the repository rename, remote updates, local folder rename with worktree repair, memory directory move, and session cutover, each with a verification step.
- [ ] The runbook contains no absolute host path.
- [ ] The runbook is listed in the rename tool's exclusion list (coordinated with the tool child; the entry is added by the tool child's table or by the residual child).
- [ ] Markdown passes the repository's docs checks.

## Constraints & Risks

- Documentation only; no code.
- The memory path encoding must be described from Claude Code's documented behavior or verified locally; state what is verified.

## Next Step

- [ ] Promote (feature) and prepare under epic #1249.
