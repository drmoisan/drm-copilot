# Release runbook: publish drm-harness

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

1. Open this repository in VS Code and select **Terminal**, then **New Terminal**. The terminal opens in the repository folder. Run every PowerShell block in this runbook there.
2. Check that you are signed in to npm and GitHub:

   ```powershell
   npm whoami
   gh api user --jq .login
   ```

   The first line must be `dmoisan` and the second `drmoisan`. If not, run `npm login` or `gh auth login` and sign in with that account.
3. Have your npm second factor ready (authenticator app, passkey, or security key).

Where a step has an agent prompt, start a Claude Code session in this repository, copy the whole block, and paste it as your message.

## Step 1: Check that the new names are free (complete)

Done on 2026-12-09 and 2026-12-10. Nothing to do.

## Step 2: Reserve the npm package name (complete)

Done on 2026-12-10. You published the placeholder version `2.0.5-bootstrap.0` of `@dmoisan/drm-harness-mcp`. Do not repeat this step.

The placeholder cannot run. Until step 6 is finished, anything that starts the MCP server from npm fails. This is expected.

## Step 3: Allow GitHub to publish the npm package

This lets the workflow `publish-mcp-npm.yml` publish to npm without a stored password or token. The permission expires if nothing is published with it within 2 days, so do this on the day you release.

a. Create the permission:

```powershell
npm trust github "@dmoisan/drm-harness-mcp" --file publish-mcp-npm.yml --repo drmoisan/drm-copilot --allow-publish
```

b. Read the summary that npm prints. It must show the repository `drmoisan/drm-copilot`, the file `publish-mcp-npm.yml`, and the permission `publish`. Confirm when npm asks.

c. Complete the two-factor check. npm may open your browser for it.

d. Check that the permission was saved:

```powershell
npm trust list "@dmoisan/drm-harness-mcp"
```

You are done when the list shows `publish-mcp-npm.yml` and `drmoisan/drm-copilot`.

**If a value is wrong, or npm says a permission already exists:** copy the id from the list, remove that entry, and repeat from a.

```powershell
npm trust revoke "@dmoisan/drm-harness-mcp" --id "PASTE-ID-HERE"
```

## Step 4: Allow GitHub to publish the VS Code extension

This is the same kind of permission for the Visual Studio Marketplace. It can only be created on the website.

a. Open the publisher page:

```powershell
Start-Process "https://marketplace.visualstudio.com/manage"
```

b. Sign in with the Microsoft account that owns the **DanMoisan** publisher.

c. If you see more than one publisher, select **DanMoisan**.

d. Select **Trusted Publishing**, then expand **Create**.

e. Fill in the form:

| Field | Enter |
| --- | --- |
| Policy name | `drm-harness release workflow` |
| Repository owner | `drmoisan` |
| Repository | `drm-copilot` |
| Workflow | `publish-extension.yml` |
| Environment | Leave empty |

f. Select **Create**.

You are done when the policy appears in the list.

## Step 5: Create and merge the version update

This raises the version number of both packages, normally from `2.0.4` to `2.0.5`. It publishes nothing.

a. Make sure no Claude Code or Codex session is working in this folder. The script changes the branch.

b. Update `main`:

```powershell
git switch main
git pull origin main
git status --short
```

The last command must print nothing. If it lists files, commit or stash them before you continue.

c. Create the version update pull request:

```powershell
pwsh ./scripts/dev-tools/Invoke-FullRelease.ps1 -ConfirmToken yes
```

The last line is the address of the new pull request.

d. Wait about one minute for the checks to start, then watch them:

```powershell
gh pr checks --watch
```

This can take 20 minutes or more. Continue only when every check has passed or was skipped. If a check fails, go to step 8, case D.

e. Merge the pull request:

```powershell
gh pr merge --merge
```

f. Go back to `main` and read the new version:

```powershell
git switch main
git pull origin main
(Get-Content packages/mcp-server/package.json -Raw | ConvertFrom-Json).version
```

You are done when the last line shows the new version, normally `2.0.5`.

## Step 6: Publish

**This step cannot be undone.** A published version number can never be used again. Continue only if steps 3, 4, and 5 are done.

a. Start both publish workflows:

```powershell
pwsh ./scripts/dev-tools/Invoke-ReleaseTagPush.ps1 -ConfirmToken yes
```

You should see two lines that begin with `Workflow run for`. If you see an error, do not run the command again. Go to step 8, case D.

b. Watch the npm workflow until it ends:

```powershell
$version = (Get-Content packages/mcp-server/package.json -Raw | ConvertFrom-Json).version
$npmRun = gh run list --workflow publish-mcp-npm.yml --branch "mcp-server-v$version" --limit 1 --json databaseId --jq '.[0].databaseId'
gh run watch $npmRun
gh run view $npmRun --json conclusion --jq .conclusion
```

The last line must be `success`. If it is not, go to step 8, case A.

c. Watch the extension workflow until it ends:

```powershell
$version = (Get-Content packages/mcp-server/package.json -Raw | ConvertFrom-Json).version
$extRun = gh run list --workflow publish-extension.yml --branch "v$version" --limit 1 --json databaseId --jq '.[0].databaseId'
gh run watch $extRun
gh run view $extRun --json conclusion --jq .conclusion
```

This workflow waits until npm lists the new package, which can take from a few minutes to about 4 hours. The last line must be `success`. If it is not, go to step 8, case B or C.

You are done when both workflows show `success`.

## Step 7: Check that both were published

a. Check the npm package:

```powershell
$version = (Get-Content packages/mcp-server/package.json -Raw | ConvertFrom-Json).version
npm view "@dmoisan/drm-harness-mcp" dist-tags.latest
npm view "@dmoisan/drm-harness-mcp@$version" dist.attestations.provenance.predicateType
```

The first line must be the new version, without `-bootstrap`. The second must be `https://slsa.dev/provenance/v1`, which confirms that GitHub built the package.

b. Check the extension:

```powershell
npx --yes "@vscode/vsce@4" show DanMoisan.drm-harness
```

The new version must be in the list. If the extension is not found, wait 10 minutes and try again.

c. Run the repository's own release check:

```powershell
gh workflow run verify-published-releases.yml
Start-Sleep -Seconds 15
$checkRun = gh run list --workflow verify-published-releases.yml --event workflow_dispatch --limit 1 --json databaseId --jq '.[0].databaseId'
gh run watch $checkRun
gh run view $checkRun --json conclusion --jq .conclusion
```

You are done when a and b show the new version and c ends with `success`. Skip step 8 and go to step 9.

## Step 8: Fix a failed release (only if something went wrong)

Find the case that matches and follow only that one.

### Case A: the npm workflow failed

a. Read the error:

```powershell
$version = (Get-Content packages/mcp-server/package.json -Raw | ConvertFrom-Json).version
$npmRun = gh run list --workflow publish-mcp-npm.yml --branch "mcp-server-v$version" --limit 1 --json databaseId --jq '.[0].databaseId'
gh run view $npmRun --log-failed
```

b. If the **Publish to npm** step failed with a permission, sign-in, or not-found error (`E401`, `E403`, or `E404`), the permission from step 3 is wrong or expired. Remove it and create it again as step 3 describes. For any other error, use case D.

c. Run the failed workflow again. This is safe, because it skips the publish if the version is already on npm.

```powershell
gh run rerun $npmRun --failed
```

d. Return to step 6b.

### Case B: the extension workflow was refused by the Marketplace

Use this case if the **Publish to Marketplace** step failed with a permission or sign-in error. Microsoft does not say whether the permission from step 4 works for an extension that has never been published. If it does not, upload the first version yourself. Later releases use the permission.

a. Check the form values from step 4. If one was wrong, delete the policy, create it again, run the command below, and return to step 6c. If they were all correct, continue with b.

```powershell
$version = (Get-Content packages/mcp-server/package.json -Raw | ConvertFrom-Json).version
$extRun = gh run list --workflow publish-extension.yml --branch "v$version" --limit 1 --json databaseId --jq '.[0].databaseId'
gh run rerun $extRun --failed
```

b. Build the extension file and open its folder:

```powershell
npm --prefix extensions/drm-harness ci
npm --prefix extensions/drm-harness run compile
Push-Location extensions/drm-harness
npx --yes "@vscode/vsce@4" package
Invoke-Item .
Pop-Location
```

c. Open `https://marketplace.visualstudio.com/manage` and select **DanMoisan**.

d. Select **New extension**, then **Visual Studio Code**.

e. Drag the new `drm-harness-<version>.vsix` file from the folder onto the page and confirm the upload.

f. Wait until the page shows the version as published. This can take several minutes. Then go to step 7.

### Case C: the extension workflow stopped waiting for npm

Use this case if the step **Wait for the pinned MCP server version on npm** failed. Nothing was published to the Marketplace, so trying again is safe.

a. Check that npm lists the new version:

```powershell
$version = (Get-Content packages/mcp-server/package.json -Raw | ConvertFrom-Json).version
npm view "@dmoisan/drm-harness-mcp@$version" version
```

b. If it prints the version, run the workflow again and return to step 6c. If it prints an error, use case A.

```powershell
$extRun = gh run list --workflow publish-extension.yml --branch "v$version" --limit 1 --json databaseId --jq '.[0].databaseId'
gh run rerun $extRun --failed
```

### Case D: anything else

Copy this prompt into a Claude Code session in this repository:

```text
The drm-harness release failed. I am following
.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md.

Find the cause. Check the open version update pull request, the latest runs of
publish-mcp-npm.yml and publish-extension.yml, the release tags on origin, and the
published versions on npm and the Visual Studio Marketplace.

Only read. Do not publish, push or delete a tag, merge, or change a file.

Tell me in plain language what failed, whether the version number has been used up,
and which step of the runbook to return to. Give me the exact PowerShell commands to run.
```

## Step 9: Finish the release

a. Remove the temporary setting that makes Claude Code run the MCP server from this folder. From now on it uses the published package.

```powershell
claude mcp remove drm-harness -s local
```

If it says that no such server exists, the setting is already gone.

b. Delete the two old publishing tokens from GitHub. No workflow uses them now.

```powershell
gh secret delete VSCE_PAT
gh secret delete NPM_TOKEN
```

c. Optional: block token publishing for the npm package. Run the command below and sign in as `dmoisan`. Select **Settings**, then **Publishing access**, then **Require two-factor authentication and disallow tokens**, then **Update Package Settings**.

```powershell
Start-Process "https://www.npmjs.com/package/@dmoisan/drm-harness-mcp"
```

d. Record the result. Copy this prompt into a Claude Code session in this repository:

```text
Steps 3 to 9 of
.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md
are done. Confirm on npm and the Visual Studio Marketplace that the new version is
published. Then set rows 2 and 3 of the "Start here" table to Complete in that file and
in docs/drm-harness-rename-runbook.md. The "Start here" sections of both files must stay
identical. Open a pull request, and merge it when its checks pass.
```

Next: open the rename runbook (`docs/drm-harness-rename-runbook.md`) and do Stages 0 and 1. Then return here for step 11.

## Step 10: Deprecate the old npm package (deferred)

Do this when you can sign in to the npm account `danmoisan` again. It does not hold up any other step.

a. Sign in as `danmoisan`:

```powershell
npm logout
npm login
npm whoami
```

The last line must be `danmoisan`.

b. Deprecate the old package. If npm asks for a code, enter the one from your second factor.

```powershell
npm deprecate "@danmoisan/drm-copilot-mcp" "This package was renamed. Use @dmoisan/drm-harness-mcp instead. @danmoisan/drm-copilot-mcp receives no further releases."
```

c. Check the result. It must print the message from b.

```powershell
npm view "@danmoisan/drm-copilot-mcp" deprecated
```

d. Sign back in as `dmoisan`:

```powershell
npm logout
npm login
npm whoami
```

You are done when the last line is `dmoisan`. People who already use the old package can still install it, and they now see the message.

## Step 11: Deprecate the old VS Code extension

Do this after rename runbook Stage 1. It points users of the old extension to the new one.

a. Open the publisher page:

```powershell
Start-Process "https://marketplace.visualstudio.com/manage"
```

b. Sign in and select **DanMoisan**.

c. Find the old extension, **drm-copilot**, in the list. Make sure it is not `drm-harness`.

d. Open the actions for that extension and select **Deprecate**. Do not select **Unpublish** or **Remove**; those take the extension away from its users.

e. In the dialog, enter this as the replacement extension, then confirm:

```text
DanMoisan.drm-harness
```

You are done when the publisher page shows `drm-copilot` as deprecated. VS Code 1.149.0 and later show this to users.

**If you cannot find Deprecate:** contact Marketplace support from the publisher page. Microsoft announced this option on 2026-12-07 in `https://github.com/microsoft/vscode-discussions/discussions/1` and asks publishers not to post new requests in that thread.

## Step 12: Rename the GitHub repository

Open the rename runbook (`docs/drm-harness-rename-runbook.md`) and follow Stage 2, then Stages 3 to 5. Stage 2 sends you back here to repeat steps 5 to 7 for a second release.

## Background

You do not need this section to do the release.

- **Why the npm scope changed:** the account `danmoisan` is locked, and an npm scope belongs to one account. The new package is therefore under `@dmoisan` (issue #1286).
- **Why step 3 comes after step 2:** npm only accepts a publishing permission for a package that already exists.
- **Why the release tag check ignores older versions:** `config/release-reconciliation-floor.json` holds `2.0.4`, the last version published under the old name.
- **Why the old extension is not unpublished:** unpublishing removes it, instead of pointing its users to the new one.
- **Where this file must stay:** the rename runbook and `extensions/drm-harness/PUBLISHING.md` link to this path. Both runbooks must have the same **Start here** section, and a test checks this.
- **Sources, read on 2026-12-10:** `https://docs.npmjs.com/trusted-publishers`, `https://docs.npmjs.com/cli/v11/commands/npm-trust`, `https://code.visualstudio.com/api/working-with-extensions/publishing-extension`, and the discussion linked in step 11.
