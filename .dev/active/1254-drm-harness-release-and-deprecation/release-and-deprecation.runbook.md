# Release and Deprecation Runbook (issue #1254)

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

- Agent: a Claude Code or Codex session that the owner starts in this repository and instructs directly (a main-session agent). A helper agent that such a session starts is not meant.
- Owner: the repository owner, signed in with the personal npm, Microsoft, and GitHub accounts named in `### Before you start`.
- dist-tag: a label on an npm package that points at one version. `latest` is the version that `npm install` and `npx` use when no version is given. This runbook also uses the label `bootstrap`.
- Trusted publisher: a record on the settings page of an npm package that allows one GitHub Actions workflow of one repository to publish the package without a stored token.
- OIDC (OpenID Connect): the standard that a GitHub Actions run uses to prove to npm and to the Visual Studio Marketplace which repository and workflow is running. Trusted publishing relies on it.
- Provenance: a signed statement on the npm package page that names the repository and the workflow that built and published a version.
- Trusted Publishing policy: the Visual Studio Marketplace counterpart of the npm trusted publisher, created on the publisher management page.
- Epic and integration pull request: the rename was delivered as an epic, a set of related changes that were merged into one integration branch and then into `main` through one integration pull request (pull request #1283, merged on 2026-12-09).
- Decision labels: labels such as OD-1254-1 and H5 are decision identifiers from the spec and research files of this feature folder (`.dev/active/1254-drm-harness-release-and-deprecation/`). In this runbook each label is followed by the decision it names.

## About this runbook

This runbook is the one-time procedure for the first release of the renamed listings, `DanMoisan.drm-harness` on the Visual Studio Marketplace and `@dmoisan/drm-harness-mcp` on npm, and for the deprecation of the old listings. The owner's local cutover and the GitHub repository rename are in the rename runbook, `docs/drm-harness-rename-runbook.md`.

This runbook lives under `.dev/`, which the product rename guard does not scan (rule G1 in `scripts/product-rename/ProductRename.Surface.psm1`), so it can name the old listings. It stays at this path until step 12 is complete, because `docs/drm-harness-rename-runbook.md` names this path. A change that moves this feature folder updates the path in both runbooks, including both copies of `## Start here`, in the same change.

Each step in the ordered procedure carries an `Actor:` line:

- **Agent**: the agent (see `## Terms`) can perform the step on the owner's instruction, with the repository's own scripts, `gh`, `git`, and read-only registry and Marketplace queries. It needs no owner credential beyond the GitHub CLI login the session already uses.
- **Owner**: the step needs the owner's personal npm or Marketplace login, a one-time password, a settings page of a third-party service, or a post made under the owner's name. An agent cannot perform it, but it can prepare the command or text.
- **Agent, owner merges**: the agent performs the step, and the owner merges the pull request it opens, because an issue-less release pull request has no merge authorization record an agent can use.

## Decisions and context

Labels such as OD-1254-1 and H5 are decision identifiers from the spec and research files of this feature folder (see `## Terms`).

- OD-1254-1: `publish-extension.yml` uses Marketplace Trusted Publishing (`vsce publish --oidc`, job permissions `contents: read` and `id-token: write`), because the VS Code publishing documentation states that global Azure DevOps personal access tokens are retired on 2026-12-01.
- OD-1254-2: issue #723 (npm verify window) is already fixed in the tree: `publish-extension.yml` carries a tag-guarded gate step that waits for the pinned MCP server version on npm before the Marketplace publish. This runbook only records that a red `verify-published-releases` step after a green publish step is not a failed release (step 8).
- Issue #724 (Marketplace publish authentication) is fixed in the tree by OD-1254-1; the owner-side policy in step 4 is its prerequisite.
- Floor design decision: the reconciliation floor is an exclusive version floor stored in `config/release-reconciliation-floor.json` (key `version_floor`), copied once from `packages/mcp-server/package.json` when issue #1254 was implemented (value `2.0.4`). A floor read from the manifest at workflow run time would rise with every release bump and drop the newest tags from the daily sweep, so it is a data file. Tags at or below the floor belong to the pre-rename package and are not compared with the new package.
- First-publish window (H5): until step 6 publishes the release version, `.mcp.json` (`npx -y @dmoisan/drm-harness-mcp`, unpinned) resolves the `latest` dist-tag, which is the placeholder `2.0.5-bootstrap.0` without an executable, and the Codex configuration pin names `@dmoisan/drm-harness-mcp@2.0.4`, which does not exist. MCP sessions in this repository cannot start the server in that window. Mitigation: run steps 3 to 7 on one day; `Invoke-FullRelease.ps1` rewrites both pins in the version bump pull request (step 5).
- The release version is the next patch version produced by the existing automation. Both old tags `v2.0.1` and `mcp-server-v2.0.1` already exist. A hand-edited bump is not used.
- `vsce unpublish` is rejected as a deprecation mechanism: it removes the listing and its install history instead of pointing users at the replacement.
- Package scope move (issue #1286): on 2026-12-10 the MCP package moved from the `@danmoisan` scope to `@dmoisan/drm-harness-mcp`. The owner lost access to the npm account `danmoisan`, which owns the `@danmoisan` scope, and an npm scope belongs to one account, so the new account `dmoisan` cannot publish under `@danmoisan`. Neither package name had been published, and the new name was confirmed free on 2026-12-10 before step 2. The old package `@danmoisan/drm-copilot-mcp` stays under `danmoisan`, so its deprecation (step 10) waits until the owner regains that account.

## Token-scope findings and owner actions

Values and scopes of secrets are not readable by an agent; every check in this section is owner-only.

| Finding | Owner action |
| --- | --- |
| `VSCE_PAT`: no workflow uses it after this change. Global Azure DevOps personal access tokens retire on 2026-12-01, so a token minted from `PUBLISHING.md` instructions would stop working. | Confirm that no workflow or script needs the secret, then delete the repository secret `VSCE_PAT` after the first OIDC publish succeeds. The manual first-publish fallback in step 4 does not need a repository secret. |
| `NPM_TOKEN`: no workflow uses it, and the guard test `test_workflow_npm_token_guard.py` forbids `NPM_TOKEN` and `NODE_AUTH_TOKEN` in any workflow. | None. Step 2 was done with an interactive login on 2026-12-10. |
| npm trusted-publisher record for `@dmoisan/drm-harness-mcp` does not exist yet. | Create it in step 3. |
| Marketplace Trusted Publishing policy for `publish-extension.yml` does not exist yet. | Create it in step 4. |

## Ordered procedure

Each step lists its verification check. The order in which the steps run is decided by the sequence table in `## Start here`.

1. Preconditions. This step only reads state and changes nothing.
   - Status: complete on 2026-12-09 (`evidence/other/release-preconditions.2026-12-09T17-43.md` in this feature folder). The name `@dmoisan/drm-harness-mcp` was confirmed free on 2026-12-10 before step 2.
   - Actor: Agent.
   - Action: confirm each of the following, in this order:
     1. `main` contains the merge of the rename integration pull request, and the push-triggered `CI` run on that commit is green.
     2. Neither new name is taken. `npm view @dmoisan/drm-harness-mcp` returns 404, and the Marketplace page for `DanMoisan.drm-harness` returns HTTP 404.
     3. The repository is public. npm provenance statements are only produced for public repositories.
     4. Issues #723 (npm verify window) and #724 (Marketplace publish authentication) are closed, or their fixes are on `main`.
   - Check: a file `evidence/other/release-preconditions.<timestamp>.md` in this feature folder records each result with the command used and the UTC time.
2. Owner, npm: bootstrap the new package.
   - Status: complete on 2026-12-10. The owner published `@dmoisan/drm-harness-mcp@2.0.5-bootstrap.0`.
   - Actor: Owner. The publish runs from the owner's local npm login.
   - Action: trusted publishing is package-scoped and cannot be configured before the package exists, and no workflow may use a token, so the owner published a placeholder from a local login with a non-colliding prerelease version and the dist-tag `bootstrap`.
   - Instructions: `### Owner step 2` under `## Owner instructions` (kept as the record of what was done).
   - Check: registry state after the step: the dist-tags `latest` and `bootstrap` both point to `2.0.5-bootstrap.0`, and the registry also lists a version `0.0.0-stage`, which npm created because the command-line publish was held for approval and approved on the npm website. Consequence: until step 6 publishes the release version, `latest` is the placeholder, which has no executable (see H5).
3. Owner, npm: create the trusted-publisher record for `publish-mcp-npm.yml`.
   - Actor: Owner (npm package settings page, signed in as `dmoisan`).
   - Action: repository owner `drmoisan`, repository `drm-copilot` (rename runbook Stage 2 replaces this record after the repository rename), workflow file `publish-mcp-npm.yml`, environment field empty (no workflow uses `environment:`), and the allowed action `npm publish` enabled, because the workflow runs `npm publish --provenance --access public`. The npm documentation states that a new configuration expires if its first successful publish does not happen within 2 days, so do this step on release day, immediately before step 5.
   - Instructions: `### Owner step 3` under `## Owner instructions`.
   - Check: the npm package settings page lists the record.
4. Owner, Marketplace: create the Trusted Publishing policy for `publish-extension.yml` on the `DanMoisan` publisher page.
   - Actor: Owner (Marketplace publisher page; the fallback manual publish also uses the owner's publisher login).
   - Action: create the policy with repository `drm-copilot`. Rename runbook Stage 2 replaces this policy after the repository rename.
   - Fallback: the policy is created in this step. If the step 6 extension publish job fails with an authorization error, the owner uploads the packaged extension manually (`### Owner step 4`), and later releases use the existing policy.
   - Instructions: `### Owner step 4` under `## Owner instructions`.
   - Check: the publisher page lists the policy.
5. Version bump.
   - Actor: Agent, owner merges.
   - Action: run `scripts/dev-tools/Invoke-FullRelease.ps1` (confirm token `yes`). It opens the version bump pull request (both manifests, lock files, both Codex pins). Merge it through the normal pull request gate. With `packages/mcp-server/package.json` at `2.0.4`, the release version is `2.0.5`. It is a different version from the placeholder `2.0.5-bootstrap.0`, and its publish moves `latest`.
   - Check: the pull request is merged on `main` and `packages/mcp-server/package.json` holds the next patch version.
6. Tag push.
   - Actor: Agent, only on the owner's explicit instruction, because the tag push is the publish and cannot be undone.
   - Action: from updated `main`, run `scripts/dev-tools/Invoke-ReleaseTagPush.ps1` (confirm token `yes`). It pushes `mcp-server-v<version>` first, verifies the run and the registry, checks that the Codex pin resolves, and then pushes `v<version>`. The tag `mcp-server-v*` triggers `publish-mcp-npm.yml`; `v*` triggers `publish-extension.yml`.
   - Check: both workflow runs finish green.
7. Verify both listings.
   - Actor: Agent.
   - Action: `npm view @dmoisan/drm-harness-mcp@<version> version` returns the version and the npm page shows the provenance statement; the Marketplace page for `DanMoisan.drm-harness` shows the version; dispatch `verify-published-releases.yml` with `gh workflow run verify-published-releases.yml`.
   - Check: the dispatched run ends green.
8. Recovery from a red verify step.
   - Actor: Agent. A step of the missed npm publish runbook that needs the owner's login stays with the owner.
   - Action: a red verify step after a green publish step is not a failed release. Query the registry for the version (do not re-publish), and follow `.dev/engineering/missed-npm-publish.runbook.md`, using `@dmoisan/drm-harness-mcp` as the package name in its commands. If the npm publish succeeded and the extension did not, push the paired extension tag `v<version>`.
   - Check: `npm view` returns the version and a re-dispatched verify run is green.
9. Gate for the rename runbook and the deprecations.
   - Actor: Agent.
   - Action: confirm that step 7 is green for both listings. After that, the owner runs rename runbook Stages 0 and 1 (`docs/drm-harness-rename-runbook.md`), then step 11. Step 10 is deferred until the owner regains the `danmoisan` npm account and does not block later rows. The sequence table in `## Start here` decides the order.
   - Check: the step 7 evidence exists for both listings.
10. Owner, npm: deprecate the old package.
    - Status: deferred until the owner regains the `danmoisan` npm account. Only the owner of the `@danmoisan` scope can deprecate `@danmoisan/drm-copilot-mcp`.
    - Actor: Owner (local npm login signed in as `danmoisan`, one-time password). An agent can verify the result.
    - Action: after `npm login` signed in as `danmoisan`, run this command, verbatim: `npm deprecate "@danmoisan/drm-copilot-mcp" "This package was renamed. Use @dmoisan/drm-harness-mcp instead. @danmoisan/drm-copilot-mcp receives no further releases."` Add `--otp <code>` when two-factor authentication is required. Trusted publishing covers `npm publish` only, so this is an owner action from a local login.
    - Instructions: `### Owner step 10` under `## Owner instructions`.
    - Check: the registry document of `@danmoisan/drm-copilot-mcp` shows a `deprecated` value on each version.
11. Owner, Marketplace: request deprecation of the old extension.
    - Actor: Owner (the request is posted under the publisher's own account).
    - Action: after rename runbook Stage 1 Verify passed (row 6 of `## Start here`), post this comment in the VS Code Deprecated extensions discussion thread: `Please mark DanMoisan.drm-copilot (https://marketplace.visualstudio.com/items?itemName=DanMoisan.drm-copilot) as deprecated in favor of the extension DanMoisan.drm-harness (https://marketplace.visualstudio.com/items?itemName=DanMoisan.drm-harness). Reason: the product was renamed from drm-copilot to drm-harness. I am the publisher of both. The new extension migrates settings and keeps the old command ids as deprecated aliases for one release.`
    - Instructions: `### Owner step 11` under `## Owner instructions`.
    - Check: the listing of the old extension later shows as deprecated in VS Code (the team processes the request manually).
12. Repository rename and publishing records.
    - Actor: Owner and Agent.
    - Procedure: rename runbook Stage 2 (`docs/drm-harness-rename-runbook.md`, `## Stage 2 - GitHub Repository Rename and Publishing Records`).
    - Check: Stage 2 Verify of that runbook.

## Owner instructions

Step-by-step instructions for every step whose actor is the owner. They assume no earlier experience with npm publishing, npm trusted publishing, or the Visual Studio Marketplace. Commands are for PowerShell on Windows; each command block is run in one PowerShell window, top to bottom.

Order and timing:

- The sequence table in `## Start here` decides the order.
- Steps 3 and 4 are done on release day, immediately before the agent starts step 5, because an npm trusted-publisher record that is not used for a successful publish within 2 days expires.
- Step 11 follows rename runbook Stages 0 and 1, which follow step 9.
- Step 10 is deferred until the owner regains the `danmoisan` npm account. It does not block later rows of the sequence table.

### Before you start

1. Accounts you need:
   - The npm account `dmoisan`, which owns the `@dmoisan` scope. You use it for step 3 and for rename runbook Stage 2.
   - The npm account `danmoisan`, only for the deferred step 10.
   - The Microsoft account that owns the `DanMoisan` publisher on the Visual Studio Marketplace.
   - The GitHub account `drmoisan`.
2. Check that Node.js and npm are installed. In PowerShell, run `node --version` and `npm --version`. Each prints a version number. If either command is not found, install the LTS version of Node.js from `https://nodejs.org` and open a new PowerShell window.
3. Have the second factor of your npm account at hand: the authenticator app, the passkey, or the security key. npm asks for it when you sign in, publish, or deprecate.

### Owner step 2: publish the placeholder package

Status: completed on 2026-12-10. Do not repeat this step.

Registry state after this step, recorded as status: the dist-tags `latest` and `bootstrap` both point to `2.0.5-bootstrap.0`. npm held the command-line publish for approval on the npm website, the owner approved it there, and npm recorded an extra version `0.0.0-stage`.

The instructions below are the record of what was done. Purpose: npm only lets you configure trusted publishing for a package that already exists. This step created `@dmoisan/drm-harness-mcp` with a placeholder version that contains only a README.

1. Sign in at `https://www.npmjs.com` as `dmoisan`.
   - If the account does not exist, create it first at `https://www.npmjs.com/signup`: enter the user name `dmoisan`, your email address, and a password, accept the terms, and select **Create An Account**.
   - If npm asks you to verify your email address, open the email that npm sent and select the verification link. npm does not let an account publish until its email address is verified.
   - Turn on two-factor authentication: select your profile picture, then **Account**, then **Two-Factor Authentication**, then **Enable 2FA**, and enter your password. When npm offers an authenticator app, choose it rather than only a security key: scan the QR code with the authenticator app and enter the six-digit code it shows. Keep the default level, which asks for the second factor for authorization and for writes. Reason: a lost security key locked the previous npm account.
   - If npm offers only a security key or passkey, register a synced passkey, one that is stored on your phone or in a password manager, instead of a single physical key. Add a second key where npm offers it.
   - npm then shows recovery codes. Save them in a safe place, for example a password manager or a printed copy kept apart from your phone and keys. Each code works once. Then select **Go back to settings**.
2. Create a folder outside the repository and open it in a terminal:

   ```powershell
   New-Item -ItemType Directory -Force "$HOME\drm-harness-mcp-bootstrap" | Out-Null
   Set-Location "$HOME\drm-harness-mcp-bootstrap"
   ```

3. Create the package files. The version `2.0.5-bootstrap.0` assumes that `version` in `packages/mcp-server/package.json` is still `2.0.4`.

   ```powershell
   npm init -y
   npm pkg set name=@dmoisan/drm-harness-mcp version=2.0.5-bootstrap.0 license=MIT
   npm pkg set description="Placeholder that reserves the package name. Do not install this version."
   npm pkg delete main scripts keywords
   Set-Content README.md "# @dmoisan/drm-harness-mcp (placeholder)`n`nThis version only reserves the package name. Install a version without the -bootstrap suffix."
   ```

4. Check what would be published, without publishing:

   ```powershell
   npm publish --dry-run --access public --tag bootstrap
   ```

   Check the output: the name is `@dmoisan/drm-harness-mcp`, the version is `2.0.5-bootstrap.0`, the tag is `bootstrap`, and the file list holds only `package.json` and `README.md`. If anything differs, repeat item 3 of this list.
5. Sign in to npm in the terminal. If another npm account is signed in, run `npm logout` first. Run `npm login`. It prints a URL and offers to open the browser; press Enter, sign in as `dmoisan` in the browser, and return to PowerShell. Then run `npm whoami`; it prints `dmoisan`.
6. Publish:

   ```powershell
   npm publish --access public --tag bootstrap
   ```

   `--access public` is required the first time a scoped package is published; without it npm rejects the publish. `--tag bootstrap` adds the `bootstrap` label to the version; because this was the first publish of the package, npm also set `latest` to the placeholder (see item 7). If npm asks for the code from your authenticator app or opens the browser for a passkey or security key, complete it. The last line of the output is `+ @dmoisan/drm-harness-mcp@2.0.5-bootstrap.0`. npm can also hold the publish for approval on its website; in that case it prints a link, and you open it, sign in as `dmoisan`, and approve the publish there.
7. Verify:

   ```powershell
   npm view @dmoisan/drm-harness-mcp dist-tags
   ```

   The expected output is `{ latest: '2.0.5-bootstrap.0', bootstrap: '2.0.5-bootstrap.0' }`. npm sets `latest` on the first publish of a new package, so `latest` also points to the placeholder until step 6.
8. Tell the agent that step 2 is done. The folder `drm-harness-mcp-bootstrap` can be deleted afterward.

If the publish fails with `E403` and a message that the name is taken or that you have no permission, stop and report the full message to the agent; do not try another name.

### Owner step 3: add the npm trusted publisher

Purpose: this lets the GitHub workflow `publish-mcp-npm.yml` publish the package without any stored token.

1. In a browser, sign in at `https://www.npmjs.com` as `dmoisan`.
2. Open `https://www.npmjs.com/package/@dmoisan/drm-harness-mcp` and select the **Settings** tab. If no Settings tab is shown, you are not signed in as an owner of the package.
3. Find the **Trusted Publisher** section. Under **Select your publisher**, select **GitHub Actions**.
4. Fill in the form exactly as follows. Values are case-sensitive.

   | Field | Value |
   | --- | --- |
   | Organization or user | `drmoisan` |
   | Repository | `drm-copilot` |
   | Workflow filename | `publish-mcp-npm.yml` (the file name only, not a path) |
   | Environment name | leave empty |
   | Allowed actions | enable **npm publish**. Leave **npm dist-tag** disabled. |

   The repository name is `drm-copilot` until rename runbook Stage 2 (`docs/drm-harness-rename-runbook.md`) replaces this record.
5. Save the form with the button at the bottom of it. npm does not check the values when you save, so read them again in the saved entry.
6. Tell the agent that step 3 is done. The agent starts step 5 only after you have also reported step 4 done. The first successful publish in step 6 must happen within 2 days, or the record expires and has to be deleted and created again.

Optional, after step 7 is green: under **Settings**, then **Publishing access**, select **Require two-factor authentication and disallow tokens**, then **Update Package Settings**. The npm documentation recommends this once trusted publishing works. Your own `npm login` keeps working.

### Owner step 4: add the Marketplace Trusted Publishing policy

Purpose: this lets the GitHub workflow `publish-extension.yml` publish the extension to the Visual Studio Marketplace without a personal access token.

1. In a browser, open `https://marketplace.visualstudio.com/manage` and sign in with the Microsoft account that owns the `DanMoisan` publisher.
2. If more than one publisher is listed, select **DanMoisan**.
3. Select **Trusted Publishing**, then expand **Create**.
4. Fill in the form:

   | Field | Value |
   | --- | --- |
   | Policy name | `drm-harness release workflow` |
   | Repository owner | `drmoisan` |
   | Repository | `drm-copilot` |
   | Workflow | `publish-extension.yml` |
   | Environment | leave empty |

   Rename runbook Stage 2 (`docs/drm-harness-rename-runbook.md`) replaces this policy after the repository rename.
5. Select **Create**. The policy appears in the list.
6. Tell the agent that step 4 is done.

The VS Code documentation does not state whether a policy can authorize the first publish of an extension name that does not exist yet. If the extension publish job of step 6 fails with an authorization error, the agent reports it and builds the extension package file (`drm-harness-<version>.vsix`). Then upload it yourself:

1. Open `https://marketplace.visualstudio.com/manage` and select **DanMoisan**.
2. Select **New extension**, then **Visual Studio Code**.
3. Drag the `.vsix` file into the upload area, or browse to it, and confirm the upload.
4. The Marketplace verifies the package, which can take several minutes. When the status shows the version as published, tell the agent. Later releases use the policy.

### Owner step 10: deprecate the old npm package

Status: deferred until the owner regains the `danmoisan` npm account. Do this only after the account is accessible again and the agent has reported step 7 green for both listings.

1. Open PowerShell, run `npm login`, and sign in as `danmoisan` in the browser. Then run `npm whoami`; it prints `danmoisan`.
2. Run the command exactly as written, on one line:

   ```powershell
   npm deprecate "@danmoisan/drm-copilot-mcp" "This package was renamed. Use @dmoisan/drm-harness-mcp instead. @danmoisan/drm-copilot-mcp receives no further releases."
   ```

   If npm asks for a one-time password, enter it. If it fails with `EOTP`, add `--otp <code>` with the current code from your authenticator app and run it again.
3. Verify: `npm view @danmoisan/drm-copilot-mcp deprecated` prints the message. Users who install the old package now see it as a warning. The old versions stay installable.
4. Run `npm logout`, so that later npm commands do not run as `danmoisan`.

### Owner step 11: request deprecation of the old extension

Do this after rename runbook Stage 1 Verify passed (row 6 of `## Start here`). By then step 7 is green for both listings, which matters because the request points users to the new extension.

1. Sign in to `https://github.com` as `drmoisan`.
2. Open `https://github.com/microsoft/vscode-discussions/discussions/1`, the thread titled "Deprecated extensions". The VS Code documentation names this thread as the way to deprecate an extension.
3. Scroll to the comment box at the bottom of the page and paste the request text from step 11 of the ordered procedure.
4. Select **Comment**.
5. The VS Code team processes requests by hand. It may contact the publisher's email address to confirm ownership; answer from that address. There is no fixed processing time. Once processed, VS Code shows the old extension with a strike-through and offers to switch users to `DanMoisan.drm-harness`. Installed copies are not migrated automatically.

### Owner step 12: rename the repository and update the publishing records

Follow rename runbook Stage 2 (`docs/drm-harness-rename-runbook.md`, `## Stage 2 - GitHub Repository Rename and Publishing Records`).
