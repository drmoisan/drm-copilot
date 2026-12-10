# drm-harness Rename Runbook

## Start here

Start with the release runbook (`.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md`). Do not start the rename runbook until release step 9 is complete.

| Runbook (path) | Covers | Does not cover | Who acts |
| --- | --- | --- | --- |
| Release runbook (`.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md`) | Publishing `@dmoisan/drm-harness-mcp` on npm and `DanMoisan.drm-harness` on the Visual Studio Marketplace, verifying them, and deprecating the old npm package and the old extension. | Anything on the owner's computer, and the GitHub repository rename. | Owner and agent, as each step states. |
| Rename runbook (`docs/drm-harness-rename-runbook.md`) | Installing the new extension and removing the old one, restarting sessions, the GitHub repository rename together with replacing both publishing records, the local folder rename, moving the Claude Code project directory, and the Codex trust entries. | Publishing and deprecation. | Owner, and the agent for the Stage 2 follow-up pull request and release. |

| Order | Runbook | Steps | Actor | Starts when | Status |
| --- | --- | --- | --- | --- | --- |
| 1 | Release | Steps 1-2 | Agent (step 1) and Owner (step 2) | First row | Complete |
| 2 | None (repository change) | Merge of issue #1286, which moves the npm package to `@dmoisan/drm-harness-mcp` and makes these runbooks current | Agent | Row 1 is complete | Complete |
| 3 | Release | Steps 3-4 | Owner | Row 2 is complete, on release day, immediately before row 4 | Not started |
| 4 | Release | Steps 5-9 | Agent; the owner merges the version bump pull request and approves the tag push | Row 3 is complete, within 2 days of release step 3 | Not started |
| 5 | Rename | Stages 0-1 | Owner | Row 4 is complete (release step 9 passed) | Not started |
| 6 | Release | Step 11; step 10 is deferred until the `danmoisan` npm account is recovered | Owner | Row 5 is complete (rename Stage 1 Verify passed) | Not started |
| 7 | Rename | Stage 2, which includes the release step 12 record replacement and is followed by the agent's manifest URL pull request and a release within 2 days | Owner and Agent | Row 6 is complete (release step 11 done) | Not started |
| 8 | Rename | Stages 3-5 | Owner | Row 7 is complete (rename Stage 2 Verify passed), in stage order | Not started |

If a step in either runbook appears to conflict with this table, follow this table and report the conflict.

## Terms

- Agent: a Claude Code or Codex session that the owner starts in this repository and instructs directly.
- dist-tag: a label on an npm package that points at one version. `latest` is the version that `npm install` and `npx` use when no version is given.
- Trusted publisher: a record on the settings page of an npm package that allows one GitHub Actions workflow of one repository to publish the package without a stored token.
- Trusted Publishing policy: the Visual Studio Marketplace counterpart of the npm trusted publisher, created on the publisher management page.
- Provenance: a signed statement on the npm package page that names the repository and the workflow that built and published a version.
- Epic run and parallel run: multi-task agent runs that a Claude Code or Codex session starts in this repository; each works in its own linked worktree.
- Linked worktree: an additional working folder of the same clone, created with `git worktree add`. A sibling worktree is a linked worktree whose folder is outside `<repo-root>`, for example under `<repo-parent>`. `git worktree list` shows every linked worktree.
- Push-down: the extension command that copies this repository's harness files, including CI workflow callers, into another repository (a destination).

## Purpose and Audience

This runbook is for the repository owner. It describes the owner-run steps that complete the rename of `drm-copilot` to `drm-harness`. The code rename merged into `main` on 2026-12-09 (pull request #1283). Publishing the new npm package and the new extension, and the deprecations, are in the release runbook, `.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md`. A repository change cannot perform the steps of this runbook, because they change state outside the repository: the installed extension, the GitHub repository name, the publishing records, the local clone folder, the Claude Code per-project directory, and the Codex trust entries.

The rename changes these identifiers, which this runbook names on purpose:

- Repository: `drmoisan/drm-copilot` becomes `drmoisan/drm-harness`.
- Extension: `DanMoisan.drm-copilot` becomes `DanMoisan.drm-harness`.
- npm package: `@danmoisan/drm-copilot-mcp` becomes `@dmoisan/drm-harness-mcp`. The scope changed to `@dmoisan` on 2026-12-10 (issue #1286), because the npm account that owns `@danmoisan` is not accessible.
- MCP server key and tool prefix: `mcp__drm-copilot__` becomes `mcp__drm-harness__`.
- Command id and settings prefix: `drmCopilotExtension.` becomes `drmHarnessExtension.`. The three settings are `newClaudeWorktreeSession.preClaudeScriptPath`, `newCodexWorktreeSession.postCodexScriptPath`, and `newCodexWorktreeSession.codexExecutablePath` under each prefix.

Because this file must name the old identifiers, it is listed by its exact path, `docs/drm-harness-rename-runbook.md`, in the permanent exclusion list of the rename tool and guard. The new names are on `main` since the rename merged on 2026-12-09. On a computer they take effect after Stage 1.

The stages are ordered. Each stage has Steps, Verify, and Rollback sections. Complete the Verify section of a stage before starting the next stage. The stages interleave with the release runbook; the sequence table in `## Start here` decides the order.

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
| `<name>` | The name of a single linked worktree. |
| `<pack>` | The name of a harness CI pack, as it appears in the reusable workflow file name `harness-<pack>.yml`. |

## Ordering Table

The sequence table in `## Start here` decides when each stage starts; this table only restates each stage's precondition from that table and how the stage is reversed.

| Stage | Precondition (from `## Start here`) | Reversible by |
|---|---|---|
| Stage 0 - Preflight | Row 5: release runbook step 9 passed. | Nothing changes, so no reversal is needed. |
| Stage 1 - Session Cutover | Row 5: Stage 0 Verify passed. | Reinstall `DanMoisan.drm-copilot` and uninstall `DanMoisan.drm-harness`. |
| Stage 2 - GitHub Repository Rename and Publishing Records | Row 7: Stage 1 Verify passed and release runbook step 11 done (step 10 is deferred and does not block). | Rename the repository back, recreate the publishing records with `drm-copilot`, and revert the pull request of Stage 2 step 6. |
| Stage 3 - Local Folder Rename | Row 8: Stage 2 Verify passed and all sessions closed. | Rename the folder back and run `git worktree repair` again. |
| Stage 4 - Claude Code Project Directory Move | Row 8: Stage 3 Verify passed. | Move the directory back or restore the Stage 0 backup. |
| Stage 5 - Codex Trust Entries | Row 8: Stage 4 Verify passed. | Restore the Stage 0 backup of `config.toml`. |

## Stage 0 - Preflight

### Stage 0 Steps

1. Confirm that the code rename is merged into `main` (done on 2026-12-09, pull request #1283; recorded in step 1 of `.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md`).
2. Confirm that the release version of the npm package is published: run `npm view @dmoisan/drm-harness-mcp dist-tags.latest`. It prints a version that has no `-bootstrap` suffix and equals `version` in `packages/mcp-server/package.json` on `main`.
3. Confirm that the new Marketplace extension `DanMoisan.drm-harness` is published, as reported by step 7 of `.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md`.
4. Confirm that no orchestration is in-flight: no Claude Code or Codex session is still working on a task in this repository, including an epic run or a parallel run (see `## Terms`).
5. Confirm that no linked worktree holds unpushed work: for each linked worktree listed by `git worktree list`, either push its commits or preserve them in another way. A worktree with unpushed commits is called unpushed here.
6. Back up the old Claude Code project directory `<home>/.claude/projects/<encoded-old>/` by copying the whole directory to a folder outside `<home>/.claude/projects/`.
7. Back up `<home>/.codex/config.toml` by copying the file. Keep both backups until Stage 5 Verify passes.
8. Record the repository rulesets: open the repository on GitHub, then **Settings**, **Rules**, **Rulesets**, and write down each ruleset name, its status, and its required status checks. Stage 2 Verify compares the rulesets with this record.

Rationale for the publish gate: the renamed `.mcp.json` runs `npx -y @dmoisan/drm-harness-mcp`, which runs the version that the `latest` dist-tag names. Until release step 6, `latest` is the placeholder `2.0.5-bootstrap.0`, which has no executable, so a session cannot start the `drm-harness` server. A check of the package version alone prints the placeholder and does not prove that the release is published; step 2 therefore reads `dist-tags.latest` and rejects a `-bootstrap` version.

### Stage 0 Verify

- `npm view @dmoisan/drm-harness-mcp dist-tags.latest` prints a version that has no `-bootstrap` suffix and equals `version` in `packages/mcp-server/package.json` on `main`.
- The Marketplace lists `DanMoisan.drm-harness`.
- `git worktree list` shows no worktree with unpushed commits.
- Both backups exist and are readable.
- The ruleset record of step 8 exists.

### Stage 0 Rollback

Stage 0 changes nothing except the two backup copies and the ruleset record. To roll back, delete the backup copies if they are no longer needed. If a gate in this stage fails, stop and do not start Stage 1.

## Stage 1 - Session Cutover

### Stage 1 Steps

1. Install `DanMoisan.drm-harness` from the Extensions view of VS Code.
2. Verify the new extension (see Stage 1 Verify) before removing the old one.
3. Uninstall `DanMoisan.drm-copilot` from the Extensions view. Running both extensions at the same time is the failure case.
4. Reload the VS Code window.
5. Restart every Claude Code and Codex session, so that the `drm-harness` MCP server key and the `mcp__drm-harness__*` tool names take effect.
6. Expect one new approval prompt for the renamed project-scoped MCP server. The approval of the old server key is not expected to carry over (see Unverified 9.7).
7. Search the user-level and local Claude Code settings for the string `mcp__drm-copilot__` and replace each match with `mcp__drm-harness__`.
8. Check the settings migration. Nothing is required in the normal case. At its first start, `DanMoisan.drm-harness` copies the user-level and workspace-level values of `drmCopilotExtension.newClaudeWorktreeSession.preClaudeScriptPath`, `drmCopilotExtension.newCodexWorktreeSession.postCodexScriptPath`, and `drmCopilotExtension.newCodexWorktreeSession.codexExecutablePath` to the matching `drmHarnessExtension.` settings. The copy runs once, without a prompt or notification, and skips a setting that already has a new value.
   - What you can check: open **View**, **Output**, select `drm-harness`, and read the lines that start with `[drmHarnessExtension.settingsMigration]`. Each copy writes a `copied` line. No such line means that no old setting had a value.
   - If it fails: a `failed to copy` line means reload the window, and the copy runs again. A `Folder-level value ... was not migrated` line means set that value yourself in user or workspace settings.
   - The old `drmCopilotExtension.` entries stay in the settings files. Delete them after you have confirmed the new values.

The `code` command-line options for installing and uninstalling extensions are an optional route. That route is unverified on this host; use the Extensions view as the primary route.

### Stage 1 Verify

- Only `DanMoisan.drm-harness` appears in the Extensions view.
- In a restarted Claude Code session, `/mcp` lists `drm-harness` as connected.
- `codex mcp list` shows `drm-harness`.
- A search of the user-level and local settings finds no `mcp__drm-copilot__` string.

### Stage 1 Rollback

Reinstall `DanMoisan.drm-copilot`, uninstall `DanMoisan.drm-harness`, reload the window, and restart sessions. Restore any settings string that was changed in step 7. The settings migration of step 8 added `drmHarnessExtension.` values and left the `drmCopilotExtension.` values unchanged. The old extension ignores the new keys; delete them if you roll back permanently.

## Stage 2 - GitHub Repository Rename and Publishing Records

This stage is the only procedure for the GitHub repository rename. Step 12 of the release runbook points here.

Precondition: Stage 1 Verify passed, release runbook step 11 is done, no release is in progress (no open version bump pull request and no pending tag push), and you can finish the record replacement and the release within 2 days.

### Stage 2 Steps

1. Rename the repository: open `https://github.com/drmoisan/drm-copilot`, select **Settings**, and under **General** change **Repository name** from `drm-copilot` to `drm-harness`, then select **Rename**.
   - Redirects: clone, fetch, and push against the old location continue to work through the redirect. Two cases are not redirected: GitHub Pages project-site URLs, and calls to an action or reusable workflow hosted by the renamed repository (a `uses:` reference). Destination repositories whose CI was pushed down in `reference` mode call `drmoisan/drm-copilot/.github/workflows/harness-<pack>.yml`; they fail after the rename until step 9 is done.
   - Never create a new repository under the old name. A new repository with the old name ends the redirect.
2. In each clone of the repository, run `git remote set-url origin https://github.com/drmoisan/drm-harness.git`, then `git remote -v`, which shows the new URL. A linked worktree reads `remote.origin.url` from the main checkout, so one command per clone is enough (see Verified Facts).
3. Replace the npm trusted-publisher record. Sign in at `https://www.npmjs.com` as `dmoisan`, open `https://www.npmjs.com/package/@dmoisan/drm-harness-mcp`, and select **Settings**, then the **Trusted Publisher** section. npm records cannot be edited, so add a new GitHub Actions record and remove the old one; if npm accepts only one record, remove the old one first. Use the field values of `### Owner step 3: add the npm trusted publisher` in the release runbook, with **Repository** `drm-harness`. Save, then read the saved values again. The 2-day period of step 8 starts here.
4. Replace the Marketplace Trusted Publishing policy. Open `https://marketplace.visualstudio.com/manage`, select **DanMoisan**, then **Trusted Publishing**, and create a new policy with the field values of `### Owner step 4: add the Marketplace Trusted Publishing policy` in the release runbook, with **Repository** `drm-harness`. Then delete the policy whose repository is `drm-copilot`. If the policy name is refused because the old policy holds it, delete the old policy first.
5. Tell the agent that steps 1 to 4 are done.
6. The agent opens a follow-up pull request, and the owner merges it. The pull request:
   - updates the manifest URL fields `repository.url`, `bugs.url`, and `homepage` in `extensions/drm-harness/package.json` and `packages/mcp-server/package.json` to the `drmoisan/drm-harness` repository;
   - sets `CI_HARNESS_REPOSITORY` in `extensions/drm-harness/src/lib/push-down/push-down-ci-workflows.ts` to `drmoisan/drm-harness`, because destination `uses:` references are not redirected;
   - decides each other live reference to `drmoisan/drm-copilot` one by one: `.devcontainer/codespaces/devcontainer.json`, `.devcontainer/CODESPACES-SETUP.md`, `.devcontainer/RECREATE-CODESPACE.md`, the push-down `reference` mode line of `extensions/drm-harness/README.md`, the ruleset `gh api` sentence of the four execution-environment skill copies, `EXTERNAL_REFERENCE_EXEMPTIONS` and `FROZEN_IDENTIFIER_EXEMPTIONS` in `extensions/drm-harness/src/lib/push-down/legacy-name-mapping.ts`, the protected span in `scripts/product-rename/rename-mapping.json`, and the test fixtures.

   The pull request merges after the records are replaced and before the tag push, because npm requires the published `package.json` `repository.url` to match the repository exactly. Merging it publishes nothing.
7. The owner approves the tag push when the agent asks.
8. The agent runs steps 5 to 7 of `.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md` within 2 days of the new npm record of step 3: step 5 opens the version bump pull request, which the owner merges; step 6 pushes the tags on the approval of step 7; step 7 verifies both listings. Reason: a newly created npm trusted-publisher configuration expires if its first successful publish does not happen within 2 days, and an expired record must be deleted and created again.
9. Search your other repositories for references to `drmoisan/drm-copilot`, as a `uses:` target in a workflow or as a devcontainer feature, and update each reference (see Unverified 9.4). For each destination whose CI calls the old repository's reusable workflows, refresh its push-down with the extension version of step 8 installed, or edit its `uses:` lines to `drmoisan/drm-harness`.

### Stage 2 Verify

- `git remote -v` in each clone shows `https://github.com/drmoisan/drm-harness.git`.
- `git fetch` completes without a redirect warning.
- The npm **Settings** page of `@dmoisan/drm-harness-mcp` lists one trusted-publisher record, and its repository is `drm-harness`.
- The Marketplace **Trusted Publishing** page of **DanMoisan** lists one policy for `publish-extension.yml`, and its repository is `drm-harness`.
- Release runbook step 7 is green for the release of step 8, and the npm package page shows a provenance statement that names `drmoisan/drm-harness`.
- Under **Settings**, **Rules**, **Rulesets**, each ruleset matches the record of Stage 0 step 8 (see Unverified 9.3).
- The search of the other repositories finds no remaining reference, or each reference is recorded for follow-up.

### Stage 2 Rollback

Rename the repository back to `drm-copilot` under repository Settings, then run `git remote set-url origin https://github.com/drmoisan/drm-copilot.git` in each clone. Recreate the npm trusted-publisher record and the Marketplace policy with repository `drm-copilot`, and revert the pull request of step 6. Re-run the Stage 2 Verify checks.

## Stage 3 - Local Folder Rename

### Stage 3 Steps

1. Finish or abandon every in-flight orchestration before the rename. Close all Claude Code and Codex sessions and all VS Code windows for the repository.
2. Rename the clone folder from `drm-copilot` to `drm-harness` inside `<repo-parent>`. The new path is `<repo-parent>/drm-harness`, which is the new `<repo-root>`.
3. From the renamed main folder, run `git worktree repair` with explicit paths: one path for each linked worktree under `<repo-root>/.claude/worktrees/<name>` and one for each sibling worktree (see `## Terms`). Example: `git worktree repair <repo-root>/.claude/worktrees/<name>`. The explicit-path form is valid whether or not the no-argument form recovers the worktrees (see Unverified 9.2).
4. Run `git worktree list` and confirm that every worktree shows its new path.
5. Run `git worktree prune -n` (the dry run) and read its output. Run a prune without `-n` only after the dry run lists nothing that is still in use.
6. Reinstall the dependencies in the renamed folder. Run `poetry install` for the Python packages. Then run `npm ci` in each folder that holds a `package-lock.json`: the repository root, `extensions/drm-harness`, and `packages/mcp-server`. If `poetry run python -c "import sys; print(sys.prefix)"` prints a path under the old folder, delete the `.venv` folder and run `poetry install` again.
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
| A new npm trusted-publisher configuration expires if its first successful publish does not happen within 2 days; a record cannot be changed, only deleted and created again; the package `repository.url` must exactly match the GitHub repository. | Documented | npm documentation page `trusted-publishers`, read on 2026-12-10. |
| Whether Claude Code rewrites paths stored inside session files after a move. | Unknown | Assume it does not; leave transcripts unedited. |
| Which processes hold project files open. | Unknown | Close all sessions before any move. |
| How Codex normalizes and matches project paths. | Unknown | Add an entry for each path in use. |
| Whether Codex rollout files record the working directory. | Unknown | Do not rely on it; add the trust entries. |

## Verified Facts

These facts were confirmed on the host on 2026-11-29 with Claude Code 2.1.332.

- A linked worktree reads `remote.origin.url` from the `.git/config` of the main checkout, and `extensions.worktreeConfig` is unset on this host. One `git remote set-url origin https://github.com/drmoisan/drm-harness.git` per clone is sufficient, and no per-worktree remote step is needed.
- `codex mcp list` exists on the installed Codex. It is the command used to verify the `drm-harness` server in Stage 1 and Stage 5.

## Unverified Items

The items below are not verified. Each states the safe action to take. The numbers are identifiers from the research record of issue #1255; missing numbers are items that were verified or resolved.

Unverified 9.2: whether `git worktree repair` with no arguments recovers linked worktrees under `<repo-root>/.claude/worktrees/`. Safe action: use the explicit-path form in Stage 3, which is valid either way.

Unverified 9.3: whether the repository ruleset and its required status contexts persist across the rename. Safe action: record them in Stage 0 step 8 and compare them in the Stage 2 Verify section.

Unverified 9.4: whether any other repository of the owner references `drmoisan/drm-copilot`. Safe action: run the search in Stage 2 step 9.

Unverified 9.5: which repository path Claude Code encodes when it starts from a linked worktree. Safe action: list `<home>/.claude/projects/` instead of composing the name.

Unverified 9.7: whether the `.mcp.json` approval persists across a key rename. Safe action: expect a new approval prompt and approve it.

## Troubleshooting

### Duplicate Extension

Symptom: both `DanMoisan.drm-copilot` and `DanMoisan.drm-harness` are installed and commands or tools appear twice. Action: uninstall `DanMoisan.drm-copilot`, reload the window, and restart sessions.

### Unpublished Package

Symptom: `/mcp` shows `drm-harness` as failed, or `npx` cannot run `@dmoisan/drm-harness-mcp`. Action: run `npm view @dmoisan/drm-harness-mcp dist-tags.latest`. If it prints nothing or a `-bootstrap` version, the release is not published; the release runbook steps 3 to 7 (`.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md`) publish it. Then restart the session.

### Stale Worktree Registration

Symptom: a hook reports `TARGET_WORKTREE_NOT_DERIVABLE` and names a stale root. Action: run `git worktree list`, then `git worktree repair` with the explicit path of each affected worktree, then `git worktree prune -n` before any prune.

### Existing Encoded-New Directory

Symptom: `Move-Item` reports that `<encoded-new>` exists, because Claude Code was started in the renamed folder before the move. Action: merge the two directories by hand and delete neither side until `claude --resume` lists the earlier sessions.

### MCP Server Failed

Symptom: `/mcp` shows `drm-harness` as failed. Action: check the package publication (see Unpublished Package), check that the server was approved, and restart the session.

### Trust Prompt

Symptom: Claude Code or Codex asks for trust in the renamed folder. Action: this is expected after the folder rename. Accept the prompt for `<repo-root>` and for each worktree in use.

## References

- Release runbook: `.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md`.
- Claude Code documentation pages `sessions`, `memory`, `worktrees`, and `mcp`.
- Codex configuration reference and the Codex Memories page.
- GitHub documentation page "Renaming a repository".
- npm documentation page "Trusted publishing for npm packages" (`trusted-publishers`).
- Git documentation page `git-worktree`.
- VS Code MCP extension guide.
