# drm-harness Rename Runbook

## Start here

Two runbooks take you through the change from `drm-copilot` to `drm-harness`. Begin with the release runbook, then follow the order in the second table.

| Runbook | What you do in it |
| --- | --- |
| Release runbook (`.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md`) | Publish the new npm package and the new VS Code extension, then mark the old ones as deprecated. |
| Rename runbook (`docs/drm-harness-rename-runbook.md`) | Switch your computer to the new extension, rename the GitHub repository, and rename the local folder. |

Work through the rows from top to bottom. Finish one row before you start the next.

| Order | Do this | In this runbook | When | Status |
| --- | --- | --- | --- | --- |
| 1 | Steps 1 and 2 | Release | Already done | Complete |
| 2 | Steps 3 and 4: allow GitHub to publish | Release | On the day you release | Not started |
| 3 | Steps 5 to 9: release and check | Release | The same day. Step 6 must finish within 2 days of step 3. | Not started |
| 4 | Stages 0 and 1: switch to the new extension | Rename | After release step 9 | Not started |
| 5 | Step 11: deprecate the old extension | Release | After rename Stage 1 | Not started |
| 6 | Stage 2: rename the GitHub repository | Rename | After release step 11. Allow time for a second release within 2 days. | Not started |
| 7 | Stages 3 to 5: rename the local folder | Rename | After rename Stage 2 | Not started |
| Later | Step 10: deprecate the old npm package | Release | When you can sign in to the npm account `danmoisan` again. Nothing else waits for this. | Deferred |

## Before you begin

1. Use PowerShell 7. Stages 0 to 2 run in the VS Code terminal of this repository (**Terminal**, then **New Terminal**). Stages 3 to 5 run in a separate PowerShell 7 window, because VS Code must be closed.
2. The commands assume that the repository is in `$HOME\repos\drm-copilot`. If yours is somewhere else, change the `$repos` line in each block.
3. Finish each stage before you start the next. Every stage ends with a check, followed by how to undo it.

Where a step has an agent prompt, start a Claude Code session in this repository, copy the whole block, and paste it as your message.

## Stage 0: Check and back up

a. Check that the new npm package is published:

```powershell
npm view "@dmoisan/drm-harness-mcp" dist-tags.latest
```

It must print a version without `-bootstrap`. If it does not, return to the release runbook, steps 3 to 7.

b. Check that the new extension is published:

```powershell
npx --yes "@vscode/vsce@4" show DanMoisan.drm-harness
```

It must list at least one version.

c. Let any running agent work finish. Do not start new work until Stage 5 is done, except where this runbook asks for it.

d. Look for work that exists only on this computer:

```powershell
git fetch origin
git worktree list --porcelain | Where-Object { $_ -like 'worktree *' } | ForEach-Object {
    $path = $_.Substring(9)
    [pscustomobject]@{
        UnpushedCommits = @(git -C $path log --oneline HEAD --not --remotes).Count
        ChangedFiles    = @(git -C $path status --porcelain).Count
        Folder          = $path
    }
} | Where-Object { $_.UnpushedCommits -or $_.ChangedFiles } | Format-Table -AutoSize
```

If it prints nothing, go to e. If it lists folders, copy this prompt into a Claude Code session in this repository:

```text
I am about to rename this repository and its folder. Some worktrees hold commits or files
that exist only on this computer. For each worktree with unpushed commits or changed files,
tell me in one line what the work is and whether it is already on main. Then push every
branch that has unpushed commits that are not on main. Do not delete a worktree, a branch,
or a file. List anything you could not push and tell me what to do about it.
```

e. Back up the settings that later stages change:

```powershell
$repos = "$HOME\repos"
$backup = "$HOME\drm-rename-backup"
$project = "$repos\drm-copilot" -replace '[^A-Za-z0-9]', '-'
New-Item -ItemType Directory -Force $backup | Out-Null
Copy-Item "$HOME\.claude\projects\$project" "$backup\claude-project" -Recurse -Force
Copy-Item "$HOME\.claude\settings.json" "$backup\claude-settings.json" -Force
Copy-Item "$HOME\.codex\config.toml" "$backup\codex-config.toml" -Force
gh api repos/drmoisan/drm-copilot/rulesets --jq '.[] | "\(.name) \(.enforcement)"' | Set-Content "$backup\rulesets.txt"
Get-ChildItem $backup
```

You are done when the last command lists `claude-project`, `claude-settings.json`, `codex-config.toml`, and `rulesets.txt`.

**To undo:** nothing has changed yet. Keep the backup until Stage 5 is done.

## Stage 1: Switch to the new extension

a. Install the new extension:

```powershell
code --install-extension DanMoisan.drm-harness
```

b. Reload VS Code: press **Ctrl+Shift+P**, type `Developer: Reload Window`, and press **Enter**. At its first start, the new extension copies your settings from the old one.

c. Remove the old extension. Do not keep both, because their commands and tools would appear twice.

```powershell
code --uninstall-extension DanMoisan.drm-copilot
```

d. Reload VS Code again, as in b.

e. Close every Claude Code and Codex session and start the ones you need again. If Claude Code asks whether to trust the MCP server `drm-harness`, approve it.

f. Check the result:

```powershell
code --list-extensions | Select-String "drm-"
claude mcp get drm-harness
codex mcp list | Select-String "drm-harness"
```

You are done when only `drm-harness` is in the extension list, Claude Code shows the server as connected, and Codex lists it.

**If the server is not connected:** start Claude Code in this repository, type `/mcp`, select `drm-harness`, and approve or reconnect it.

**To undo:**

```powershell
code --install-extension DanMoisan.drm-copilot
code --uninstall-extension DanMoisan.drm-harness
```

Next: return to the release runbook and do step 11. Then come back for Stage 2.

## Stage 2: Rename the GitHub repository

This stage includes a second release. Start only if you can finish it within 2 days, because the new npm permission from step d expires otherwise.

**Never create a new repository named `drm-copilot`.** GitHub forwards the old address to the new one only while the old name is unused.

a. Check that no release is in progress. This must print nothing:

```powershell
gh pr list --state open --search "release: bump in:title"
```

b. Rename the repository:

```powershell
gh repo rename drm-harness --repo drmoisan/drm-copilot --yes
```

c. Point your local copy at the new address:

```powershell
git remote set-url origin https://github.com/drmoisan/drm-harness.git
git remote -v
git fetch origin
```

Both lines from `git remote -v` must end in `drm-harness.git`. If you have another clone of this repository, run the same commands there. Worktrees need nothing.

d. Replace the npm permission. First show the current one and copy its id:

```powershell
npm trust list "@dmoisan/drm-harness-mcp"
```

Then put the id in place of `PASTE-ID-HERE` and run this block. Confirm and complete the two-factor check when npm asks.

```powershell
npm trust revoke "@dmoisan/drm-harness-mcp" --id "PASTE-ID-HERE"
npm trust github "@dmoisan/drm-harness-mcp" --file publish-mcp-npm.yml --repo drmoisan/drm-harness --allow-publish
npm trust list "@dmoisan/drm-harness-mcp"
```

The last command must show `drmoisan/drm-harness`.

e. Replace the Marketplace permission. Open the publisher page:

```powershell
Start-Process "https://marketplace.visualstudio.com/manage"
```

Select **DanMoisan**, then **Trusted Publishing**. Delete the policy for the repository `drm-copilot`. Then expand **Create**, enter these values, and select **Create**:

| Field | Enter |
| --- | --- |
| Policy name | `drm-harness release workflow` |
| Repository owner | `drmoisan` |
| Repository | `drm-harness` |
| Workflow | `publish-extension.yml` |
| Environment | Leave empty |

f. Update the repository name in your Claude Code settings, which list this repository as trusted:

```powershell
$file = "$HOME\.claude\settings.json"
(Get-Content $file -Raw).Replace('drm-copilot', 'drm-harness') | Set-Content $file -NoNewline -Encoding utf8NoBOM
Select-String $file -Pattern 'drm-copilot'
```

The last command must print nothing. Restart your Claude Code sessions.

g. Update the old address inside the repository. Copy this prompt into a Claude Code session in this repository:

```text
The GitHub repository was renamed from drmoisan/drm-copilot to drmoisan/drm-harness. Update
the repository to match, open a pull request, and merge it when its checks pass.

Required changes:
- repository.url, bugs.url, and homepage in extensions/drm-harness/package.json and
  packages/mcp-server/package.json. npm refuses the next release unless repository.url
  matches the new name exactly.
- CI_HARNESS_REPOSITORY in
  extensions/drm-harness/src/lib/push-down/push-down-ci-workflows.ts.

Decide each of these one by one, and explain any that you leave unchanged:
- .devcontainer/codespaces/devcontainer.json, .devcontainer/CODESPACES-SETUP.md, and
  .devcontainer/RECREATE-CODESPACE.md
- the push-down "reference" mode text in extensions/drm-harness/README.md
- the ruleset "gh api" sentence in the four copies of the execution-environment skill
- EXTERNAL_REFERENCE_EXEMPTIONS and FROZEN_IDENTIFIER_EXEMPTIONS in
  extensions/drm-harness/src/lib/push-down/legacy-name-mapping.ts
- the protected span in scripts/product-rename/rename-mapping.json
- test fixtures

Do not publish anything and do not push a tag. Tell me when the pull request is merged.
```

h. Wait until the agent says that the pull request is merged. Then do steps 5 to 7 of the release runbook again. This publishes the next version from the renamed repository.

i. Check that the branch protection rules survived the rename:

```powershell
Get-Content "$HOME\drm-rename-backup\rulesets.txt"
gh api repos/drmoisan/drm-harness/rulesets --jq '.[] | "\(.name) \(.enforcement)"'
```

Both commands must print the same lines.

j. Look for your other repositories that still use the old address:

```powershell
gh search code "drmoisan/drm-copilot" --owner drmoisan --limit 100 --json repository,path --jq '.[] | "\(.repository.nameWithOwner)  \(.path)"' | Where-Object { $_ -notmatch '^drmoisan/drm-(harness|copilot) ' }
```

Only files under `.github/workflows/` and `.devcontainer/` need a change, because GitHub does not forward those references. Replace `drmoisan/drm-copilot` with `drmoisan/drm-harness` in them. Notes and history can stay as they are.

You are done when the second release passed step 7 of the release runbook and the checks in i and j are clean.

**To undo:** rename the repository back, then repeat d and e with `drm-copilot` as the repository. Ask an agent to revert the pull request from g, and restore `claude-settings.json` from the backup.

```powershell
gh repo rename drm-copilot --repo drmoisan/drm-harness --yes
git remote set-url origin https://github.com/drmoisan/drm-copilot.git
```

## Stage 3: Rename the local folder

a. Close every Claude Code and Codex session and every VS Code window. Windows cannot rename a folder that a program is using.

b. Open PowerShell 7 from the Start menu and keep this window open until the end of Stage 5.

c. Rename the folder:

```powershell
$repos = "$HOME\repos"
Set-Location $repos
Rename-Item "$repos\drm-copilot" "drm-harness"
```

If Windows says that the folder is in use, something from a is still open. Close it and try again.

d. Reconnect the worktrees:

```powershell
$repos = "$HOME\repos"
$main = "$repos\drm-harness"
$paths = git -C $main worktree list --porcelain | Where-Object { $_ -like 'worktree *' } | Select-Object -Skip 1 | ForEach-Object { $_.Substring(9) -replace '/drm-copilot/', '/drm-harness/' }
if ($paths) { git -C $main worktree repair @paths }
git -C $main worktree list
```

No line may end with `prunable`. The folder `drm-copilot-wt`, next to the repository, can keep its name.

e. Reinstall the dependencies, because the Python environment stores the old folder path:

```powershell
$repos = "$HOME\repos"
Set-Location "$repos\drm-harness"
if (Test-Path .venv) { Remove-Item .venv -Recurse -Force }
poetry install
npm ci
npm --prefix extensions/drm-harness ci
npm --prefix packages/mcp-server ci
```

f. Check the result:

```powershell
git status --short --branch
poetry env info --path
```

You are done when Git reports the branch `main` and the second command prints a path that contains `drm-harness`.

**To undo:** run this block, then repeat e in the old folder.

```powershell
$repos = "$HOME\repos"
Set-Location $repos
Rename-Item "$repos\drm-harness" "drm-copilot"
$main = "$repos\drm-copilot"
$paths = git -C $main worktree list --porcelain | Where-Object { $_ -like 'worktree *' } | Select-Object -Skip 1 | ForEach-Object { $_.Substring(9) -replace '/drm-harness/', '/drm-copilot/' }
if ($paths) { git -C $main worktree repair @paths }
```

## Stage 4: Move the Claude Code history and memory

Claude Code stores the history and memory of a project in a folder named after the project's path. Do this before you start Claude Code in the renamed folder.

a. In the same PowerShell window, rename that folder:

```powershell
$repos = "$HOME\repos"
$projects = "$HOME\.claude\projects"
$oldName = "$repos\drm-copilot" -replace '[^A-Za-z0-9]', '-'
$newName = "$repos\drm-harness" -replace '[^A-Za-z0-9]', '-'
if (Test-Path "$projects\$newName") { "STOP: $newName already exists." } else { Rename-Item "$projects\$oldName" $newName }
```

b. If it printed `STOP`, Claude Code was already started in the renamed folder. Keep that newer folder under another name, then run block a again:

```powershell
Rename-Item "$projects\$newName" "$newName-early"
```

c. Check that the memory moved:

```powershell
Test-Path "$projects\$newName\memory\MEMORY.md"
```

It must print `True`.

d. Start Claude Code in the renamed folder. Trust the folder and approve the `drm-harness` server if it asks.

```powershell
Set-Location "$repos\drm-harness"
claude --resume
```

You are done when the list shows your earlier sessions.

**To undo:** close Claude Code, then run:

```powershell
Rename-Item "$projects\$newName" $oldName
```

## Stage 5: Let Codex trust the new folder

a. Close Codex, then add the new folder to its trusted projects:

```powershell
$repos = "$HOME\repos"
$config = "$HOME\.codex\config.toml"
$header = "[projects.'$repos\drm-harness']"
if (Select-String -Path $config -Pattern $header -SimpleMatch) { "Already trusted." } else { Add-Content $config "`n$header`ntrust_level = `"trusted`"" }
```

b. Check that Codex still reads its settings and lists the server:

```powershell
codex mcp list | Select-String "drm-harness"
```

You are done when it prints the `drm-harness` line.

**To undo:**

```powershell
Copy-Item "$HOME\drm-rename-backup\codex-config.toml" "$HOME\.codex\config.toml" -Force
```

c. Record that the rename is finished. Copy this prompt into a Claude Code session in the renamed folder:

```text
All stages of docs/drm-harness-rename-runbook.md are done. Confirm that the origin remote is
drmoisan/drm-harness, that "git worktree list" shows no prunable worktree, and that the
drm-harness MCP server is connected. Then set rows 4 to 7 of the "Start here" table to
Complete in that file and in
.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md.
The "Start here" sections of both files must stay identical. Open a pull request, and merge
it when its checks pass.
```

d. After a few days without problems, delete the backup:

```powershell
Remove-Item "$HOME\drm-rename-backup" -Recurse -Force
```

The rename is finished.

## If something goes wrong

| What you see | What to do |
| --- | --- |
| Commands or tools appear twice in VS Code | Both extensions are installed. Do Stage 1 c and d. |
| `drm-harness` shows as failed in `/mcp` | Do Stage 0 a. If the package is published, approve the server and restart the session. |
| A message contains `TARGET_WORKTREE_NOT_DERIVABLE` | A worktree still points to the old folder. Do Stage 3 d. |
| Claude Code does not list your earlier sessions | Do Stage 4 a to c again. If the folder is missing, copy `claude-project` from the backup to the new folder name. |
| Claude Code or Codex asks whether to trust the folder | This is expected after the folder rename. Accept it. |

For anything else, copy this prompt into a Claude Code session:

```text
I am following docs/drm-harness-rename-runbook.md and a step failed. The stage and step are:
The message I got is:

Find the cause without changing anything. Then tell me in plain language what happened and
give me the exact PowerShell commands to fix it.
```

## Background

You do not need this section to do the rename.

| What changes | Old | New |
| --- | --- | --- |
| GitHub repository | `drmoisan/drm-copilot` | `drmoisan/drm-harness` |
| VS Code extension | `DanMoisan.drm-copilot` | `DanMoisan.drm-harness` |
| npm package | `@danmoisan/drm-copilot-mcp` | `@dmoisan/drm-harness-mcp` |
| MCP tool prefix | `mcp__drm-copilot__` | `mcp__drm-harness__` |
| VS Code commands and settings | `drmCopilotExtension.` | `drmHarnessExtension.` |

- **Why this file names the old product:** the steps need both names. The product rename guard skips this file by its exact path, so do not move it.
- **What GitHub forwards after the rename:** web, clone, fetch, and push addresses. It does not forward references to actions or reusable workflows (`uses:`).
- **What was tested:** on 2026-12-10 the folder rename and worktree repair in Stage 3 were run on a test repository, with one worktree inside the folder and one next to it. The other changes were not run in advance.
- **Sources, read on 2026-12-10:** the built-in help of `gh repo rename`, `npm trust`, and `code`, and `https://docs.npmjs.com/trusted-publishers`. The naming rule in Stage 4 is from the Claude Code documentation page `sessions`.
