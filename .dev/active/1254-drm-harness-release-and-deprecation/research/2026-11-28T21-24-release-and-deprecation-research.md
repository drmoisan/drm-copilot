# Research: release surface of the drm-harness rename (issue #1254)

Epic #1249 (`drm-harness-rename`), child `drm-harness-release-and-deprecation`, wave 2, C2. Research date 2026-11-28. Planning-time tree still holds `extensions/drm-copilot`; at execution time the folder is `extensions/drm-harness` after the extension child merges.

File naming note: this file carries the same content as `research.md` in the same folder (the path the orchestrator supplied). It was written under the `<timestamp>-<short-name>-research.md` convention because the task-researcher stop hook requires that name. The stamp is the stamp of this feature's plan file, not a clock reading by the researcher. Keep one of the two files.

Method: every repository fact below was read with Read, Grep, or Glob in the planning-time worktree. Web facts come from the official pages named in each section, fetched with WebFetch on 2026-11-28; a WebFetch answer is a model summary of the page, so each such fact is marked "docs" and the ones that decide an irreversible action are listed under `## Automation Feasibility` for re-confirmation. This agent has no `git`, `gh`, or `npm` access; facts that need them are marked ORCHESTRATOR-CONFIRM.

## Summary of Decisions (autonomous mode)

1. #723: context only, not a blocker. The fix is already in the tree (see section 4).
2. #724: blocks the new Marketplace listing in practice. Recommended: fix it inside this child by moving `publish-extension.yml` to Marketplace Trusted Publishing (`vsce publish --oidc`), with the owner-side policy listed as a prerequisite. Reason: the VS Code publishing page states that global Azure DevOps PATs are retired on 2026-12-01, and `PUBLISHING.md` instructs minting exactly such a PAT ("All accessible organizations").
3. Hand design is required in four places the rename tool cannot decide: the daily reconciliation sweep against the new package, the historical CHANGELOG entries, the deprecation text (names old listings), and the publish workflow's authentication step.
4. The procedure document lives in the feature folder (excluded from rewrite), with a short new-name-only pointer in `PUBLISHING.md`.
5. The first publish of the new npm name needs an owner bootstrap (section 3a). The new npm name and the new Marketplace listing are both unclaimed today (verified).

## 1. Release Surface Inventory

### 1.1 Surface boundary

The epic surface table lists for `release`: `.github/workflows/publish-*.yml`, `.github/workflows/verify-published-releases.yml`, the extension `PUBLISHING.md` and `CHANGELOG.md`, and "release scripts". The table does not name the script paths. The release scripts present in the tree are:

- `scripts/dev-tools/Invoke-FullRelease.ps1`, `Invoke-FullReleaseFlow.ps1` (plus `.CheckHelpers.ps1`, `.MergeWait.ps1`), `Invoke-MarketplacePublish.ps1`, `Invoke-ReleaseReconciliation.ps1`, `Invoke-ReleaseTagPush.ps1`, `Invoke-ReleaseVerification.ps1`, `Invoke-ReleaseVerificationHelpers.ps1`, `SideloadedExtensionPublish.psm1`, `publish-sideloaded-extension.ps1`.
- `scripts/powershell/Publish-DrmCopilotExtension.ps1`. Its file name carries the old token `DrmCopilot`, so the tool's path rename would apply to it.

Boundary hazard: `scripts/dev-tools/` (hyphen, release and shell scripts) is a different folder from `scripts/dev_tools/` (underscore, claimed by the python surface). The same hyphen folder also holds non-release files with old tokens (`DrmCopilotPromptSupport.ps1`, `Enter-DrmCopilotShell.ps1`, `HookProcessCost.psm1`, `HostBootstrap.psm1`, `HostBootstrapWorkspace.psm1`, `ProcessReductionChain.psm1`) that are not release scripts and fall to the residual child.

Plan assumption: the tool child encodes the exact release path set. The plan must not hard-code which scripts the tool claims. First task of the work: run the tool's dry-run report with the release surface value and compare the claimed paths with this inventory. Any release script reported as `residual` is recorded as a gap in evidence and left to the residual child (it is not claimed by this surface, so this surface's marker does not cover it). Do not extend the surface by editing the tool's surface table from this child.

### 1.2 Old-name tokens per file

Token set searched: `drm-copilot`, `drmCopilot`, `DrmCopilot`, `drm_copilot`, `DRM_COPILOT`, `DanMoisan.drm-copilot`, `@danmoisan/drm-copilot-mcp`, `mcp__drm-copilot__`. Counts are matching lines, informational only.

Legend for disposition: M = rewritten mechanically by the mapping table; H = needs hand design; X = external URL kept until D3.

| File | Lines with tokens | Tokens and symbol or heading context | Disposition |
| --- | --- | --- | --- |
| `.github/workflows/publish-extension.yml` | 9 | `pull_request.paths` `extensions/drm-copilot/**`; job id `drm-copilot-extension-tests`; `needs: drm-copilot-extension-tests`; `npm --prefix extensions/drm-copilot ci` (two jobs); `run test`; `run compile`; `working-directory: extensions/drm-copilot` (two steps) | M. The step `Publish to Marketplace` (`vsce publish --pat ${{ secrets.VSCE_PAT }}`) is H under #724 (section 4). |
| `.github/workflows/publish-mcp-npm.yml` | 5 | job id `drm-copilot-extension-tests`; `needs`; `npm --prefix extensions/drm-copilot ci` and `run test`; step `Verify the published version resolves on the registry` operand `@danmoisan/drm-copilot-mcp@$version` | M. No `NPM_TOKEN` or `NODE_AUTH_TOKEN` (guarded by a test). Workflow file name and tag prefixes (`mcp-server-v*`, `v*`) contain no old token and do not change. |
| `.github/workflows/verify-published-releases.yml` | 1 | step `Reconcile pushed tags against published versions`: `npm view '@danmoisan/drm-copilot-mcp' versions --json` | M for the name; H for the sweep logic (section 5.1). |
| `extensions/drm-copilot/PUBLISHING.md` | 16 | title, folder path, script name `Publish-DrmCopilotExtension.ps1` (6 command lines), `artifacts/vsix/drm-copilot-<version>-<timestamp>.vsix` and two `code --install-extension` lines, `git add extensions/drm-copilot/...`, `git commit -m "chore(drm-copilot): release v0.0.2"`, `.vscodeignore` path, `npm install` path | M. Also stale: section `## CI/CD (Future)` says the workflow "is not yet implemented" although it exists. H (optional): rewrite that section when #724 lands. |
| `extensions/drm-copilot/CHANGELOG.md` | 3 | intro line "documented here" (drm-copilot extension); one `[Unreleased]` `### Added` entry for issue #1050 (workflow and data-file names `drm-copilot-ci.yml`, `.github/drm-copilot/`, `drm-copilot-<pack>.yml`); the `[0.0.1] - 2026-05-02` entry `drmCopilotMcpProvider` | M for the intro and the Unreleased entry (the entry describes unreleased behavior, which the push-down child renames). H for the released `[0.0.1]` entry: a mechanical rewrite alters release history. See section 6. |
| `scripts/dev-tools/Invoke-FullRelease.ps1` | 11 | `.SYNOPSIS`/help text; `$pinPattern` and `$replacement` regex on `@danmoisan/drm-copilot-mcp`; throw message "must contain exactly one drm-copilot MCP args entry"; `ShouldProcess` text "Pin drm-copilot MCP package"; paths `extensions/drm-copilot/package.json`, `package-lock.json`, bundled `resources/codex-and-agents-customizations/.codex/config.toml`, `$extensionDir` | M |
| `scripts/dev-tools/Invoke-MarketplacePublish.ps1` | 3 | help text path; `$extensionManifest`; `$extensionDir` | M |
| `scripts/dev-tools/Invoke-ReleaseTagPush.ps1` | 2 | help text path; `$extensionManifest` | M |
| `scripts/dev-tools/Invoke-ReleaseVerification.ps1` | 3 | three `$PackageName = '@danmoisan/drm-copilot-mcp'` defaults | M |
| `scripts/dev-tools/Invoke-ReleaseVerificationHelpers.ps1` | 1 | `$PackageName` default | M |
| `scripts/dev-tools/SideloadedExtensionPublish.psm1` | 2 | `$RelativeExtensionPath = 'extensions\drm-copilot'`; vsix name `drm-copilot-{0}.vsix` | M |
| `scripts/powershell/Publish-DrmCopilotExtension.ps1` | 7 | synopsis, description, two example lines (script name), information message, vsix name `drm-copilot-$version-$timestamp.vsix`, `extensions\drm-copilot` path; the file name itself | M, including the path rename to `Publish-DrmHarnessExtension.ps1` through `git mv` |
| `scripts/dev-tools/Invoke-ReleaseReconciliation.ps1`, `Invoke-FullReleaseFlow*.ps1`, `publish-sideloaded-extension.ps1` | 0 | no old token | none |

External URLs: none of the files above contains `drmoisan/drm-copilot` or any other GitHub URL (verified by search). The only external URLs in the extension and MCP manifests (`repository`, `bugs`, `homepage` in `extensions/drm-copilot/package.json` and `packages/mcp-server/package.json`) belong to the extension surface, not this one. Interaction with this child: `npm publish --provenance` compares `repository.url` with the repository that runs the workflow. After D3 the repository name changes, so the manifest URLs and the npm trusted-publisher record must change before the next publish. See section 5, step 12.

Hand-design items where the mapping gives a wrong or incomplete result:

- H1. Deprecation text names old listings (must survive the sweep; section 5.3).
- H2. Reconciliation sweep (section 5.1).
- H3. CHANGELOG history (section 6).
- H4. `publish-extension.yml` authentication step (section 4).
- H5. First-publish sequencing of the Codex pin and `.mcp.json` (section 5, risk R1).

Tool interface assumptions (the tool child is not merged; no file path or CLI shape is invented here): the plan must refer to the tool child's interface by name. Assumed from the tool child's potential record: a PowerShell 7.4 tool taking a surface selector (`-Surface release`), a dry-run mode that prints a report (each file with occurrence counts, each path rename, each `.dev/active` folder with issue state), and an apply mode that rewrites content and renames paths with `git mv`; a guard script that enforces a surface only when that surface's own marker file exists. Phrase each task so it holds either way: "run the rename tool's dry run for the release surface and record the report as evidence", "run it in apply mode", "create the release surface marker exactly as the tool child's merged specification states", "run the guard's documented command for the release surface". Open interface questions the Phase 0 task must answer from the merged tool child (and escalate if unanswered, never guess): (a) the tool's exact parameter spelling and the guard's invocation; (b) the marker file path; (c) whether the exclusion list supports a per-file or per-segment allowance for old-name text that must stay (needed by H1 and H3); (d) whether the claimed path set includes the release scripts of section 1.1.

## 2. Tests That Pin the Release Surface

Search method A: tests mentioning workflow file names, `PUBLISHING`, `CHANGELOG`, `verify-published-releases`, `Invoke-ReleaseReconciliation`. Search method B: old-token search inside `tests/scripts/workflows` and `tests/scripts/dev-tools`. Both methods agree on the set below; the many `blast_radius`, `parallel_drift`, and release-allowance test files that matched `CHANGELOG` or `release` carry only generic fixture strings (`package.json`, `CHANGELOG.md` as example allowed paths) and are not pinned to this surface.

| Test file | What it asserts | Old-token lines | Disposition |
| --- | --- | --- | --- |
| `tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1` | Describe `publish-mcp-npm.yml workflow invariants`: pull_request trigger scope; ref guards on the publish and poll steps; tag-equals-manifest step ordering; poll budget (14 attempts, backoff `min(10 x k, 60)`, at least 600 seconds), interval cap, no sleep after the final attempt; timeout message does not claim the tag push failed; exit-code reset and exact-version operand; poll runs only after a successful publish | 2 (operand `@danmoisan/drm-copilot-mcp@$version`) | Updated mechanically (the operand assertion moves to the new name). Other assertions unchanged. |
| `tests/scripts/workflows/VerifyPublishedReleasesWorkflow.Tests.ps1` | schedule trigger; pull_request scope on the workflow and the reconciliation script; registry sweep gated off pull_request runs; exit-code reset | 0 | Unchanged by the mapping. Extended in this child if H2 changes the sweep (new assertion for the floor). |
| `tests/scripts/workflows/CiChangeScopeWorkflow.Tests.ps1` | reusable-workflow file and job names including `_drm-copilot-extension-tests.yml` | 5 | Owned by the extension surface (workflow file `_drm-copilot-extension-tests.yml`); not this child. Listed so the plan records "unaffected by this surface". |
| `tests/scripts/dev_tools/test_workflow_npm_token_guard.py`, `npm_token_guard_test_support.py` | no `NPM_TOKEN` or `NODE_AUTH_TOKEN` reference in any `.github/**` YAML; `publish-mcp-npm.yml` is enumerated | 0 | Unchanged. It constrains the design: no token-based npm publish may be added to any workflow, including a bootstrap job. |
| `tests/scripts/dev-tools/Invoke-ReleaseTagPush.Tests.ps1` | tag and workflow file names (`publish-mcp-npm.yml`, `publish-extension.yml`), ordering, pre-push inverted registry check | 3 | Mechanical. Workflow file names unchanged. |
| `tests/scripts/dev-tools/Invoke-ReleaseVerification.Tests.ps1` | verifier states, package operand | 3 | Mechanical. |
| `tests/scripts/dev-tools/Invoke-ReleaseVerificationHelpers.Tests.ps1` | Codex pin parsing | 2 | Mechanical. |
| `tests/scripts/dev-tools/Invoke-FullRelease.Tests.ps1` | patch bump of both manifests, pin rewrite regex, throw message `drm-copilot MCP args entry`, folder paths | 11 | Mechanical. The throw-message substring `drm-copilot MCP` changes in script and test together. |
| `tests/scripts/dev-tools/Invoke-FullReleaseFlow.Tests.ps1` (and the `AdditionalFailurePaths`, `CheckHelpers`, `ChecksWait`, `MergeWait` variants) | flow orchestration | 1 (main file only) | Mechanical for the one line; variants have no tokens. |
| `tests/scripts/dev-tools/Invoke-MarketplacePublish.Tests.ps1` | manifest and folder paths | 4 | Mechanical. |
| `tests/scripts/dev-tools/Invoke-ReleaseReconciliation.Tests.ps1` | `Get-UnpublishedTagVersion`, `Get-ReconciliationReport` pure functions | 0 | Extended if H2 adds a floor parameter. |
| `tests/scripts/dev-tools/SideloadedExtensionPublish.Tests.ps1`, `SideloadedExtensionPublish.Invoke.Tests.ps1`, `publish-sideloaded-extension.Tests.ps1` | sideloaded publish module | 8, 4, 8 | Mechanical. |
| `tests/scripts/powershell/Publish-DrmCopilotExtension.Tests.ps1` | the package script modes | 14 (path and name) | Mechanical, including renaming the test file to follow the script. `config/poshqc-shard-weights.json` keys the old test path; `PoshQC.ShardWeights.Tests.ps1` case SW02 gives an unlisted file the median weight, so a stale key is harmless to correctness (the config path is the residual child's). |
| `tests/scripts/dev-tools/Invoke-ReleaseTagPushCallSiteBudgets.Tests.ps1` | call-site budgets | 0 | Unchanged. |

Tests that pin `PUBLISHING.md` or `CHANGELOG.md` content: none found. There is no test for `publish-extension.yml` itself. A new Pester suite under `tests/scripts/workflows/` for `publish-extension.yml` is therefore required by this child if H4 changes that workflow (mirror the structure of `PublishMcpNpmWorkflow.Tests.ps1`: an `id-token` permission assertion, `--oidc` and absence of `--pat` and `VSCE_PAT`, the `v*` ref guard on the publish step, the pull_request trigger paths). Test files live under `tests/scripts/workflows/` because a suite mirroring `.github/workflows/` literally would not be discovered (comment in the existing suite).

Test-isolation rule for new tests: read the workflow text through the same path resolution the existing suites use (read-only, repository file); no temporary files.

## 3. Token Scope and Publishing Authentication

### 3.0 Authentication path of each publish (verified from the workflows)

- npm (`publish-mcp-npm.yml`): OIDC trusted publishing. Job `Publish to npm` sets `permissions: contents: read, id-token: write`, uses Node 24, upgrades npm to 11.18.0, runs `npm publish --provenance --access public`. No token. `test_workflow_npm_token_guard.py` forbids `NPM_TOKEN`, `NODE_AUTH_TOKEN`, and token config lines in every `.github/**` YAML. The repository secret `NPM_TOKEN` (updated 2026-07-03, per the orchestrator) is therefore read by no workflow in the tree (search for `NPM_TOKEN` in `.github/workflows` returns nothing). The registry confirms the trusted-publisher path: the metadata of `@danmoisan/drm-copilot-mcp` shows `_npmUser` "GitHub Actions" with a trusted-publisher entry from 1.0.7 onward (WebFetch of the public registry document, 2026-11-28).
- Marketplace (`publish-extension.yml`): `vsce publish --pat ${{ secrets.VSCE_PAT }}` on `refs/tags/v*`. No `id-token` permission. `VSCE_PAT` (updated 2026-09-27) is the only secret the tree uses.
- No workflow uses `environment:`; the environment `copilot` is unused by publishing. A trusted-publisher record must therefore leave the environment field empty.
- The old package `@danmoisan/drm-copilot-mcp` has dist-tag `latest` = 2.0.1 and maintainer `danmoisan` (registry document). The new name `@danmoisan/drm-harness-mcp` returns HTTP 404 (verified 2026-11-28), and the Marketplace page for `DanMoisan.drm-harness` returns 404 (verified 2026-11-28). Both names are currently unclaimed. Re-check immediately before publishing.

### 3a. Can npm trusted publishing do the FIRST publish of a new package name?

Finding: not established by the official documentation; plan on "no".

- npm docs page "Trusted publishers" (`docs.npmjs.com/trusted-publishers`): requires npm CLI 11.5.1 or later and Node 22.14.0 or later (the workflow's npm 11.18.0 and Node 24 satisfy this). The trusted publisher is configured on npmjs.com in the package's settings (Packages, the package, Settings, Trusted publishing), with organization or user, repository, workflow filename (file name only, with extension), and an optional environment. The page states that npm does not validate the record when saved and that "a newly created trusted publisher configuration must complete its first successful publish within 2 days" (docs; re-confirm at execution). The page does not say whether a record can be created before the package exists. The GitHub changelog post for general availability gives the same instruction ("Navigate to your package settings") and is also silent on first publish.
- Consequence: the configuration surface is package-scoped, so the working assumption is that the package must exist first. This is the common behavior for npm (there is no "pending publisher" concept in the documentation), but it is unverified here. An owner attempt on npmjs.com is the only conclusive check, and it needs a login. An agent cannot perform it.
- Recommended owner bootstrap (autonomous decision): the owner publishes one placeholder version of `@danmoisan/drm-harness-mcp` from a local login with `npm publish --access public --tag bootstrap`, using a version that cannot collide with a real release (for example a prerelease such as `0.0.0-bootstrap.0`), then creates the trusted-publisher record (repository owner `drmoisan`, repository `drm-copilot` until D3, workflow `publish-mcp-npm.yml`, no environment), then proceeds with the tag push inside the 2-day window. Reason: publishing the real first version by hand would make `Invoke-ReleaseTagPush.ps1` abort with `VERSION_CONSUMED_ELSEWHERE` (its step 4 refuses a version that already resolves), and the guard test forbids a token-based bootstrap workflow. The `--tag bootstrap` keeps the placeholder off the `latest` dist-tag; the first real publish through the workflow then sets `latest`. If the owner finds the record can be created before the package exists, the bootstrap is skipped.

### 3b. Does a granular `NPM_TOKEN` cover a new package name under `@danmoisan`?

Not decidable by an agent, and not needed by the recommended design.

- The secret value and its scope cannot be read (`gh secret list` shows names and dates only). `npm token list` and the token settings page need a login.
- npm docs page "About access tokens": a granular token is scoped to selected packages and scopes (up to 50 packages or scopes in total), is read-only or read and write, and cannot exceed the owner's own permissions. The page does not say whether a token granted a scope also covers packages created later. Treat "a token scoped to named packages does not cover a new name" as the safe assumption.
- The page also states direct publishing with bypass-2FA tokens is being deprecated with removal planned for January 2027 and points CI users to trusted publishing. That supports not adding any token path.
- Design consequence: no workflow uses `NPM_TOKEN`; the bootstrap in 3a is a manual owner login, so token scope is moot. Owner action only if the owner prefers a token-based bootstrap: confirm or create a token whose packages-and-scopes setting covers `@danmoisan/drm-harness-mcp` (or the `@danmoisan` scope) with read and write.

### 3c. Can a `VSCE_PAT` for publisher `DanMoisan` publish a new extension name under the same publisher?

Likely yes, unverified by any read-only check.

- VS Code publishing page: the PAT needs organization "All accessible organizations" and scope "Marketplace (Manage)"; `vsce` publishes `<publisher>.<name>` from the manifest; extension names must be unique across the Marketplace. The page does not state first-publish behavior for a new name, but a new extension under an existing publisher is the ordinary `vsce publish` case (the publisher owns the namespace; the PAT authorizes the publisher).
- Blocking fact: the same page states "On December 1, 2026, global Personal Access Tokens (PATs) in Azure DevOps are retired" and recommends federated identity. `PUBLISHING.md` instructs minting the PAT with "All accessible organizations", which is a global PAT. Whether `VSCE_PAT` (set 2026-09-27) stops working on that date is not provable by an agent. The owner can test with `vsce verify-pat DanMoisan` using the secret's value, or by waiting for the publish.
- Read-only agent check: none for the secret's validity. `gh secret list` shows only names and `updated_at` (already provided).

### 3d. How a Marketplace extension is marked deprecated in favor of another

- Not a `vsce` command and not a `package.json` field. The VS Code page states: "To mark your extension as deprecated, please leave a comment in the Deprecated extensions discussion thread" (`github.com/microsoft/vscode-discussions/discussions/1`). Deprecation may be recorded with no alternative, with an alternative extension, or with an alternative setting. The thread is free-form; requests typically give the Marketplace link of the old extension, the replacement extension id, the reason, and the source repository, and the VS Code team verifies each request manually (ownership may be confirmed by email). The list is "maintained on an internal CDN by the VS Code team"; self-service deprecation is planned but not available. Once listed, VS Code shows the extension struck through with a Migrate button when an alternative exists; installed copies are not migrated automatically.
- Automation: not automatable by a workflow. Posting the comment is an owner action under the owner's identity. This child prepares the comment text only.
- `vsce unpublish` and removal are irreversible, drop the listing and its install base, and make the name unreusable; they are rejected as the deprecation mechanism.

### 3e. `npm deprecate`

- Syntax (npm docs, `npm-deprecate`): `npm deprecate <package-spec> <message>`. With a bare package name the deprecation applies to every version; a range such as `"<=2.0.1"` limits it. An empty message `""` clears the deprecation. Scoped names are quoted by the shell as needed.
- Command for this procedure: `npm deprecate "@danmoisan/drm-copilot-mcp" "<message>"`. Use `--otp <code>` when the account requires two-factor authentication.
- Permissions: the caller must be an owner of the package (docs). The page does not state which token scope is required. Trusted publishing (OIDC) is documented for `npm publish` only, so a workflow cannot be assumed able to deprecate; this is an owner action from a local login.
- Read-only agent checks that are possible: anonymous registry reads through WebFetch, for example the package document (already done for both names). Not possible for an agent: `npm access`, `npm token list`, `npm owner ls` (all need a login or a shell).

Checks an agent can do read-only: registry document of either package name; Marketplace page existence; official-docs reads; `gh secret list` (orchestrator). Owner-only: the secret values and token scopes; creating the npm bootstrap, the trusted-publisher record, and the Marketplace Trusted Publishing policy; `npm deprecate`; the Marketplace deprecation comment.

## 4. #723 and #724

### #723 (npm verify window)

State in the tree: already fixed. `publish-mcp-npm.yml` step `Verify the published version resolves on the registry` carries `$maxAttempts = 14`, a wait of `min(10 x k, 60)` seconds skipped after the final attempt (630 seconds in total), the `$LASTEXITCODE = 0` reset, and a timeout message that says the version was "not yet resolvable", that the publish step succeeded, and to check the registry before re-running. `PublishMcpNpmWorkflow.Tests.ps1` asserts each of these. The operator runbook `.dev/engineering/missed-npm-publish.runbook.md` already has the section `Red verify step after a green publish step` (including "the paired extension tag still needs to be pushed"). The feature record exists under `.dev/archive/0723-npm-publish-verify-window-too-short/` (all six acceptance criteria checked). The GitHub issue is reported open: ORCHESTRATOR-CONFIRM with `gh issue view 723`; if it is open only because nobody closed it, closing it is outside this child's file set.

Recommendation: context only, not a blocker. Record in the procedure that a red verify step after a green publish step is not a failed release, and that the exact-version check is `npm view @danmoisan/drm-harness-mcp@<version> version` (the registry's propagation for the new package is unmeasured; it may exceed 630 seconds for a brand-new package, in which case the operator checks the registry and does not re-run, because a second publish of a consumed version fails). Hazard that remains for the first publish: `Invoke-ReleaseTagPush.ps1` stops on a failed verification before pushing the extension tag, which is the sequence that skipped the paired extension tag last time. The procedure therefore tells the operator what to do on `UNRESOLVED`: wait, re-query, then push the extension tag by hand.

### #724 (expiring VSCE_PAT)

Recommendation: BLOCKS the Marketplace publish of the new listing; fix it in this child.

- Evidence: PAT expiry already failed the v1.1.12 publish (promoted record `2026-09-27-marketplace-publish-uses-expiring-pat`); the official page states global PATs retire on 2026-12-01; `PUBLISHING.md` mints a global PAT; epic execution starts only after D4's conditions, so the publish will occur after that date.
- Recommended fix: move `publish-extension.yml` from `--pat` to Marketplace Trusted Publishing: add `permissions: contents: read, id-token: write` to the `publish` job and run `npx --yes @vscode/vsce publish --oidc` on `refs/tags/v*`. Docs: the owner creates a policy on the publisher's Trusted Publishing page with repository owner, repository name, and workflow filename (`publish-extension.yml`); the environment field is only needed when the workflow uses one; the OIDC token is single-use and the exchanged credential lasts 15 minutes; for a private repository the workflow must run within 48 hours of creating the policy (ORCHESTRATOR-CONFIRM repository visibility). The docs say the page "doesn't currently support other OIDC providers" (GitHub is supported). The record in #724 proposed Entra federation with `--azure-credential`; the official page now offers the GitHub-native `--oidc` route, which needs no Azure resources and is simpler, so it replaces that proposal.
- Unverified: whether a policy can authorize the first publish of an extension name that does not exist yet (the page says "open the publisher that owns your extension"); the policy is created under the publisher, which suggests it is publisher-scoped, but this is not stated. Mitigation in the procedure: the Marketplace publish can be re-run after a failure (a failed publish consumes no version), by `gh workflow run publish-extension.yml --ref v<version>` because the publish step is guarded on the ref, not on the event. Fallback if OIDC cannot create the listing: the owner publishes the first version from a local login with a PAT or with the packaged VSIX uploaded on the Marketplace management page, then re-enables the workflow route. Keep `VSCE_PAT` out of the workflow after the change; owner removes the secret after the first successful OIDC publish.
- Rejected alternatives: (a) keep `--pat` and record #724: fails after 2026-12-01 if the PAT is global, and the owner cannot know until the publish; (b) fix #724 in a separate item: adds a serialization edge on the same file (`publish-extension.yml`) with no benefit; (c) Entra `--azure-credential`: needs an Azure subscription, a service principal, and `azure/login`; more owner setup for the same outcome.
- Scope note: this adds a new Pester suite for `publish-extension.yml` and a behavior change in a workflow that the PR run cannot exercise end to end (the PR run packages but does not publish). Acceptance for the publish step is "pending integration CI plus the first real publish".
- Constraint from the issue ("fix them here only when they block the new listings"): the recommendation satisfies it because of the 2026-12-01 retirement. If the orchestrator rejects this evidence, the fallback is to record #724 and make the owner's PAT renewal a procedure prerequisite; the plan then carries no workflow change.

## 5. Ordered Post-Merge Procedure (P5)

### 5.1 Pre-merge hand design the procedure depends on

- Reconciliation sweep (H2). `verify-published-releases.yml` collects every remote `mcp-server-v*` tag and diffs it against `npm view <package> versions`. After the rename the package is the new name, which has no published versions, so every historical tag (1.0.x to 2.0.1) becomes "unpublished" and the daily job fails permanently after the first publish (and before it, once the new package has an empty list). Recommended design: add a pure parameter to `Get-UnpublishedTagVersion`/the script (an exclusive floor, named by the plan, for example the last legacy tag version) so that only tags with a version strictly greater than the last pre-rename release are compared; the floor value is the `packages/mcp-server/package.json` version read at execution time on the integration base (2.0.1 at planning time; read it at execution, do not hard-code 2.0.1 in the plan). Every release after the rename is greater than that version, so the rule needs no later edit. Compare versions numerically with a version type; the existing set-difference function stays pure. Add Pester cases to `Invoke-ReleaseReconciliation.Tests.ps1` and one assertion to `VerifyPublishedReleasesWorkflow.Tests.ps1`. Rejected alternative: query both the old and the new package and union the published sets (needs the old name in the workflow, which the guard would flag, and depends on the tool's unknown exclusion mechanism).
- Release version (decision). Both old tags `v2.0.1` and `mcp-server-v2.0.1` exist, so the first release of the new listings must use a new version. Recommended: the existing patch-bump automation (`Invoke-FullRelease.ps1`, then merge, then `Invoke-ReleaseTagPush.ps1`), which produces the next patch version. Rejected: a hand-edited minor or major bump (the automation is patch-only and a manual bump adds an untested path); a new listing starting at the same version as the old one (impossible for the tag).
- Window risk R1. After the integration PR merges, `.mcp.json` (unpinned `npx -y @danmoisan/drm-harness-mcp`) and `.codex/config.toml` and its bundled copy (pinned `@danmoisan/drm-harness-mcp@<legacy version>`) point at a package version that does not exist until the first publish. Claude Code sessions started in the repository cannot start the MCP server, and `Invoke-ReleaseTagPush.ps1` requires the Codex pin to resolve after the mcp tag is verified (it will resolve once the bump PR has re-pinned to the published version). Mitigation: run steps 3 to 9 on the day of the merge; make the placeholder publish (step 2) a day earlier; record in the procedure that `Invoke-FullRelease.ps1` rewrites the pins during the bump PR. This window is inherent in P5 (publish only from `main`) and is not removable inside this child. The harness child owns `.mcp.json` and `.codex/config.toml` content; this child only documents the window.

### 5.2 Procedure

Executor of every numbered step: the owner (or a main-session run on the owner's instruction), after the integration PR into `main` has merged. No step runs during the epic.

1. Preconditions (read-only): `main` contains the rename merge and CI is green on it; re-check both names are unclaimed (registry document returns 404, Marketplace page returns 404); confirm repository visibility and #723/#724 issue states.
2. Owner, npm: bootstrap the package (section 3a). Check: the registry document for `@danmoisan/drm-harness-mcp` now returns metadata with the bootstrap version and the `bootstrap` dist-tag.
3. Owner, npm: create the trusted-publisher record for `publish-mcp-npm.yml` (repository owner `drmoisan`, repository `drm-copilot` while D3 has not happened, no environment). The record expires if the first publish is not completed within 2 days (docs).
4. Owner, Marketplace: create the Trusted Publishing policy for `publish-extension.yml` on the `DanMoisan` publisher page (if #724 is fixed here). Alternative if the PAT route is kept: confirm the PAT works.
5. Run `Invoke-FullRelease.ps1` (confirm token `yes`): opens the version bump PR (both manifests, lock files, both Codex pins). Merge it through the normal PR gate.
6. Run `Invoke-ReleaseTagPush.ps1` (confirm token `yes`) from updated `main`. It pushes `mcp-server-v<version>` first, verifies the run and the registry, checks the Codex pin resolves, then pushes `v<version>` (Marketplace). Tags: `mcp-server-v*` triggers `publish-mcp-npm.yml`, `v*` triggers `publish-extension.yml`.
7. Verify: `npm view @danmoisan/drm-harness-mcp@<version> version` returns the version; the npm page shows the provenance statement; the Marketplace page for `DanMoisan.drm-harness` shows the version; `gh workflow run verify-published-releases.yml` (dispatch) ends green (a manual dispatch runs the full sweep).
8. On a red verify step after a green publish step, follow `missed-npm-publish.runbook.md` (do not re-publish; query the registry; push the paired extension tag).
9. Only after step 7 is green for both listings: deprecate the old listings (steps 10 and 11).
10. Owner, npm: `npm deprecate "@danmoisan/drm-copilot-mcp" "<npm text>"`. Verify with the registry document of the old package: each version shows a `deprecated` value.
11. Owner, Marketplace: post the deprecation request (section 5.3) in the VS Code Deprecated extensions thread. Verify later by the struck-through listing in VS Code (the team processes the request manually).
12. Hand-off to the repository rename (D3, owned by the rename runbook child): after the repository is renamed, update the npm trusted-publisher record and the Marketplace policy to the new repository name, update the `repository`, `bugs`, and `homepage` URLs in both manifests (extension surface content), and publish the next release; npm provenance and OIDC both identify the repository by name, so a stale record or URL fails the next publish (docs-implied; the provenance URL-match behavior is prior knowledge and is not verified here, so it is listed for confirmation at execution).

### 5.3 Deprecation text (proposed)

npm message (single line, names only, no URL that changes at D3):

`This package was renamed. Use @danmoisan/drm-harness-mcp instead. @danmoisan/drm-copilot-mcp receives no further releases.`

Marketplace request (comment body for the thread; ownership statement included):

`Please mark DanMoisan.drm-copilot (https://marketplace.visualstudio.com/items?itemName=DanMoisan.drm-copilot) as deprecated in favor of the extension DanMoisan.drm-harness (https://marketplace.visualstudio.com/items?itemName=DanMoisan.drm-harness). Reason: the product was renamed from drm-copilot to drm-harness. I am the publisher of both. The new extension migrates settings and keeps the old command ids as deprecated aliases for one release.`

The source-repository field of such a request uses the repository name at the time; if D3 has already happened, the new name. These two texts name the old listings, so they must live where the rename tool does not rewrite them.

### 5.4 Where the procedure lives

Recommendation: the feature folder `.dev/active/1254-drm-harness-release-and-deprecation/`, as a runbook file inside it (the planner names the file), with a pointer from `PUBLISHING.md`.

- Reasons: (1) the text must name the old listings; the tool rewrites `.dev/active/` folders of open issues and excludes folders of closed issues, but it excludes this epic's child folders during the epic (P2), so a file in the feature folder is protected during the epic and, once #1254 closes and the folder moves to `.dev/completed/` or `.dev/archive/`, by D1a; (2) `PUBLISHING.md` is inside the release surface and the guard enforces that surface, so old-name text there either fails the guard or needs an exclusion entry whose mechanism is not yet known; (3) `.dev/engineering/missed-npm-publish.runbook.md` is a rewritten file (residual surface) and would turn the deprecation text into "deprecate drm-harness in favor of drm-harness".
- `PUBLISHING.md` gets a short section, new names only, saying that the first release of the renamed listings follows the one-time procedure recorded in issue #1254, so a maintainer finds it by issue number, not by path (paths move when the folder is archived).
- Rename-runbook child (wave 0) owns the repository, local folder, and memory-directory runbook; this procedure cross-references it by feature name and owns only publish, verify, and deprecate. Step 12 above is the single handoff point. ORCHESTRATOR-CONFIRM that the runbook child states its own step "update npm trusted publisher and Marketplace policy after the repository rename" or accepts step 12 as an input.

## 6. CHANGELOG Conventions

Verified from the file: Keep a Changelog 1.1.0 and Semantic Versioning (stated in the preamble). Headings: `## [Unreleased]` followed by `### Added`, `### Changed`, `### Fixed`, `### Removed`; released sections use `## [x.y.z] - YYYY-MM-DD` (only `[0.0.1] - 2026-05-02` exists). There are no compare links. Entries are bullets that name the issue in parentheses, for example "Push-down integration (issue #1051): ...", sometimes long single lines, and earlier entries wrap at about 90 columns. Entries are not removed when released (the file has been accumulating under `[Unreleased]` although the extension is at 2.0.1; the release automation does not rewrite this file).

Proposed entry shape (the plan writes the final text):

- One `### Changed` bullet: "Rename (issue #1249, epic drm-harness-rename): the product is renamed from drm-copilot to drm-harness. The extension id is DanMoisan.drm-harness, the MCP package is @danmoisan/drm-harness-mcp, the MCP server key is drm-harness (tools are mcp__drm-harness__*), command ids move from drmCopilotExtension.* to drmHarnessExtension.*, and settings keys move to the drmHarness prefix." The old identifiers appear in this bullet by necessity (H1/H3).
- One `### Added` bullet for the migration (one-time settings copy from old keys to new keys on activation, new key wins) and deprecated command aliases kept for one release with a deprecation notice. The exact behavior is defined by the extension child; the CHANGELOG bullet must be written from that child's merged spec, not from this record.
- One `### Removed` or `### Changed` note that the old listings are deprecated in favor of the new ones, only after the publish procedure completes (the entry can describe intent: "the old listings are deprecated after the first release of the new listings").
- H3: the mapping rewrites old tokens in released history (`[0.0.1]` `drmCopilotMcpProvider`) and in the preamble. Required hand treatment: preserve the released `[0.0.1]` section byte for byte (restore after apply, or use the tool's per-file or per-segment exclusion if the tool child provides one); rewrite the preamble to the new name; the new rename bullets keep their old-name text through the same exclusion mechanism. If the tool offers no in-file exclusion, the guard marker for the release surface cannot be satisfied for `CHANGELOG.md` without a tool-child change; escalate to the orchestrator (do not edit the tool's exclusion list from this child). A numeric statement about how many old tokens remain in `CHANGELOG.md` is not proposed.

## 7. Validation for These Files

- actionlint is pinned at 1.7.12 in `scripts/host-tools.manifest.json` and in the devcontainer files. The local route is `scripts/dev-tools/run-actionlint.ps1` (tests: `tests/scripts/dev-tools/run-actionlint.Tests.ps1` and `run-actionlint.EnvironmentIsolation.Tests.ps1`). The executor has no PowerShell tool; run the script from a `sh` launcher file under `SCRATCH` that invokes PowerShell 7 inside the file, per the execution-environment skill.
- No `.github/workflows/*.yml` file contains `actionlint` (search of the workflows directory returned no match), so no CI job runs actionlint. `github-actions.instructions.md` says "CI: job `actionlint` in `.github/workflows/ci.yml`", which does not match the tree. The planning consequence: actionlint is a local gate for this child only; do not write an acceptance criterion that cites a CI actionlint job. ORCHESTRATOR-CONFIRM if a different workflow runs it under a name other than `actionlint` (the search covered the whole workflows directory).
- Contract tests for workflows: `PublishMcpNpmWorkflow.Tests.ps1`, `VerifyPublishedReleasesWorkflow.Tests.ps1`, `test_workflow_npm_token_guard.py` (pytest), and the new `publish-extension.yml` suite (section 2). `.claude/rules/ci-workflows.md` applies to any new `pwsh` step: reset the exit code after a deliberately failing nested command. Prefer putting new logic in the script (`Invoke-ReleaseReconciliation.ps1`) rather than inline YAML, as the existing design does.
- Rule `modified-workflow-needs-green-run`: a workflow diff needs a green branch-head run. `publish-extension.yml` and `publish-mcp-npm.yml` have `pull_request` triggers scoped by paths (after the rename, `extensions/drm-harness/**` and `packages/mcp-server/**`), and the publish steps are ref-guarded, so the integration PR exercises packaging and tests. Under `child_ci: integration_only`, this is verified on the integration PR, and the plan marks it pending integration CI.
- Pester through the launcher for task checks (`pester` suite with `-TestPath`); the full suite only at the baseline and final QA.

## 8. Automation Feasibility

| Step needing a human | Why | Recommended response |
| --- | --- | --- |
| Confirm secret validity and token scopes (`VSCE_PAT` validity, `NPM_TOKEN` scope) | Values and scopes are not readable by an agent or `gh secret list` | `exception` with a runbook entry: the procedure lists each check and its expected result. Do not halt the epic. |
| npm bootstrap publish of the new package name | Trusted publishing is package-scoped and the docs do not allow a record before the package exists; a token workflow is forbidden by the guard test | `exception` with a runbook: owner placeholder publish with a non-colliding prerelease version and `--tag bootstrap`. |
| Create npm trusted-publisher record for `publish-mcp-npm.yml` | npmjs.com settings UI; 2-day completion window | `exception` with a runbook; schedule on the day of the tag push. |
| Create Marketplace Trusted Publishing policy for `publish-extension.yml` (if #724 is fixed here) | Marketplace publisher management UI | `exception` with a runbook. If the owner will not do it before the publish, fall back to a manual first publish by the owner. |
| The publish itself (tags, workflows) | P5: listings are built from `main` after the integration PR merges; irreversible; `tag_or_publish` is an always-refused owner-directive class | `exception`: documented procedure executed post-merge by the owner or a main-session run on the owner's instruction. The epic delivers the procedure and the prepared workflows only. |
| `npm deprecate` of the old package | Needs an owner login; OIDC is documented for publish only | `exception` with a runbook entry and the prepared text. |
| Marketplace deprecation | Not automatable; manual request processed by the VS Code team | `exception` with a runbook entry and the prepared request text. Do not use `vsce unpublish`. |
| D3 follow-up: update trusted-publisher record, Marketplace policy, manifest URLs after the repository rename | Depends on the owner's repository rename | `exception`: handoff step 12; cross-reference the rename-runbook child. |
| Decide #724 route (OIDC versus keeping the PAT) | Evidence-based recommendation exists (section 4) | Autonomous decision: fix in this child (OIDC). `scope_change` only if the orchestrator rejects it, in which case #724 is recorded and PAT renewal becomes a procedure prerequisite. |
| Guard marker or tool interface missing at execution | The tool child's interface is not merged at planning time | `halt` only if the merged tool child lacks a surface selector, dry run, apply mode, or marker mechanism; otherwise proceed. Escalate (not guess) when no in-file exclusion exists (H1/H3). |

No acceptance criterion may require that a publish, a deprecation, or a token change happen during the epic. Criteria for those are "procedure documented with verification steps and prepared text".

## Rejected Alternatives (brief)

- Keep the old package as the publish target of `publish-mcp-npm.yml` and add the new package later: contradicts D2.
- Put the procedure in `PUBLISHING.md`: collides with the guard on old-name text and is rewritten by later sweeps.
- Union-of-both-packages sweep (section 5.1): needs the old name in the workflow.
- Entra federation for the Marketplace: replaced by `--oidc`.

## Pre-Mortem

- Review checklists: the review could fail on `modified-workflow-needs-green-run`, on a missing `.claude/rules/ci-workflows.md` exit-code reset in a new pwsh step, on a missing disposition for a test in section 2, or on "old name present in release surface" (the deprecation text and the CHANGELOG history). Mitigation: the plan lists every test file of section 2 with its disposition, keeps new logic in the script, resolves H1 and H3 through the tool's exclusion mechanism before closing, and records the interface answers from the merged tool child as Phase 0 evidence.
- Coverage: new PowerShell (the reconciliation floor) needs at least 85% line coverage; the pure functions are already isolated and the new parameter needs boundary cases (floor equal, floor above all tags, empty tag list, invalid version string). The new `publish-extension.yml` suite is a contract test, not coverage-bearing. Mitigation: the plan names the boundary cases as test cases and reads coverage from the Pester coverage file.
- Mirror parity: this surface has no byte-identical mirror copy except text that quotes release facts. `execution-environment` SKILL.md (four copies) names `tests/scripts/dev_tools` and other facts but no release workflow content; the changed facts in this child are not stated there. Mitigation: a task greps the four copies of the brief and the `.claude/rules/ci-workflows.md` text for any statement about `publish-*.yml`, the verify workflow, or the release scripts before closing, and the harness child handles any brief update (its mirrors are the harness surface). If the brief states none, record "no mirror update" as evidence.
- File size: `PublishMcpNpmWorkflow.Tests.ps1`, `Invoke-ReleaseVerification.Tests.ps1` (about 1,300 lines per the weights file), `Invoke-ReleaseTagPush.Tests.ps1`, and `Invoke-FullReleaseFlow.MergeWait.Tests.ps1` (above 1,000 lines per the weights file) may already be above the 800-line limit; they are listed in `config/file-size-baseline.json` if so. The mapping must not grow them. A path rename of a baselined file changes the baseline key, owned by the residual or tool child (ORCHESTRATOR-CONFIRM which child edits `config/file-size-baseline.json` for renamed paths). New tests go in new files.
- Test isolation: tests create no temporary files, read the workflow YAML from the repository, and use in-memory literals for the reconciliation cases. A new test must not read `artifacts/` state or `gh` output.
- CI-only behavior: the PR run of the two publish workflows exercises the `needs` job and packaging on Linux and Windows but does not publish; Windows path separators matter for the script tests (the existing tests use forward-slash literals such as `/repo/extensions/drm-copilot/package.json`; after the rename they must keep that shape). The actionlint check is local only. `child_ci: integration_only` means no child-level CI evidence; the integration PR is the only workflow run.
- Evidence: write append-only under `.dev/active/1254-drm-harness-release-and-deprecation/evidence/<kind>/`; record the dry-run report, the applied report, the actionlint output, the guard result, and the registry and Marketplace 404 checks with their timestamps; no absolute paths and no secret values in artifacts; scratch locations as the token `SCRATCH`.

## Numeric Derivation Evidence

No numeric count, enumeration, or population is proposed for any `spec.md` acceptance criterion by this record. The line counts in section 1.2 and section 2 are informational, were derived from a single per-file match search per file, and must not be asserted in the spec; the plan's token-absence criteria are phrased as "no match of the old-name token set in the release surface outside the exclusion list" and are verified by the guard.

## Sources

- Repository files cited by name and heading above.
- `docs.npmjs.com/trusted-publishers`, `docs.npmjs.com/cli/v11/commands/npm-deprecate`, `docs.npmjs.com/about-access-tokens`, `github.blog/changelog/2025-07-31-npm-trusted-publishing-with-oidc-is-generally-available/`.
- `code.visualstudio.com/api/working-with-extensions/publishing-extension`, `github.com/microsoft/vscode-discussions/discussions/1`.
- Public registry document for `@danmoisan/drm-copilot-mcp` and `@danmoisan/drm-harness-mcp`, and the Marketplace item page for `DanMoisan.drm-harness` (fetched 2026-11-28).
