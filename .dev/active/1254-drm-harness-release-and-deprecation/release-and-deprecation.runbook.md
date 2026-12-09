# Release and Deprecation Runbook (issue #1254)

This runbook is the one-time procedure for the first release of the renamed listings, `DanMoisan.drm-harness` on the Visual Studio Marketplace and `@danmoisan/drm-harness-mcp` on npm, and for the deprecation of the old listings. It is the only file that names the old listings. It lives in the feature folder because the rename tool excludes the epic child folders during the epic and `.dev/completed/` and `.dev/archive/` afterward (decision D1a).

Executor of every step: the repository owner, or a main-session run on the owner's instruction, after the integration pull request into `main` has merged. No step runs during the epic (decision P5). The agent that wrote this runbook performed no publish, tag push, deprecation, or token action.

Each step in the ordered procedure carries an `Actor:` line:

- **Agent**: a main-session agent can perform the step on the owner's instruction, with the repository's own scripts, `gh`, `git`, and read-only registry and Marketplace queries. It needs no owner credential beyond the GitHub CLI login the session already uses.
- **Owner**: the step needs the owner's personal npm or Marketplace login, a one-time password, a settings page of a third-party service, or a post made under the owner's name. An agent cannot perform it, but it can prepare the command or text.
- **Agent, owner merges**: the agent performs the step, and the owner merges the pull request it opens, because an issue-less release pull request has no merge authorization record an agent can use.

## Decisions and context

- OD-1254-1: `publish-extension.yml` uses Marketplace Trusted Publishing (`vsce publish --oidc`, job permissions `contents: read` and `id-token: write`), because the VS Code publishing documentation states that global Azure DevOps personal access tokens are retired on 2026-12-01.
- OD-1254-2: issue #723 (npm verify window) is already fixed in the tree: `publish-extension.yml` carries a tag-guarded gate step that waits for the pinned MCP server version on npm before the Marketplace publish. This runbook only records that a red `verify-published-releases` step after a green publish step is not a failed release (step 8).
- Issue #724 (Marketplace publish authentication) is fixed in the tree by OD-1254-1; the owner-side policy in step 4 is its prerequisite.
- Floor design decision: the reconciliation floor is an exclusive version floor stored in `config/release-reconciliation-floor.json` (key `version_floor`), copied once from `packages/mcp-server/package.json` when this child executed (value `2.0.4`). A floor read from the manifest at workflow run time would rise with every release bump and drop the newest tags from the daily sweep, so it is a data file. Tags at or below the floor belong to the pre-rename package and are not compared with the new package.
- First-publish window (H5): after the integration pull request merges, `.mcp.json` (unpinned package reference) and the Codex configuration pin (a pinned package version) point at a version of `@danmoisan/drm-harness-mcp` that does not exist until the first publish. Claude Code sessions started in the repository cannot start the MCP server in that window. Mitigation: do step 2 a day earlier and steps 3 to 7 on the day of the merge; `Invoke-FullRelease.ps1` rewrites the pins in the version bump pull request (step 5).
- The release version is the next patch version produced by the existing automation. Both old tags `v2.0.1` and `mcp-server-v2.0.1` already exist. A hand-edited bump is not used.
- `vsce unpublish` is rejected as a deprecation mechanism: it removes the listing and its install history instead of pointing users at the replacement.

## Token-scope findings and owner actions

Values and scopes of secrets are not readable by an agent; every check in this section is owner-only.

| Finding | Owner action |
| --- | --- |
| `VSCE_PAT`: no workflow uses it after this change. Global Azure DevOps personal access tokens retire on 2026-12-01, so a token minted from `PUBLISHING.md` instructions would stop working. | Confirm that no workflow or script needs the secret, then delete the repository secret `VSCE_PAT` after the first OIDC publish succeeds. The manual first-publish fallback in step 4 does not need a repository secret. |
| `NPM_TOKEN`: no workflow uses it, and the guard test `test_workflow_npm_token_guard.py` forbids `NPM_TOKEN` and `NODE_AUTH_TOKEN` in any workflow. It matters only for a token-based bootstrap of the new package name. | If the bootstrap in step 2 uses a token instead of an interactive login, confirm that its packages-and-scopes setting covers `@danmoisan/drm-harness-mcp` (or the `@danmoisan` scope) with read and write. Otherwise no action. |
| npm trusted-publisher record for the new package does not exist yet. | Create it in step 3. |
| Marketplace Trusted Publishing policy for `publish-extension.yml` does not exist yet. | Create it in step 4. |

## Ordered procedure

Each step lists its verification check.

1. Preconditions. This step only reads state and changes nothing.
   - Actor: Agent.
   - Action: confirm each of the following, in this order:
     1. `main` contains the merge of the rename integration pull request, and the push-triggered `CI` run on that commit is green.
     2. Neither new name is taken. `npm view @danmoisan/drm-harness-mcp` returns 404, and the Marketplace page for `DanMoisan.drm-harness` returns HTTP 404. After step 2 has run, the npm query returns the bootstrap version instead, which is expected.
     3. The repository is public. npm provenance statements are only produced for public repositories.
     4. Issues #723 (npm verify window) and #724 (Marketplace publish authentication) are closed, or their fixes are on `main`.
   - Check: a file `evidence/other/release-preconditions.<timestamp>.md` in this feature folder records each result with the command used and the UTC time.
2. Owner, npm: bootstrap the new package.
   - Actor: Owner. The publish runs from the owner's local npm login. An agent can prepare the placeholder package and the exact command.
   - Action: trusted publishing is package-scoped and cannot be configured before the package exists, and no workflow may use a token, so the owner publishes a placeholder from a local login with a non-colliding prerelease version and a non-`latest` dist-tag (`--tag bootstrap`), for example a `-bootstrap.0` prerelease of the current version.
   - Instructions: `### Owner step 2` under `## Owner instructions`.
   - Check: the registry document for `@danmoisan/drm-harness-mcp` returns metadata with the bootstrap version and the `bootstrap` dist-tag. The npm documentation does not state whether the registry also sets `latest` on the first publish of a new package. If it does, the placeholder is `latest` until step 6 publishes the real version, which moves `latest`; that is acceptable, because nothing can use the package name before then in any case.
3. Owner, npm: create the trusted-publisher record for `publish-mcp-npm.yml`.
   - Actor: Owner (npm package settings page).
   - Action: repository owner `drmoisan`, repository `drm-copilot` while the repository rename (D3) has not happened, workflow file `publish-mcp-npm.yml`, environment field empty (no workflow uses `environment:`), and the allowed action `npm publish` enabled, because the workflow runs `npm publish --provenance --access public`. The npm documentation states that a new configuration expires if its first successful publish does not happen within 2 days, so do this step on the day of the tag push.
   - Instructions: `### Owner step 3` under `## Owner instructions`.
   - Check: the npm package settings page lists the record.
4. Owner, Marketplace: create the Trusted Publishing policy for `publish-extension.yml` on the `DanMoisan` publisher page.
   - Actor: Owner (Marketplace publisher page; the fallback manual publish also uses the owner's publisher login).
   - Fallback: if a policy cannot authorize the first publish of a new extension name, the owner performs a manual first publish of the packaged extension with an interactive publisher login, then creates the policy before the next release.
   - Instructions: `### Owner step 4` under `## Owner instructions`.
   - Check: the publisher page lists the policy, or the manual publish shows the version on the Marketplace page.
5. Version bump.
   - Actor: Agent, owner merges.
   - Action: run `scripts/dev-tools/Invoke-FullRelease.ps1` (confirm token `yes`). It opens the version bump pull request (both manifests, lock files, both Codex pins). Merge it through the normal pull request gate.
   - Check: the pull request is merged on `main` and `packages/mcp-server/package.json` holds the next patch version.
6. Tag push.
   - Actor: Agent, only on the owner's explicit instruction, because the tag push is the publish and cannot be undone.
   - Action: from updated `main`, run `scripts/dev-tools/Invoke-ReleaseTagPush.ps1` (confirm token `yes`). It pushes `mcp-server-v<version>` first, verifies the run and the registry, checks that the Codex pin resolves, and then pushes `v<version>`. The tag `mcp-server-v*` triggers `publish-mcp-npm.yml`; `v*` triggers `publish-extension.yml`.
   - Check: both workflow runs finish green.
7. Verify both listings.
   - Actor: Agent.
   - Action: `npm view @danmoisan/drm-harness-mcp@<version> version` returns the version and the npm page shows the provenance statement; the Marketplace page for `DanMoisan.drm-harness` shows the version; dispatch `verify-published-releases.yml` with `gh workflow run verify-published-releases.yml`.
   - Check: the dispatched run ends green.
8. Recovery from a red verify step.
   - Actor: Agent. A step of the missed npm publish runbook that needs the owner's login stays with the owner.
   - Action: a red verify step after a green publish step is not a failed release. Query the registry for the version (do not re-publish), and follow the missed npm publish runbook under `.dev/engineering/`. If the npm publish succeeded and the extension did not, push the paired extension tag `v<version>`.
   - Check: `npm view` returns the version and a re-dispatched verify run is green.
9. Gate for deprecation.
   - Actor: Agent.
   - Action: continue to steps 10 and 11 only after step 7 is green for both listings.
   - Check: the step 7 evidence exists for both listings.
10. Owner, npm: deprecate the old package. Actor: Owner (local npm login, one-time password). An agent can verify the result. Command, verbatim:

    `npm deprecate "@danmoisan/drm-copilot-mcp" "This package was renamed. Use @danmoisan/drm-harness-mcp instead. @danmoisan/drm-copilot-mcp receives no further releases."`

    Add `--otp <code>` when two-factor authentication is required. Trusted publishing covers `npm publish` only, so this is an owner action from a local login. Instructions: `### Owner step 10` under `## Owner instructions`.
    - Check: the registry document of `@danmoisan/drm-copilot-mcp` shows a `deprecated` value on each version.
11. Owner, Marketplace: request deprecation of the old extension. Actor: Owner (the request is posted under the publisher's own account). Post this comment in the VS Code Deprecated extensions discussion thread:

    `Please mark DanMoisan.drm-copilot (https://marketplace.visualstudio.com/items?itemName=DanMoisan.drm-copilot) as deprecated in favor of the extension DanMoisan.drm-harness (https://marketplace.visualstudio.com/items?itemName=DanMoisan.drm-harness). Reason: the product was renamed from drm-copilot to drm-harness. I am the publisher of both. The new extension migrates settings and keeps the old command ids as deprecated aliases for one release.`

    If the repository rename (D3) has already happened, use the repository name at that time in any source-repository field of the request. Instructions: `### Owner step 11` under `## Owner instructions`.
    - Check: the listing of the old extension later shows as deprecated in VS Code (the team processes the request manually).
12. Handoff after the repository rename (D3), owned by the rename runbook child.
   - Actor: split. Owner: rename the repository and update the npm trusted-publisher record and the Marketplace policy. Agent: update the manifest URLs through a pull request and run the next release through steps 5 to 7.
    - Action: after the repository is renamed, update the npm trusted-publisher record (step 3) and the Marketplace policy (step 4) to the new repository name, update the `repository`, `bugs`, and `homepage` URLs in both manifests, and publish the next release. npm provenance and OIDC identify the repository by name, so a stale record or URL fails the next publish; the provenance URL-match behavior is not verified here and is confirmed at execution.
    - Check: the next release publishes green from the renamed repository.
    - Instructions: `### Owner step 12` under `## Owner instructions`.

## Owner instructions

Step-by-step instructions for every step whose actor is the owner. They assume no earlier experience with npm publishing, npm trusted publishing, or the Visual Studio Marketplace. Commands are for PowerShell on Windows; each command block is run in one PowerShell window, top to bottom.

Order and timing:

- Step 2 can be done at any time.
- Steps 3 and 4 are done on release day, immediately before the agent starts step 5. An npm trusted-publisher record that has not been used for a successful publish within 2 days expires.
- Steps 10 and 11 are done only after the agent reports step 7 green for both listings.

### Before you start

1. Accounts you need:
   - The npm account that owns the `@danmoisan` scope. Its user name is `danmoisan`.
   - The Microsoft account that owns the `DanMoisan` publisher on the Visual Studio Marketplace.
   - The GitHub account `drmoisan`.
2. Check that Node.js and npm are installed. In PowerShell, run `node --version` and `npm --version`. Each prints a version number. If either command is not found, install the LTS version of Node.js from `https://nodejs.org` and open a new PowerShell window.
3. If your npm account uses two-factor authentication, have the authenticator app or security key at hand. npm asks for it when you publish or deprecate.

### Owner step 2: publish the placeholder package

Purpose: npm only lets you configure trusted publishing for a package that already exists. This step creates `@danmoisan/drm-harness-mcp` with a placeholder version that contains only a README.

1. Create an empty folder outside the repository and open it:

   ```powershell
   New-Item -ItemType Directory -Force "$HOME\drm-harness-mcp-bootstrap" | Out-Null
   Set-Location "$HOME\drm-harness-mcp-bootstrap"
   ```

2. Create the package files:

   ```powershell
   npm init -y
   npm pkg set name=@danmoisan/drm-harness-mcp version=2.0.5-bootstrap.0 license=MIT
   npm pkg set description="Placeholder that reserves the package name. Do not install this version."
   npm pkg delete main scripts keywords
   Set-Content README.md "# @danmoisan/drm-harness-mcp (placeholder)`n`nThis version only reserves the package name. Install a version without the -bootstrap suffix."
   ```

3. Check what would be published, without publishing:

   ```powershell
   npm publish --dry-run --access public --tag bootstrap
   ```

   The output lists `package.json` and `README.md`, the name `@danmoisan/drm-harness-mcp`, and the version `2.0.5-bootstrap.0`. If the name or the version differs, repeat step 2 of this list.
4. Sign in to npm. Run `npm login`. It prints a URL and offers to open the browser; press Enter, sign in as `danmoisan` in the browser, and return to PowerShell. Then run `npm whoami`; it prints `danmoisan`.
5. Publish:

   ```powershell
   npm publish --access public --tag bootstrap
   ```

   `--access public` is required the first time a scoped package is published; without it npm rejects the publish. `--tag bootstrap` labels the version so that it is not offered as the normal version. If npm asks for a one-time password or opens the browser for a security key, complete it. The last line of the output starts with `+ @danmoisan/drm-harness-mcp@2.0.5-bootstrap.0`.
6. Verify:

   ```powershell
   npm view @danmoisan/drm-harness-mcp dist-tags
   ```

   The output contains `bootstrap: '2.0.5-bootstrap.0'`. It may also show `latest: '2.0.5-bootstrap.0'`; that is acceptable (see the check of step 2 in the ordered procedure).
7. Tell the agent that step 2 is done. The folder `drm-harness-mcp-bootstrap` can be deleted afterward.

If the publish fails with `E403` and a message that the name is taken or that you have no permission, stop and report the full message to the agent; do not try another name.

### Owner step 3: add the npm trusted publisher

Purpose: this lets the GitHub workflow `publish-mcp-npm.yml` publish the package without any stored token.

1. In a browser, sign in at `https://www.npmjs.com` as `danmoisan`.
2. Open `https://www.npmjs.com/package/@danmoisan/drm-harness-mcp` and select the **Settings** tab. If no Settings tab is shown, you are not signed in as an owner of the package.
3. Find the **Trusted Publisher** section. Under **Select your publisher**, select **GitHub Actions**.
4. Fill in the form exactly as follows. Values are case-sensitive.

   | Field | Value |
   | --- | --- |
   | Organization or user | `drmoisan` |
   | Repository | `drm-copilot` |
   | Workflow filename | `publish-mcp-npm.yml` (the file name only, not a path) |
   | Environment name | leave empty |
   | Allowed actions | enable **npm publish**. Leave **npm dist-tag** disabled. |

   The repository name is `drm-copilot` until the GitHub repository is renamed in step 12.
5. Save the form with the button at the bottom of it. npm does not check the values when you save, so read them again in the saved entry.
6. Tell the agent that step 3 is done. The agent then starts step 5. The first successful publish in step 6 must happen within 2 days, or the record expires and has to be deleted and created again.

Optional, after step 7 is green: under **Settings**, then **Publishing access**, select **Require two-factor authentication and disallow tokens**, then **Update Package Settings**. The npm documentation recommends this once trusted publishing works. Your own `npm login` keeps working for step 10.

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

5. Select **Create**. The policy appears in the list.
6. Tell the agent that step 4 is done.

The VS Code documentation does not state whether a policy can authorize the first publish of an extension name that does not exist yet. If the extension publish job of step 6 fails with an authorization error, the agent reports it and builds the extension package file (`drm-harness-<version>.vsix`). Then upload it yourself:

1. Open `https://marketplace.visualstudio.com/manage` and select **DanMoisan**.
2. Select **New extension**, then **Visual Studio Code**.
3. Drag the `.vsix` file into the upload area, or browse to it, and confirm the upload.
4. The Marketplace verifies the package, which can take several minutes. When the status shows the version as published, tell the agent. Later releases use the policy.

### Owner step 10: deprecate the old npm package

Do this only after the agent reports step 7 green for both listings.

1. Open PowerShell and run `npm whoami`. If it does not print `danmoisan`, run `npm login` as in step 2.
2. Run the command exactly as written, on one line:

   ```powershell
   npm deprecate "@danmoisan/drm-copilot-mcp" "This package was renamed. Use @danmoisan/drm-harness-mcp instead. @danmoisan/drm-copilot-mcp receives no further releases."
   ```

   If npm asks for a one-time password, enter it. If it fails with `EOTP`, add `--otp <code>` with the current code from your authenticator app and run it again.
3. Verify: `npm view @danmoisan/drm-copilot-mcp deprecated` prints the message. Users who install the old package now see it as a warning. The old versions stay installable.

### Owner step 11: request deprecation of the old extension

Do this only after the agent reports step 7 green for both listings, because the request points users to the new extension.

1. Sign in to `https://github.com` as `drmoisan`.
2. Open `https://github.com/microsoft/vscode-discussions/discussions/1`, the thread titled "Deprecated extensions". The VS Code documentation names this thread as the way to deprecate an extension.
3. Scroll to the comment box at the bottom of the page and paste the request text from step 11 of the ordered procedure.
4. Select **Comment**.
5. The VS Code team processes requests by hand. It may contact the publisher's email address to confirm ownership; answer from that address. There is no fixed processing time. Once processed, VS Code shows the old extension with a strike-through and offers to switch users to `DanMoisan.drm-harness`. Installed copies are not migrated automatically.

### Owner step 12: rename the repository and update the publishing records

Do this when you are ready to rename the GitHub repository, and plan the next release for the same day or the day after.

1. Rename the repository:
   1. Open `https://github.com/drmoisan/drm-copilot` and select **Settings**.
   2. Under **General**, change **Repository name** to the new name and select **Rename**.
   3. GitHub redirects the old URL to the new one, so existing clones keep working. To point your local clone at the new URL, run `git remote set-url origin https://github.com/drmoisan/<new-name>.git` in the repository folder.
2. Replace the npm trusted-publisher record. npm records cannot be edited.
   1. Open the package **Settings** tab as in step 3, delete the existing GitHub Actions record, and create a new one with the same values except **Repository**, which is the new repository name.
   2. The new record also expires if it is not used for a successful publish within 2 days, so tell the agent to run the next release (steps 5 to 7) within that time.
3. Replace the Marketplace policy. Open **Trusted Publishing** for **DanMoisan** as in step 4, create a policy with the new repository name, and delete the old policy.
4. Tell the agent that step 12 is done. The agent updates the `repository`, `bugs`, and `homepage` URLs in both manifests through a pull request and then runs the release.
