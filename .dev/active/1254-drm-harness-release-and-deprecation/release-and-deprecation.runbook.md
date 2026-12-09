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
   - Check: the registry document for `@danmoisan/drm-harness-mcp` returns metadata with the bootstrap version and the `bootstrap` dist-tag, and `latest` is not set to the placeholder.
3. Owner, npm: create the trusted-publisher record for `publish-mcp-npm.yml`.
   - Actor: Owner (npm package settings page).
   - Action: repository owner `drmoisan`, repository `drm-copilot` while the repository rename (D3) has not happened, workflow file `publish-mcp-npm.yml`, environment field empty (no workflow uses `environment:`). The record expires if the first publish is not completed within the completion window of two days stated in the npm documentation; re-confirm the window in the documentation at execution and schedule this step on the day of the tag push.
   - Check: the npm package settings page lists the record.
4. Owner, Marketplace: create the Trusted Publishing policy for `publish-extension.yml` on the `DanMoisan` publisher page.
   - Actor: Owner (Marketplace publisher page; the fallback manual publish also uses the owner's publisher login).
   - Fallback: if a policy cannot authorize the first publish of a new extension name, the owner performs a manual first publish of the packaged extension with an interactive publisher login, then creates the policy before the next release.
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

    Add `--otp <code>` when two-factor authentication is required. Trusted publishing covers `npm publish` only, so this is an owner action from a local login.
    - Check: the registry document of `@danmoisan/drm-copilot-mcp` shows a `deprecated` value on each version.
11. Owner, Marketplace: request deprecation of the old extension. Actor: Owner (the request is posted under the publisher's own account). Post this comment in the VS Code Deprecated extensions discussion thread:

    `Please mark DanMoisan.drm-copilot (https://marketplace.visualstudio.com/items?itemName=DanMoisan.drm-copilot) as deprecated in favor of the extension DanMoisan.drm-harness (https://marketplace.visualstudio.com/items?itemName=DanMoisan.drm-harness). Reason: the product was renamed from drm-copilot to drm-harness. I am the publisher of both. The new extension migrates settings and keeps the old command ids as deprecated aliases for one release.`

    If the repository rename (D3) has already happened, use the repository name at that time in any source-repository field of the request.
    - Check: the listing of the old extension later shows as deprecated in VS Code (the team processes the request manually).
12. Handoff after the repository rename (D3), owned by the rename runbook child.
   - Actor: split. Owner: rename the repository and update the npm trusted-publisher record and the Marketplace policy. Agent: update the manifest URLs through a pull request and run the next release through steps 5 to 7.
    - Action: after the repository is renamed, update the npm trusted-publisher record (step 3) and the Marketplace policy (step 4) to the new repository name, update the `repository`, `bugs`, and `homepage` URLs in both manifests, and publish the next release. npm provenance and OIDC identify the repository by name, so a stale record or URL fails the next publish; the provenance URL-match behavior is not verified here and is confirmed at execution.
    - Check: the next release publishes green from the renamed repository.
