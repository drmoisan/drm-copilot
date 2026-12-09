# drm-harness-rename-runbook — Spec

- **Issue:** #1255
- **Parent (optional):** epic #1249 (drm-harness-rename), wave 0
- **Owner:** drmoisan
- **Last Updated:** 2026-11-29
- **Status:** Draft
- **Version:** 0.2

## Overview

Owner decision D3: the owner renames the GitHub repository from `drmoisan/drm-copilot` to `drmoisan/drm-harness` after the code rename merges. Renaming the local folder changes the Claude Code per-project memory path (`~/.claude/projects/<encoded path>/memory`), so the memory directory must move with it. The Codex trust entries in `~/.codex/config.toml` are keyed by absolute project path and need a new entry. These steps cannot be automated by the epic. This feature delivers one Markdown runbook that the owner follows after the integration PR merges.

The feature is documentation only. It adds one new file and changes no code, tool, guard, test, or existing documentation file.

## Deliverable and Permanent Exclusion Path

- Runbook path (exact, repository-relative): `docs/drm-harness-rename-runbook.md`.
- Basis: research option A. The path contains only the new name, so the rename tool's path-rename pass has nothing to rename, and the flat layout matches the current `docs/` folder.
- Permanent exclusion entry (planner decision P2): the exact string `docs/drm-harness-rename-runbook.md` must appear in the rename tool's and guard's permanent exclusion list.
- Exclusion by exact path, not by pattern. The runbook necessarily names the old identifiers `drm-copilot`, `DanMoisan.drm-copilot`, `@danmoisan/drm-copilot-mcp`, `mcp__drm-copilot__`, `drmoisan/drm-copilot`, and `drmCopilotExtension`.
- Ownership: the tool child (#1250, drm-harness-rename-tool-and-guard) owns the mapping table and the exclusion list and adds the entry. If it does not, the residual child adds it. This child does not edit the tool, the guard, or `docs/README.md`.
- Fan-in check: confirm the entry exists in the exclusion list before the integration PR is accepted.

## Behavior

The runbook is organized as ordered stages. Each stage contains `Steps`, `Verify`, and `Rollback`.

- **Stage 0, preflight.** Confirm the integration PR is merged. Confirm the new npm package `@danmoisan/drm-harness-mcp` and the new Marketplace extension `DanMoisan.drm-harness` are published, per the release child's procedure. Confirm no in-flight orchestration and no worktree with unpushed work. Back up the old Claude Code project directory `<home>/.claude/projects/<encoded-old>/` and `<home>/.codex/config.toml`. Rationale: the renamed `.mcp.json` runs `npx -y @danmoisan/drm-harness-mcp`, so a session started on merged `main` before the publish cannot start the `drm-harness` server.
- **Stage 1, session cutover.** Install `DanMoisan.drm-harness`, verify it, then uninstall `DanMoisan.drm-copilot`, then reload the window. Running both extensions at once is the failure case. The Extensions view is the primary route; the `code` command-line install and uninstall options are optional and labeled unverified. Restart Claude Code and Codex sessions so the `drm-harness` MCP server key and the `mcp__drm-harness__*` tool names take effect. Expect one new approval prompt for the renamed project-scoped server. Direct the owner to search user-level and local settings for `mcp__drm-copilot__` and replace each with `mcp__drm-harness__`. Direct the owner to check Settings for old `drmCopilotExtension.*` keys after first launch, and cite the extension child's one-time migration as that child's contract without specifying it.
- **Stage 2, GitHub repository rename.** Rename under repository Settings, field Repository Name. Document redirect behavior: clone, fetch, and push against the old location continue to work; GitHub Pages project-site URLs and calls to an action hosted by the renamed repository are not redirected. Warn against creating a new repository under the old name. Run `git remote set-url origin <new-url>` once per clone. Include a search step for the owner's other repositories that reference `drmoisan/drm-copilot` as a `uses:` target or devcontainer feature.
- **Stage 3, local folder rename.** Close all sessions and windows. Rename the folder. Run `git worktree repair` from the renamed main folder with explicit paths for each linked worktree under `<repo-root>/.claude/worktrees/` and for each sibling worktree. Run `git worktree prune -n` (dry run) before any non-dry prune. Reinstall dependencies (`poetry install`, and `npm ci` as a fallback). State the symptom of a missed repair: `TARGET_WORKTREE_NOT_DERIVABLE` naming a stale root. Direct the owner to finish or abandon in-flight orchestrations before the rename and to reopen any VS Code workspace file kept outside the repository.
- **Stage 4, Claude Code per-project directory move.** Derive the old and new directory names with the documented rule (every character that is not a letter or digit becomes `-`; letters keep case), not hard-coded to one host. List `<home>/.claude/projects/` and choose the matching directory ignoring drive-letter case. Move `<encoded-old>` to `<encoded-new>` with PowerShell `Move-Item`. Optionally move each `<encoded-old>--claude-worktrees-<name>` directory by replacing the prefix. If `<encoded-new>` already exists, merge by hand and delete neither side until verified. Do not edit transcripts. First launch in the renamed folder: accept the workspace trust prompt and approve the `drm-harness` project MCP server.
- **Stage 5, Codex trust entries.** Add a trust entry for `<repo-root>` and each worktree path still in use, by accepting Codex's trust prompt or by adding a table with the same quoting shape as the existing entries. Optionally remove stale `[projects.'<old path>']` tables after verification. Codex memories and sessions are not path-keyed, so nothing is moved. Restart Codex sessions so `[mcp_servers.drm-harness]` loads.

Common to all stages: the runbook uses the placeholders `<repo-root>`, `<repo-parent>`, `<home>`, `<user>`, `<encoded-old>`, and `<encoded-new>` only. It records no absolute path of any host and no host user name. It also contains an ordering table, a placeholder legend, a troubleshooting section, and a references section naming the documentation pages used.

## Fact Table Requirement

The runbook contains a fact table for the Claude Code memory path encoding and the Codex equivalent. Each row carries one status, and each verified row states how it was verified.

- **Verified locally:** directory listing on the host on 2026-11-29 with Claude Code 2.1.332. Applies to the transcript location under `~/.claude/projects/<project>/`, the appearance of drive-letter case in both forms, the double hyphen in worktree directory names, the Codex `~/.codex/config.toml` `[projects.'<path>']` trust tables, and the date-keyed Codex session layout. The statement that session entries embed the working directory is also verified locally from a session file.
- **Documented:** with the documentation page named. Applies to the encoding rule (non-alphanumeric characters become `-`), the 200-character truncation with a hash suffix, auto memory under `~/.claude/projects/<project>/memory/` derived from the git repository, the resume fallback for a deleted worktree, `CLAUDE_CODE_PROJECT_DIR_NAME`, `autoMemoryDirectory`, the Codex `trust_level` semantics, and global Codex memories under `$CODEX_HOME`. Pages: Claude Code `sessions`, `memory`, `worktrees`, and `mcp`; Codex configuration reference and Memories page; GitHub "Renaming a repository"; git `git-worktree`; VS Code MCP extension guide.
- **Unknown:** labeled as unknown with the stated runbook behavior. Applies to whether Claude Code rewrites paths stored inside session files after a move (assume it does not), which processes hold project files open (close all sessions), how Codex normalizes and matches project paths, and whether rollout files record the working directory.

## Verified Facts Stated by the Runbook

These were confirmed by the orchestrator and the runbook states them as verified:

- A linked worktree reads `remote.origin.url` from the main checkout's `.git/config`, and `extensions.worktreeConfig` is unset on this host. One `git remote set-url origin <new-url>` per clone suffices; no per-worktree remote step is needed.
- `codex mcp list` exists on the installed Codex and is the command used to verify the `drm-harness` server in Stage 1 and Stage 5.

## Unverified Items the Runbook Must Label

The runbook marks each of the following as unverified, with the safe action stated beside it. They correspond to items 9.2, 9.3, 9.4, 9.5, 9.7, and 9.8 of the research record.

- 9.2: whether `git worktree repair` with no arguments recovers linked worktrees under `<repo-root>/.claude/worktrees/`. The runbook gives the explicit-path form, which is valid either way.
- 9.3: whether the repository ruleset and required status contexts persist across the rename. The runbook lists them in the Stage 2 verification as an owner check.
- 9.4: whether any other repository of the owner references `drmoisan/drm-copilot`. The runbook gives the search step.
- 9.5: which repository path Claude Code encodes when started from a linked worktree. The runbook instructs listing the projects directory rather than composing the name.
- 9.7: whether the `.mcp.json` approval persists across a key rename. The runbook expects a new prompt.
- 9.8: the publish order of the new npm package relative to Stage 1. The runbook makes publication a Stage 0 gate and cites the release child's procedure.

## Inputs / Outputs

- Inputs: the research record `research/2026-11-29T02-40-drm-harness-rename-runbook-research.md`, `issue.md`, and epic `.dev/epics/drm-harness-rename/epic.md` (decisions D1 to D4, D1a, P1 to P5).
- Outputs: one new file, `docs/drm-harness-rename-runbook.md`.
- Config keys and defaults: none.
- Versioning or backward-compatibility constraints: none; the runbook is a point-in-time procedure for one rename.

## API / CLI Surface

None. The runbook quotes owner-run commands (`git remote set-url`, `git worktree repair`, `git worktree prune -n`, `git worktree list`, `Move-Item`, `claude --resume`, `codex mcp list`, `npm view`) as instructions; this feature adds no command.

## Data & State

- No data flow or persistence change in the repository.
- The runbook describes moves of owner-local state outside the repository: the Claude Code project directory, the Codex trust entries, and the local clone folder.
- Backups of the old project directory and `config.toml` are taken in Stage 0 and kept until verification passes.

## Constraints & Risks

- Documentation only; no code, no tests, no new Python, no edit to the tool, guard, or `docs/README.md`.
- The memory path encoding is described from Claude Code's documented behavior or local verification, with status stated per the fact table.
- No absolute host path and no host user name anywhere in the runbook.
- Professional, neutral tone per `.claude/rules/tonality.md`; no hyperbole or metaphor.
- No numeric requirement is asserted. This spec states no count of stages, sections, lines, or occurrences as an acceptance criterion, and no numeric derivation record is required. Counts observed on the host in research (for example settings-rule matches and trust tables) are observations and are not carried into the runbook as requirements.
- Risk: a missing exclusion entry lets the residual sweep or the guard rewrite or flag the runbook. Mitigation: the exact path above, a cross-child dependency, and a fan-in re-check.
- Risk: `docs-validation / Documentation Validation` does not read files under `docs/`. It checks only that root `README.md` exists and is non-empty, that `LICENSE` exists, and warns on two other files. It therefore cannot fail on the new file, and a green result is not evidence about the runbook content. The meaningful local checks are the tone policy and the host-path search.
- Markdown files are exempt from the file-size tiers.

## Acceptance Criteria

- [x] The runbook exists at `docs/drm-harness-rename-runbook.md`, is non-empty, and covers the stages preflight, session cutover, GitHub repository rename with `git remote set-url`, local folder rename with `git worktree repair` using explicit paths, Claude Code per-project directory move, and Codex trust entries, each with `Steps`, `Verify`, and `Rollback` sections.
- [x] The runbook contains no absolute host path and no host user name; it uses only the placeholders `<repo-root>`, `<repo-parent>`, `<home>`, `<user>`, `<encoded-old>`, and `<encoded-new>`. Verified by text searches for drive-letter and home-directory patterns and for the host user name, each paired with a positive control, recorded under `evidence/`.
- [x] The runbook contains a fact table for the Claude Code memory path encoding and the Codex equivalent, labeling each fact as verified locally, documented, or unknown, and stating how each verified fact was verified (host directory listing on 2026-11-29 with Claude Code 2.1.332; documentation page names).
- [x] The runbook states as verified that a linked worktree reads `remote.origin.url` from the main checkout and that `extensions.worktreeConfig` is unset on the host, and labels items 9.2, 9.3, 9.4, 9.5, 9.7, and 9.8 as unverified.
- [x] The runbook text, the spec, and the user story pass a read-through against `.claude/rules/tonality.md`.
- [ ] Cross-child dependency, pending integration: the exact path `docs/drm-harness-rename-runbook.md` is present in the permanent exclusion list added by the tool child (#1250) or the residual child. This child does not make that edit; the criterion is checked at fan-in.
- [ ] Pending integration CI (`child_ci: integration_only`): `docs-validation / Documentation Validation` is green on the integration PR. This job does not read files under `docs/`, so the result confirms only that the PR did not remove root `README.md` or `LICENSE`.

## Implementation Strategy

- Implementation scope: add `docs/drm-harness-rename-runbook.md` with the structure: purpose, audience, and placeholder legend; preconditions and ordering table; Stages 0 to 5 each with Steps, Verify, Rollback; fact table; troubleshooting (`TARGET_WORKTREE_NOT_DERIVABLE` naming a stale root, `/mcp` showing `drm-harness` failed, trust prompt, duplicate extension); references.
- New classes/functions/commands: none.
- Dependency changes: none.
- Logging/telemetry additions: none.
- Rollout plan: the owner follows the runbook after the integration PR merges and the release child publishes. Stage order is retained for these reasons: the session cutover depends on merge and publication and is reversible without touching paths; the GitHub rename precedes the folder rename because the redirect keeps old clones working; the memory move follows the folder rename because the project directory name derives from the folder path.

## Definition of Done

- [ ] Acceptance criteria documented and mapped to text checks or integration CI
- [ ] Runbook content matches the acceptance criteria
- [ ] No test code added; documentation only, so no coverage measurement applies
- [ ] Edge cases covered in the runbook: pre-existing `<encoded-new>` directory, stale worktree registrations, unpublished package, duplicate extension
- [ ] Docs updated: the runbook file only; `docs/README.md` is intentionally not edited
- [ ] Telemetry/logging: not applicable
- [ ] Toolchain pass: not applicable beyond the text checks above; no code language is in scope
