# move-mcp-package-to-dmoisan-npm-scope (Issue #1286)

- Date captured: 2026-12-10
- Author: repository owner
- Status: Promoted -> .dev/active/1286-move-mcp-package-to-dmoisan-npm-scope/ (Issue #1286)

- Issue: #1286
- Issue URL: https://github.com/drmoisan/drm-copilot/issues/1286
- Last Updated: 2026-12-10
- Work Mode: full-feature

## Problem / Why

The MCP server package is named `@danmoisan/drm-harness-mcp`, and it has never been published. The repository owner can no longer sign in to the npm account `danmoisan`, which owns the `@danmoisan` scope, and will publish from the new account `dmoisan` instead. An npm scope belongs to one account, so the package cannot be published under its current name. Until it is published, `.mcp.json` on `main` cannot start the MCP server.

## Proposed Behavior

Rename the package to `@dmoisan/drm-harness-mcp` in every live reference: the MCP server configurations (`.mcp.json`, `.codex/config.toml`, and the harness generator source with the files it generates), the package manifest and lock file, the publish and verify workflows, the release and verification scripts, the extension and its pushed-down bundle copies, the documentation, and the tests that assert the name. Update the release runbook of issue #1254 for the `dmoisan` account and defer the deprecation of `@danmoisan/drm-copilot-mcp` until the owner regains the `danmoisan` account. History under `.dev/` stays unchanged.

## Acceptance Criteria (early draft)

- [ ] No live file names `@danmoisan/drm-harness-mcp`; every live reference names `@dmoisan/drm-harness-mcp`.
- [ ] References to `@danmoisan/drm-copilot-mcp` that describe the old published package are unchanged.
- [ ] The harness generator `-Check` reports no drift, and the product rename guard passes.
- [ ] The release scripts and workflows publish, poll, and verify `@dmoisan/drm-harness-mcp`, and their tests assert the new name.
- [ ] The #1254 runbook names the `dmoisan` account and the new package, and marks step 10 as deferred until the `danmoisan` account is recovered.

## Constraints & Risks

- Nothing is published, tagged, or deprecated by this change.
- A missed reference would make the release poll or verify the wrong package; a repository-wide search for the old name is part of verification.
- Generated files change only through their generator.

## Test Conditions to Consider

- [ ] Pester tests of the release, verification, and npm-wait scripts and of the publish workflow.
- [ ] Python resource-contract tests of the pushed-down Codex configuration.
- [ ] Extension tests that read the package name.

## Next Step

- [ ] Promote to GitHub issue (feature request template)
- [ ] Create `.dev/active/move-mcp-package-to-dmoisan-npm-scope/` folder from the template
