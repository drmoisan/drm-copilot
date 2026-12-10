# `move-mcp-package-to-dmoisan-npm-scope` — User Story

- Issue: #1286
- Owner: drmoisan
- Status: Draft
- Last Updated: 2026-12-10T15-45
- Spec: `.dev/active/1286-move-mcp-package-to-dmoisan-npm-scope/spec.md`

## Story Statement

- As the repository owner, I want every live reference to the MCP server package to name `@dmoisan/drm-harness-mcp`, so that the package is published from the `dmoisan` npm account that I control, and the release workflows and scripts publish, poll, and verify a package that can exist.
- As the repository owner, I want the #1254 release runbook to record that I completed release step 2 and to keep the complete instructions I followed, so that the record is accurate and I do not repeat the step.
- As the repository owner doing these steps for the first time, I want the release runbook and the rename runbook to start with the same `Start here` section, with one combined order, exact paths, the repository rename in one place, and no stale statements or undefined terms, so that I can follow both runbooks from start to end without guessing which file or step comes next.
- As a maintainer of a destination repository that receives push-down files, I want the pushed-down MCP configuration and the legacy-name conversion to name `@dmoisan/drm-harness-mcp`, so that the MCP server starts once the package is published and my repository is not told to convert to a name that cannot be published.

## Problem / Why

The MCP server package was named `@danmoisan/drm-harness-mcp`, a name that was never published. The repository owner can no longer sign in to the npm account `danmoisan`, which owns the `@danmoisan` scope, and publishes from the account `dmoisan` instead. An npm scope belongs to one account, so the package moves to `@dmoisan/drm-harness-mcp`. On 2026-12-10 the owner published the placeholder `@dmoisan/drm-harness-mcp@2.0.5-bootstrap.0`. Until a release version is published, `.mcp.json` on `main` cannot start the MCP server.

The owner completes the release and the rename with two runbooks: `.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md` and `docs/drm-harness-rename-runbook.md`. The runbooks currently have these defects:

- They do not state which runbook covers what, or in which order their steps run.
- They point to each other with vague references such as "the release child of the epic".
- They describe the repository rename twice, with different content.
- They contain statements that became stale when the epic merged on 2026-12-09 and when step 2 completed.
- Their Stage 0 publish check passes on the placeholder.

## Personas & Scenarios

- Persona: Repository owner (release operator, first-time operator)
  - Who: the single maintainer of the repository. The owner publishes the extension and the MCP server package and performs the owner steps of both runbooks.
  - Cares about: a release path that publishes the right package, an npm account that cannot be lost again, and runbooks that can be followed in order without contradictions.
  - Constraints:
    - The owner has lost access to the `danmoisan` npm account.
    - The owner has not done a release, a deprecation, or a repository rename with these runbooks before.
    - Decision labels and terms such as "dist-tag" or "trusted publisher" are not self-explanatory to the owner.
  - Goals and frustrations: the owner wants the MCP server to start from `.mcp.json` on `main`. The owner was locked out of the previous account after losing a security key, and does not want to follow a step that a later step contradicts.
  - Context and motivation: the release cannot proceed until the package name belongs to an account that the owner controls and the runbooks state one order.
- Persona: Destination-repository maintainer
  - Who: a maintainer of a repository that receives the harness through the extension's push-down commands.
  - Cares about: pushed-down MCP configuration that starts the server, and legacy-name conversion that points to the current package.
  - Constraints: does not edit the pushed-down files by hand, and relies on the extension bundle.
  - Goals and frustrations: does not want a configuration that names a package that can never be published, or CI that calls a repository name that no longer resolves.
  - Context and motivation: some destinations still name the old package `@danmoisan/drm-copilot-mcp` and need a correct conversion target.

- Scenario: The owner prepares the repository for the new package
  - Actor: repository owner, through an orchestrated item run.
  - Trigger: loss of access to the `danmoisan` npm account.
  - Steps:
    - The generator source changes to `@dmoisan/drm-harness-mcp`, and the generator rewrites `.mcp.json`, `.codex/config.toml`, and their bundle copies.
    - The package manifest, lock file, workflows, release scripts, extension sources, documentation, and tests change to the new name.
    - The product rename mapping declares the `@danmoisan/` to `@dmoisan/` scope move.
  - Obstacles or decisions:
    - Rule M2 of the product rename validator rejects a scope change unless it is declared in `scope_moves` (decision D-1286-5).
    - The guard rejects new prose that names `@danmoisan/drm-copilot-mcp` outside excluded paths.
  - Expected outcome: a repository search finds no live `@danmoisan/drm-harness-mcp`, the generator `-Check` reports no drift, the product rename guard passes, and nothing is published.

- Scenario: The release runbook records the completed bootstrap publish
  - Actor: repository owner, reading owner step 2 of the release runbook after this item merges.
  - Trigger: the owner published `@dmoisan/drm-harness-mcp@2.0.5-bootstrap.0` on 2026-12-10.
  - Steps:
    - The owner opens owner step 2. The first line states that the step is complete and must not be repeated.
    - A status paragraph records the registry state.
    - The complete instructions that the owner followed remain below as the record: account, email verification, two-factor authentication with an authenticator app or the synced-passkey fallback, recovery codes, the bootstrap folder commands, the dry run, `npm login` and `npm whoami`, the publish, the `dist-tags` check, and the hand-off.
  - Obstacles or decisions: npm held the command-line publish for approval on the website and recorded an extra version `0.0.0-stage`. This is recorded as status, not as an instruction.
  - Expected outcome: the owner does not repeat step 2. The runbook states that `latest` and `bootstrap` both point to `2.0.5-bootstrap.0` until release step 6.

- Scenario: The owner follows both runbooks for the first time
  - Actor: repository owner who has not done these steps before.
  - Trigger: this item merges, and row 3 of the `Start here` sequence table is next.
  - Steps:
    - The owner opens either runbook and reads the `Start here` section first. It is identical in both files.
    - The section says to begin with the release runbook. Its scope table states which runbook covers publishing, verification, and deprecation, and which covers the local cutover and the repository rename. Its sequence table lists every row with the runbook, steps, actor, start condition, and status.
    - The owner follows the rows in order:
      - release steps 3-4 on release day;
      - the agent's release steps 5-9;
      - rename Stages 0-1, where Stage 0 accepts the published package only when `dist-tags.latest` is the release version and not a `-bootstrap` version;
      - release step 11, with step 10 deferred;
      - rename Stage 2;
      - rename Stages 3-5.
    - In rename Stage 2, the owner renames the repository and updates each clone's remote. The agent's pull request updates the manifest URLs and `CI_HARNESS_REPOSITORY`. The owner replaces the npm trusted-publisher record and the Marketplace Trusted Publishing policy, and the agent runs the next release within 2 days of the new npm record.
    - In rename Stage 1 step 8, the owner checks the `drm-harness` output channel for the settings migration lines and needs to do nothing in the normal case.
  - Obstacles or decisions:
    - A step appears to conflict with the sequence table. The owner follows the table and reports the conflict.
    - A term or label is unfamiliar. The runbook defines it.
    - The npm record expires if the release does not publish within 2 days. Rename Stage 2 has the owner replace the records first, then the agent merges its URL pull request and runs the release within 2 days of the new npm record, matching row 7 of the `Start here` table (decision D-1286-10).
  - Expected outcome: the owner completes both runbooks in one order. No instruction refers to completed work as pending, and the repository rename is performed once, from rename Stage 2.

- Scenario: The owner defers the old-package deprecation
  - Actor: repository owner.
  - Trigger: release step 10 requires the `danmoisan` account, which the owner cannot access.
  - Steps: the owner continues with step 11 after rename Stage 1, as the sequence table states, and leaves step 10 until the `danmoisan` account is recovered.
  - Obstacles or decisions: only the owner of the `@danmoisan` scope can deprecate `@danmoisan/drm-copilot-mcp`.
  - Expected outcome: `@danmoisan/drm-copilot-mcp` is deprecated later, signed in as `danmoisan`, with a message that names `@dmoisan/drm-harness-mcp`.

- Scenario: A destination repository receives the updated harness
  - Actor: destination-repository maintainer.
  - Trigger: a push-down from an extension build that contains this change.
  - Steps: the push-down writes the bundled `.mcp.json` and Codex configuration. The legacy-name scanner finds `@danmoisan/drm-copilot-mcp` in an older destination file.
  - Obstacles or decisions: none for the maintainer; the conversion target comes from `LEGACY_NAME_TOKENS`.
  - Expected outcome: the configuration names `@dmoisan/drm-harness-mcp`, and the scanner's conversion target is `@dmoisan/drm-harness-mcp`.

## Acceptance Criteria

- [x] No tracked live file outside `.dev/` (excluding gitignored output) contains `@danmoisan/drm-harness-mcp`. Every such reference names `@dmoisan/drm-harness-mcp`, and the generated and bundle MCP configuration files change only through `scripts/harness-generation/Invoke-HarnessGeneration.ps1` (spec AC-1, verified by the recorded repository search and the generator `-Check`).
- [x] These are unchanged: references to `@danmoisan/drm-copilot-mcp` that describe the old published package, the unscoped `bin` name `drm-harness-mcp`, the Marketplace publisher identities, and the GitHub owner `drmoisan` (spec AC-2, verified by the recorded repository search).
- [x] The product rename mapping maps `@danmoisan/drm-copilot-mcp` to `@dmoisan/drm-harness-mcp` through a declared `scope_moves` entry, M2 stays strict for undeclared scope changes, and the guard passes on the tree (spec AC-3 and AC-4, verified by `ProductRename.Mapping.Tests.ps1`, `ProductRename.RepoGate.Tests.ps1`, the Jest test `LEGACY_NAME_TOKENS parity with the rename tool`, and `scripts/product-rename/Invoke-ProductRenameGuard.ps1`).
- [x] The release scripts and workflows publish, poll, and verify `@dmoisan/drm-harness-mcp`, and their tests assert the new name (spec AC-5, verified by the Pester tests named there).
- [x] `packages/mcp-server/package.json` and both name fields of `packages/mcp-server/package-lock.json` name `@dmoisan/drm-harness-mcp`, and the root `package-lock.json` is not changed (spec AC-6, verified by `npm --prefix packages/mcp-server ci --dry-run` and the branch diff).
- [x] The harness generator `-Check` reports no drift and the push-down contract tests pass, so destination repositories receive configuration that names `@dmoisan/drm-harness-mcp` (spec AC-7, verified by `HarnessGeneration.RepoGate.Tests.ps1`, `test_push_down_codex_and_agents_resource_contracts.py`, and `test_push_down_claude_resource_contracts.py`).
- [x] The release runbook names the `dmoisan` account and `@dmoisan/drm-harness-mcp` throughout (spec AC-8). Release steps 1 and 2 carry a completed status. Owner step 2 opens with a line that says the step is complete and must not be repeated. The registry state is recorded as status: `latest` and `bootstrap` at `2.0.5-bootstrap.0`, and the extra version `0.0.0-stage` from the website approval. The complete instructions (a) to (h) remain below as the record of what was done (spec AC-9). Verified by review recorded in the feature audit.
- [x] Owner step 3 targets `@dmoisan/drm-harness-mcp` under the `dmoisan` account. Owner steps 3 and 4 state that rename Stage 2 replaces their records. Step 10 is deferred until the `danmoisan` account is recovered, with a message naming `@dmoisan/drm-harness-mcp`. The decisions section records the 2026-12-10 scope move and its reasons (spec AC-10, AC-11, and AC-12, verified by review recorded in the feature audit).
- [x] This item publishes, tags, deprecates, and renames nothing, and changes no npm trusted-publisher record or Marketplace policy (spec AC-13, verified by the item evidence and `git ls-remote --tags origin`).
- [x] The PowerShell, Python, and TypeScript toolchains pass, `ProductRename.Mapping.psm1` keeps at least 85% line coverage with its new branches tested, and no file exceeds the file-size limits (spec AC-14, verified by the final QA loop evidence).
- [ ] A first-time owner who opens either runbook first reads an identical `Start here` section as the first section. It contains, in this order: the sentence that says to start with the release runbook and not to start the rename runbook before release step 9 is complete; a scope table stating what each runbook covers, does not cover, and who acts; one numbered sequence table for both runbooks with Order, Runbook, Steps, Actor, Starts when, and Status; and the rule that this table wins over any conflicting step (spec AC-15 and AC-16). Verified by a durable Pester test, run in CI, that asserts the two sections are identical after line-ending normalization and first in both files, and finds the release runbook under `.dev/active/` or `.dev/completed/`.
- [ ] Every cross-reference between the runbooks names a repository-relative path and a step or stage number, the order of every step agrees with the sequence table, and every term or label that a first-time operator would not know is defined (spec AC-17, verified by recorded zero-match searches and the end-to-end review).
- [x] The GitHub repository rename is described once, in rename Stage 2. Stage 2 covers the rename, the remote update, the agent's manifest URL and `CI_HARNESS_REPOSITORY` pull request, the npm trusted-publisher record replacement, the Marketplace policy replacement, and the next release within 2 days with the reason for that limit. Release step 12 and owner step 12 only point to it (spec AC-18, verified by review and a recorded search).
- [x] No stale statement remains in either runbook: the epic-era executor text, the "do step 2 a day earlier" mitigation, Unverified 9.8, every `@danmoisan/drm-harness-mcp`, and the other findings of the runbook research addendum are removed or corrected (spec AC-19, verified by recorded zero-match searches and the review of each addendum finding).
- [x] Rename Stage 1 step 8 tells the owner what the settings migration does, that nothing is required in the normal case, which output lines to check, and what to do when a copy fails or a folder-level value is not migrated (spec AC-20, verified by review against the migration code).
- [x] Rename Stage 0 accepts the published package only when `npm view @dmoisan/drm-harness-mcp dist-tags.latest` prints a version without a `-bootstrap` suffix that equals the manifest version on `main` (spec AC-21, verified by review and a recorded search).
- [ ] A final-phase task and the feature review read both runbooks end to end in the sequence-table order and record, in an evidence file under `evidence/qa-gates/` of the feature folder, that no instruction contradicts another or the `Start here` table, and that none refers to completed or obsolete state. Every finding is fixed before the item completes (spec AC-22, verified by the evidence file and the feature audit).

## Non-Goals

- Publishing a release version of `@dmoisan/drm-harness-mcp`. The bootstrap version is already published and is only recorded.
- Deprecating `@danmoisan/drm-copilot-mcp` or the old Marketplace extension.
- Changing Marketplace publisher identities, listings, or Trusted Publishing policies, or changing an npm trusted-publisher record.
- Renaming the GitHub repository or pushing tags.
- Making the `CI_HARNESS_REPOSITORY` or manifest URL change. Rename Stage 2 describes it for a later agent pull request.
- Moving either runbook.
- Regenerating the root `package-lock.json` or refreshing dependency metadata in `packages/mcp-server/package-lock.json`.
- Creating or securing the `dmoisan` npm account. This is done, and the runbook records it.
