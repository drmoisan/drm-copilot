# move-mcp-package-to-dmoisan-npm-scope — Spec

- **Issue:** #1286
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-10T15-45
- **Status:** Draft
- **Version:** 0.3
- **Research:** `.dev/active/1286-move-mcp-package-to-dmoisan-npm-scope/research/research.2026-12-10T15-16.md`
- **Research addendum (runbooks):** `.dev/active/1286-move-mcp-package-to-dmoisan-npm-scope/research/2026-12-10T15-34-runbooks-research.md`

## Overview

The MCP server package was named `@danmoisan/drm-harness-mcp`, a name that was never published. The repository owner can no longer sign in to the npm account `danmoisan`, which owns the `@danmoisan` scope, and publishes from the account `dmoisan` instead. An npm scope belongs to one account, so the package moves to `@dmoisan/drm-harness-mcp`. Release steps 1 and 2 of the #1254 runbook are complete: on 2026-12-10 the owner published the placeholder `@dmoisan/drm-harness-mcp@2.0.5-bootstrap.0`. Until the release publishes a real version, `.mcp.json` on `main` cannot start the MCP server.

This item has two parts:

1. Repository rename of the package reference. Every live reference names `@dmoisan/drm-harness-mcp`, and the product rename mapping and its validator accept the scope change explicitly.
2. Owner runbook consistency (decision D-1286-7). The owner follows two runbooks: the release runbook `.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md` and the rename runbook `docs/drm-harness-rename-runbook.md`. Both runbooks are made consistent and current for an owner who has not done these steps before. They state the division of work and one combined order in an identical `Start here` section, give the repository rename in one place (rename Stage 2), and contain no stale statements. A durable Pester test proves that the two `Start here` sections are identical (decision D-1286-8).

The item publishes, tags, deprecates, and renames nothing.

## Behavior

- Every tracked live file (everything outside `.dev/`, excluding gitignored output) that named `@danmoisan/drm-harness-mcp` names `@dmoisan/drm-harness-mcp` instead. The inventory is section 1 of the research record.
- `.mcp.json`, `.codex/config.toml`, and their bundle copies under `extensions/drm-harness/resources/` change only through the harness generator, after the `package` field of `scripts/harness-generation/sources/mcp-servers.json` changes.
- The release workflows and scripts publish, poll, pin, and verify `@dmoisan/drm-harness-mcp`.
- The product rename tool keeps mapping the old published package `@danmoisan/drm-copilot-mcp`, now to `@dmoisan/drm-harness-mcp`. A new optional top-level `scope_moves` list in `scripts/product-rename/rename-mapping.json` declares the scope change. Validation rule M2 accepts a declared scope move and stays strict for everything else.
- The push-down legacy-name table `LEGACY_NAME_TOKENS` maps `@danmoisan/drm-copilot-mcp` to `@dmoisan/drm-harness-mcp`. Destination repositories that still name the old package are told to convert to the new name, which can be published.
- These references do not change: those that describe the old published package `@danmoisan/drm-copilot-mcp`, the unscoped `bin` name `drm-harness-mcp`, the Marketplace publisher identities, and the GitHub owner `drmoisan`.
- Release runbook content:
  - It names the `dmoisan` account and the `@dmoisan/drm-harness-mcp` package.
  - Release steps 1 and 2 carry a completed status.
  - Owner step 2 keeps the complete first-time instructions as the record of what was done. A completed-status line above them says not to repeat the step.
  - The registry state after step 2 is recorded as status.
  - Step 10 (deprecation of `@danmoisan/drm-copilot-mcp`) is deferred until the owner regains the `danmoisan` account.
- Both runbooks start with the same `Start here` section. It holds the first-step sentence, a scope table that states the division of work, one numbered sequence table for both runbooks, and the rule that the table wins over any conflicting step.
- Rename Stage 2 is the only procedure for the GitHub repository rename. It covers the rename, the remote update, the replacement of the npm trusted-publisher record and of the Marketplace Trusted Publishing policy, and the agent's follow-up pull request. That pull request updates the manifest URL fields and `CI_HARNESS_REPOSITORY`, and the next release runs within 2 days. Release step 12 and owner step 12 only point to rename Stage 2.
- The rename Stage 0 publish check reads `dist-tags.latest`. It rejects a `-bootstrap` version, because the placeholder `2.0.5-bootstrap.0` is currently `latest` and has no executable.
- Rename Stage 1 step 8 states what the owner sees and does for the settings migration. The source is the extension's migration code.

## Inputs / Outputs

- Inputs (CLI flags, files, env vars):
  - `scripts/harness-generation/sources/mcp-servers.json` (`package` field of server `drm-harness`) as the generator source.
  - `packages/mcp-server/package.json` (`name`, and `version` as the Codex pin source).
  - `scripts/product-rename/rename-mapping.json` (`entries`, `protected_spans`, and the new optional `scope_moves`).
  - The `-PackageName` parameter defaults of `scripts/ci/Wait-PinnedMcpServerVersion.ps1` and `scripts/dev-tools/Invoke-ReleaseVerification.ps1`.
  - The two runbooks: `.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md` (later `.dev/completed/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md`) and `docs/drm-harness-rename-runbook.md`. The new Pester test reads both.
  - No new environment variable. `NPM_TOKEN` and `NODE_AUTH_TOKEN` remain forbidden in workflows.
- Outputs (artifacts, logs, telemetry):
  - Regenerated `.mcp.json`, `.codex/config.toml` (MCP region), `extensions/drm-harness/resources/claude-dir-customizations/.mcp.json`, and `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/config.toml`.
  - Workflow notices and errors in `publish-mcp-npm.yml` and `verify-published-releases.yml` that name the new package.
  - A new validation error label for malformed `scope_moves`, emitted with the existing `PRODUCT_RENAME_MAPPING_INVALID:` prefix.
  - The revised release runbook and rename runbook.
  - A new Pester test file for the `Start here` identity, in a folder of `config/poshqc-scan.json` `test.scanFolders` (`scripts`, `tests/powershell`, `tests/scripts`).
  - Verification evidence under `.dev/active/1286-move-mcp-package-to-dmoisan-npm-scope/evidence/<kind>/`. The end-to-end runbook reading goes under `evidence/qa-gates/`.
- Config keys and defaults:
  - `rename-mapping.json` `scope_moves`: optional; when it is absent, no scope move is allowed. Committed value: `[{"from": "@danmoisan/", "to": "@dmoisan/"}]`.
  - `rename-mapping.json` `mapping_version` may be raised to 2; no test pins its value.
  - `-PackageName` default: `@dmoisan/drm-harness-mcp`.
- Versioning or backward-compatibility constraints:
  - This item does not change `packages/mcp-server/package.json` `version`; the Codex pin keeps reading it.
  - `config/release-reconciliation-floor.json` is keyed by version (`version_floor` `2.0.4`) and does not change. The first release version of the new package is above the floor.
  - A mapping file without `scope_moves` validates exactly as before.
  - The rename runbook stays at exactly `docs/drm-harness-rename-runbook.md` and on the product rename guard's permanent exclusion list, because product-rename files and tests pin that path (addendum section 9).

## API / CLI Surface

- Example invocations with expected outputs (concise):
  - `pwsh -File scripts/harness-generation/Invoke-HarnessGeneration.ps1` writes the generated and bundle MCP configuration files. The same script with `-Check` then reports no drift.
  - `pwsh -File scripts/product-rename/Invoke-ProductRenameGuard.ps1` exits 0 on the tree.
  - The MCP configuration entry runs `npx -y @dmoisan/drm-harness-mcp` (Claude, unpinned) and `@dmoisan/drm-harness-mcp@<version>` (Codex, pinned to `packages/mcp-server/package.json` `version`).
  - `publish-mcp-npm.yml` checks `npm view @dmoisan/drm-harness-mcp@<version>` and polls the same exact-version operand after publishing.
  - `verify-published-releases.yml` runs `npm view '@dmoisan/drm-harness-mcp' versions --json`.
  - Rename Stage 0 owner check: `npm view @dmoisan/drm-harness-mcp dist-tags.latest` prints a version that has no `-bootstrap` suffix and equals `version` in `packages/mcp-server/package.json` on `main`.
- Contracts and validation rules:
  - `scope_moves` shape (new rule label, recommended `M7`): an array of objects with string `from` and `to`. Each value matches `^@[a-z0-9][a-z0-9._-]*/$`, `from` values are unique, and `from` differs from `to`. Any violation throws `PRODUCT_RENAME_MAPPING_INVALID:` with the new label.
  - Rule M2: the expected `to` of an entry is the base-form rewrite of its `from`. When that rewrite starts (ordinal comparison) with a declared `scope_moves[].from`, the prefix is replaced by the matching `to`. Any other mismatch fails M2 as it does now.
  - Rule M3 (a `to` must not contain any `from`) is unchanged and passes for `@dmoisan/drm-harness-mcp`.
  - The guard reports occurrences of mapping `from` tokens only. It never searches for a `to` value, so `@dmoisan/drm-harness-mcp` needs no allowlist entry.
  - `Start here` identity contract: in each runbook, the `Start here` section runs from its heading to the next heading of equal or higher level. After line-ending normalization, the two sections are byte-equal. The `Start here` heading is the first heading after the `# ` title.

## Data & State

- Data transformations and invariants:
  - `rename-mapping.json` entry `@danmoisan/drm-copilot-mcp` keeps its `from`; its `to` becomes `@dmoisan/drm-harness-mcp`.
  - These three stay equal pair for pair: the `rename-mapping.json` entries, `Get-ProductRenameSpecEntry` and `Get-ProductRenameSpecMappingObject` in `tests/scripts/product-rename/ProductRename.SpecTables.ps1`, and `LEGACY_NAME_TOKENS` in `extensions/drm-harness/src/lib/push-down/legacy-name-mapping.ts`.
  - `toLegacyName("@dmoisan/drm-harness-mcp")` returns `@danmoisan/drm-copilot-mcp` (longest token first).
  - `RENAMED_MCP_PACKAGE` in `extensions/drm-harness/src/lib/push-down-integration/integration-legacy-names.ts` and `PACKAGE` in `extensions/drm-harness/test/lib/push-down/push-down-legacy-conversion.test.ts` equal the new `LEGACY_NAME_TOKENS` entry.
  - The root and bundle copies of each generated MCP configuration stay byte-equal.
  - The two `Start here` sections stay byte-equal after line-ending normalization. The `Status` column changes in both copies together.
- Registry state, recorded as status in the release runbook (supplied by the coordinator; this item does not re-query the registry):
  - Release steps 1 and 2 are complete. On 2026-12-10, step 2 published `@dmoisan/drm-harness-mcp@2.0.5-bootstrap.0`.
  - The dist-tags `latest` and `bootstrap` both point to `2.0.5-bootstrap.0`.
  - The registry also lists a version `0.0.0-stage`. npm created it because the command-line publish was staged and then approved on the npm website.
- Caching or persistence details: none. This item changes no registry state.
- Migration or backfill requirements (if any):
  - `packages/mcp-server/package-lock.json` top-level `name` and `packages[""].name` are edited literally. There is no `npm install` regeneration, so resolved dependency metadata does not change. The root `package-lock.json` carries no occurrence and is not changed.
  - History under `.dev/` is not rewritten, except the #1254 release runbook.

## Constraints & Risks

- This change publishes, tags, deprecates, and renames nothing (owner directive OD-1). The runbooks describe owner and agent actions that take place after this item merges.
- Rule M2 trap: if the mapping `to` changes without the `scope_moves` extension, `ConvertFrom-ProductRenameMappingJson` throws `PRODUCT_RENAME_MAPPING_INVALID: M2`. That fails the CI job `product-rename-guard / Product Rename Guard`, `ProductRename.RepoGate.Tests.ps1`, and `ProductRename.Mapping.Tests.ps1`. Mitigation: the M2 extension and its negative tests land together with the data change.
- Mapping coupling: editing `rename-mapping.json` without `ProductRename.SpecTables.ps1` and `legacy-name-mapping.ts` fails `contains the spec entry <From> -> <To>` and the Jest test `LEGACY_NAME_TOKENS parity with the rename tool`. Mitigation: the three files change in one task.
- Generator drift: `-Check` and `HarnessGeneration.RepoGate.Tests.ps1` report a hand edit of `.mcp.json`, `.codex/config.toml`, or either bundle copy as drift. Mitigation: edit only the generator source, then run the generator and `-Check`.
- Guard text trap: `scripts/product-rename/enforced/full.json` enforces every tracked path. New text that names a rename-mapping `from` token (for example `drm-copilot` or `@danmoisan/drm-copilot-mcp`) fails the guard outside the guard-excluded paths. Those paths are `.dev/**`, `docs/drm-harness-rename-runbook.md`, `extensions/*/CHANGELOG.md`, and the legacy-name-mapping source and test. Both runbooks are guard-excluded. The new Pester test file is not, so it must not contain any `from` token. Mitigation: the test compares the two files and does not embed old identities; run the guard locally.
- CI-only guard on ubuntu: the guard runs on `ubuntu-latest` over `git ls-files`, so a skipped local run shows a guard failure only in CI. Mitigation: run `scripts/product-rename/Invoke-ProductRenameGuard.ps1` locally before every push.
- Missed reference: if one occurrence is missed, the release would poll or verify a package that cannot be published. Mitigation: the repository search in AC-1 is part of verification.
- npm two-factor change: the research record reports that npm stopped accepting new authenticator-app (TOTP) setups in 2025. Decision D-1286-6 keeps the authenticator-app instruction where npm offers it and documents the synced-passkey fallback.
- False-pass trap in rename Stage 0: `npm view <package> version` prints `2.0.5-bootstrap.0` before the real release, because the placeholder is `latest`. A first-time operator would pass Stage 0 and install an extension whose `.mcp.json` cannot start the server. Mitigation: AC-21 replaces the check with a `dist-tags.latest` comparison that rejects `-bootstrap`.
- Destination CI after the repository rename: `CI_HARNESS_REPOSITORY` in `extensions/drm-harness/src/lib/push-down/push-down-ci-workflows.ts` is written into destination caller workflows as a `uses:` reference. GitHub does not redirect action calls to a renamed repository. Mitigation: rename Stage 2 assigns the constant change to the agent's follow-up pull request and tells the owner to refresh destination push-downs. This item does not make the code change.
- npm trusted-publisher expiry: a newly created npm trusted-publisher configuration expires if its first successful publish does not happen within 2 days (`docs.npmjs.com/trusted-publishers`, read 2026-12-10). An expired record must be deleted and created again. Mitigation: rename Stage 2 has the owner replace the records, then the agent merges its URL pull request and runs the next release within 2 days of the new npm record (decision D-1286-10).
- Start here drift: the two copies can diverge when one is edited. Mitigation: the durable Pester test (AC-16) fails CI on any difference.
- #1254 folder move: when the #1254 feature completes, its folder moves to `.dev/completed/`. Mitigation: the test resolves the release runbook at either path and fails when neither exists. The `Start here` text names the `.dev/active/` path, so the change that moves the folder must update that path in both copies in the same change. The test then still passes, because it compares the two copies.
- Pester scan scope: CI runs a Pester file only when it lies under a folder of `config/poshqc-scan.json` `test.scanFolders` (`scripts`, `tests/powershell`, `tests/scripts`). A file under `tests/docs/` would never run. Mitigation: the planner places the test under `tests/scripts/` or `tests/powershell/`, mirroring a sensible location.
- PowerShell batch budget: the production PowerShell files `Wait-PinnedMcpServerVersion.ps1`, `Invoke-FullRelease.ps1`, `Invoke-ReleaseVerification.ps1`, and `ProductRename.Mapping.psm1` change, so the item checkpoint selects the `large` route. The new Pester file is a test file and adds no production PowerShell file.
- File size: `ProductRename.Mapping.psm1` is 587 lines. The `scope_moves` helper stays compact; if the file would reach 700 lines, the helper moves to a new module. Markdown runbooks are exempt from the file-size tiers.

## Decisions

- D-1286-5 (product rename mapping): extend the mapping with an explicit optional `scope_moves` key and amend M2. The alternatives were rejected. Skipping M2 for any scoped name would silently accept a mistyped scope. A TypeScript-only second mapping stage would leave the old name in live files. This is the recommended option of research section 4, selected in the coordinator task prompt.
- D-1286-6 (npm two-factor method): the runbook tells the owner to choose an authenticator app when npm offers it. When npm offers only a security key or passkey, the owner registers a synced passkey (phone or password manager) instead of a single physical key, adds a second key where offered, and saves the recovery codes.
- D-1286-7 (scope widening, coordinator task direction): the item also makes the release runbook and the rename runbook consistent and current, according to addendum sections 3 to 8. The coordinator's `Start here` content (AC-16) replaces the recommended text of addendum section 10.
- D-1286-8 (Start here identity proof, coordinator task direction): a durable, committed Pester test proves that the two `Start here` sections are identical. It replaces the addendum's recommendation of a one-time scratch script (addendum sections 11 item 1 and 12). Two addendum objections are addressed. The folder move is handled by resolving either path. The test is a repository gate on documentation shared by two files, so it belongs with the existing repository-gate Pester tests.
- D-1286-9 (order inside rename Stage 2, autonomous mode under OD-2, recommended option of addendum section 7): the agent's URL pull request merges after the repository rename and before the owner replaces the npm trusted-publisher record and the Marketplace policy. The next release then runs within 2 days of the new npm record. This order starts the 2-day period as late as possible. Merging the pull request publishes nothing, because publishing runs only on a tag push. In the `Start here` sequence table, row 7 lists these actions as the content of rename Stage 2 and does not impose a different order. Superseded by D-1286-10.
- D-1286-10 (coordinator, supersedes D-1286-9): row 7 of the owner's `Start here` table says the record replacement is part of rename Stage 2 and the agent then updates the manifest URLs and runs a release within 2 days. Stage 2 follows that order so that no step contradicts the table: rename the repository, set the remotes, replace the npm trusted-publisher record and the Marketplace policy, tell the agent, the agent's URL pull request merges, then the release runs within 2 days of the new npm record. The order is workable: the URL pull request is a small agent change, and the published `repository.url` is correct at the time of the release because the pull request merges before the tag push.

## Implementation Strategy

- Implementation scope (what changes, not sequencing):
  - Generator source `scripts/harness-generation/sources/mcp-servers.json`, then a generator run for `.mcp.json`, `.codex/config.toml`, and their bundle copies.
  - `packages/mcp-server/package.json`, `packages/mcp-server/package-lock.json`, `packages/mcp-server/README.md`.
  - Workflows `.github/workflows/publish-mcp-npm.yml`, `.github/workflows/verify-published-releases.yml`, and the comment in `.github/workflows/publish-extension.yml`.
  - Scripts `scripts/ci/Wait-PinnedMcpServerVersion.ps1`, `scripts/dev-tools/Invoke-FullRelease.ps1` (pin regex and replacement), `scripts/dev-tools/Invoke-ReleaseVerification.ps1`.
  - Product rename: `scripts/product-rename/rename-mapping.json`, `scripts/product-rename/ProductRename.Mapping.psm1`, `tests/scripts/product-rename/ProductRename.SpecTables.ps1`, `tests/scripts/product-rename/ProductRename.Mapping.Tests.ps1`.
  - Extension: `src/lib/push-down/legacy-name-mapping.ts`, `src/lib/push-down-integration/integration-legacy-names.ts`, `src/migrate-development-docs-cli.ts`, `test/lib/push-down/push-down-legacy-conversion.test.ts`, `README.md`, `PUBLISHING.md`, `CHANGELOG.md` (the Unreleased #1249 entry, updated in place), all under `extensions/drm-harness/`.
  - Documentation: `README.md`.
  - Tests that assert the name: `tests/scripts/ci/Wait-PinnedMcpServerVersion.Tests.ps1`, `tests/scripts/dev-tools/Invoke-FullRelease.Tests.ps1`, `tests/scripts/dev-tools/Invoke-ReleaseVerification.Tests.ps1`, `tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1`, `tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py`.
  - Runbooks: `.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md` and `docs/drm-harness-rename-runbook.md`, revised according to addendum sections 3, 4, 7, and 8 and AC-15 to AC-21.
  - A new Pester test for the `Start here` identity. The planner chooses the path under `tests/scripts/` or `tests/powershell/`.
- New classes/functions/commands to add or update:
  - A compact `scope_moves` validation helper called from `ConvertFrom-ProductRenameMappingJson`.
  - The M2 comparison in `Assert-ProductRenameMappingEntry` applies a matching scope move.
  - The returned mapping object may carry `ScopeMoves`.
  - The new Pester test has a section-extraction helper, defined in the test file or a test-support file. It extracts the text from a heading to the next heading of equal or higher level, and it is exercised with in-memory strings.
- Dependency changes (new/removed packages) and rationale: none.
- Logging/telemetry additions and locations: none beyond the new validation error label and the renamed workflow notice and error text.
- Rollout plan (feature flags, staged deploys, fallback path): the change merges to `main` without a release. Publication of the release version of `@dmoisan/drm-harness-mcp` follows the release runbook as owner and agent actions outside this item. Until then, `.mcp.json` on `main` still cannot start the MCP server, as it cannot now.

## Acceptance Criteria

- [x] AC-1: No tracked live file (everything outside `.dev/`, excluding gitignored output) contains `@danmoisan/drm-harness-mcp`. Every such reference in the research inventory (section 1 of the research record) names `@dmoisan/drm-harness-mcp`. This includes the generator source `scripts/harness-generation/sources/mcp-servers.json` and the generated or bundle files `.mcp.json`, `.codex/config.toml`, `extensions/drm-harness/resources/claude-dir-customizations/.mcp.json`, and `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/config.toml`. These generated and bundle files change only through `scripts/harness-generation/Invoke-HarnessGeneration.ps1`, never by hand. Verified by a recorded repository search for the literal `@danmoisan/drm-harness-mcp` over the item worktree, with `.gitignore` honored and `.dev/**` excluded, that returns no match, and by the generator `-Check` (AC-7).
- [x] AC-2: The following are unchanged: references to `@danmoisan/drm-copilot-mcp` that describe the old published package, the unscoped `bin` name `drm-harness-mcp`, the Marketplace publisher identities (`DanMoisan`, `danmoisan.drm-copilot`, `danmoisan.drm-harness`), and the GitHub owner `drmoisan`. Verified by a recorded repository search for `@danmoisan/drm-copilot-mcp` and for `danmoisan` over the item worktree (`.gitignore` honored, `.dev/**` excluded) whose hits match research sections 2 and 3, and by the Jest assertion on `manifest.bin` in `extensions/drm-harness/test/packaging/discovery-resources.test.ts`.
- [x] AC-3: Product rename mapping (decision D-1286-5):
  - `scripts/product-rename/rename-mapping.json` keeps the entry from `@danmoisan/drm-copilot-mcp`, and its `to` is `@dmoisan/drm-harness-mcp`.
  - The file has an optional top-level `scope_moves` list `[{"from": "@danmoisan/", "to": "@dmoisan/"}]`.
  - `ConvertFrom-ProductRenameMappingJson` in `scripts/product-rename/ProductRename.Mapping.psm1` validates `scope_moves` under a new rule label: an array of objects with string `from` and `to` matching `^@[a-z0-9][a-z0-9._-]*/$`, unique `from`, and `from` not equal to `to`.
  - Rule M2 applies a matching scope move (ordinal prefix) after the base-form rewrite and stays strict for everything else.
  - `tests/scripts/product-rename/ProductRename.SpecTables.ps1` and `LEGACY_NAME_TOKENS` in `extensions/drm-harness/src/lib/push-down/legacy-name-mapping.ts` change together with the mapping.

  Verified by:
  - new Pester cases in `tests/scripts/product-rename/ProductRename.Mapping.Tests.ps1` proving that the committed mapping loads, that a `@dmoisan/` target without `scope_moves` fails M2, and that a malformed `scope_moves` fails with the new label;
  - `scripts/product-rename/Invoke-ProductRenameGuard.ps1` exiting 0 on the tree;
  - `ProductRename.RepoGate.Tests.ps1` and the Jest test `LEGACY_NAME_TOKENS parity with the rename tool` passing.
- [x] AC-4: New prose that names `@danmoisan/drm-copilot-mcp` appears only in guard-excluded paths (`.dev/**`, `docs/drm-harness-rename-runbook.md`, `extensions/*/CHANGELOG.md`, the legacy-name-mapping source and test). Verified by the product rename guard `scripts/product-rename/Invoke-ProductRenameGuard.ps1` exiting 0 locally and by the CI job `product-rename-guard / Product Rename Guard` passing.
- [x] AC-5: The release scripts and workflows publish, poll, and verify `@dmoisan/drm-harness-mcp`. This covers `.github/workflows/publish-mcp-npm.yml`, `.github/workflows/verify-published-releases.yml`, the comment in `.github/workflows/publish-extension.yml`, the `-PackageName` defaults of `scripts/ci/Wait-PinnedMcpServerVersion.ps1`, the pin regex and replacement of `Set-CodexMcpVersionPin` in `scripts/dev-tools/Invoke-FullRelease.ps1`, and the `-PackageName` default of `scripts/dev-tools/Invoke-ReleaseVerification.ps1`. `config/release-reconciliation-floor.json` is unchanged. Verified by `tests/scripts/ci/Wait-PinnedMcpServerVersion.Tests.ps1`, `tests/scripts/dev-tools/Invoke-FullRelease.Tests.ps1`, `tests/scripts/dev-tools/Invoke-ReleaseVerification.Tests.ps1`, and `tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1` asserting the new name and passing, and by `git diff` of the branch showing no change to `config/release-reconciliation-floor.json`.
- [x] AC-6: `packages/mcp-server/package.json` `name` and the top-level `name` and `packages[""].name` of `packages/mcp-server/package-lock.json` are `@dmoisan/drm-harness-mcp` (literal edit), and the root `package-lock.json` is not changed. Verified by `npm --prefix packages/mcp-server ci --dry-run` succeeding, the CI job `NPM Audit Gate / npm audit (packages/mcp-server)` passing, and `git diff` of the branch showing no change to the root `package-lock.json`.
- [x] AC-7: The harness generator `scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` reports no drift, and the push-down contract tests pass. Verified by `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1` (`reports no drift for any generated target in the working tree`), `tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py`, and `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py` passing.
- [x] AC-8: The release runbook `.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md` names the npm account `dmoisan` and the package `@dmoisan/drm-harness-mcp` throughout: the intro, the H5 decision, the token table, ordered-procedure steps 1, 2, 3, 7, and 10, `### Before you start`, and the owner instructions. `### Before you start` names `dmoisan` for step 3 and rename Stage 2, and `danmoisan` only for the deferred step 10. Verified by a recorded search of that file for `danmoisan`. The only remaining hits are the old package `@danmoisan/drm-copilot-mcp`, the deferred step 10 sign-in account, and the scope-move decision record.
- [x] AC-9: Release steps 1 and 2 are recorded as complete, and owner step 2 keeps the complete first-time instructions as the record of what was done.
  - Ordered-procedure step 1 carries the status "complete on 2026-12-09", citing `evidence/other/release-preconditions.2026-12-09T17-43.md` of the #1254 folder.
  - Ordered-procedure step 2 carries the status "complete on 2026-12-10". Its check text, which said whether npm sets `latest` and claimed that nothing can use the name, is replaced by the registry-state facts. The consequence is stated: until release step 6, `latest` is the placeholder.
  - The first line of `### Owner step 2: publish the placeholder package` is a completed-status line: the step was completed on 2026-12-10 and must not be repeated.
  - A status paragraph, not phrased as an instruction, records the registry state:
    - the dist-tags `latest` and `bootstrap` both point to `2.0.5-bootstrap.0`;
    - npm held the command-line publish for approval on the npm website, the owner approved it there, and npm recorded an extra version `0.0.0-stage`.
  - Below the status lines, the instructions remain complete for someone who has never published to npm, in this order:
    - (a) Sign in at npmjs.com as `dmoisan` (create the account first if it does not exist) and verify the account's email address if npm asks. Turn on two-factor authentication under Account, then Two-Factor Authentication, choosing an authenticator app (not only a security key), and save the recovery codes in a safe place. One sentence says why: a lost security key locked the previous account. Per decision D-1286-6, the step states the fallback when npm offers only a security key or passkey: register a synced passkey (phone or password manager) instead of a single physical key, add a second key where offered, and save the recovery codes.
    - (b) Create a folder outside the repository and open it in a terminal.
    - (c) Run `npm init -y`, `npm pkg set name=@dmoisan/drm-harness-mcp version=2.0.5-bootstrap.0 license=MIT`, `npm pkg delete main scripts keywords`, and the command that creates the README. A statement says that the version assumes `packages/mcp-server/package.json` is still `2.0.4`.
    - (d) Run the dry run `npm publish --dry-run --access public --tag bootstrap`, and check its output: the package name, the version, the tag, and a file list of only `package.json` and `README.md`.
    - (e) Run `npm login` (browser sign-in as `dmoisan`), then `npm whoami`, which prints `dmoisan`.
    - (f) Run `npm publish --access public --tag bootstrap` and enter the authenticator code if asked. The expected last output line is `+ @dmoisan/drm-harness-mcp@2.0.5-bootstrap.0`. A note states that npm can hold the publish for approval on the website.
    - (g) Run `npm view @dmoisan/drm-harness-mcp dist-tags` and compare with its expected output.
    - (h) Tell the agent.

  Verified by review of ordered-procedure steps 1 and 2 and `### Owner step 2: publish the placeholder package` against these items, in order, recorded in the feature audit.
- [x] AC-10: Owner step 3 of the release runbook is configured on the `@dmoisan/drm-harness-mcp` package under the `dmoisan` account (package URL `https://www.npmjs.com/package/@dmoisan/drm-harness-mcp`) and keeps the existing field table with the npm publish allowed action. Its repository note states that the repository name is `drm-copilot` until rename runbook Stage 2 replaces this record. Owner step 4 states that rename runbook Stage 2 replaces its policy. Verified by review of `### Owner step 3: add the npm trusted publisher` and `### Owner step 4: add the Marketplace Trusted Publishing policy`, recorded in the feature audit.
- [x] AC-11: Release step 10 (`npm deprecate` of `@danmoisan/drm-copilot-mcp`) and owner step 10 are marked as deferred until the owner regains the `danmoisan` account. The deprecation message names `@dmoisan/drm-harness-mcp`, and the step states that it is run after `npm login` signed in as `danmoisan`. Release step 9 and the owner `Order and timing` text state the deferral. They also state that the `Start here` sequence table decides the order, in which step 11 follows rename Stages 0 and 1 and step 10 does not block later rows. Verified by review of ordered-procedure steps 9 and 10, `Order and timing`, and `### Owner step 10: deprecate the old npm package`, recorded in the feature audit.
- [x] AC-12: The `## Decisions and context` section of the release runbook records that the package moved to the `@dmoisan` scope on 2026-12-10, and why: access to the `danmoisan` account was lost, a scope belongs to one account, neither package name had been published, and the new name was confirmed free on 2026-12-10. Verified by review of `## Decisions and context`, recorded in the feature audit.
- [x] AC-13: This item publishes, tags, deprecates, and renames nothing. Verified by the item evidence recording no `npm publish`, `npm deprecate`, `vsce publish`, tag push, release workflow dispatch, repository rename, npm trusted-publisher change, or Marketplace policy change, and by `git ls-remote --tags origin` showing no tag created from the branch.
- [x] AC-14: The PowerShell, Python, and TypeScript toolchains pass (format, lint, type check, architecture, unit tests). `scripts/product-rename/ProductRename.Mapping.psm1` keeps at least 85% line coverage, and a Pester case exercises each new `scope_moves` and M2 branch. No touched file exceeds 800 lines, and no baselined legacy file grows. Verified by the final QA loop evidence under `.dev/active/1286-move-mcp-package-to-dmoisan-npm-scope/evidence/`, the Pester coverage report for `ProductRename.Mapping.psm1`, and the repository file-size check.
- [x] AC-15: Division of work. The scope table of the `Start here` section (AC-16) states the division of work at the top of each runbook:
  - The release runbook `.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md` covers publishing the new npm package and the new Marketplace extension, verifying them, and the deprecations.
  - The rename runbook `docs/drm-harness-rename-runbook.md` covers the owner's local cutover and the GitHub repository rename.

  In addition, the opening prose of each runbook (the release intro and the rename `## Purpose and Audience`) names the other runbook by its repository-relative path. The rename `## Purpose and Audience` states that the code rename merged into `main` on 2026-12-09 (pull request #1283). Verified by review of both runbooks, recorded in the feature audit and in the AC-22 evidence.
- [ ] AC-16: `Start here` section (decision D-1286-8). Both runbooks have, as the first section after the `# ` title (heading `## Start here`, with only blank lines between the title and it), an identical section that consists of these elements in this order:
  1. The sentence: "Start with the release runbook (`.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md`). Do not start the rename runbook until release step 9 is complete."
  2. A scope table with one row per runbook and the columns "Runbook (path)", "Covers", "Does not cover", and "Who acts":
     - Release runbook row (`.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md`). Covers: publishing `@dmoisan/drm-harness-mcp` and `DanMoisan.drm-harness`, verifying them, and deprecating the old npm package and the old extension. Does not cover: anything on the owner's computer, or the GitHub repository rename. Who acts: owner and agent, as each step states.
     - Rename runbook row (`docs/drm-harness-rename-runbook.md`). Covers: installing the new extension and removing the old one, restarting sessions, the GitHub repository rename together with replacing both publishing records, the local folder rename, moving the Claude Code project directory, and the Codex trust entries. Does not cover: publishing or deprecation. Who acts: owner, and the agent for the Stage 2 follow-up pull request and release.
  3. A single numbered sequence table for both runbooks, with the columns "Order", "Runbook", "Steps", "Actor", "Starts when", and "Status", and these rows in this order:
     - 1: release steps 1-2; actor Agent (step 1) and Owner (step 2); starts when: first row; status Complete.
     - 2: the merge of issue #1286 (this change); actor Agent; starts when: row 1 is complete; status Complete. Row 2 becomes complete when this change merges.
     - 3: release steps 3-4; actor Owner; starts when: row 2 is complete, on release day, immediately before row 4; status Not started.
     - 4: release steps 5-9; actor Agent, with the owner merging the version bump pull request and approving the tag push; starts when: row 3 is complete, within 2 days of release step 3; status Not started.
     - 5: rename Stages 0-1; actor Owner; starts when: row 4 is complete (release step 9 passed); status Not started.
     - 6: release step 11, with step 10 deferred until the `danmoisan` npm account is recovered; actor Owner; starts when: row 5 is complete (rename Stage 1 Verify passed); status Not started.
     - 7: rename Stage 2, which includes the release step 12 record replacement and is followed by the agent's manifest URL pull request and a release within 2 days; actor Owner and Agent; starts when: row 6 is complete (release step 11 done); status Not started.
     - 8: rename Stages 3-5; actor Owner; starts when: row 7 is complete (rename Stage 2 Verify passed), in stage order; status Not started.
  4. The rule: "If a step in either runbook appears to conflict with this table, follow this table and report the conflict."

  The `Start here` text names only current identities (`drm-harness`, `DanMoisan.drm-harness`, `@dmoisan/drm-harness-mcp`). An old identity is permitted in it only if it is needed, because both runbooks are guard-excluded.

  Verified by a new durable Pester test that:
  - extracts the `Start here` section from each runbook (from its heading to the next heading of equal or higher level);
  - asserts byte equality after line-ending normalization;
  - asserts that it is the first section after the title;
  - locates the release runbook at `.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md`, or at `.dev/completed/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md` when the active path does not exist, and fails with a clear message when neither exists;
  - has in-memory cases for its extraction helper: equal after CRLF/LF normalization, a one-character difference, a section that is not first, and a missing section. No temporary files are used.

  The test file lies under a folder of `config/poshqc-scan.json` `test.scanFolders` (`tests/scripts/` or `tests/powershell/`; `tests/docs/` is not scanned), so CI runs it. It contains no rename-mapping `from` token (for example `drm-copilot` or `@danmoisan/drm-copilot-mcp`), because the test file is not guard-excluded. The test passes locally and in CI, and the product rename guard exits 0. The sequence-table content is additionally verified by review in the AC-22 evidence.
- [ ] AC-17: One combined order and exact references. Every step, stage, precondition, and cross-reference in either runbook is consistent with the `Start here` sequence table. Every reference to the other runbook or to a step or stage names a repository-relative file path plus a step or stage number. Every vague reference is replaced, including "the procedure of the release child of the epic", "the release child", "the extension child of the epic", "the rename runbook child", and the label "D3". The rename `## Ordering Table` is removed, or reduced to stage preconditions that cite `Start here` (addendum RN-7). Every term or label that a first-time operator would not know is defined, or is replaced by plain text:
  - decision labels such as `OD-1254-1` and `H5`;
  - "dist-tag", "trusted publisher", "provenance", "OIDC", "Trusted Publishing policy", "main-session agent";
  - "integration pull request", "epic", "sibling worktree".

  A short `## Terms` list after `Start here` is acceptable (addendum RL-6, RL-11, RL-19, RL-24). Verified by recorded zero-match searches of both runbooks for `release child`, `extension child`, `rename runbook child`, and `(D3)`, and by the AC-22 review.
- [x] AC-18: The repository rename in one place. Rename Stage 2 (heading `## Stage 2 - GitHub Repository Rename and Publishing Records`) is the only procedure for the GitHub repository rename.
  - Precondition: rename Stage 1 Verify passed, release step 11 done, no release in progress, and the owner can finish the record replacement and the release within 2 days.
  - Its steps, in order (decision D-1286-10):
    1. Rename the repository to `drm-harness` under **Settings**, **General**, keeping the redirect facts (GitHub Pages and `uses:` action calls are not redirected) and the instruction never to reuse the old name.
    2. In each clone, run `git remote set-url origin https://github.com/drmoisan/drm-harness.git`, then `git remote -v`. The `<new-url>` placeholder is removed.
    3. Replace the npm trusted-publisher record on `@dmoisan/drm-harness-mcp`, signed in as `dmoisan`. npm records cannot be edited, so add the new record and remove the old one; if npm accepts only one record, remove the old one first. Use the fields of release owner step 3 with repository `drm-harness`, and read the saved values again.
    4. Replace the Marketplace Trusted Publishing policy: create the new policy with the fields of release owner step 4 and repository `drm-harness`, then delete the policy whose repository is the old name. If the policy name is refused, delete the old policy first.
    5. Tell the agent.
    6. The agent's follow-up pull request, which the owner merges:
       - it updates the manifest URL fields (`repository.url`, `bugs.url`, `homepage`) in `extensions/drm-harness/package.json` and `packages/mcp-server/package.json`;
       - it sets `CI_HARNESS_REPOSITORY` in `extensions/drm-harness/src/lib/push-down/push-down-ci-workflows.ts` to `drmoisan/drm-harness`, because destination `uses:` references are not redirected;
       - it decides each other live reference to the old repository that the addendum lists.
       It merges after the records are replaced and before the tag push. npm requires the published `package.json` `repository.url` to match the repository exactly, and merging publishes nothing.
    7. The owner approves the tag push when the agent asks.
    8. The agent runs release steps 5-7 of the release runbook within 2 days of the new npm record. Reason: a newly created npm trusted-publisher configuration expires if its first successful publish does not happen within 2 days, and an expired record must be deleted and created again.
    9. Search other repositories for the old repository name, and refresh the push-down of each destination whose CI calls the old repository's reusable workflows.
  - Stage 2 Verify adds these checks: one npm record and one Marketplace policy with repository `drm-harness`; release step 7 green for the release of step 8; the npm provenance statement names `drmoisan/drm-harness`; and the ruleset matches a record taken in a new Stage 0 step.
  - Stage 2 Rollback adds recreating the old records and reverting the pull request of step 6.
  - Release ordered-procedure step 12 and `### Owner step 12` contain only a pointer to rename Stage 2 by path and heading, and repeat no part of the procedure.

  Verified by review of rename Stage 2 against these steps in order, and by a recorded search showing that release step 12 and owner step 12 contain no `git remote`, no record field table, and no `<new-name>`. Both are recorded in the AC-22 evidence.
- [x] AC-19: Stale and conflicting statements removed or corrected in both runbooks. Every finding row of addendum section 3 (rows `RN-*`) and section 4 (rows `RL-*`) is applied as corrected there, or, where this spec supersedes the correction, as this spec states. Applied at least:
  - "No step runs during the epic" and the executor paragraph are removed (the epic merged on 2026-12-09).
  - The first-publish-window mitigation "do step 2 a day earlier" is replaced by the current H5 text (steps 3 to 7 on one day).
  - Rename `Unverified 9.8` is deleted, because the publish order is now defined.
  - Every `@danmoisan/drm-harness-mcp` is replaced.
  - "It is the only file that names the old listings" is deleted.
  - The release step 11 sentence that allows the repository rename before step 11 is deleted.
  - The rename Stage 1 Rollback statement "The settings are not otherwise touched by this stage." is corrected.
  - The rename Stage 3 step 6 `npm ci` "fallback" is corrected (`poetry install`, then `npm ci` in each folder with a `package-lock.json`).
  - The rename `### Unpublished Package` troubleshooting is corrected to the `dist-tags.latest` check.
  - Release step 8 names `.dev/engineering/missed-npm-publish.runbook.md`.
  - Release step 5 states that the release version `2.0.5` differs from the placeholder and moves `latest`.
  - The `NPM_TOKEN` token-table row states that no owner action is needed.

  Verified by recorded zero-match searches of both runbooks for `@danmoisan/drm-harness-mcp`, `No step runs during the epic`, `decision P5`, `a day earlier`, `Unverified 9.8`, `does not specify that migration`, `<new-name>`, and `only file that names the old listings`, and by the AC-22 review of each addendum row, recorded in the AC-22 evidence.
- [x] AC-20: Rename Stage 1 step 8 replaces "is not specified here" with what the owner sees and does, taken from the extension's migration code (addendum section 8):
  - Nothing is required in the normal case. At its first start, `DanMoisan.drm-harness` copies the user-level and workspace-level values of the `drmCopilotExtension.` settings named by `LEGACY_SETTINGS_SUFFIXES` (`extensions/drm-harness/src/legacy-identity/legacy-identity-map.ts`), each named in the step text, to the matching `drmHarnessExtension.` settings. The copy runs once, without a prompt or notification, and skips a setting that already has a new value.
  - What the owner can check: under **View**, **Output**, `drm-harness`, the lines that start with `[drmHarnessExtension.settingsMigration]`. No such line means that no old setting had a value.
  - What to do if it fails: a `failed to copy` line means reload the window, and the copy runs again. A `Folder-level value ... was not migrated` line means set that value yourself in user or workspace settings.
  - The old entries stay in the settings files and can be deleted after the new values are confirmed.

  Verified by review of rename Stage 1 step 8 against `extensions/drm-harness/src/legacy-identity/settings-migration.ts` and `settings-migration-plan.ts`, recorded in the AC-22 evidence.
- [x] AC-21: Rename Stage 0 publish check. Stage 0 step 2, the first Stage 0 Verify bullet, and the publish-gate rationale use `npm view @dmoisan/drm-harness-mcp dist-tags.latest`. The check passes only when the printed version has no `-bootstrap` suffix and equals `version` in `packages/mcp-server/package.json` on `main`. The rationale states that until release step 6, `latest` is the placeholder `2.0.5-bootstrap.0`, which has no executable. Stage 0 step 3 points to step 7 of the release runbook by path. A new Stage 0 step records each repository ruleset, with its status and required status checks, for the Stage 2 comparison. Verified by review of `## Stage 0 - Preflight`, and by a recorded search of the rename runbook showing that `npm view` appears only in the `dist-tags.latest` form. Both are recorded in the AC-22 evidence.
- [ ] AC-22: End-to-end consistency verification. A final-phase plan task reads both runbooks end to end in the order of the `Start here` sequence table and records an evidence file under `.dev/active/1286-move-mcp-package-to-dmoisan-npm-scope/evidence/qa-gates/`, with `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:`, stating that:
  - no instruction contradicts another instruction or the `Start here` table;
  - no instruction refers to completed or obsolete state as pending, and each completed step carries a status, not an instruction;
  - every sequence-table row names a step or stage that exists in the named file;
  - the zero-match searches of AC-17 and AC-19 and the AC-16 Pester test passed, with their commands and results.

  Each finding is fixed before the item completes, and the evidence records the fix and a re-read. The feature review repeats the end-to-end reading and records its result in the feature audit. Verified by the evidence file and the feature audit.

## Out of Scope

- Publishing any package, including a release version of `@dmoisan/drm-harness-mcp`. The bootstrap version was published by the owner before this revision and is recorded only as status.
- Deprecating `@danmoisan/drm-copilot-mcp` or the old Marketplace extension.
- Marketplace actions: publisher identities, listings, and Trusted Publishing policies.
- Creating, changing, or deleting an npm trusted-publisher record.
- Renaming the GitHub repository.
- The `CI_HARNESS_REPOSITORY` and manifest URL changes (`repository.url`, `bugs.url`, `homepage`). Rename Stage 2 only describes them, for the later agent pull request.
- Pushing tags or running release workflows.
- Regenerating or editing the root `package-lock.json`, and refreshing resolved dependency metadata in `packages/mcp-server/package-lock.json`.
- Moving either runbook. The rename runbook path is pinned by product-rename files and tests, and the #1254 folder move belongs to issue #1254.
- Rewriting history under `.dev/` other than the release runbook.
- Creating, verifying, or securing the `dmoisan` npm account (owner actions, already done, recorded by the runbook).

## Definition of Done

- [ ] Acceptance criteria documented and mapped to tests or demos
- [ ] Behavior matches acceptance criteria in all documented environments
- [ ] Tests updated/added (unit/integration as applicable)
- [ ] Edge cases and error handling covered by tests
- [ ] Docs updated (README, .dev/active/... links)
- [ ] Telemetry/logging added or updated (if applicable)
- [ ] Toolchain pass completed (format → lint → type-check → test)

## Seeded Test Conditions (from potential)

- [ ] Pester tests of the release, verification, and npm-wait scripts and of the publish workflow.
- [ ] Python resource-contract tests of the pushed-down Codex configuration.
- [ ] Extension tests that read the package name.
- [ ] Pester test of the `Start here` identity of the two owner runbooks.
