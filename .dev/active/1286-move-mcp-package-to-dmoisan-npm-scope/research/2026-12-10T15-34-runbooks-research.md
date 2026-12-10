# Research Addendum: Owner Runbook Consistency (Issue #1286, decision D-1286-7)

- Issue: #1286
- Branch: `feature/move-mcp-package-to-dmoisan-npm-scope-1286`
- Researcher: task-researcher (read-only; no `git`, `gh`, or shell access)
- Base research: `.dev/active/1286-move-mcp-package-to-dmoisan-npm-scope/research/research.2026-12-10T15-16.md` (not edited)
- Runbooks in scope:
  - Rename runbook: `docs/drm-harness-rename-runbook.md`
  - Release runbook: `.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md`
- Search method: the Grep, Glob, and Read tools over the item worktree (`.gitignore` honored). External facts: `docs.npmjs.com/trusted-publishers` and the GitHub documentation page "Renaming a repository", both read on 2026-12-10.
- Layout input: the coordinator's later entry OD-5 asks for one identical `Start here` section as the first section of both runbooks (section 10 follows that layout).
- Filename note: this file supersedes `research-runbooks.2026-12-10T15-34.md` in the same folder, which has identical content and a filename that does not match the research naming convention. The orchestrator removes that duplicate.

## Summary of Findings

1. Neither runbook states the division of work or the combined order, and their cross-references are vague: the rename runbook points to "the procedure of the release child of the epic" or "the release child" three times, and the release runbook points to "the rename runbook child" and to an undefined label "D3" three times. No cross-reference names a file path or a step number.
2. The repository rename is described twice with different content: rename runbook Stage 2 renames the repository and changes the remote, but does not replace the publishing records; release owner step 12 repeats the rename (with `<new-name>` instead of `drm-harness`) and adds the record replacement. Following Stage 2 alone breaks the next publish, because npm requires the package `repository.url` to match the repository exactly and the trusted-publisher record names the repository.
3. **False-pass trap in rename Stage 0:** the Stage 0 check `npm view <package> version` "prints a version" now passes before the real release, because step 2 made the placeholder `2.0.5-bootstrap.0` the `latest` dist-tag. The placeholder has no executable, so `npx -y @dmoisan/drm-harness-mcp` in `.mcp.json` cannot start the server until release step 6 moves `latest`. The check must compare `dist-tags.latest` with the manifest version and reject a `-bootstrap` suffix.
4. **Gap in Stage 2 (destination CI):** `CI_HARNESS_REPOSITORY = "drmoisan/drm-copilot"` in `extensions/drm-harness/src/lib/push-down/push-down-ci-workflows.ts` is written into destination caller workflows as a `uses:` reference (push-down `reference` mode, `extensions/drm-harness/README.md`). GitHub states that it "will not redirect calls to an action hosted by a renamed repository"; reusable-workflow calls are most likely affected the same way (the page does not name them). The Stage 2 agent pull request must change this constant with the manifest URLs, and destinations must refresh their push-down after the release.
5. The settings migration that Stage 1 step 8 leaves "not specified" is fully determined by the code: it runs silently at the first activation of `DanMoisan.drm-harness`, copies at most three `drmCopilotExtension.*` settings to `drmHarnessExtension.*` at user and workspace level, never removes the old keys, shows no notification, and reports only in the `drm-harness` output channel. In the normal case the owner does nothing (section 8).
6. No test, script, or contract reads the content of either runbook. Six product-rename files pin the rename runbook **path** (`docs/drm-harness-rename-runbook.md`), which must not change; prose naming `drm-copilot` and `@danmoisan/drm-copilot-mcp` stays permitted in it (section 9).

## 1. Structural Outline: Rename Runbook (`docs/drm-harness-rename-runbook.md`)

- `# drm-harness Rename Runbook`
- `## Purpose and Audience`: "This runbook is for the repository owner. It describes the owner-run steps that complete the rename of `drm-copilot` to `drm-harness` after the code rename has merged." Identifier list: Repository `drmoisan/drm-copilot` becomes `drmoisan/drm-harness`; Extension `DanMoisan.drm-copilot` becomes `DanMoisan.drm-harness`; "npm package: `@danmoisan/drm-copilot-mcp` becomes `@danmoisan/drm-harness-mcp`."; MCP server key and tool prefix; "Extension settings prefix: `drmCopilotExtension` is replaced by the settings keys of the new extension." Then the permanent-exclusion paragraph and "The stages are ordered. Each stage has Steps, Verify, and Rollback sections."
- `## Placeholder Legend`: `<repo-root>`, `<repo-parent>`, `<home>`, `<user>`, `<encoded-old>`, `<encoded-new>`, `<new-url>`, `<name>`.
- `## Ordering Table`: Stage 0 "Integration pull request merged."; Stage 1 "Stage 0 Verify passed."; Stage 2 "Stage 1 Verify passed."; Stage 3 "Stage 2 Verify passed and all sessions closed."; Stage 4 "Stage 3 Verify passed."; Stage 5 "Stage 3 Verify passed."
- `## Stage 0 - Preflight`
  - `### Stage 0 Steps`: 1 "Confirm that the integration pull request is merged into `main`." 2 "Confirm that the new npm package is published: run `npm view @danmoisan/drm-harness-mcp version` and confirm that it prints a version." 3 "Confirm that the new Marketplace extension `DanMoisan.drm-harness` is published, following the procedure of the release child of the epic." 4 "Confirm that no orchestration is in-flight ..." 5 "Confirm that no linked worktree holds unpushed work ..." 6 "Back up the old Claude Code project directory ..." 7 "Back up `<home>/.codex/config.toml` ..." Then "Rationale for the publish gate: the renamed `.mcp.json` runs `npx -y @danmoisan/drm-harness-mcp`. ..."
  - `### Stage 0 Verify`: "`npm view @danmoisan/drm-harness-mcp version` prints a version."; "The Marketplace lists `DanMoisan.drm-harness`."; worktree check; backups.
  - `### Stage 0 Rollback`.
- `## Stage 1 - Session Cutover`
  - `### Stage 1 Steps`: 1 install `DanMoisan.drm-harness`; 2 verify before removing the old one; 3 uninstall `DanMoisan.drm-copilot`; 4 reload; 5 restart every Claude Code and Codex session; 6 expect one new MCP approval prompt (Unverified 9.7); 7 replace `mcp__drm-copilot__` with `mcp__drm-harness__` in settings; 8 "After the first launch, open Settings and look for old `drmCopilotExtension.*` keys. The extension child of the epic provides a one-time settings migration; this runbook does not specify that migration, and the contract of the migration belongs to that child." Then the `code` CLI note.
  - `### Stage 1 Verify`: only `DanMoisan.drm-harness`; `/mcp` lists `drm-harness`; `codex mcp list`; no `mcp__drm-copilot__`.
  - `### Stage 1 Rollback`: "... The settings are not otherwise touched by this stage."
- `## Stage 2 - GitHub Repository Rename`
  - `### Stage 2 Steps`: 1 rename under Settings; 2 redirect behavior (Pages and `uses:` not redirected); 3 do not reuse the old name; 4 "In each clone of the repository, run `git remote set-url origin <new-url>` once."; 5 search other repositories for `drmoisan/drm-copilot` (Unverified 9.4).
  - `### Stage 2 Verify`: `git remote -v`; `git fetch`; "Owner check, the ruleset ... (see Unverified 9.3)."; other-repository search.
  - `### Stage 2 Rollback`.
- `## Stage 3 - Local Folder Rename`: Steps 1 to 7 (step 6: "Reinstall the dependencies in the renamed folder with `poetry install`. If that fails, run `npm ci` as a fallback for the Node.js packages."); Verify; Rollback.
- `## Stage 4 - Claude Code Project Directory Move`: Steps 1 to 7; Verify; Rollback.
- `## Stage 5 - Codex Trust Entries`: Steps 1 to 4; Verify; Rollback.
- `## Fact Table`, `## Verified Facts`, `## Unverified Items` (9.2, 9.3, 9.4, 9.5, 9.7, and 9.8: "the publish order of the new npm package relative to Stage 1. Safe action: treat publication as the Stage 0 gate, following the procedure of the release child of the epic.").
- `## Troubleshooting`: `### Duplicate Extension`, `### Unpublished Package`, `### Stale Worktree Registration`, `### Existing Encoded-New Directory`, `### MCP Server Failed`, `### Trust Prompt`.
- `## References`.

## 2. Structural Outline: Release Runbook (`.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md`)

- `# Release and Deprecation Runbook (issue #1254)`: intro (listings, "It is the only file that names the old listings.", decision D1a), executor paragraph ("No step runs during the epic (decision P5)."), actor definitions (Agent; Owner; Agent, owner merges).
- `## Decisions and context`: OD-1254-1 (Marketplace OIDC), OD-1254-2 (#723), #724, floor design, "First-publish window (H5)", release version, `vsce unpublish` rejected.
- `## Token-scope findings and owner actions`: rows `VSCE_PAT`, `NPM_TOKEN`, npm trusted-publisher record, Marketplace policy.
- `## Ordered procedure`: 1 Preconditions (Agent); 2 "Owner, npm: bootstrap the new package."; 3 "Owner, npm: create the trusted-publisher record for `publish-mcp-npm.yml`."; 4 "Owner, Marketplace: create the Trusted Publishing policy ..."; 5 Version bump (Agent, owner merges); 6 Tag push (Agent, on the owner's explicit instruction); 7 Verify both listings (Agent); 8 Recovery from a red verify step (Agent); 9 Gate for deprecation (Agent); 10 "Owner, npm: deprecate the old package."; 11 "Owner, Marketplace: request deprecation of the old extension."; 12 "Handoff after the repository rename (D3), owned by the rename runbook child."
- `## Owner instructions`: intro; "Order and timing:" (three bullets); `### Before you start` (accounts, Node.js check, 2FA device); `### Owner step 2: publish the placeholder package` (items 1 to 7 and the `E403` note); `### Owner step 3: add the npm trusted publisher` (items 1 to 6, field table, optional publishing-access setting); `### Owner step 4: add the Marketplace Trusted Publishing policy` (items 1 to 6, field table, manual-upload fallback 1 to 4); `### Owner step 10: deprecate the old npm package` (items 1 to 3); `### Owner step 11: request deprecation of the old extension` (items 1 to 5); `### Owner step 12: rename the repository and update the publishing records` (items 1 to 4).

## 3. Rename Runbook: Statement-by-Statement Findings

| ID | Location | Quoted statement | Problem | Correction |
| --- | --- | --- | --- | --- |
| RN-1 | `## Purpose and Audience` para 1 | "It describes the owner-run steps that complete the rename ... after the code rename has merged." | No division of work; no status. | Insert the `Start here` section (section 10) as the first section; state in Purpose that the code rename merged into `main` on 2026-12-09. |
| RN-2 | same, identifier list | "npm package: `@danmoisan/drm-copilot-mcp` becomes `@danmoisan/drm-harness-mcp`." | Stale package name. | "npm package: `@danmoisan/drm-copilot-mcp` becomes `@dmoisan/drm-harness-mcp`. The scope changed to `@dmoisan` on 2026-12-10 (issue #1286), because the npm account that owns `@danmoisan` is not accessible." |
| RN-3 | same | "Extension settings prefix: `drmCopilotExtension` is replaced by the settings keys of the new extension." | Vague. | "Command id and settings prefix: `drmCopilotExtension.` becomes `drmHarnessExtension.`. The three settings are `newClaudeWorktreeSession.preClaudeScriptPath`, `newCodexWorktreeSession.postCodexScriptPath`, and `newCodexWorktreeSession.codexExecutablePath` under each prefix." |
| RN-4 | same, last para | "The new names take effect only after the integration pull request merges, `DanMoisan.drm-harness` is installed, and sessions restart." | Stale (merged); "integration pull request" undefined. | "The new names are on `main` since the rename merged on 2026-12-09. On a computer they take effect after Stage 1." |
| RN-5 | same | "The epic cannot automate these steps, because ..." | "epic" undefined for the reader. | "A repository change cannot perform these steps, because ..." |
| RN-6 | same | "The stages are ordered. ... Complete the Verify section of a stage before starting the next stage." | Omits the interleaving with the release runbook. | Add: "The stages interleave with the release runbook; the sequence table in `Start here` decides the order." |
| RN-7 | `## Ordering Table` | Stage 0 precondition "Integration pull request merged."; Stage 2 precondition "Stage 1 Verify passed." | Stage 0 must follow release step 9; Stage 2 must follow release step 11. | Stage 0: "Release runbook step 9 passed." Stage 2: "Stage 1 Verify passed and release runbook step 11 done (step 10 is deferred and does not block)." Stage 2 "Reversible by": add "and recreate the publishing records with `drm-copilot`". Rename the Stage 2 row to "Stage 2 - GitHub Repository Rename and Publishing Records". Alternatively remove the table and point to `Start here`, which avoids two order statements. |
| RN-8 | Stage 0 step 1 | "Confirm that the integration pull request is merged into `main`." | Done; the evidence exists. | Keep as a check and add "(done 2026-12-09; recorded in release runbook step 1)". |
| RN-9 | Stage 0 step 2, Stage 0 Verify bullet 1, rationale paragraph | "run `npm view @danmoisan/drm-harness-mcp version` and confirm that it prints a version." | Wrong package; and the check passes on the placeholder, because `latest` is `2.0.5-bootstrap.0`. | "Run `npm view @dmoisan/drm-harness-mcp dist-tags.latest`. It prints a version that has no `-bootstrap` suffix and equals `version` in `packages/mcp-server/package.json` on `main`." Rationale: name `@dmoisan`, and add "Until release step 6, `latest` is the placeholder, which has no executable." |
| RN-10 | Stage 0 step 3 | "following the procedure of the release child of the epic." | Vague. | "as reported by step 7 of `.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md`." |
| RN-11 | Stage 0 step 4 | "no running agent, epic run, or parallel run" | Undefined terms. | "no Claude Code or Codex session is still working on a task in this repository (an epic run or a parallel run is a multi-task agent run started from such a session)". |
| RN-12 | Stage 0 (new step 8) | none | Stage 2 Verify compares the ruleset with an unrecorded state (Unverified 9.3). | "Open the repository on GitHub, then **Settings**, **Rules**, **Rulesets**; write down each ruleset name, its status, and its required status checks." |
| RN-13 | Stage 1 step 8 | "The extension child of the epic provides a one-time settings migration; this runbook does not specify that migration, and the contract of the migration belongs to that child." | Unexplained gap. | Replace with the text in section 8. |
| RN-14 | Stage 1 Rollback | "The settings are not otherwise touched by this stage." | Incorrect: the migration writes `drmHarnessExtension.*` values at user and workspace level. | "The settings migration added `drmHarnessExtension.*` values and left the `drmCopilotExtension.*` values unchanged. The old extension ignores the new keys; delete them if you roll back permanently." |
| RN-15 | Stage 2 heading and steps | Stage 2 renames the repository without the publishing records. | Incomplete; duplicated by release owner step 12. | Replace with the merged procedure in section 7. |
| RN-16 | Placeholder Legend and Stage 2 step 4 | "`<new-url>` The new remote URL of the renamed repository." | The value is fixed, not host-specific. | Write the value `https://github.com/drmoisan/drm-harness.git` and remove the `<new-url>` placeholder. |
| RN-17 | Stage 2 step 2 | "Two cases are not redirected: GitHub Pages project-site URLs, and calls to an action hosted by the renamed repository (a `uses:` reference)." | Correct (GitHub docs), but the consequence for push-down destinations is not stated. | Keep, and add: "Destination repositories whose CI was pushed down in `reference` mode call `drmoisan/drm-copilot/.github/workflows/harness-<pack>.yml`; they fail after the rename until step 2.9 is done." |
| RN-18 | Stage 2 Verify bullet 3 | "Owner check, the ruleset: confirm that the repository ruleset and its required status contexts are still present and active after the rename (see Unverified 9.3)." | Where and against what is not stated. | "Under **Settings**, **Rules**, **Rulesets**, compare each ruleset with the record of Stage 0 step 8." |
| RN-19 | Stage 3 step 3 | "and one for each sibling worktree" | Undefined term. | "A sibling worktree is a linked worktree whose folder is outside `<repo-root>`, for example under `<repo-parent>`; `git worktree list` shows every linked worktree." |
| RN-20 | Stage 3 step 6 | "Reinstall the dependencies in the renamed folder with `poetry install`. If that fails, run `npm ci` as a fallback for the Node.js packages." | Incorrect: `npm ci` is not a fallback for Poetry; they install different dependency sets. | "Run `poetry install` (Python). Then run `npm ci` in each folder that holds a `package-lock.json`: the repository root, `extensions/drm-harness`, and `packages/mcp-server`." The in-project `.venv` most likely records the old absolute path (editable installs); add "If `poetry run python -c "import sys; print(sys.prefix)"` prints a path under the old folder, delete `.venv` and run `poetry install` again." |
| RN-21 | `## Unverified Items` | "Unverified 9.8: the publish order of the new npm package relative to Stage 1. Safe action: ... following the procedure of the release child of the epic." | Resolved by the sequence table. | Delete 9.8. Add above the list: "The numbers are identifiers from the research record of issue #1255; missing numbers are items that were verified." |
| RN-22 | `### Unpublished Package` | "...`npx` cannot resolve `@danmoisan/drm-harness-mcp`. Action: run `npm view @danmoisan/drm-harness-mcp version`. If it prints nothing, return to Stage 0 and wait for the release child to publish the package." | Stale name; vague; misses the placeholder case. | "`npx` cannot run `@dmoisan/drm-harness-mcp`. Action: run `npm view @dmoisan/drm-harness-mcp dist-tags.latest`. If it prints nothing or a `-bootstrap` version, the release is not published; complete steps 3 to 7 of the release runbook, then restart the session." |
| RN-23 | `## References` | lists external pages only | Missing the companion runbook. | Add the release runbook path. |

## 4. Release Runbook: Statement-by-Statement Findings

| ID | Location | Quoted statement | Problem | Correction |
| --- | --- | --- | --- | --- |
| RL-1 | Intro para 1 | "`@danmoisan/drm-harness-mcp` on npm" | Stale name. | `@dmoisan/drm-harness-mcp`. |
| RL-2 | Intro para 1 | "It is the only file that names the old listings." | False: `docs/drm-harness-rename-runbook.md`, `extensions/drm-harness/CHANGELOG.md`, and `extensions/drm-harness/src/legacy-identity/` also name them. | Delete. |
| RL-3 | Intro para 1 | "It lives in the feature folder because the rename tool excludes the epic child folders during the epic and `.dev/completed/` and `.dev/archive/` afterward (decision D1a)." | Stale; "D1a" undefined. | "It lives under `.dev/`, which the product rename guard does not scan (rule G1 in `scripts/product-rename/ProductRename.Surface.psm1`). It stays at this path until step 12 is complete, because `docs/drm-harness-rename-runbook.md` names this path; a move of the feature folder updates that path in the same change." |
| RL-4 | Intro para 2 | "Executor of every step: the repository owner, or a main-session run ..., after the integration pull request into `main` has merged. No step runs during the epic (decision P5). The agent that wrote this runbook performed no publish, tag push, deprecation, or token action." | Stale (the epic merged on 2026-12-09). | Delete; the `Status` column of the sequence table and the status paragraph of section 10 replace it. |
| RL-5 | `## Decisions and context` | "First-publish window (H5): ... point at a version of `@danmoisan/drm-harness-mcp` that does not exist until the first publish. ... Mitigation: do step 2 a day earlier and steps 3 to 7 on the day of the merge; ..." | Stale: step 2 is done, the name moved, and the merge is past. | "First-publish window (H5): until step 6 publishes the release version, `.mcp.json` (`npx -y @dmoisan/drm-harness-mcp`, unpinned) resolves `latest`, which is the placeholder `2.0.5-bootstrap.0` without an executable, and the Codex pin names `@dmoisan/drm-harness-mcp@2.0.4`, which does not exist. MCP sessions in this repository cannot start the server in that window. Mitigation: run steps 3 to 7 on one day; step 5 rewrites both pins." |
| RL-6 | `## Decisions and context` | labels "OD-1254-1", "OD-1254-2", "H5", "P5", "D1a", "D3" | Undefined for a first-time operator. | Add at the top of the section: "Labels such as OD-1254-1 and H5 are decision identifiers from the spec and research files of this feature folder." Replace every "D3" with "the repository rename (rename runbook Stage 2)". P5 and D1a disappear with RL-3 and RL-4. |
| RL-7 | Token table, `NPM_TOKEN` row | "If the bootstrap in step 2 uses a token ... covers `@danmoisan/drm-harness-mcp` (or the `@danmoisan` scope) ..." | Stale; step 2 was done with an interactive login. | Owner action: "None. Step 2 was done with an interactive login on 2026-12-10." |
| RL-8 | Step 1 | "`npm view @danmoisan/drm-harness-mcp` returns 404 ... After step 2 has run, the npm query returns the bootstrap version instead, which is expected." | Done; the recorded check names the earlier name. | "Status: complete on 2026-12-09 (`evidence/other/release-preconditions.2026-12-09T17-43.md`). The name `@dmoisan/drm-harness-mcp` was confirmed free on 2026-12-10 before step 2." Use `@dmoisan` in the condition text. |
| RL-9 | Step 2 Check | "The npm documentation does not state whether the registry also sets `latest` on the first publish ... that is acceptable, because nothing can use the package name before then in any case." | Resolved, and incorrect: `latest` was set, and `.mcp.json` on `main` does use the name. | Replace with the status facts (section 6) and "Consequence: until step 6, `latest` is the placeholder (see H5)." |
| RL-10 | Step 3 Action | "repository `drm-copilot` while the repository rename (D3) has not happened" | Undefined label. | "repository `drm-copilot` (rename runbook Stage 2 replaces this record after the repository rename)". The 2-day sentence stays. |
| RL-11 | Step 5 | "It opens the version bump pull request ..." | Version not stated. | Add: "With `packages/mcp-server/package.json` at `2.0.4`, the release version is `2.0.5`. It is a different version from the placeholder `2.0.5-bootstrap.0`, and its publish moves `latest`." |
| RL-12 | Step 7 | "`npm view @danmoisan/drm-harness-mcp@<version> version`" | Stale name. | `@dmoisan`. |
| RL-13 | Step 8 | "follow the missed npm publish runbook under `.dev/engineering/`." | Vague path; that file's commands name the earlier package. | "follow `.dev/engineering/missed-npm-publish.runbook.md`, using `@dmoisan/drm-harness-mcp` as the package name in its commands." |
| RL-14 | Step 9 | "continue to steps 10 and 11 only after step 7 is green for both listings." | Omits the interleaving and the deferral. | "After step 7 is green for both listings, the owner runs rename runbook Stages 0 and 1, then step 11. Step 10 is deferred (see step 10)." |
| RL-15 | Step 10 and `### Owner step 10` | "`npm deprecate ... Use @danmoisan/drm-harness-mcp instead. ...`"; "If it does not print `danmoisan`, run `npm login` as in step 2." | Stale replacement name; step 2 now signs in as `dmoisan`. | Mark "Deferred until the owner regains the `danmoisan` account" (spec AC-11); the message names `@dmoisan/drm-harness-mcp`; "run `npm login` and sign in as `danmoisan`." Normalize to the `- Actor:` / `- Action:` / `- Check:` bullet form of steps 1 to 9. |
| RL-16 | Step 11 | "If the repository rename (D3) has already happened, use the repository name at that time in any source-repository field of the request." | In the sequence the rename follows step 11. | Delete the sentence. Normalize the bullet form. |
| RL-17 | Step 12 | "Handoff after the repository rename (D3), owned by the rename runbook child." ... "the provenance URL-match behavior is not verified here and is confirmed at execution." | Duplicate procedure; vague owner; the URL rule is documented. | Replace with the pointer R-12 in section 7. |
| RL-18 | `## Owner instructions`, "Order and timing:" | "Step 2 can be done at any time." | Stale. | Replace the three bullets with: "The sequence table in `Start here` decides the order. Steps 3 and 4 are done on release day, immediately before the agent starts step 5, because an npm trusted-publisher record that is not used for a successful publish within 2 days expires." |
| RL-19 | `### Before you start` item 1 | "The npm account that owns the `@danmoisan` scope. Its user name is `danmoisan`." | Stale. | "`dmoisan` for step 3 and rename Stage 2; `danmoisan` only for the deferred step 10." |
| RL-20 | `### Owner step 2` | whole subsection | Complete; must not be repeated, but spec AC-9 requires the full instructions. | Keep the full rewritten instructions (base research section 5, AC-9) under a first line "Status: complete on 2026-12-10. Do not repeat this step." Record that npm held the command-line publish for approval on the website, the owner approved it there, and npm recorded the extra version `0.0.0-stage`. |
| RL-21 | `### Owner step 3` item 4 | "The repository name is `drm-copilot` until the GitHub repository is renamed in step 12." | Stale pointer. | "... until rename runbook Stage 2 replaces this record." Sign-in account `dmoisan`; URL `https://www.npmjs.com/package/@dmoisan/drm-harness-mcp`. |
| RL-22 | `### Owner step 4` table row Repository | "`drm-copilot`" | Correct now, but no pointer to the replacement. | Add "Rename runbook Stage 2 replaces this policy." |
| RL-23 | `### Owner step 12` | whole subsection | Duplicate of rename Stage 2. | Replace the body with "Follow rename runbook Stage 2 (`docs/drm-harness-rename-runbook.md`, `## Stage 2 - GitHub Repository Rename and Publishing Records`)." |
| RL-24 | Whole file | "dist-tag", "trusted publisher", "provenance", "OIDC", "Trusted Publishing policy", "main-session agent" | Undefined for a first-time operator. | Add a short `## Terms` list after `Start here`. |

Not changed (checked current): the actor definition "Agent, owner merges" (this repository commits no `.claude/release-commit-allowance.json`, so the release merge leg of issue #1234 does not apply); the step 11 request text ("The new extension migrates settings and keeps the old command ids as deprecated aliases for one release" matches `extensions/drm-harness/README.md` `## Deprecated command ids`).

Outside the two runbooks, one live pointer is vague: `extensions/drm-harness/PUBLISHING.md` `## First Release of the Renamed Listings` says "The procedure is recorded in issue #1254." The plan may name the release runbook path there (the file is already edited by this item; the guard enforces it, so the sentence must not name an old identifier).

## 5. Cross-References and Conflicts Between the Runbooks

Current cross-references (none names a path or a step number):

| From | Text | To |
| --- | --- | --- |
| Rename Stage 0 step 3 | "following the procedure of the release child of the epic" | release step 7 |
| Rename Unverified 9.8 | "following the procedure of the release child of the epic" | release steps 3 to 7 |
| Rename `### Unpublished Package` | "wait for the release child to publish the package" | release steps 3 to 7 |
| Release step 3 Action | "while the repository rename (D3) has not happened" | rename Stage 2 |
| Release step 11 | "If the repository rename (D3) has already happened" | rename Stage 2 |
| Release step 12 | "Handoff after the repository rename (D3), owned by the rename runbook child" | rename Stage 2 |
| Release `### Owner step 3` item 4 | "until the GitHub repository is renamed in step 12" | release step 12 |

Conflicts:

- C-1: The repository rename is a procedure in both files (rename Stage 2 steps 1 to 4; release owner step 12 item 1), with the fixed target `drm-harness` in one and `<new-name>` in the other.
- C-2: Remote update: "In each clone of the repository" (rename Stage 2 step 4) versus "your local clone" (release owner step 12 item 1.3).
- C-3: Rename Stage 2 omits the npm record, the Marketplace policy, the URL update, and the release; release step 12 has them. Following the rename runbook alone breaks the next publish.
- C-4: Timing: release owner step 12 says "plan the next release for the same day or the day after"; rename Stage 2 has no timing.
- C-5: Release step 11 allows the rename before step 11; the required sequence puts it after.
- C-6: The release step 2 check says "nothing can use the package name before then in any case"; the rename runbook rationale says `.mcp.json` on `main` uses it. The code supports the rename runbook: `.mcp.json` runs `npx -y <package>` unpinned.
- C-7: Both name `@danmoisan/drm-harness-mcp`.

## 6. Status Facts

Recorded as status, not instructions: release steps 1 and 2 complete; step 2 published `@dmoisan/drm-harness-mcp@2.0.5-bootstrap.0` (owner, 2026-12-10); dist-tags `latest` and `bootstrap` both at `2.0.5-bootstrap.0`; an extra version `0.0.0-stage` exists because the command-line publish was staged and approved on the website. These facts come from the coordinator prompt; the researcher has no registry access and did not re-query them. The epic merge: `evidence/other/release-preconditions.2026-12-09T17-43.md` in the #1254 folder records the rename integration pull request merged as `18eda70ab`, with `origin/main` at `fe7e9c3c1`, which records pull request #1283. The orchestrator should confirm the pull request number with `gh` before a runbook names one.

## 7. Step 12 / Stage 2 Merge

Source of the 2-day constraint in the release runbook: step 3 Action ("The npm documentation states that a new configuration expires if its first successful publish does not happen within 2 days"), the `Order and timing` bullet 2, `### Owner step 3` item 6, and `### Owner step 12` item 2.2. External source, `docs.npmjs.com/trusted-publishers` (read 2026-12-10): "A newly created trusted publisher configuration must complete its first successful publish within 2 days." The same page states "Existing trusted publisher connections cannot be changed. ... To change them, delete the connection and create a new one." and "your package's `repository.url` field in `package.json` must exactly match your GitHub repository." The last statement replaces the release step 12 note that the URL match "is not verified here".

Recommended Stage 2, heading `## Stage 2 - GitHub Repository Rename and Publishing Records`, in order.

Precondition: Stage 1 Verify passed; release step 11 done; no release in progress (no open version bump pull request and no pending tag push); the owner can finish steps 2.5 to 2.8 within 2 days.

1. 2.1 (Owner) Rename: open `https://github.com/drmoisan/drm-copilot`, **Settings**, **General**, change **Repository name** to `drm-harness`, select **Rename**. Keep the current text on redirects (Pages and `uses:` calls are not redirected) and on never reusing the old name.
2. 2.2 (Owner) In each clone: `git remote set-url origin https://github.com/drmoisan/drm-harness.git`, then `git remote -v`. One command per clone is enough (Verified Facts).
3. 2.3 (Owner) Tell the agent that the repository is renamed.
4. 2.4 (Agent; owner merges) One pull request that replaces the repository URL:
   - `extensions/drm-harness/package.json`: `repository.url` `https://github.com/drmoisan/drm-harness.git`, `bugs.url` `https://github.com/drmoisan/drm-harness/issues`, `homepage` `https://github.com/drmoisan/drm-harness#readme`.
   - `packages/mcp-server/package.json`: `repository.url` `git+https://github.com/drmoisan/drm-harness.git`, `bugs.url`, `homepage` (same values as above).
   - `extensions/drm-harness/src/lib/push-down/push-down-ci-workflows.ts`: `CI_HARNESS_REPOSITORY` becomes `drmoisan/drm-harness`, because destination `uses:` references are not redirected.
   - The other live references that a search for `drmoisan/drm-copilot` outside `.dev/` finds, decided one by one: `.devcontainer/codespaces/devcontainer.json` (`customizations.codespaces.repositories` key), `.devcontainer/CODESPACES-SETUP.md`, `.devcontainer/RECREATE-CODESPACE.md`, `extensions/drm-harness/README.md` (push-down `reference` mode line), and the `gh api repos/drmoisan/drm-copilot/rulesets/...` sentence of the four execution-environment brief copies (one change in all four copies). `EXTERNAL_REFERENCE_EXEMPTIONS` and `FROZEN_IDENTIFIER_EXEMPTIONS` in `extensions/drm-harness/src/lib/push-down/legacy-name-mapping.ts`, the protected span in `scripts/product-rename/rename-mapping.json`, and test fixtures are reviewed in the same pull request; the comment "External references that keep the old name until the repository rename" marks that review point.
   - This pull request merges before release step 5 runs, because the published `package.json` must match the repository.
5. 2.5 (Owner) After the pull request of 2.4 is merged, replace the npm trusted-publisher record (npm records cannot be edited): sign in at `https://www.npmjs.com` as `dmoisan`, open `https://www.npmjs.com/package/@dmoisan/drm-harness-mcp`, **Settings**, **Trusted Publisher**; delete the GitHub Actions record; create a new one with Organization or user `drmoisan`, Repository `drm-harness`, Workflow filename `publish-mcp-npm.yml`, Environment name empty, Allowed actions **npm publish** enabled and **npm dist-tag** disabled. Save and read the saved values again. The 2-day period starts here.
6. 2.6 (Owner) Replace the Marketplace Trusted Publishing policy: `https://marketplace.visualstudio.com/manage`, **DanMoisan**, **Trusted Publishing**, **Create** with Policy name `drm-harness release workflow`, Repository owner `drmoisan`, Repository `drm-harness`, Workflow `publish-extension.yml`, Environment empty; **Create**; then delete the policy whose repository is `drm-copilot`. If the name is refused because the old policy holds it, delete the old policy first. Whether a policy can be edited in place is not stated in the runbooks; replacement follows release owner step 12 item 3.
7. 2.7 (Owner) Tell the agent that 2.5 and 2.6 are done, and instruct the tag push.
8. 2.8 (Agent) Run release steps 5 to 7 of `.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md` within 2 days of 2.5: step 5 opens the version bump pull request (the owner merges), step 6 pushes the tags on the instruction of 2.7, step 7 verifies. Reason: the new npm record expires unless its first successful publish happens within 2 days, and an expired record must be deleted and created again.
9. 2.9 (Owner) Run the search of other repositories (current step 5). For each destination whose CI calls `drmoisan/drm-copilot/.github/workflows/harness-<pack>.yml`, refresh the push-down with the extension version of 2.8 installed, or edit its `uses:` lines to `drmoisan/drm-harness`.

Ordering rationale: 2.4 precedes 2.5 so that the 2-day period starts as late as possible; nothing is published between 2.1 and 2.8, so no publish runs with a stale record or URL. The old npm record and policy were already used by the first release (release step 6), so deleting them loses nothing.

Stage 2 Verify (add to the current bullets): the npm **Settings** page lists one record with repository `drm-harness`; the Marketplace **Trusted Publishing** page lists one policy with repository `drm-harness`; release step 7 is green for the release of 2.8, and the npm package page shows a provenance statement that names `drmoisan/drm-harness`; the ruleset matches the Stage 0 record. Stage 2 Rollback (add): recreate the npm record and the Marketplace policy with `drm-copilot` and revert the pull request of 2.4.

Release step 12 then reads (R-12): "12. Repository rename and publishing records. Actor: Owner and Agent. Procedure: rename runbook Stage 2 (`docs/drm-harness-rename-runbook.md`, `## Stage 2 - GitHub Repository Rename and Publishing Records`), which replaces the npm trusted-publisher record and the Marketplace policy, has the agent update the repository URLs, and runs the next release (steps 5 to 7) within 2 days. Check: Stage 2 Verify."

## 8. Settings Migration (Rename Stage 1 Step 8)

Code, all under `extensions/drm-harness/src/`:

- Activation trigger: `package.json` `activationEvents` is `["onStartupFinished"]`. `activate` in `extension.ts` calls `activateLegacyIdentity` (`legacy-identity/legacy-identity-activation.ts`) after every command is registered and discards the migration promise (`void legacyIdentity.migration`), so the migration runs in the background at the first activation after install.
- What is copied: `runSettingsMigration` (`legacy-identity/settings-migration.ts`) uses `LEGACY_SETTINGS_KEYS` (`legacy-identity/legacy-identity-map.ts`), built from `LEGACY_SETTINGS_SUFFIXES`: `newClaudeWorktreeSession.preClaudeScriptPath`, `newCodexWorktreeSession.postCodexScriptPath`, `newCodexWorktreeSession.codexExecutablePath`, from prefix `drmCopilotExtension.` to `drmHarnessExtension.`. `planSettingsMigration` (`legacy-identity/settings-migration-plan.ts`) copies a value at the Global target (user settings) and the Workspace target (workspace settings) only when the old value is set at that target and the new value is not (skip reasons `old-key-unset` and `new-key-set`).
- Run once: the marker `drmHarnessExtension.settingsMigration.v1` (`SETTINGS_MIGRATION_MARKER_KEY`) is written to `globalState` and to `workspaceState` after every copy of that scope succeeded. The workspace marker is per workspace, so the workspace copy runs once in each workspace where the extension first activates. A failed copy leaves the marker unset, so the next activation retries.
- Old settings: "Old keys are never written or cleared" (`settings-migration.ts` header comment). They stay in the settings files.
- Multi-root: a folder-level old value is not copied, because the keys are window-scoped; the line "Folder-level value of <old> was not migrated: <new> is window-scoped; set it in user or workspace settings." is written.
- What the owner sees: no notification and no prompt. Output goes only to the output channel `drm-harness` (`createOutputChannel` in `command-runtime.ts`), with the tag `[drmHarnessExtension.settingsMigration]`: "copied <old> to <new> at Global|Workspace" or "failed to copy ... : <error>". Skipped keys write nothing, so when no old setting had a value the channel shows no migration line. A warning message appears only when a deprecated `drmCopilotExtension.*` command id is run (`registerLegacyCommandAliases` in `legacy-identity/command-aliases.ts`); the aliases are not registered while `DanMoisan.drm-copilot` is installed, and they register after Stage 1 steps 3 and 4.
- Not verified: reading an old key while no installed extension declares it depends on VS Code returning settings-file values from `inspect` for undeclared keys. In the Stage 1 order the new extension activates while the old one is still installed (steps 1 and 2), so the keys are declared at that time. The unit tests in `extensions/drm-harness/test/legacy-identity/settings-migration.test.ts` use in-memory doubles.

Recommended Stage 1 step 8 text: "8. Check the settings migration. Nothing is required in the normal case: at its first start, `DanMoisan.drm-harness` copies the user-level and workspace-level values of `drmCopilotExtension.newClaudeWorktreeSession.preClaudeScriptPath`, `drmCopilotExtension.newCodexWorktreeSession.postCodexScriptPath`, and `drmCopilotExtension.newCodexWorktreeSession.codexExecutablePath` to the matching `drmHarnessExtension.` settings, once and without a prompt, unless the new setting already has a value. Open **View**, **Output**, select `drm-harness`, and read the lines that start with `[drmHarnessExtension.settingsMigration]`. No such line means that no old setting had a value. A `failed to copy` line: reload the window; the copy runs again. A `Folder-level value ... was not migrated` line: set that value yourself in user or workspace settings. The old `drmCopilotExtension.` entries stay in the settings files; delete them after you have confirmed the new values."

## 9. Readers of the Runbooks

- Rename runbook path pins (path, not content): `scripts/product-rename/rename-surfaces.json` (surface `runbook` with `include` `docs/drm-harness-rename-runbook.md` and `invocable` false; the `permanent_exclusions` entry; `runbook_path`); `tests/scripts/product-rename/ProductRename.SpecTables.ps1` (surface row, `permanent_exclusions`, `runbook_path`); `tests/scripts/product-rename/ProductRename.Surface.Tests.ps1` (`ExclusionGlobs`, `X4Paths`, `RunbookPath | Should -BeExactly 'docs/drm-harness-rename-runbook.md'`); `tests/scripts/product-rename/ProductRename.RepoGate.Tests.ps1` (row case for the path, surface `runbook`, `Literal = $true`, rule R7); `tests/scripts/product-rename/Invoke-ProductRenameGuard.Tests.ps1` and `Invoke-ProductRename.Apply.Tests.ps1` (in-memory path lists). The file must stay at exactly `docs/drm-harness-rename-runbook.md` and on the permanent exclusion list.
- Permitted prose: the guard drops permanent exclusions and reports only mapping `from` tokens (base research section 4), so `drm-copilot`, `DanMoisan.drm-copilot`, `drmCopilotExtension`, `mcp__drm-copilot__`, and `@danmoisan/drm-copilot-mcp` are permitted in the rename runbook. `@dmoisan/drm-harness-mcp` is a `to` value and is never reported.
- Content readers: a search for the runbook headings (`Unverified 9`, `Stage 0 - Preflight`, `Ordering Table`, `Placeholder Legend`, `Owner step 12`, `Release and Deprecation Runbook`) matches only files under `.dev/` (the #1255 plan and evidence, this item's research, and the runbooks). No test, script, workflow, or contract reads the content of either runbook. `_docs-validation.yml` checks only `README.md` and `LICENSE`.
- Release runbook: no reference outside `.dev/`; the guard skips every `.dev/**` path (rule G1).
- CI scope: `docs/drm-harness-rename-runbook.md` is not on the docs-only allowlist `config/ci-docs-only-paths.json`; the item changes code anyway, so this has no effect.

## 10. Recommended `Start here` Section (identical in both runbooks)

Placement: the first section after the title in both files (`## Start here`). The text below is the recommended content, word for word in both files.

> ## Start here
>
> Begin with the release runbook, `.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md`. The rename runbook, `docs/drm-harness-rename-runbook.md`, continues after release step 9.
>
> | Runbook | Covers |
> | --- | --- |
> | `.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md` | Publishing the new npm package `@dmoisan/drm-harness-mcp` and the new Marketplace extension `DanMoisan.drm-harness`, and the deprecation of the old package and the old extension. |
> | `docs/drm-harness-rename-runbook.md` | The owner's local cutover (Stages 0, 1, 3, 4, and 5) and the GitHub repository rename (Stage 2), which also replaces the publishing records and runs the next release. |
>
> | Order | Runbook | Steps | Actor | Starts when | Status |
> | --- | --- | --- | --- | --- | --- |
> | 1 | Release | Step 1 | Agent | Rename merged into `main` | Complete (2026-12-09) |
> | 2 | Release | Step 2 | Owner | After step 1 | Complete (2026-12-10): `@dmoisan/drm-harness-mcp@2.0.5-bootstrap.0` published |
> | 3 | Release | Steps 3 and 4 | Owner | Release day, immediately before step 5 | Open |
> | 4 | Release | Steps 5 to 7 | Agent; the owner merges step 5 and instructs step 6 | Within 2 days of step 3 | Open |
> | 5 | Release | Step 8 | Agent | Only when a verify step is red after a green publish | Open |
> | 6 | Release | Step 9 | Agent | Step 7 green for both listings | Open |
> | 7 | Rename | Stage 0 | Owner | After release step 9 | Open |
> | 8 | Rename | Stage 1 | Owner | After Stage 0 Verify | Open |
> | 9 | Release | Step 10 | Owner | After the `danmoisan` npm account is recovered; does not block later rows | Deferred |
> | 10 | Release | Step 11 | Owner | After Stage 1 Verify | Open |
> | 11 | Rename | Stage 2 (includes release step 12) | Owner and Agent | After release step 11 | Open |
> | 12 | Rename | Stages 3, 4, and 5 | Owner | After Stage 2 Verify, in stage order | Open |
>
> This table decides the order. Where a step or stage elsewhere in either runbook states a different order or condition, this table wins.
>
> Registry state after step 2: the dist-tags `latest` and `bootstrap` both point to `2.0.5-bootstrap.0`, and the registry also lists a version `0.0.0-stage`, which npm created because the command-line publish was staged and then approved on the website. These facts are status; do not repeat step 2.

Maintenance: the `Status` column is the only place that records progress, so both copies change together whenever a row completes. The rename runbook keeps its `## Ordering Table` only if it is reduced to stage preconditions that cite `Start here`; otherwise it is removed (RN-7).

## 11. Verification Task

One task reads both runbooks end to end in the order of the sequence table and records `evidence/other/runbook-consistency.<timestamp>.md` with `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:`.

1. Identity check: a script under `SCRATCH`, run with `sh` and PowerShell 7, extracts from each file the text from the line `## Start here` up to (not including) the next line that starts with `## `, normalizes line endings to LF, and compares the two blocks ordinally; it exits 0 when they are identical and 1 otherwise, and prints the first differing line. The recorded `EXIT_CODE` is 0. A committed test is not recommended: it would read a `.dev/active/` path that moves when the #1254 folder is completed, and it would be a test of documentation text.
2. `## Start here` is the first `## ` heading in both files.
3. Every row of the sequence table names a step or stage that exists in the named file; every cross-reference in either file names a path and a step or stage number.
4. Zero matches in both files for: `@danmoisan/drm-harness-mcp`, `release child`, `extension child`, `rename runbook child`, `(D3)`, `decision P5`, `No step runs during the epic`, `a day earlier`, `Unverified 9.8`, `does not specify that migration`, `<new-name>`.
5. In the release runbook every `danmoisan` hit is the old package `@danmoisan/drm-copilot-mcp`, the deferred step 10 account, or the scope-move decision record (spec AC-8).
6. Rename Stage 2 contains the actions of section 7 in order, and release step 12 and `### Owner step 12` contain only the pointer.
7. Each status fact of section 6 appears as status, not as an instruction.
8. `scripts/product-rename/Invoke-ProductRenameGuard.ps1` exits 0, and `ProductRename.RepoGate.Tests.ps1` and `ProductRename.Surface.Tests.ps1` pass (path pins unchanged).

## 12. Rejected Alternatives

- Keep the rename procedure in release owner step 12 and point Stage 2 to it: the task requires one location in the rename runbook, and Stage 2 already holds the redirect and remote facts.
- Move the release runbook to `docs/`: the guard enforces `docs/**` except the one excluded path, so the old names would fail it unless `rename-surfaces.json` and its pinned tests change.
- Delete the completed owner step 2 instructions: spec AC-9 requires the complete instructions; a status line prevents repetition.
- A committed Pester test for the `Start here` identity: rejected in section 11 item 1.

## Automation Feasibility

- The changes are Markdown edits to the two runbooks, plus the optional `PUBLISHING.md` pointer (section 4). The code changes listed in Stage 2.4 are runbook text that describes agent work after the rename; this item does not make them.
- No step inside the item needs a human: no publish, tag, deprecation, rename, registry write, or settings change. The verification task is reading, searching, and one comparison script.
- Markdown is exempt from the file-size tiers; this scope widening adds no PowerShell or Python production file, so the batch budget is unchanged.
- Conclusion: the widened scope can be executed autonomously.

## Pre-Mortem

- Review checklists: a reviewer may find a remaining vague pointer or a status fact phrased as an instruction. Mitigation: the plan applies every row of sections 3 and 4 and runs the zero-match searches of section 11.
- Coverage: not applicable; the scope widening changes Markdown only and adds no production code.
- Mirror parity: the two `Start here` copies can drift. Mitigation: the identity check of section 11 item 1 runs in the final QA loop and is recorded as evidence. No generator, bundle, or execution-environment brief copy reads either runbook; the brief sentence named in Stage 2.4 is runbook text for later work, not an edit in this item.
- File size: not applicable; Markdown is exempt.
- Test isolation: not applicable; no test is added or changed by this scope widening, and the identity check runs from `SCRATCH` without writing into the tree.
- CI-only behavior: the product rename guard runs on `ubuntu-latest`; `PUBLISHING.md` is enforced, so new text there must not name an old identifier. Mitigation: run the guard locally before push and keep old-name prose in the two runbooks only.
- Evidence: the verification artifact records each search command, its scope (the two runbook paths), every remaining hit, and the identity-check exit code; the status facts of section 6 come from the coordinator and are marked as not re-queried by the researcher.

## Numeric Derivation Evidence

No numeric count, enumeration, or population is proposed for a `spec.md` acceptance criterion in this addendum. The verification assertions of section 11 are zero-match searches and an identity comparison over two named files, and the lists in sections 3 to 5 cite locations, not totals.
