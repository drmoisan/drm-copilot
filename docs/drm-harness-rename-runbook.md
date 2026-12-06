# drm-harness Rename Runbook

## Purpose and Audience

This runbook is for the repository owner. It describes the owner-run steps that complete the rename of `drm-copilot` to `drm-harness` after the code rename has merged. The epic cannot automate these steps, because they change state outside the repository: the installed extension, the GitHub repository name, the local clone folder, the Claude Code per-project directory, and the Codex trust entries.

The rename changes these identifiers, which this runbook names on purpose:

- Repository: `drmoisan/drm-copilot` becomes `drmoisan/drm-harness`.
- Extension: `DanMoisan.drm-copilot` becomes `DanMoisan.drm-harness`.
- npm package: `@danmoisan/drm-copilot-mcp` becomes `@danmoisan/drm-harness-mcp`.
- MCP server key and tool prefix: `mcp__drm-copilot__` becomes `mcp__drm-harness__`.
- Extension settings prefix: `drmCopilotExtension` is replaced by the settings keys of the new extension.

Because this file must name the old identifiers, it is listed by its exact path, `docs/drm-harness-rename-runbook.md`, in the permanent exclusion list of the rename tool and guard. The new names take effect only after the integration pull request merges, `DanMoisan.drm-harness` is installed, and sessions restart.

The stages are ordered. Each stage has Steps, Verify, and Rollback sections. Complete the Verify section of a stage before starting the next stage.

## Placeholder Legend

This runbook uses placeholders in place of host-specific values. Substitute the value for your host when you run a command.

| Placeholder | Meaning |
|---|---|
| `<repo-root>` | The absolute path of the main clone folder of the repository. |
| `<repo-parent>` | The absolute path of the folder that contains the clone folder. |
| `<home>` | The home folder of the account that runs Claude Code and Codex. |
| `<user>` | The account name of that user. |
| `<encoded-old>` | The Claude Code project directory name derived from the old clone path. |
| `<encoded-new>` | The Claude Code project directory name derived from the new clone path. |
| `<new-url>` | The new remote URL of the renamed repository. |
| `<name>` | The name of a single linked worktree. |

## Ordering Table

| Stage | Precondition | Reversible by |
|---|---|---|
| Stage 0 - Preflight | Integration pull request merged. | Nothing changes, so no reversal is needed. |
| Stage 1 - Session Cutover | Stage 0 Verify passed. | Reinstall `DanMoisan.drm-copilot` and uninstall `DanMoisan.drm-harness`. |
| Stage 2 - GitHub Repository Rename | Stage 1 Verify passed. | Rename the repository back under repository Settings. |
| Stage 3 - Local Folder Rename | Stage 2 Verify passed and all sessions closed. | Rename the folder back and run `git worktree repair` again. |
| Stage 4 - Claude Code Project Directory Move | Stage 3 Verify passed. | Move the directory back or restore the Stage 0 backup. |
| Stage 5 - Codex Trust Entries | Stage 3 Verify passed. | Restore the Stage 0 backup of `config.toml`. |

## Stage 0 - Preflight

### Stage 0 Steps

1. Confirm that the integration pull request is merged into `main`.
2. Confirm that the new npm package is published: run `npm view @danmoisan/drm-harness-mcp version` and confirm that it prints a version.
3. Confirm that the new Marketplace extension `DanMoisan.drm-harness` is published, following the procedure of the release child of the epic.
4. Confirm that no orchestration is in-flight: no running agent, epic run, or parallel run in any Claude Code or Codex session.
5. Confirm that no linked worktree holds unpushed work: for each linked worktree listed by `git worktree list`, either push its commits or preserve them in another way. A worktree with unpushed commits is called unpushed here.
6. Back up the old Claude Code project directory `<home>/.claude/projects/<encoded-old>/` by copying the whole directory to a folder outside `<home>/.claude/projects/`.
7. Back up `<home>/.codex/config.toml` by copying the file. Keep both backups until Stage 5 Verify passes.

Rationale for the publish gate: the renamed `.mcp.json` runs `npx -y @danmoisan/drm-harness-mcp`. A session started on merged `main` before the package is published cannot start the `drm-harness` server.

### Stage 0 Verify

- `npm view @danmoisan/drm-harness-mcp version` prints a version.
- The Marketplace lists `DanMoisan.drm-harness`.
- `git worktree list` shows no worktree with unpushed commits.
- Both backups exist and are readable.

### Stage 0 Rollback

Stage 0 changes nothing except the two backup copies. To roll back, delete the backup copies if they are no longer needed. If a gate in this stage fails, stop and do not start Stage 1.

## Stage 1 - Session Cutover

### Stage 1 Steps

1. Install `DanMoisan.drm-harness` from the Extensions view of VS Code.
2. Verify the new extension (see Stage 1 Verify) before removing the old one.
3. Uninstall `DanMoisan.drm-copilot` from the Extensions view. Running both extensions at the same time is the failure case.
4. Reload the VS Code window.
5. Restart every Claude Code and Codex session, so that the `drm-harness` MCP server key and the `mcp__drm-harness__*` tool names take effect.
6. Expect one new approval prompt for the renamed project-scoped MCP server. The approval of the old server key is not expected to carry over (see Unverified 9.7).
7. Search the user-level and local Claude Code settings for the string `mcp__drm-copilot__` and replace each match with `mcp__drm-harness__`.
8. After the first launch, open Settings and look for old `drmCopilotExtension.*` keys. The extension child of the epic provides a one-time settings migration; this runbook does not specify that migration, and the contract of the migration belongs to that child.

The `code` command-line options for installing and uninstalling extensions are an optional route. That route is unverified on this host; use the Extensions view as the primary route.

### Stage 1 Verify

- Only `DanMoisan.drm-harness` appears in the Extensions view.
- In a restarted Claude Code session, `/mcp` lists `drm-harness` as connected.
- `codex mcp list` shows `drm-harness`.
- A search of the user-level and local settings finds no `mcp__drm-copilot__` string.

### Stage 1 Rollback

Reinstall `DanMoisan.drm-copilot`, uninstall `DanMoisan.drm-harness`, reload the window, and restart sessions. Restore any settings string that was changed in step 7. The settings are not otherwise touched by this stage.

## Stage 2 - GitHub Repository Rename

### Stage 2 Steps

1. Open the repository on GitHub, then Settings, and change the field Repository Name from `drm-copilot` to `drm-harness`.
2. Note the redirect behavior. Clone, fetch, and push against the old location continue to work through the redirect. Two cases are not redirected: GitHub Pages project-site URLs, and calls to an action hosted by the renamed repository (a `uses:` reference).
3. Do not create a new repository under the old name. A new repository with the old name ends the redirect.
4. In each clone of the repository, run `git remote set-url origin <new-url>` once. A linked worktree reads `remote.origin.url` from the main checkout, so one command per clone is enough (see Verified Facts).
5. Search the owner's other repositories for references to `drmoisan/drm-copilot`, as a `uses:` target in a workflow or as a devcontainer feature, and update each reference (see Unverified 9.4).

### Stage 2 Verify

- `git remote -v` in the clone shows `<new-url>`.
- `git fetch` completes without a redirect warning.
- Owner check, the ruleset: confirm that the repository ruleset and its required status contexts are still present and active after the rename (see Unverified 9.3).
- The search of the other repositories finds no remaining reference, or each reference is recorded for follow-up.

### Stage 2 Rollback

Rename the repository back to `drm-copilot` under repository Settings, then run `git remote set-url origin` with the old URL in each clone. Re-run the Stage 2 Verify checks.

## Stage 3 - Local Folder Rename

### Stage 3 Steps

1. Finish or abandon every in-flight orchestration before the rename. Close all Claude Code and Codex sessions and all VS Code windows for the repository.
2. Rename the clone folder from `drm-copilot` to `drm-harness` inside `<repo-parent>`. The new path is `<repo-parent>/drm-harness`, which is the new `<repo-root>`.
3. From the renamed main folder, run `git worktree repair` with explicit paths: one path for each linked worktree under `<repo-root>/.claude/worktrees/<name>` and one for each sibling worktree. Example: `git worktree repair <repo-root>/.claude/worktrees/<name>`. The explicit-path form is valid whether or not the no-argument form recovers the worktrees (see Unverified 9.2).
4. Run `git worktree list` and confirm that every worktree shows its new path.
5. Run `git worktree prune -n` (the dry run) and read its output. Run a prune without `-n` only after the dry run lists nothing that is still in use.
6. Reinstall the dependencies in the renamed folder with `poetry install`. If that fails, run `npm ci` as a fallback for the Node.js packages.
7. Reopen the VS Code workspace file, that is, the saved workspace file that names the old folder. If such a file is kept outside the repository, edit its folder entry to the new path.

A missed repair shows as `TARGET_WORKTREE_NOT_DERIVABLE` in a hook message that names a stale root.

### Stage 3 Verify

- `git worktree list` shows only new paths and no prunable entry, and `git status` runs in each worktree.
- `git worktree prune -n` lists no worktree that is still in use.
- No hook reports `TARGET_WORKTREE_NOT_DERIVABLE`.

### Stage 3 Rollback

Close all sessions, rename the folder back to `drm-copilot`, and run `git worktree repair` again with the explicit old paths. Reopen the old workspace file.

## Stage 4 - Claude Code Project Directory Move

### Stage 4 Steps

1. Derive the directory names with the documented rule: every character of the absolute path that is not a letter or a digit becomes `-`, and letters keep their case. Apply the rule to the old clone path to obtain `<encoded-old>` and to the new clone path to obtain `<encoded-new>`. Do not hard-code the names for one host.
2. List `<home>/.claude/projects/` and choose the directory that matches `<encoded-old>`, ignoring the case of the drive letter. Listing the directory is safer than composing the name (see Unverified 9.5).
3. Confirm that no session is running, then move the directory with PowerShell: `Move-Item -LiteralPath '<home>/.claude/projects/<encoded-old>' -Destination '<home>/.claude/projects/<encoded-new>'`.
4. Optional: for each worktree directory named `<encoded-old>--claude-worktrees-<name>`, move it to the name that replaces the `<encoded-old>` prefix with `<encoded-new>`.
5. If `<encoded-new>` already exists, do not overwrite it. Merge the two directories by hand, and delete neither side until Stage 4 Verify passes.
6. Do not edit transcripts. Files inside the project directory keep the old working directory (see Unknown rows of the Fact Table).
7. Start Claude Code in the renamed folder. Accept the workspace trust prompt and approve the `drm-harness` project MCP server when prompted.

### Stage 4 Verify

- `claude --resume` in the renamed folder lists the earlier sessions.
- The auto memory of the project is present under `<home>/.claude/projects/<encoded-new>/memory/`.
- `/mcp` shows `drm-harness` as connected.

### Stage 4 Rollback

Move `<encoded-new>` back to `<encoded-old>`, or restore the directory from the Stage 0 backup. Do this with all sessions closed.

## Stage 5 - Codex Trust Entries

### Stage 5 Steps

1. Add a trust entry for `<repo-root>` and for each worktree path that is still in use. Either accept the Codex trust prompt on first launch, or add a table to `<home>/.codex/config.toml` with the same quoting shape as the existing entries: `[projects.'<repo-root>']` with the key `trust_level` set as in the existing entries.
2. Optional: after verification, remove the stale tables for the old paths, which have the form `[projects.'<repo-root>']` with the old path as the key.
3. Codex memories and sessions are not keyed by path, so nothing is moved.
4. Restart the Codex sessions so that `[mcp_servers.drm-harness]` loads.

### Stage 5 Verify

- Codex starts in `<repo-root>` without a trust prompt.
- `codex mcp list` shows `drm-harness`.

### Stage 5 Rollback

Restore the Stage 0 backup of `config.toml`, then restart Codex sessions.

## Fact Table

Each row has one status. A verified row states how it was verified.

| Fact | Status | Basis |
|---|---|---|
| Claude Code transcripts live in one directory per project under `<home>/.claude/projects/`. | Verified locally | Directory listing on the host on 2026-11-29 with Claude Code 2.1.332. |
| The drive letter appears in both upper-case and lower-case forms in the project directory names. | Verified locally | Directory listing on the host on 2026-11-29 with Claude Code 2.1.332. |
| Worktree project directories carry a double hyphen before `claude-worktrees`. | Verified locally | Directory listing on the host on 2026-11-29 with Claude Code 2.1.332. |
| Codex trust entries are `[projects.'<repo-root>']` style tables, keyed by absolute path, in `<home>/.codex/config.toml`. | Verified locally | Reading the file on the host on 2026-11-29 (Claude Code 2.1.332 host). |
| Codex sessions use a date-keyed directory layout. | Verified locally | Directory listing on the host on 2026-11-29 with Claude Code 2.1.332. |
| Session entries embed the working directory. | Verified locally | Reading a session file on the host on 2026-11-29 with Claude Code 2.1.332. |
| Every non-alphanumeric character of the path becomes `-` in the project directory name. | Documented | Claude Code documentation page `sessions`. |
| Names longer than 200 characters are truncated and end in a hash suffix. | Documented | Claude Code documentation page `sessions`. |
| Auto memory lives in a `memory/` folder inside the project directory under `<home>/.claude/projects/` and is derived from the git repository. | Documented | Claude Code documentation page `memory`. |
| Resume has a fallback for a deleted worktree. | Documented | Claude Code documentation page `worktrees`. |
| `CLAUDE_CODE_PROJECT_DIR_NAME` and `autoMemoryDirectory` control the directory names. | Documented | Claude Code documentation pages `sessions` and `memory`. |
| Project MCP servers need approval. | Documented | Claude Code documentation page `mcp`. |
| Codex `trust_level` marks a project as trusted. | Documented | Codex configuration reference. |
| Global Codex memories live under `$CODEX_HOME`. | Documented | Codex Memories page. |
| Whether Claude Code rewrites paths stored inside session files after a move. | Unknown | Assume it does not; leave transcripts unedited. |
| Which processes hold project files open. | Unknown | Close all sessions before any move. |
| How Codex normalizes and matches project paths. | Unknown | Add an entry for each path in use. |
| Whether Codex rollout files record the working directory. | Unknown | Do not rely on it; add the trust entries. |

## Verified Facts

These facts were confirmed on the host on 2026-11-29 with Claude Code 2.1.332.

- A linked worktree reads `remote.origin.url` from the `.git/config` of the main checkout, and `extensions.worktreeConfig` is unset on this host. One `git remote set-url origin <new-url>` per clone is sufficient, and no per-worktree remote step is needed.
- `codex mcp list` exists on the installed Codex. It is the command used to verify the `drm-harness` server in Stage 1 and Stage 5.

## Unverified Items

The items below are not verified. Each states the safe action to take.

Unverified 9.2: whether `git worktree repair` with no arguments recovers linked worktrees under `<repo-root>/.claude/worktrees/`. Safe action: use the explicit-path form in Stage 3, which is valid either way.

Unverified 9.3: whether the repository ruleset and its required status contexts persist across the rename. Safe action: check them as an owner in the Stage 2 Verify section.

Unverified 9.4: whether any other repository of the owner references `drmoisan/drm-copilot`. Safe action: run the search in Stage 2 step 5.

Unverified 9.5: which repository path Claude Code encodes when it starts from a linked worktree. Safe action: list `<home>/.claude/projects/` instead of composing the name.

Unverified 9.7: whether the `.mcp.json` approval persists across a key rename. Safe action: expect a new approval prompt and approve it.

Unverified 9.8: the publish order of the new npm package relative to Stage 1. Safe action: treat publication as the Stage 0 gate, following the procedure of the release child of the epic.

## Troubleshooting

### Duplicate Extension

Symptom: both `DanMoisan.drm-copilot` and `DanMoisan.drm-harness` are installed and commands or tools appear twice. Action: uninstall `DanMoisan.drm-copilot`, reload the window, and restart sessions.

### Unpublished Package

Symptom: `/mcp` shows `drm-harness` as failed, or `npx` cannot resolve `@danmoisan/drm-harness-mcp`. Action: run `npm view @danmoisan/drm-harness-mcp version`. If it prints nothing, return to Stage 0 and wait for the release child to publish the package.

### Stale Worktree Registration

Symptom: a hook reports `TARGET_WORKTREE_NOT_DERIVABLE` and names a stale root. Action: run `git worktree list`, then `git worktree repair` with the explicit path of each affected worktree, then `git worktree prune -n` before any prune.

### Existing Encoded-New Directory

Symptom: `Move-Item` reports that `<encoded-new>` exists, because Claude Code was started in the renamed folder before the move. Action: merge the two directories by hand and delete neither side until `claude --resume` lists the earlier sessions.

### MCP Server Failed

Symptom: `/mcp` shows `drm-harness` as failed. Action: check the package publication (see Unpublished Package), check that the server was approved, and restart the session.

### Trust Prompt

Symptom: Claude Code or Codex asks for trust in the renamed folder. Action: this is expected after the folder rename. Accept the prompt for `<repo-root>` and for each worktree in use.

## References

- Claude Code documentation pages `sessions`, `memory`, `worktrees`, and `mcp`.
- Codex configuration reference and the Codex Memories page.
- GitHub documentation page "Renaming a repository".
- Git documentation page `git-worktree`.
- VS Code MCP extension guide.
