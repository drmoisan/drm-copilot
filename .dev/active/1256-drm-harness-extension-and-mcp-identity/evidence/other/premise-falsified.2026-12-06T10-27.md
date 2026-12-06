# Premise Falsified ([P1-T5], halting rule)

Timestamp: 2026-12-06T10-27
Command: the [P1-T5] unit stage recorded in .dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/qa-gates/phase-gate.P1.2026-12-06T10-27.md; surface ownership read with SCRATCH/exec/issue-1256-owner.ps1 (Get-ProductRenameSurfaceMap over the committed rename-surfaces.json)
EXIT_CODE: 1
Output Summary:
- blocked_reason: premise_falsified
- State at the stop: [P1-T1] to [P1-T4] are complete and committed (apply commit 6c5d51b5a, lock regeneration after it); [P1-T5] is not checked; no hand edit was made to any swept file, test, or #1250 file.
- 30 tests that passed at the Phase 0 baseline fail on the post-apply tree. None names a python-surface path or module that only #1251 renames, so none qualifies for the pending-integration classification of orchestrator-decision.2026-12-06T09-28.md. They fall into five rows; each pairs a file this child's full-mapping apply rewrote with a file another wave child owns, or is an old-folder form no reference pair matches.

## Rows

1. CC-b, unrewritten old folder path form (plan halting clause "a failure traced to an unrewritten old folder path form").
   - Tests: `tests/scripts/dev-tools/Invoke-FullRelease.Tests.ps1` (`bumps both manifests and opens a PR against main`) and `tests/scripts/dev-tools/Invoke-MarketplacePublish.Tests.ps1` (`bumps only the extension manifest and opens a PR against main`); surface `release` (owner child drm-harness-release-and-deprecation).
   - Form: the regular-expression literal `extensions[\\/]drm-copilot` (and `extensions[\\/]drm-copilot[\\/]package\.json`, `...package-lock\.json` in Invoke-FullRelease.Tests.ps1). No extension `reference_rewrites` pair matches a character-class separator, and the [P1-T2] completeness helper searched only `/`, `\`, `\\`, and quoted-segment forms, so the form was not reported. The production scripts `Invoke-FullRelease.ps1` and `Invoke-MarketplacePublish.ps1` now pass `extensions/drm-harness`.
   - Data read: `scripts/product-rename/rename-surfaces.json` extension `reference_rewrites`; report section `## Cross-Surface References` of rename-apply.2026-12-06T09-35.md (neither test file is listed).
2. X-13, extension-owned publish test against a release-owned producer.
   - Tests: `tests/scripts/dev-tools/publish-sideloaded-extension.Tests.ps1` cases `AC05-PUBLISH-WHATIF-NOSEAMS` and `AC15-PUBLISH-INHERITED-WHATIF-NOSEAMS` (surface `extension` under X-13).
   - The full mapping rewrote the test's expected file name to `*drm-harness-*.vsix`; `scripts/dev-tools/SideloadedExtensionPublish.psm1` (surface `release`) still builds `drm-copilot-<stamp>.vsix`, because the follow-through rewrites only old-folder forms. The plan's X-13 row expected only `uses canonical drm-copilot name metadata` to be affected.
3. Push-down-owned tests that read this child's rewritten command ids.
   - Tests: `extensions/drm-harness/test/extension.push-down-claude-customizations.test.ts` (7) and `extensions/drm-harness/test/repo-automation-command-registration-admin.push-down.test.ts` (5); surface `push-down` (owner child drm-harness-push-down-compatibility).
   - They look up handlers by `drmCopilotExtension.*` ids; this child's apply renamed every registration to `drmHarnessExtension.*` (AC-8). They pass only once the push-down child's run renames them.
4. Extension-owned tests that read harness-owned or residual-owned data.
   - `extensions/drm-harness/test/packaging/additive-index-wiring.test.ts` (4, AC-47 to AC-50): now asserts `mcp__drm-harness__resolve_additive_index_conflicts` in `.claude/skills/orchestrate/SKILL.md` and the other harness skills and agent (surface `harness`, owner child drm-harness-harness-sources-regeneration), which still carry `mcp__drm-copilot__`.
   - `extensions/drm-harness/test/lib/validate/semantic-mcp-identity.test.ts` (8): the shared fixture `tests/fixtures/orchestration-handoff/contract/semantic-mcp-alias-cases.json` (surface `harness`) still maps the old transport ids to `drm-copilot.` semantic ids, which the rewritten validator rejects (AC-17 behavior).
   - `extensions/drm-harness/test/lib/validate/orchestration-handoff-authority-service-binding.test.ts` (2): the test's `workspaceRoot` became `C:/Users/operator/drm-harness`, while the envelope fixtures under `tests/fixtures/orchestration-handoff/contract/` (surface `residual`, owner child drm-harness-residual-sweep-and-guard-enforcement) keep `C:/Users/operator/drm-copilot`, so binding returns `HANDOFF_WORKSPACE_MISMATCH`.
5. Consequence: the [P1-T5] gate cannot pass on this branch alone. The plan forbids a hand edit of swept content or of these tests and forbids `[expect-fail]` tags; the orchestrator decision limits the pending-integration class to python-surface nodes of #1251.

## Resolution Options for the Orchestrator

1. Extend the pending-integration classification of orchestrator-decision.2026-12-06T09-28.md to rows 3 and 4 (cross-child tests that pass once the push-down, harness, and residual children land in the integration branch), and decide rows 1 and 2, which need a data change: a release `reference_rewrites` pair (or a #1250 tool or data revision) for the `extensions[\\/]drm-copilot` regular-expression form, and an X-13 revision that either keeps the publish test in release or adds the vsix file-name literal to the release producer's scope.
2. Merge the other wave-1 children first, or run them against this branch, then resume at [P1-T5] (rows 1 and 2 still need the data decision).
3. A plan revision through atomic-planner that adds the missing data rows before the apply and re-runs [P1-T2] to [P1-T4]; the apply commit 6c5d51b5a would be reverted with a new commit, never a reset.
