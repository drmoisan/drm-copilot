# Research: drm-harness rename runbook (Issue #1255, epic #1249)

- Timestamp note: the filename stamp could not be read from the host clock because the researcher has no shell tool. It is set to a value after the plan stamp (`plan.2026-11-28T21-24` America/New_York = 2026-11-29T02-24 UTC). The orchestrator may rename the file to the clock reading; nothing inside the file depends on it.
- Placeholders used throughout: `<repo-root>`, `<repo-parent>`, `<home>`, `<user>`, `<encoded-old>`, `<encoded-new>`. No absolute host path is recorded.

## 1. Current State

### 1.1 How the extension and the repository register the MCP server today

Two independent registrations exist. They produce different tool-name surfaces.

| Registration | Where | Identifier | Consumer |
| --- | --- | --- | --- |
| VS Code MCP provider | `extensions/drm-copilot/package.json` `contributes.mcpServerDefinitionProviders[0]` (`id: drmCopilotMcpProvider`, label `drm-copilot Repo Automation`); `extensions/drm-copilot/src/mcp-provider.ts` calls `vscode.lm.registerMcpServerDefinitionProvider("drmCopilotMcpProvider", ...)` and returns a `McpStdioServerDefinition` labelled `drmCopilotExtension` running `node out/mcp-server.js` from the installed extension folder | provider id and label | VS Code (Copilot Chat); verified by reading both files |
| Project MCP file for Claude Code | `<repo-root>/.mcp.json`, server key `drm-copilot`, `npx -y @danmoisan/drm-copilot-mcp` | server key `drm-copilot`, giving tool names `mcp__drm-copilot__*` | Claude Code; verified by reading the file |
| Codex MCP table | `<repo-root>/.codex/config.toml`, `[mcp_servers.drm-copilot]` with `args = ["-y", "@danmoisan/drm-copilot-mcp@<pinned version>"]` and 16 `[mcp_servers.drm-copilot.tools.<tool>]` approval tables | server key `drm-copilot` | Codex; verified by reading the file |

Consequences for the cutover (verified from the files above):

- Claude Code and Codex do not get their `mcp__drm-harness__*` tools from the VS Code extension. They get them from the project files `.mcp.json` and `.codex/config.toml`, which launch the npm package through `npx`. The extension install is therefore necessary for VS Code Copilot and the extension commands, but it does not by itself change the Claude Code or Codex tool names.
- `.claude/settings.json` contains 13 lines that match `mcp__drm-copilot__` (permission rules and hook matchers; verified by count). These change through the harness child, not through the runbook, but the cutover is not complete until the restarted session loads the regenerated file.
- Ordering dependency the runbook must state: the renamed `.mcp.json` runs `npx -y @danmoisan/drm-harness-mcp`. Planner decision P5 publishes the new npm package after the integration PR merges. Until that publish succeeds, a Claude Code or Codex session started on the merged `main` cannot start the `drm-harness` server. The runbook's first stage therefore starts with a gate: confirm the new package and the new Marketplace extension are published (owner: release child's procedure) before restarting sessions. This is flagged for the orchestrator to carry into the release child's hand-off and the spec.
- Claude Code project-scoped servers need approval in interactive sessions (documented: "Claude Code prompts for approval in interactive sessions before using project-scoped servers from `.mcp.json` files"; reset with `claude mcp reset-project-choices`). A renamed key is a new server, so the owner should expect one approval prompt after the restart. Whether Claude Code carries an earlier approval across a key rename is unverified; the documented behavior implies it does not.

### 1.2 What the user checks after restart

- Claude Code: `/mcp` lists connected servers with a tool count per server (documented, `code.claude.com/docs/en/mcp`). Expected: `drm-harness` listed as connected with a non-zero tool count; `drm-copilot` absent. `claude mcp list` shows the same statuses from a shell (documented).
- Claude Code tool names: documented examples show the form `mcp__<server>__<tool>`; the key `drm-harness` therefore gives `mcp__drm-harness__<tool>` (the doc fetch did not state the general rule in the part read; treated as documented-by-example, and consistent with the current `drm-copilot` key giving `mcp__drm-copilot__*` on this repository).
- Codex: the Codex MCP listing command was not verified from documentation in this research (the config reference page was only partly readable). The runbook should say to confirm the server in the Codex session's MCP or tools listing and mark the exact command as owner-confirmed. Unverified.
- VS Code: **MCP: List Servers** is documented (`code.visualstudio.com/api/extension-guides/ai/mcp`) with **Show Output**. Expected: the provider label from the renamed extension. The renamed label text is owned by the extension child; the runbook should not hard-code it.

### 1.3 Extension replacement mechanics

- Extension identity is `<publisher>.<name>`: current `package.json` has `"name": "drm-copilot"` and `"publisher": "DanMoisan"`, so `DanMoisan.drm-copilot` becomes `DanMoisan.drm-harness` (a separate Marketplace listing, decision D2). The two can be installed at the same time because they are different extension ids. Running both is the failure case: two extensions would each register an MCP provider and each would contribute commands. The runbook order is install new, verify, then uninstall old, then reload the window.
- `extensions/drm-copilot/PUBLISHING.md` line 86 only says to verify that "the extension loads, commands appear, and the MCP provider registers". It has no uninstall guidance. The runbook supplies it (`code --uninstall-extension DanMoisan.drm-copilot` and `code --install-extension DanMoisan.drm-harness` are standard VS Code CLI options; not verified in this research against current VS Code documentation, so list the Extensions view as the primary route and the CLI as optional).
- Settings keys `drmCopilotExtension.*` become `drmHarnessExtension.*` (mapping table). The extension child owns a one-time settings migration (epic wave 1). The runbook should tell the owner to check Settings for the old keys after the first launch and to treat the migration's behavior as the extension child's contract (cross-reference only; not specified here).

## 2. GitHub Repository Rename (owner action, D3)

Source: GitHub Docs, "Renaming a repository" (fetched).

- Who: organization owner or anyone with admin permission on the repository.
- Path: repository main page, Settings (under the repository name; use the More menu if it is not visible), field "Repository Name", then Rename.
- Redirects (documented): most existing data is redirected to the new name, including issues, wikis, stars, followers; the exception is project-site URLs (GitHub Pages). "All `git clone`, `git fetch`, or `git push` operations targeting the previous location will continue to function as if made on the new location."
- Not redirected (documented): GitHub Pages project site URLs; calls to an action hosted by the renamed repository ("GitHub will not redirect calls to an action hosted by a renamed repository"). This repository is the source of reusable workflows (`.github/workflows/_*.yml`, called within the repository) and a devcontainer feature reference `drmoisan/drm-copilot` appears in `.devcontainer/codespaces/devcontainer.json` (verified by search). Whether any destination repository references `drmoisan/drm-copilot` as `uses:` is unknown from this repository; the runbook should include a search step for the owner (search the owner's other repositories for `drmoisan/drm-copilot`). Unverified for destinations.
- Reuse warning (documented): do not create a new repository with the old name; doing so stops the redirects.
- Local clones (documented recommendation): GitHub "strongly recommends" `git remote set-url origin NEW_URL`.
- Worktrees: a linked worktree shares the repository's `config` file, so the remote URL is stored once per clone, not once per worktree. Therefore one `git remote set-url origin <new-url>` per clone suffices and no per-worktree step is needed. This is standard git behavior but this researcher cannot run git or read git documentation for it in this session; **orchestrator to confirm**: in one worktree run `git remote get-url origin` after changing it from the main checkout, and expect the new URL. (Exception: the optional `extensions.worktreeConfig` setting gives per-worktree config; whether this host enables it is unknown, and `remote.origin.url` is not stored per-worktree by default.)
- Items outside the clone that name the old URL and are not changed by the rename: the extension's `package.json` `repository`, `bugs`, `homepage` URLs (extension child), badges and links in `README.md` (residual child), GitHub Actions secrets and rulesets (kept by GitHub on rename; the repository ruleset id 15241672 and the required status context names are described in the execution-environment brief; verifying that the ruleset and required contexts survive the rename is unverified and belongs in the runbook's verification list), Codespaces, and any local tool that stores `owner/repo` (for example `gh` aliases). Marketplace and npm listings point at repository URLs in their metadata; they update at the next publish.
- Verification: `git remote -v` shows the new URL; `git ls-remote origin` (or `git fetch`) succeeds; `gh repo view` shows the new name; opening the old web URL redirects; a push of a trivial branch succeeds. The orchestrator must run or confirm these because the researcher cannot run git or gh.
- Rollback: rename the repository back under Settings; the redirect for the older name is replaced by the restored name. The `set-url` change is reversed with `git remote set-url origin <old-url>`. Do not create any new repository under either name while rolling back.

## 3. Local Folder Rename

Source: git documentation for `git worktree` (fetched, `git-scm.com/docs/git-worktree`).

- Documented `repair` semantics: "Repair worktree administrative files, if possible, if they have become corrupted or outdated due to external factors." If the main worktree is moved, "linked worktrees will be unable to locate it. Running `repair` in the main worktree will reestablish the connection from linked worktrees back to the main worktree." If linked worktrees were also moved manually, running `repair` in the main worktree "and specifying the new path of each linked worktree will reestablish all connections in both directions." Paths are optional arguments. `git worktree move` cannot move the main worktree ("the main worktree or linked worktrees containing submodules cannot be moved with this command").
- Documented `prune`: removes administrative information for worktrees "whose working trees are missing"; `-n/--dry-run` reports without removing. `git worktree list` marks such entries `prunable`, with a verbose reason such as "gitdir file points to non-existent location".
- Worktrees under `<repo-root>/.claude/worktrees/` live inside the folder being renamed, so a rename of the main folder moves them together. Their `.git` files hold an absolute `gitdir:` path to `<old-repo-root>/.git/worktrees/<name>`, and the main repository's `.git/worktrees/<name>/gitdir` files hold absolute paths to each worktree. Both directions are stale after the rename, so run `git worktree repair` from the renamed main folder; because the relative layout under `.claude/worktrees/` is preserved but the absolute prefix changed, pass the new paths explicitly (the documented form), or run `git worktree repair` with no arguments and then check `git worktree list`. Whether no-argument repair recovers linked worktrees whose location changed implicitly is not established by the documentation read ("specifying the new path of each linked worktree" is the documented case); the runbook must therefore give the explicit-path form for the `.claude/worktrees/*` entries and for each sibling worktree.
- Sibling worktrees (outside `<repo-root>`, for example `<repo-parent>/<name>`): they do not move with the main folder. They must be repaired by running `git worktree repair` in the renamed main worktree (the main-worktree-moved case), which re-points them back. Their own folder names do not need to change.
- Harness behavior with stale registrations (verified from `.claude/skills/execution-environment/SKILL.md`, section `## Hook Execution Context`, item "Agent target resolution (#1163)"): `Resolve-AgentTargetWorktree` removes `prunable` registrations from the worktree list through `ConvertTo-AgentTargetLiveWorktreeListText`, so a registration left behind by a host move never matches a branch, an issue, or an enclosing root. A branch registered only at a prunable root returns `TARGET_WORKTREE_NOT_DERIVABLE` with a detail naming the stale root and the remedy `git worktree repair`; the hooks never run it. The runbook therefore requires the repair before any agent session, and states the symptom (`TARGET_WORKTREE_NOT_DERIVABLE` naming a stale root) as the sign that repair was missed. The "Restored-host note" referenced by the delegation exists in `.claude/rules/orchestrator-state.md` (heading text found at one very long line; full wording not extracted here, so the runbook should cite the note by name only).
- Also affected by the old folder name: checkpoints recording `worktree_path` values in `artifacts/orchestration/*.json` (gitignored; stale absolute paths). Treat as: finish or abandon in-flight orchestrations before the rename; recorded-path fallback matches a rooted path that names no live registration through the record's `branch_name` (verified in the same brief, "Recorded-path branch fallback"), so such records resolve by branch after repair. State this as a pointer, not a procedure.
- Files that embed the folder name (search results, to be cited only so the owner knows what is not handled by moving the folder):
  - `.vscode/settings.json` lines 44 and 53: a terminal profile named `PowerShell 7 (drm-copilot)` (a label, not a path); `.vscode/launch.json` and `.vscode/tasks.json` use `extensions/drm-copilot` (the in-repo extension folder, renamed by the extension child). None embeds the repository folder's own name as a path.
  - No `*.code-workspace` file exists in the tree (glob returned none). A workspace file the owner keeps outside the repository, and VS Code's recent-folders list, hold absolute paths and need a manual reopen of the renamed folder.
  - `.devcontainer/`: mount targets `/workspaces/drm-copilot`, volume names such as `drm-copilot-workspace`, the container name `drm-copilot-dev`, and the Codespaces feature reference `drmoisan/drm-copilot` (`.devcontainer/codespaces/Dockerfile` `WORKDIR`, `devcontainer.json`, README and troubleshooting text). These are in the residual child's scope. For the owner the consequence is that renamed devcontainer volumes and container names are created fresh; the old volume `drm-copilot-workspace` was already declared unused in `.devcontainer/TROUBLESHOOTING.md` line 193, and a stale container or volume under the old name can be removed with Docker after confirming nothing needs it (not verified on this host).
  - Python virtual environment: `.venv` in the repository holds absolute paths (shebangs and editable-install records). After the folder move, run the repository's Poetry install again (`poetry install`), and in agent worktrees `env -u VIRTUAL_ENV poetry install` per `## Worktree Python Environment` of the execution-environment brief. `node_modules` is relocatable in general; a reinstall (`npm ci`) is a safe fallback if tools fail. Whether the existing `.venv` stops working after a move was not tested here; marked unverified, with reinstall as the safe action.
  - Per-clone Claude Code state inside the repository: `.claude/settings.local.json` (gitignored) moves with the folder, but permission rules inside it that name the old tool names are stale (see section 4.5).
- Verification: `git worktree list` shows every worktree at its new path and none marked `prunable`; `git status` succeeds in the main folder and in one `.claude/worktrees/*` and one sibling worktree; `git worktree list --porcelain` has no `prunable` lines.
- Rollback: rename the folder back, then `git worktree repair` from the main folder. If repair was run with new paths, run it again with the old paths. `git worktree prune -n` first (dry run) before any non-dry `prune`, because `prune` deletes administrative entries of worktrees whose directory is missing.

## 4. Claude Code Per-Project State

### 4.1 Facts and evidence

| Fact | Status | Evidence |
| --- | --- | --- |
| Transcripts are stored at `~/.claude/projects/<project>/<session-id>.jsonl` | Verified locally and documented | Directory listing on the host (orchestrator, 2026-11-29); `code.claude.com/docs/en/sessions`, "Where transcripts are stored" |
| `<project>` is the working-directory path "with non-alphanumeric characters replaced by `-`" | Documented; consistent with local listing | Same page. This confirms `:`, `\`, `/`, `.` and also states that underscore and space become `-` (the orchestrator's open question) |
| If the converted name exceeds 200 characters it is truncated to 200 and a hash of the full path is appended | Documented | Same page. Not a risk for the paths of this repository but means the rule "derive, do not hand-compose" is the safe instruction |
| Drive-letter case appears in both forms in the listing | Verified locally by the orchestrator | Windows file system is case-insensitive; the derivation uses whatever case Claude Code was started with |
| Auto memory lives at `~/.claude/projects/<project>/memory/` and `<project>` "is derived from the git repository, so all worktrees and subdirectories within the same repo share one auto memory directory" | Documented (`code.claude.com/docs/en/memory`, "Storage location") | Consistent with the orchestrator's observation that agent-isolated worktrees had no project directory of their own. The page does not say which path of the repository (main checkout root vs `.git` directory) is encoded; for a non-worktree clone it is the clone root. Unverified for which path wins when started from a linked worktree |
| Sessions are stored per working directory; a session moved into a worktree is recorded under the worktree's directory ("the transcript follows") | Documented (`worktrees` page, "Transcript location") | Worktree sessions started with `--worktree` may therefore have their own `...--claude-worktrees-<name>` directories, matching the orchestrator's listing |
| Session `.jsonl` entries embed the working directory | Verified locally (count of `"cwd":` in one session file is 797, in this host's current session) | The entry format is documented as internal and subject to change, so the runbook must not instruct hand-editing of transcripts |
| Resume of a session whose worktree directory no longer exists falls back to the launch directory | Documented (`worktrees` page, "Deleted worktree") | Gives a recovery route for sessions of removed worktrees; `claude --resume <session-id>` finds an ID in "every other project on this machine" if exactly one other project holds it (`sessions` page) |
| `CLAUDE_CODE_PROJECT_DIR_NAME` (with `CLAUDE_CONFIG_DIR`) pins the `<project>` name, v2.1.234 or later | Documented | Not recommended for the runbook as the primary route: it needs `CLAUDE_CONFIG_DIR`, changes every launch, and the documented name rule is 1-64 characters of letters, digits, hyphen, underscore |
| `autoMemoryDirectory` in `settings.json` moves auto memory to a custom location | Documented | Possible alternative route; not needed because moving the directory is simpler. Not verified whether the repository sets it (not found in the files searched) |
| `~/.claude.json` holds a per-project record keyed by absolute path (trust-dialog acceptance, MCP approval state) | Partly verified locally: `hasTrustDialogAccepted` occurs 88 times and 88 top-level indented path-keyed objects exist (counts only; no values read). Key shape (forward-slash drive paths) not confirmed | Effect of a folder rename: the renamed folder is a new project and Claude Code asks for workspace trust again, and project-scoped MCP approvals are asked again. Documented elsewhere: "Interactive runs require workspace trust: if you haven't run Claude in the directory before ... run `claude` once there to accept the trust dialog" (worktrees page) |
| Whether Claude Code rewrites paths stored inside session files after a move | Unknown; no documentation found. Assume it does not | The runbook instructs "resume from the new folder; do not edit transcripts" |
| Which Claude Code processes hold files in the project directory open | Unknown | The runbook requires closing all Claude Code sessions and the VS Code window before the move |

### 4.2 Deriving the directory names (no host-specific values)

Rule for the runbook (documented rule, applied by the owner on their own paths):

1. Take the absolute path of the repository root as Claude Code sees it (Windows form with the drive letter, for example `<drive>:\...`).
2. Replace every character that is not a letter or digit with `-`. Letters keep their case.
3. Result is `<encoded>`. For old and new: `<encoded-old>` from `<repo-parent>\drm-copilot`, `<encoded-new>` from `<repo-parent>\drm-harness`.

Example shape for a path `C:\Users\<user>\repos\drm-copilot`: `C--Users-<user>-repos-drm-copilot`; the new name is `C--Users-<user>-repos-drm-harness`. Do not rely on this shape alone: list `<home>/.claude/projects/` and pick the directory whose name matches the derived value, ignoring drive-letter case. Because the rename keeps the repository's parent path, only the trailing segment `drm-copilot` becomes `drm-harness`.

Worktree directories under `.claude\worktrees\<name>` encode as `<encoded-old>--claude-worktrees-<name>` (the documented rule turns both `\` and `.` into `-`, giving the double hyphen seen in the listing). Each such directory, when present, is renamed by replacing the `<encoded-old>` prefix with `<encoded-new>`. Because worktrees are short-lived and removable, the simplest route is to leave stale ones in place; they age out under the documented 30-day retention default (`cleanupPeriodDays`) and can be removed with `claude purge` (documented under "Delete session data"; scope of `claude purge` was not read, so use it only after reading its help). Moving them preserves the ability to resume their sessions.

### 4.3 Procedure (for the runbook)

1. Quit every Claude Code session and VS Code window that has the repository open. Confirm no `claude` process remains (owner action; do not kill processes by image name).
2. Rename the repository folder (section 3).
3. In `<home>/.claude/projects/`, rename the directory `<encoded-old>` to `<encoded-new>` with PowerShell `Move-Item` (an agent session's Bash tool cannot rename directories; the owner runs this in their own shell).
4. Do the same for each `<encoded-old>--claude-worktrees-<name>` directory the owner wants to keep resumable.
5. If `<encoded-new>` already exists because Claude Code was launched in the renamed folder before the move, do not overwrite it: move the session files and `<session-id>/` folders individually, and merge `memory/` by hand (keep both `MEMORY.md` indexes; combine their one-line entries; keep the memory files with unique names, resolve name clashes by opening both). Never delete either side until the merge is verified.
6. Start Claude Code from the renamed folder; accept the workspace trust prompt; approve the `drm-harness` project MCP server.
7. Optional: remove the stale per-project record of the old path from `<home>/.claude.json` only by Claude Code's own UI where possible; hand-editing that file is discouraged (unverified how it reacts) and the old record is harmless.

### 4.4 Verification and rollback

- Verify: start Claude Code in the renamed folder; `claude --resume` (the session picker) lists the earlier sessions; the memory index loads at session start (the session reports memory entries; `/memory` is the documented command to inspect memory files; not fetched in this research, so name it as owner-confirmed); `ls <home>/.claude/projects/<encoded-new>/memory/MEMORY.md` exists and `<encoded-old>` no longer exists.
- Rollback: quit Claude Code; rename `<encoded-new>` back to `<encoded-old>` and the folder back (section 3). If new sessions were created at the new path in the meantime, they sit in `<encoded-new>` and must be moved back file by file (the same merge rule), or left in place.
- Backup before the move (cheap and revertible): copy `<home>/.claude/projects/<encoded-old>/` to a folder outside `<home>/.claude/` and keep it until the verification passes.

### 4.5 Stale permissions and approvals after the key rename

`mcp__drm-copilot__*` permission rules in user-level or local settings (`<home>/.claude/settings.json`, `.claude/settings.local.json`) are not changed by the repository sweep, because they live outside tracked files. After the key rename, those rules no longer match any tool, so the first call to each `mcp__drm-harness__*` tool prompts. The runbook should tell the owner to search their user and local settings for `mcp__drm-copilot__` and replace with `mcp__drm-harness__` (owner edit of their own permissions; no agent may do this). The tracked `.claude/settings.json` is regenerated by the harness child. Documented guidance: permission rules, subagent `tools` fields, and hook matchers need the full tool name (MCP page). Whether the extension's push-down conversion (push-down child) also edits destination settings is that child's scope.

## 5. Codex

| Fact | Status | Evidence |
| --- | --- | --- |
| `~/.codex/config.toml` holds `[projects.'<absolute path>']` tables with `trust_level = "trusted"` | Verified locally and documented (`projects.<path>.trust_level`, values trusted or untrusted) | 45 `[projects.` tables on this host (count only); the extension writes this form in `extensions/drm-copilot/src/codex-worktree-session.ts` (`[projects.'<path>']` plus `trust_level = "trusted"`, lines 57-68) |
| An untrusted project skips project-scoped `.codex/` layers (config, hooks, rules) | Documented | Config reference. Consequence: after the folder rename, the new path has no trust entry, so `<repo-root>/.codex/config.toml` (the MCP table, hooks) is ignored until trusted |
| How project paths are normalized or matched | Unknown; documentation uses only `<path>` | The runbook says: add a new entry for `<repo-root>` exactly as Codex writes it, by accepting Codex's trust prompt on first launch, or by adding the table with the same quoting shape as the existing entries |
| Memories are global under `$CODEX_HOME` (`memories_v2/` for fresh profiles or `memories/` if it already exists), no per-project keying described | Documented (Codex Memories page); `<home>/.codex/memories/` existence reported by the orchestrator | Nothing to move |
| Sessions are stored under `~/.codex/sessions/YYYY/MM/DD/rollout-<timestamp>-<id>.jsonl.zst` | Verified locally (listing) | Date-keyed, not path-keyed; no move needed. Whether the rollout files record the cwd and whether resume depends on it is unknown (documentation page for state locations returned 404) |
| MCP server key `drm-copilot` in `<repo-root>/.codex/config.toml` | Verified | Renamed by the harness child; Codex needs a restart to load the new key. The MCP tool approval tables carry the key in their names |

Runbook actions for Codex: (1) trust the renamed folder path (and each existing worktree path the owner still uses; the extension's New Codex Worktree Session command adds trust for worktrees it creates); (2) optionally remove the stale `[projects.'<old path>']` tables, one per old path, after the rename is verified (stale entries are harmless but accumulate; the 45 existing tables suggest worktree paths accumulate); (3) restart Codex sessions so `[mcp_servers.drm-harness]` loads; (4) verify that the server and its tools are listed in the Codex session (command unverified). Rollback: restore the old `[projects.'<old path>']` entries if removed; keep a copy of `config.toml` before editing.

## 6. Stage Order and Gates

| Stage | Content | Precondition | Verification | Rollback |
| --- | --- | --- | --- | --- |
| 0. Preflight | Confirm integration PR merged; confirm the new extension and npm package are published (release child's procedure); no in-flight orchestration or open worktrees with unpushed work; back up `<home>/.claude/projects/<encoded-old>/` and `<home>/.codex/config.toml` | Merge; publish | `git status` clean in each worktree; `npm view @danmoisan/drm-harness-mcp version` returns a version; Marketplace page for `DanMoisan.drm-harness` exists | None needed (read-only) |
| 1. Session cutover | Install `DanMoisan.drm-harness`, verify it, uninstall `DanMoisan.drm-copilot`, reload window; restart Claude Code and Codex sessions from a fresh checkout of `main` | Stage 0 | Extension list shows only the new id; VS Code MCP: List Servers shows the renamed provider; Claude Code `/mcp` shows `drm-harness` connected with tools, no `drm-copilot`; Codex lists `drm-harness` | Reinstall `DanMoisan.drm-copilot` (Marketplace listing is deprecated, not removed, per D2); old sessions on a pre-merge checkout continue to use `mcp__drm-copilot__*` |
| 2. GitHub rename | Settings, rename, then `git remote set-url origin` per clone | Stage 1 verified; no open work depending on the old URL | `git remote -v`, `git ls-remote origin`, `gh repo view`, ruleset and required checks still listed; web redirect works | Rename back; `set-url` back |
| 3. Local folder rename | Close all sessions and windows; rename; `git worktree repair` with paths; reinstall dependencies if needed | Stage 2 | `git worktree list` has no `prunable`; `git status` works in main, a `.claude/worktrees/*` and a sibling worktree | Rename back, repair again |
| 4. Claude Code state move | Move `<encoded-old>` to `<encoded-new>` (and worktree directories); first launch in the renamed folder: trust and MCP approval | Stage 3 | Sessions listed by `claude --resume`; memory index present at the new path | Move back; restore from backup |
| 5. Codex state | Trust the new path, optionally remove stale tables | Stage 3 | Codex loads project `.codex/` config (server `drm-harness` present) | Restore `config.toml` backup |

Reason for ordering: the session cutover is first because it is the only stage that depends on the merge and publication and it is reversible without touching paths; the GitHub rename precedes the folder rename because the remote redirect keeps old clones working, which makes stage 2 safe to pause; the memory move follows the folder rename because the project directory name derives from the folder path. The orchestrator's task statement lists them in this order; it is retained.

## 7. Runbook Location and Docs Checks

### 7.1 Layout facts (verified)

- `docs/` holds only `docs/README.md` (glob). It states: "This folder holds production documentation only. Development records ... live under `.dev/`."
- No `docs/documentation-estate/docs-profile.json` exists (search of `docs/` for `docs-profile` and `documentation-estate` found nothing), so the docs-estate legs and docs-complete gate of the execution-environment brief do not apply.
- The `.vscode` search found no workspace-folder name dependency; `docs/` is not touched by other children except the residual child's sweep, which is why the exclusion must be explicit.

### 7.2 Candidates

| Option | Path | Assessment |
| --- | --- | --- |
| A | `docs/drm-harness-rename-runbook.md` | Flat, one file, matches the existing flat `docs/` layout, no new directory, short exact entry for an exclusion list. Names the product (`drm-harness`), consistent with the epic naming. |
| B | `docs/operations/drm-harness-rename-runbook.md` | Introduces a new subfolder for a single document; more structure than the current layout supports and a directory entry for the guard to reason about. |
| C | `docs/runbooks/rename-drm-copilot-to-drm-harness.md` | The file name contains the old name, which creates a path that matches the guard's pattern if exclusion handling by path content differs from handling by path name. |

Recommendation: **option A, `docs/drm-harness-rename-runbook.md`**. Reasons: the lowest structural change to a documentation folder that currently has one file; the path contains only the new name, so the rename tool's path-rename pass has nothing to rename and the guard's path scan has nothing to match; one exact path string serves the exclusion list. Rejected alternatives: B and C (summarized in the table).

Exclusion-list contract for the spec (decision P2): the permanent exclusion entry is the exact repository-relative path `docs/drm-harness-rename-runbook.md`, to be added by the tool child's table (preferred, because the tool child owns the mapping table and the exclusion list) or by the residual child. The spec states the path; neither this child nor the runbook edits the tool or guard. The runbook intentionally contains the strings `drm-copilot`, `DanMoisan.drm-copilot`, `@danmoisan/drm-copilot-mcp`, `mcp__drm-copilot__`, `drmoisan/drm-copilot`, `drmCopilotExtension`; the exclusion must therefore be by path, not by pattern.

Optional link: a single line in `docs/README.md` pointing to the runbook. `docs/README.md` currently has no `drm-copilot` text, so adding a link does not need an exclusion for that file. This is recommended but optional; keeping the spec to one new file avoids a second edit and a second parity check. Autonomous-mode decision: do not edit `docs/README.md`.

### 7.3 What "the repository's docs checks" are for a Markdown file

Verified by reading `.github/workflows/_docs-validation.yml` and the execution-environment brief (`## Evidence and Documentation Rules`):

- `docs-validation / Documentation Validation` checks only that root `README.md` exists and is non-empty, that `LICENSE` exists, and warns when `.github/copilot-instructions.md` or `docs/code-change.instructions.md` is missing. It reads no Markdown file under `docs/`. There is no Markdown lint, link check, or spell check in CI.
- File-size gates exempt Markdown files (`general-code-change` file-size rule: "Markdown documentation files" are an exception).
- No docs-estate profile exists, so no docs-complete gate.
- Change-scope: `config/ci-docs-only-paths.json` allowlists `docs/features/...` and `docs/research/...` (and `.dev` forms), not other `docs/` paths (execution-environment brief, "Change-scope decision"). A new `docs/drm-harness-rename-runbook.md` is outside the allowlist, but since it is a child of an epic running with `child_ci: integration_only` and the integration PR touches code anyway, it causes a full run only through the integration PR, which is already a full run. No separate action.
- The spec's acceptance criterion "Markdown passes the repository's docs checks" is therefore satisfied by: file exists at the stated path, non-empty, and `Documentation Validation` is green on the integration PR (that job is unaffected by the new file). The meaningful quality checks are review-based: tone policy (`.claude/rules/tonality.md`), and a text search for absolute host paths and user names, which the plan can express as grep checks on the one file (see section 8).

## 8. Spec and Plan Implications (design for the author)

Document structure (one file, `docs/drm-harness-rename-runbook.md`):

1. Purpose, audience, and placeholder legend (`<repo-root>`, `<repo-parent>`, `<home>`, `<user>`, `<encoded-old>`, `<encoded-new>`).
2. Preconditions (stage 0) and an ordering summary table.
3. Stage 1 to Stage 5, each with Steps, Verify, Rollback (matching section 6).
4. Fact table: verified locally / documented / unknown, copied from sections 4.1 and 5, so the owner sees which statements are firm.
5. Troubleshooting: `TARGET_WORKTREE_NOT_DERIVABLE` naming a stale root (run `git worktree repair`); `/mcp` shows `drm-harness` failed (the npm package is not published or `npx` cannot fetch); trust prompt; duplicate extension.
6. References: the GitHub, git, Claude Code, Codex and VS Code documentation pages used.

Acceptance-criteria mapping:

| AC (issue draft) | Verification expressible in a plan |
| --- | --- |
| Covers repository rename, remote updates, folder rename with worktree repair, memory move, session cutover, each with verification | Grep the file for the five stage headings and, per stage, headings `Verify` and `Rollback`; count not asserted as a spec number |
| No absolute host path | Grep the file for a Windows drive pattern, a leading `/home/`, `/Users/`, `C:\` and the `<user>` literal of this host; expect no match. The author must avoid example paths that contain a real user name (use `<user>` only) |
| Listed in the exclusion list | Cross-child contract: spec states the path; verification is by the tool child's or residual child's own tests, not this child's. Record as pending integration |
| Docs checks | `Documentation Validation` green on the integration PR (child CI is `integration_only`); file exists and is non-empty |

No numeric derivation of a count is proposed for any acceptance criterion in this research; the counts quoted above (13, 16, 45, 88, 797) are observations from this host, labelled as such, and none is carried into an acceptance criterion. `## Numeric Derivation Evidence` is therefore not required. The spec must not assert a number of stages or sections without separate evidence.

## 9. Items for the Orchestrator to Confirm (researcher cannot run git or gh)

1. `git remote get-url origin` in a linked worktree returns the same URL as in the main checkout after `git remote set-url origin <url>` is run once in the main checkout (the "no per-worktree step" claim).
2. `git worktree repair` with no arguments, run from a renamed main folder, whether it recovers linked worktrees under `<repo-root>/.claude/worktrees/` without explicit paths. If it does, the runbook can offer the shorter form; the explicit-path form stays valid either way.
3. Whether the repository ruleset and required status contexts persist across a repository rename (a read-only `gh api repos/<owner>/<new-name>/rulesets` after the rename).
4. Whether any other repository of the owner uses `uses: drmoisan/drm-copilot/...` or the devcontainer feature reference (a `gh search code` query).
5. Whether the current Claude Code release (2.1.332 on this host) writes a project directory for a repository root different from the main checkout when started from a linked worktree (the memory page says the directory is derived from the git repository; this researcher could not tell which path is used).
6. The Codex command that lists configured MCP servers in the installed Codex version (`codex mcp list` is plausible but was not verified).
7. Whether the `.mcp.json` approval persists across a key rename (expected: a new prompt).
8. The release child's publish order: the new npm package must exist before step 1 of stage 1 for Claude Code and Codex sessions to start the server through `npx`.

## 10. Rejected Alternatives (brief)

- Moving transcripts by editing the embedded `cwd` fields: rejected; the format is documented as internal and changes between versions, and resume works from the new folder without edits.
- Pinning the project directory name with `CLAUDE_CODE_PROJECT_DIR_NAME` and `CLAUDE_CONFIG_DIR`: rejected as the main route; it changes every launch of Claude Code and is aimed at embedding hosts.
- Pointing `autoMemoryDirectory` at the old directory to avoid the move: rejected; it leaves the old product name in an active path and adds a settings dependency.
- Docs location options B and C: see section 7.2.

## Pre-Mortem

- Review checklists: the review may fail the runbook on the tone policy (`.claude/rules/tonality.md`), on an absolute host path, on the host user name appearing in an example, or on an unlabeled unverified claim. Mitigation: the plan carries a final read-through task with greps for drive-letter and home-directory patterns and for the host's user name, a tone check, and the fact table labelling each statement as verified, documented, or unknown.
- Coverage: not applicable; the child adds one Markdown file and no executable code, so no line or branch coverage measurement exists for it. The plan must not claim a coverage result and must not add test code.
- Mirror parity: the runbook is not a harness file and has no mirror under `.claude/`, `.agents/`, `.codex/`, or `extensions/*/resources/`; no execution-environment brief or four-copy change is needed because no tool route, CI job, or batch-budget fact changes. The plan states this explicitly. The one mirror-like risk is the exclusion list in the tool child; the plan records the cross-child dependency instead of editing it.
- File size: Markdown is exempt from the file-size tiers, but a single runbook that grows past roughly 500 lines is hard to follow; the plan keeps the runbook to the five stages plus the fact table and splits nothing unless it exceeds that. The hard 800-line gate does not apply to Markdown.
- Test isolation: not applicable; no tests, no temporary files, no shared state. Any scratch notes the executor needs live under `SCRATCH`, outside the worktree.
- CI-only behavior: `docs-validation / Documentation Validation` reads only root `README.md` and `LICENSE`, so it cannot fail on the new file; the integration PR still gets the full CI run because other children change code. The child's own acceptance criteria depend on integration CI only for the docs-validation job, marked pending integration CI per the epic's `child_ci: integration_only`. A second CI-only risk: the residual child's sweep or the guard could rewrite or flag the runbook if the exclusion by exact path is missing; mitigation is the spec's exact-path statement, handed to the tool child, and a note in the plan to re-check the exclusion list at fan-in.
- Evidence: the plan's checks are text searches on one file and a presence check; each must be recorded with `Timestamp`, `Command`, `EXIT_CODE`, and `Output Summary` under `<FEATURE>/evidence/<kind>/`, using `SCRATCH` and no absolute paths. A grep that returns zero for a mistyped pattern would pass vacuously, so the plan must include a positive control (the same grep against a line known to contain the pattern, or a grep for a known heading that must match). Facts that need `git` or `gh` (section 9) are confirmed by the orchestrator and recorded as such, not asserted by the executor from memory.

## 12. Sources Read

- Repository: `.dev/epics/drm-harness-rename/epic.md`, `.dev/active/1255-drm-harness-rename-runbook/issue.md`, `extensions/drm-copilot/package.json`, `extensions/drm-copilot/src/mcp-provider.ts`, `extensions/drm-copilot/src/codex-worktree-session.ts` (lines 1-5 and match lines), `.mcp.json`, `.codex/config.toml`, `.claude/settings.json` (match counts), `.vscode/*` (matches), `.devcontainer/*` (matches), `docs/README.md`, `.github/workflows/_docs-validation.yml`, `.claude/skills/execution-environment/SKILL.md` (supplied in context), `.claude/rules/orchestrator-state.md` (match presence only).
- Host state (counts and names only, values not recorded): the Claude per-user project file, the Codex config and sessions folders, one session transcript.
- Web: GitHub Docs "Renaming a repository"; git-scm.com `git-worktree`; Claude Code documentation pages `memory`, `sessions`, `worktrees`, `mcp`; VS Code MCP extension guide; Codex config reference and Memories page (partial; the advanced-config page returned 404).
