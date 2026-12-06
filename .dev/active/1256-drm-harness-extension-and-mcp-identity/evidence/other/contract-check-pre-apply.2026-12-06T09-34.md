# Contract Check Before Apply ([P1-T2], resumed run)

Timestamp: 2026-12-06T09-34
Command: sh SCRATCH/exec/issue-1256-pwsh.sh SCRATCH/exec/issue-1256-contracts2.ps1 -ReportPath .dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/other/rename-dry-run.2026-12-06T09-30.md; sh SCRATCH/exec/issue-1256-pwsh.sh SCRATCH/exec/issue-1256-oldforms.ps1 (same report)
EXIT_CODE: 0
Output Summary:
- Data and report rows: 70; PASS 69; FAIL 0; PENDING-INTEGRATION 1.
- PENDING-INTEGRATION (orchestrator-decision.2026-12-06T09-28.md): cross-child row `tests/scripts/dev_tools/test_discovery_documentation_contracts.py::test_gateway_operations_and_modes_match_the_service_contract`. Python child #1251 has not merged into `epic/drm-harness-rename-integration` (fetched again; `packages/discovery-runtime/src/drm_harness_discovery/` is not tracked there or here). Per the orchestrator decision the row is gated by integration pull request CI; the test is not hand-edited, not tagged `[expect-fail]`, and its content is not protected. Every local gate that would run it deselects exactly that node id.
- Reference completeness (split-aware, mechanical): 794 files listed, 794 PASS, 0 FAIL (table below).
- Every other row is PASS, so [P1-T3] proceeds (the halting rule is not triggered).

## Contract Rows

Data and report rows: 70; FAIL: 0; PENDING-INTEGRATION: 1

| Row | Item | Result | Read |
|---|---|---|---|
| CC-a (X-4) | permanent_exclusions holds `extensions/*/src/legacy-identity/**` | PASS | rename-surfaces.json permanent_exclusions |
| CC-a (X-4) | permanent_exclusions holds `extensions/*/test/legacy-identity/**` | PASS | rename-surfaces.json permanent_exclusions |
| CC-a (X-5(b)) | span `drmCopilotExtension.` with paths exactly `extensions/*/README.md` and line_contains `deprecated` | PASS | rename-mapping.json protected_spans |
| CC-b (X-3) | extension reference_follow_through is true | PASS | rename-surfaces.json extension row |
| CC-b (X-3) | extension pair `extensions/drm-copilot` -> `extensions/drm-harness` | PASS | rename-surfaces.json extension reference_rewrites |
| CC-b (X-3) | extension pair `extensions\drm-copilot` -> `extensions\drm-harness` | PASS | rename-surfaces.json extension reference_rewrites |
| CC-b (X-3) | extension pair `extensions\\drm-copilot` -> `extensions\\drm-harness` | PASS | rename-surfaces.json extension reference_rewrites |
| CC-b (X-3) | extension pair `"extensions","drm-copilot"` -> `"extensions","drm-harness"` | PASS | rename-surfaces.json extension reference_rewrites |
| CC-b (X-3) | extension pair `"extensions", "drm-copilot"` -> `"extensions", "drm-harness"` | PASS | rename-surfaces.json extension reference_rewrites |
| CC-b (X-3) | extension pair `'extensions','drm-copilot'` -> `'extensions','drm-harness'` | PASS | rename-surfaces.json extension reference_rewrites |
| CC-b (X-3) | extension pair `'extensions', 'drm-copilot'` -> `'extensions', 'drm-harness'` | PASS | rename-surfaces.json extension reference_rewrites |
| CC-c (X-2) | entry `DRM_COPILOT` -> `DRM_HARNESS` | PASS | rename-mapping.json entries |
| CC-c (X-2) | entry `DRM Copilot` -> `DRM Harness` | PASS | rename-mapping.json entries |
| CC-c (X-2) | entry `drmcopilotextension` -> `drmharnessextension` | PASS | rename-mapping.json entries |
| CC-c (X-2) | entry `mcp_drmcopilotext_` -> `mcp_drmharnessext_` | PASS | rename-mapping.json entries |
| CC-c (X-2) | entry `drmcopilotshell` -> `drmharnessshell` | PASS | rename-mapping.json entries |
| CC-d (X-1) | span 1 `urn:drm-copilot:`, no paths or line_contains | PASS | rename-mapping.json protected_spans[0] |
| CC-d (X-1) | span 2 `https://drm-copilot.dev/schemas/`, no paths or line_contains | PASS | rename-mapping.json protected_spans[1] |
| CC-d (X-1) | span 3 `drm-copilot.dev/schemas/`, no paths or line_contains | PASS | rename-mapping.json protected_spans[2] |
| CC-d (X-1) | span 4 `semantic-tool:drm-copilot.`, no paths or line_contains | PASS | rename-mapping.json protected_spans[3] |
| CC-d (X-1) | span 5 `drm-copilot/discovery`, no paths or line_contains | PASS | rename-mapping.json protected_spans[4] |
| CC-d (X-1) | span 6 `drm-copilot\discovery`, no paths or line_contains | PASS | rename-mapping.json protected_spans[5] |
| CC-d (X-1) | span 7 `'drm-copilot', 'discovery'`, no paths or line_contains | PASS | rename-mapping.json protected_spans[6] |
| CC-d (X-1) | span 8 `"drm-copilot", "discovery"`, no paths or line_contains | PASS | rename-mapping.json protected_spans[7] |
| CC-d (X-1) | span 9 `drm-copilot/test-execution`, no paths or line_contains | PASS | rename-mapping.json protected_spans[8] |
| CC-d (X-1) | span 10 `drm-copilot\test-execution`, no paths or line_contains | PASS | rename-mapping.json protected_spans[9] |
| CC-d (X-1) | span 11 `'drm-copilot', 'test-execution'`, no paths or line_contains | PASS | rename-mapping.json protected_spans[10] |
| CC-d (X-1) | span 12 `"drm-copilot", "test-execution"`, no paths or line_contains | PASS | rename-mapping.json protected_spans[11] |
| CC-d (X-1) | span 13 `drm-copilot.generation`, no paths or line_contains | PASS | rename-mapping.json protected_spans[12] |
| CC-d (X-1) | span 14 `drm-copilot.migration-v1`, no paths or line_contains | PASS | rename-mapping.json protected_spans[13] |
| CC-d (X-1) | span 15 `drmoisan/drm-copilot`, no paths or line_contains | PASS | rename-mapping.json protected_spans[14] |
| CC-e/CC-f (X-6) | extension include holds `package.json` | PASS | rename-surfaces.json extension include |
| CC-e/CC-f (X-6) | extension include holds `tests/scripts/dev_tools/test_discovery_documentation_contracts.py` | PASS | rename-surfaces.json extension include |
| CC-e/CC-f (X-6) | extension include holds `.dev/engineering/legacy-discovery-and-parity/cli-reference.md` | PASS | rename-surfaces.json extension include |
| CC-f (X-6) | `.github/workflows/_drm-copilot-extension-tests.yml` matched by no extension include | PASS | rename-surfaces.json extension include |
| CC-f (X-6) | `.github/workflows/ci.yml` matched by no extension include | PASS | rename-surfaces.json extension include |
| CC-f (X-6) | `scripts/ci/CiRequiredGate.psm1` matched by no extension include | PASS | rename-surfaces.json extension include |
| CC-g (X-10) | pair `"extensions" / "drm-copilot"` present | PASS | rename-surfaces.json extension reference_rewrites |
| CC-g (D-19, CC-b) | pair `/ "drm-copilot"` present | PASS | rename-surfaces.json extension reference_rewrites |
| CC-g (D-19, CC-b) | pair `-AdditionalChildPath 'drm-copilot'` present | PASS | rename-surfaces.json extension reference_rewrites |
| CC-g (D-19, CC-b) | pair `'drm-copilot', 'resources'` present | PASS | rename-surfaces.json extension reference_rewrites |
| CC-g (D-19, CC-b) | pair `  "drm-copilot",` present | PASS | rename-surfaces.json extension reference_rewrites |
| CC-g (X-11) | no extension pair from contains `drm-copilot-extension-tests` | PASS | rename-surfaces.json extension reference_rewrites |
| CC-g (X-11) | extension exclude holds `extensions/*/test/package-typecheck-script.test.ts` | PASS | rename-surfaces.json extension exclude |
| CC-g (X-12) | span `drm_copilot_discovery-2.0.0-py3-none-any.whl` with paths equal to the D-16 list, no line_contains | PASS | rename-mapping.json protected_spans |
| CC-g (X-12) | span `drm-copilot.vsix` with paths equal to the D-16 list, no line_contains | PASS | rename-mapping.json protected_spans |
| CC-g (X-12) | span `danmoisan-drm-copilot-mcp-1.1.22.tgz` with paths equal to the D-16 list, no line_contains | PASS | rename-mapping.json protected_spans |
| CC-g (X-13) | extension include holds the publish test glob | PASS | rename-surfaces.json extension include |
| CC-g (X-13) | release include does not hold the publish test glob | PASS | rename-surfaces.json release include |
| AC-3 | `## Path Renames` plans `extensions/drm-copilot` -> `extensions/drm-harness` | PASS | report ## Path Renames |
| AC-3 | `config/test-execution-policy.json` (suite `jest-extension` `workingDirectory`) | PASS | report ## Cross-Surface References; config/test-execution-policy.json |
| AC-3 | `scripts/dev-tools/SideloadedExtensionPublish.psm1` (`Resolve-ExtensionProjectRoot` parameter `RelativeExtensionPath`) | PASS | report ## Cross-Surface References; scripts/dev-tools/SideloadedExtensionPublish.psm1 |
| AC-3 | `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py` (pathlib bundle root, X-10) | PASS | report ## Cross-Surface References |
| AC-3 | `.github/workflows/_drm-copilot-extension-tests.yml` (`npm --prefix` lines) | PASS | report ## Cross-Surface References; the workflow file |
| AC-3 (X-11) | `extensions/drm-copilot/test/package-typecheck-script.test.ts` owner `residual`, absent from `## Files` | PASS | report ## Cross-Surface References; report ## Files |
| Files | `tests/unit/jest-config-resolution.test.ts` (escaped-backslash constants) | PASS | report ## Files |
| Files (X-13) | `tests/scripts/dev-tools/publish-sideloaded-extension.Tests.ps1` with surface `extension` | PASS | report ## Files |
| Files (D-16) | `extensions/drm-copilot/src/discovery-runtime.ts` | PASS | report ## Files |
| Files (D-16) | `extensions/drm-copilot/test/packaging/discovery-resources.test.ts` | PASS | report ## Files |
| AC-4 | `## Files` lists root `package.json` | PASS | report ## Files |
| AC-5 | no report row names a file whose only token is an X-1 span (947 such files checked; offenders: none) | PASS | report ## Files; report ## Cross-Surface References; tracked tree |
| AC-16 | `## Path Renames` has no row for `.github/workflows/_drm-copilot-extension-tests.yml` | PASS | report ## Path Renames |
| Cross-child (X-6) | `test_discovery_documentation_contracts.py::test_cli_reference_lists_every_discovery_mcp_tool_and_command`: `## Files` lists the test file and `cli-reference.md` | PASS | report ## Files |
| Cross-child (#1251) | `::test_gateway_operations_and_modes_match_the_service_contract`: python child #1251 not merged; `packages/discovery-runtime/src/drm_harness_discovery/` tracked files: 0 | PENDING-INTEGRATION (orchestrator-decision.2026-12-06T09-28.md) | git ls-files packages/discovery-runtime/src; integration-branch log |
| Cross-child (X-12) | `::test_separated_example_is_the_only_consumer_specific_page` with the X-12 rows | PASS | rename-mapping.json protected_spans |
| Cross-child (X-12) | `::test_handoff_reconciles_the_built_artifacts` with the X-12 rows | PASS | rename-mapping.json protected_spans |
| Cross-child (X-13) | `publish-sideloaded-extension.Tests.ps1` test `uses canonical drm-copilot name metadata` with the X-13 rows | PASS | report ## Files; rename-surfaces.json |
| Cross-child (X-11) | `extensions/drm-copilot/test/package-typecheck-script.test.ts` with the X-11 rows | PASS | report ## Cross-Surface References |
| Unchanged by search | `tests/scripts/dev_tools/test_orchestrator_direct_command_contracts.py`: `## Files` lists no path under `resources/` | PASS | report ## Files |
| Updated by the tool | `tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py` (D-19 pathlib pair) | PASS | report ## Cross-Surface References |

## Reference Completeness (one row per listed file)

Listed files: 794
FAIL rows: 0
Forms searched: joined `extensions/<old>`, `extensions\<old>`, `extensions\\<old>`; split: a quoted `<old>` token (double or single quotes) preceded, within one statement, by a quoted `extensions` token separated only by whitespace (including line breaks), `,`, `/`, a backtick, `+`, `-ChildPath`, or `-AdditionalChildPath`. Occurrences inside committed protected spans are not counted. Excluded: rules X1 to X6 and the report's excluded .dev/active folders; non-text files.

| Path | Owner | Joined | Split | Found | Report section | Report occurrences | Result |
|---|---|---|---|---|---|---|---|
| .agents/skills/execution-environment/SKILL.md | harness | 11 | 0 | 11 | Cross-Surface References | 11 | PASS |
| .agents/skills/orchestrator-state/SKILL.md | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .agents/skills/test-execution-policy/SKILL.md | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/hooks/docs-role-contract.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/hooks/enforce-docs-role-write-scope.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/hooks/enforce-epic-merge-gate-release.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/hooks/enforce-epic-merge-gate-resolution.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/hooks/enforce-epic-worktree-removal-gate-resolution.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/hooks/enforce-model-routing-receipt-docs.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/hooks/enforce-model-routing-receipt-parallel.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/hooks/enforce-model-routing-receipt-release.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/hooks/enforce-orchestration-preimplementation-gate-bookkeeping.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/hooks/enforce-orchestration-preimplementation-gate-child-recovery.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/hooks/enforce-orchestration-preimplementation-gate-commands.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/hooks/enforce-orchestration-preimplementation-gate-parallel-records.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/hooks/enforce-orchestration-preimplementation-gate-release-receipt.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/hooks/enforce-orchestration-preimplementation-gate-release.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/hooks/enforce-owner-directive-pass-down.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/hooks/enforce-pr-author-skill.artifact-root.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/hooks/enforce-pr-author-skill.cleanup.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/hooks/enforce-pr-author-skill.current-branch.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/hooks/enforce-pr-author-skill.docs-only.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/hooks/enforce-pr-author-skill.release.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/hooks/enforce-worktree-removal-gate-planner.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/hooks/hook-cleanup-context.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/hooks/hook-epic-bound-child.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/hooks/hook-epic-fan-in.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/hooks/hook-parallel-records-context.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/hooks/hook-release-allowance-context.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/hooks/hook-release-pull-request-context.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| .claude/hooks/owner-directive-pass-down-target.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/hooks/subagentstop-envelope.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/hooks/subagentstop-target-worktree.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/hooks/validate-docs-role-output.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/hooks/validate-feature-review-coverage-freshness.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/hooks/validate-orchestrator-output-owner-pass-down.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/hooks/validate-orchestrator-output-target.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/child-recovery/ChildWorktreeRecovery.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/child-recovery/Invoke-ChildWorktreeRecovery.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/cleanup-manifest/CleanupWorktreeManifest.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/development-docs/DevelopmentDocsRoot.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/discovery-validation/DiscoveryAuthority.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/discovery-validation/DiscoveryEncoding.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsAnalyzerArchitecture.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsAnalyzerConfigFiles.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsAnalyzerDotnetApi.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsAnalyzerDotnetConfig.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsAnalyzerDotnetHttp.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsAnalyzerExtensionImport.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsAnalyzerPythonApi.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsAnalyzerPythonCli.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsAnalyzerPythonHttp.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsAnalyzerPythonNative.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsAnalyzerRegistry.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsAnalyzerTypeScriptCli.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsAnalyzerTypeScriptExports.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsAnalyzerTypeScriptHttp.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsCSharpMember.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsCSharpSyntax.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsCSharpTokens.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsCompleteGate.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsCoverageReport.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsEvidencePins.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsExtensionShape.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsFamilyCheck.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsFinding.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsInventory.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsInventorySnapshot.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsJson.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsJsonSchemaKeys.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsLedger.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsLedgerBatch.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsLedgerBindRefs.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsLedgerCommands.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsLedgerMutation.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsLedgerRules.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsPageCheck.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsPageDiataxis.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsPageFrontMatter.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsPageLinks.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsPageMarkdown.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsPageMetadata.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsPageOrphans.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsPagePlaceholder.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsParity.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsProfile.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsProfileCommands.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsProfileFamilies.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsProfileSourceRoot.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsPythonBindings.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsPythonCliArgparse.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsPythonCliClick.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsPythonCliTyper.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsPythonHttpSites.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsPythonNativeProtocol.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsPythonSyntax.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsPythonTokens.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsReceipt.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsReceiptRevision.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsReferenceFrontMatter.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsReferenceMarkers.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsReferencePlan.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsReferenceRender.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsReferenceReport.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsReferenceSplit.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsReferenceWriter.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsReviewCadence.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsScannerCommon.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsSchema.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsSchemaWalk.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsSourceText.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsStaleness.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsSurface.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsSurfaceDelta.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsSurfaceDeltaCommands.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsTomlKeys.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsTypeScriptCliSupport.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsTypeScriptHttpDeclaration.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsTypeScriptHttpSupport.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsTypeScriptSyntax.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsTypeScriptTokens.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsValidateCommands.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsValidation.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/DocsYamlKeys.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/docs/Invoke-DocsCommand.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/epic-wave/EpicCrossDependency.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/epic-wave/EpicWave.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/hook-payload/HookPayload.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/worktree-resolution/EpicScopeReadiness.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/worktree-resolution/HookTargetWorktree.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/worktree-resolution/WorktreeResolution.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/lib/worktree-resolution/WorktreeTargetResolution.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .claude/rules/orchestrator-state.md | harness | 9 | 0 | 9 | Cross-Surface References | 9 | PASS |
| .claude/rules/parallel-orchestration.md | harness | 12 | 0 | 12 | Cross-Surface References | 12 | PASS |
| .claude/rules/plan-acceptance-gates.md | harness | 9 | 0 | 9 | Cross-Surface References | 9 | PASS |
| .claude/skills/execution-environment/SKILL.md | harness | 11 | 0 | 11 | Cross-Surface References | 11 | PASS |
| .claude/skills/test-execution-policy/SKILL.md | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .codex/hooks/agent-target-worktree.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .codex/hooks/enforce-epic-merge-gate-release.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .codex/hooks/enforce-epic-worktree-removal-gate-planner.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .codex/hooks/enforce-orchestration-preimplementation-gate-bookkeeping.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .codex/hooks/enforce-orchestration-preimplementation-gate-commands.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .codex/hooks/enforce-orchestration-preimplementation-gate-epic-resolution.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .codex/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .codex/hooks/enforce-orchestration-preimplementation-gate-release.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .codex/hooks/feature-review-coverage-target.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .codex/hooks/hook-cleanup-context.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .codex/hooks/hook-epic-fan-in.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .codex/hooks/hook-release-allowance-context.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .codex/hooks/hook-release-pull-request-context.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| .codex/hooks/hook-target-worktree.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .codex/hooks/validate-feature-review-coverage-freshness.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .dev/active/0977-current-codex-model-routing/attestation-coverage-addendum.md | residual | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| .dev/active/0977-current-codex-model-routing/plan.2026-10-17T13-21.md | residual | 11 | 0 | 11 | Cross-Surface References | 11 | PASS |
| .dev/active/0977-current-codex-model-routing/research/2026-10-17T17-22-current-codex-model-routing-research.md | residual | 6 | 0 | 6 | Cross-Surface References | 6 | PASS |
| .dev/active/0977-current-codex-model-routing/spec.md | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .dev/active/1069-refresh-host-tooling/plan.2026-11-03T20-52.md | residual | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| .dev/active/1082-devcontainer-current-baseline/plan.2026-11-04T21-35.md | residual | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| .dev/active/1082-devcontainer-current-baseline/research/2026-11-05T02-42-devcontainer-current-baseline-research.md | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .dev/engineering/documentation-estate/README.md | residual | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| .dev/engineering/documentation-estate/architecture.md | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .dev/engineering/documentation-estate/consumer-onboarding.md | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .dev/engineering/legacy-discovery-and-parity/architecture.md | residual | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| .dev/engineering/legacy-discovery-and-parity/cli-reference.md | extension | 2 | 0 | 2 | Files | 6 | PASS |
| .dev/engineering/legacy-discovery-and-parity/maintainer-guide.md | residual | 6 | 0 | 6 | Cross-Surface References | 6 | PASS |
| .dev/engineering/legacy-discovery-and-parity/running-the-workflow.md | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .dev/engineering/process-reductions/0001-parallel-only-test-gates.md | residual | 127 | 0 | 127 | Cross-Surface References | 127 | PASS |
| .dev/engineering/process-reductions/0002-concurrent-review.md | residual | 24 | 0 | 24 | Cross-Surface References | 24 | PASS |
| .dev/engineering/process-reductions/0003-light-remediation.md | residual | 43 | 0 | 43 | Cross-Surface References | 43 | PASS |
| .dev/engineering/process-reductions/0004-smaller-plans.md | residual | 5 | 0 | 5 | Cross-Surface References | 5 | PASS |
| .dev/engineering/process-reductions/0005-policy-read-removal.md | residual | 16 | 0 | 16 | Cross-Surface References | 16 | PASS |
| .dev/engineering/process-reductions/0006-test-suite-baseline-restored.md | residual | 111 | 0 | 111 | Cross-Surface References | 111 | PASS |
| .dev/engineering/process-reductions/0007-epic-main-sync-plain-merge.md | residual | 4 | 0 | 4 | Cross-Surface References | 4 | PASS |
| .dev/engineering/process-reductions/0008-g13-guideline-cutoff.md | residual | 15 | 0 | 15 | Cross-Surface References | 15 | PASS |
| .dev/engineering/process-reductions/0009-less-evidence.md | residual | 28 | 0 | 28 | Cross-Surface References | 28 | PASS |
| .dev/engineering/process-reductions/0010-early-dependent-starts.md | residual | 19 | 0 | 19 | Cross-Surface References | 19 | PASS |
| .dev/engineering/process-reductions/0011-task-check-cadence.md | residual | 66 | 0 | 66 | Cross-Surface References | 66 | PASS |
| .dev/engineering/process-reductions/0012-local-lane-exclusion.md | residual | 87 | 0 | 87 | Cross-Surface References | 87 | PASS |
| .dev/engineering/process-reductions/0013-npm-audit-advisory-exception.md | residual | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| .dev/engineering/process-reductions/0014-targeted-test-cadence.md | residual | 104 | 0 | 104 | Cross-Surface References | 104 | PASS |
| .dev/engineering/process-reductions/0015-epic-child-ci-opt-out.md | residual | 55 | 0 | 55 | Cross-Surface References | 55 | PASS |
| .dev/engineering/process-reductions/0016-runtime-tiered-test-cadence.md | residual | 49 | 0 | 49 | Cross-Surface References | 49 | PASS |
| .dev/engineering/process-reductions/0017-epic-fast-mode.md | residual | 47 | 0 | 47 | Cross-Surface References | 47 | PASS |
| .dev/engineering/process-reductions/patches/0001-parallel-only-test-gates.patch | residual | 529 | 0 | 529 | Cross-Surface References | 529 | PASS |
| .dev/engineering/process-reductions/patches/0006-test-suite-baseline-restored.patch | residual | 454 | 0 | 454 | Cross-Surface References | 454 | PASS |
| .dev/engineering/process-reductions/patches/0008-g13-guideline-cutoff.patch | residual | 56 | 4 | 60 | Cross-Surface References | 60 | PASS |
| .dev/engineering/process-reductions/patches/0009-less-evidence.patch | residual | 97 | 0 | 97 | Cross-Surface References | 97 | PASS |
| .dev/engineering/process-reductions/patches/0010-early-dependent-starts.patch | residual | 69 | 0 | 69 | Cross-Surface References | 69 | PASS |
| .dev/engineering/process-reductions/patches/0014-targeted-test-cadence.patch | residual | 393 | 0 | 393 | Cross-Surface References | 393 | PASS |
| .dev/epics/claude-runtime-portability/epic.md | residual | 5 | 0 | 5 | Cross-Surface References | 5 | PASS |
| .dev/epics/cleanup-merged-worktrees-hardening/epic-kickoff.md | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .dev/epics/cleanup-merged-worktrees-hardening/epic.md | residual | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| .dev/epics/documentation-estate-families/epic.md | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .dev/epics/documentation-estate-tooling/epic.md | residual | 16 | 0 | 16 | Cross-Surface References | 16 | PASS |
| .dev/epics/enforcement-hook-precision/epic.md | residual | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| .dev/epics/orchestrator-state-contract-correctness/epic-kickoff.md | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .dev/epics/orchestrator-state-contract-correctness/epic.md | residual | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| .dev/epics/parallel-orchestration/epic-status.md | residual | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| .dev/epics/push-down-payload-correctness/epic.md | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .dev/epics/shared-agent-harness-layer/resume-note.md | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .dev/epics/subagentstop-envelope/epic-kickoff.md | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .dev/epics/subagentstop-envelope/epic.md | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .dev/epics/worktree-scoped-state-resolution/epic-kickoff.md | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .dev/epics/worktree-scoped-state-resolution/epic.md | residual | 4 | 0 | 4 | Cross-Surface References | 4 | PASS |
| .dev/parallel/backlog-2026-09-26/parallel.md | residual | 53 | 0 | 53 | Cross-Surface References | 53 | PASS |
| .dev/parallel/blast-radius-tolerance-2026-09-27/parallel.md | residual | 17 | 0 | 17 | Cross-Surface References | 17 | PASS |
| .dev/parallel/bug-burndown-2026-09-29/parallel.md | residual | 205 | 0 | 205 | Cross-Surface References | 205 | PASS |
| .dev/parallel/bug-burndown-2026-10-08/evidence/other/edge-tolerance.2026-10-10T12-10.md | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .dev/parallel/bug-burndown-2026-10-08/parallel.md | residual | 189 | 0 | 189 | Cross-Surface References | 189 | PASS |
| .dev/parallel/bug-burndown-2026-10-11/parallel.md | residual | 98 | 0 | 98 | Cross-Surface References | 98 | PASS |
| .dev/parallel/critical-bug-fixes/parallel.md | residual | 44 | 0 | 44 | Cross-Surface References | 44 | PASS |
| .dev/parallel/critical-bug-followups/parallel.md | residual | 30 | 0 | 30 | Cross-Surface References | 30 | PASS |
| .dev/parallel/epic-655-followups/parallel.md | residual | 9 | 0 | 9 | Cross-Surface References | 9 | PASS |
| .dev/parallel/followups-2026-09-27/parallel.md | residual | 44 | 0 | 44 | Cross-Surface References | 44 | PASS |
| .dev/parallel/harness-learnings-2026-11-09/parallel.md | residual | 82 | 0 | 82 | Cross-Surface References | 82 | PASS |
| .dev/parallel/owner-directives-2026-11-28/parallel.md | residual | 75 | 0 | 75 | Cross-Surface References | 75 | PASS |
| .dev/parallel/pr-author-and-file-size/parallel.md | residual | 18 | 0 | 18 | Cross-Surface References | 18 | PASS |
| .dev/parallel/verification-integrity/parallel.md | residual | 50 | 0 | 50 | Cross-Surface References | 50 | PASS |
| .dev/potential/2026-08-07-python-repr-quote-selection-divergence.md | residual | 5 | 0 | 5 | Cross-Surface References | 5 | PASS |
| .dev/potential/2026-08-09-parallel-drift-gate-typescript-parity-divergence.md | residual | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| .dev/potential/2026-08-09-parallel-f6-typescript-parity-gap.md | residual | 6 | 0 | 6 | Cross-Surface References | 6 | PASS |
| .dev/potential/2026-08-13-codex-default-csharp-slot-carries-legacy-content.md | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .dev/potential/2026-08-15-mcp-pr-creation-ready-parity-divergence.md | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .dev/potential/2026-08-20-plan-gate-nonzero-exit-seam-semantics.md | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .dev/potential/2026-08-20-pr-context-duplicate-required-key-precedence-divergence.md | residual | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| .dev/potential/2026-09-02-mcp-validator-missing-bug-promotion-substitution.md | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .dev/potential/2026-09-07-codex-preimplementation-gate-modes-module-unregistered.md | residual | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| .dev/potential/2026-09-25-codex-pushdown-live-verification.md | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .dev/potential/2026-09-29-codex-routing-resolver-powershell-budget-two.md | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .dev/potential/2026-09-29-csharp-budget-text-per-batch-cap.md | residual | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| .dev/potential/2026-09-29-generic-orchestrator-test-file-routing-clause.md | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .dev/potential/2026-09-29-issue-734-quality-tiers-follow-ups.md | residual | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| .dev/potential/2026-09-29-python-execution-only-typed-per-batch-cap.md | residual | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| .dev/potential/2026-09-30-github-promotion-lifecycle-issue-adoption-path.md | residual | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| .dev/potential/2026-10-01-ts-blocking-count-false-divergence.md | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .dev/research/2026-05-04-publish-mcp-server-to-npm-research.md | residual | 13 | 0 | 13 | Cross-Surface References | 13 | PASS |
| .dev/research/2026-06-17-194-remove-worktrees-research.md | residual | 9 | 0 | 9 | Cross-Surface References | 9 | PASS |
| .dev/research/2026-06-17-196-bundled-validator-resync-research.md | residual | 17 | 1 | 18 | Cross-Surface References | 18 | PASS |
| .dev/research/2026-07-09-active-features-delivery-status-audit.md | residual | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| .dev/research/2026-07-09-potential-entries-duplicate-audit.md | residual | 4 | 0 | 4 | Cross-Surface References | 4 | PASS |
| .dev/research/2026-07-09-remaining-technical-debt-audit.md | residual | 5 | 0 | 5 | Cross-Surface References | 5 | PASS |
| .dev/research/20260309-push-down-copilot-customizations-implementation-research.md | residual | 16 | 0 | 16 | Cross-Surface References | 16 | PASS |
| .dev/research/20260311-expose-placeholder-commands-implementation-research.md | residual | 14 | 0 | 14 | Cross-Surface References | 14 | PASS |
| .dev/research/20260313-new-potential-entry-missing-directory-bug-research.md | residual | 4 | 0 | 4 | Cross-Surface References | 4 | PASS |
| .dev/research/20260314-bundle-hard-lock-resolver-into-extension-implementation-research.md | residual | 30 | 0 | 30 | Cross-Surface References | 30 | PASS |
| .dev/research/20260314-csharp-orchestrator-small-path-lifecycle-research.md | residual | 8 | 0 | 8 | Cross-Surface References | 8 | PASS |
| .dev/research/20260321-bundle-sync-agents-implementation-research.md | residual | 26 | 0 | 26 | Cross-Surface References | 26 | PASS |
| .dev/research/20260412-codex-github-skills-agents-migration-implementation-research.md | residual | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| .dev/research/20260417-github-bundled-customization-divergence-audit-research.md | residual | 6 | 0 | 6 | Cross-Surface References | 6 | PASS |
| .dev/research/20260417-github-instructions-not-migrated-to-claude-151-research.md | residual | 6 | 0 | 6 | Cross-Surface References | 6 | PASS |
| .dev/research/20260429-harden-feature-promotion-lifecycle-mcp-only-implementation-research.md | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .dev/research/20260616-tocompare-claude-ecosystem-hardening-audit-research.md | residual | 6 | 1 | 7 | Cross-Surface References | 7 | PASS |
| .dev/research/20260626-orchestration-enforcement-hardening-research.md | residual | 4 | 0 | 4 | Cross-Surface References | 4 | PASS |
| .dev/research/claude-ecosystem.md | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .dev/research/push-down-claude-dir-149.md | residual | 16 | 0 | 16 | Cross-Surface References | 16 | PASS |
| .devcontainer/lib/workspace.sh | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .devcontainer/local/devcontainer.json | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .devcontainer/post-create.sh | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| .github/dependabot.yml | extension | 1 | 0 | 1 | Files | 2 | PASS |
| .github/workflows/README.md | residual | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| .github/workflows/_drm-copilot-extension-tests.yml | residual | 6 | 0 | 6 | Cross-Surface References | 6 | PASS |
| .github/workflows/_npm-audit-gate.yml | extension | 1 | 0 | 1 | Files | 1 | PASS |
| .github/workflows/publish-extension.yml | release | 7 | 0 | 7 | Cross-Surface References | 7 | PASS |
| .github/workflows/publish-mcp-npm.yml | release | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| .gitignore | extension | 6 | 0 | 6 | Files | 6 | PASS |
| .vscode/launch.json | extension | 1 | 0 | 1 | Files | 1 | PASS |
| .vscode/tasks.json | extension | 4 | 0 | 4 | Files | 4 | PASS |
| AGENTS.md | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| README.md | residual | 23 | 0 | 23 | Cross-Surface References | 23 | PASS |
| config/blast-radius.json | residual | 4 | 0 | 4 | Cross-Surface References | 4 | PASS |
| config/push-down-privacy-patterns.json | residual | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| config/test-execution-policy.json | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/PUBLISHING.md | release | 7 | 0 | 7 | Cross-Surface References | 7 | PASS |
| extensions/drm-copilot/README.md | extension | 4 | 0 | 4 | Files | 62 | PASS |
| extensions/drm-copilot/package.json | extension | 1 | 0 | 1 | Files | 94 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | harness | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/orchestrator/feedback_commit_push_memory_before_pr.md | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/docs-role-contract.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-docs-role-write-scope.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-epic-merge-gate-release.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-epic-merge-gate-resolution.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-epic-worktree-removal-gate-resolution.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-model-routing-receipt-docs.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-model-routing-receipt-parallel.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-model-routing-receipt-release.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate-bookkeeping.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate-child-recovery.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate-commands.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate-parallel-records.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate-release-receipt.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate-release.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-owner-directive-pass-down.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-pr-author-skill.artifact-root.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-pr-author-skill.cleanup.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-pr-author-skill.current-branch.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-pr-author-skill.docs-only.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-pr-author-skill.release.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-worktree-removal-gate-planner.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/hook-cleanup-context.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/hook-epic-bound-child.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/hook-epic-fan-in.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/hook-parallel-records-context.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/hook-release-allowance-context.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/hook-release-pull-request-context.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/owner-directive-pass-down-target.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/subagentstop-envelope.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/subagentstop-target-worktree.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/validate-docs-role-output.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/validate-feature-review-coverage-freshness.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/validate-orchestrator-output-target.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/child-recovery/ChildWorktreeRecovery.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/child-recovery/Invoke-ChildWorktreeRecovery.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/cleanup-manifest/CleanupWorktreeManifest.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/development-docs/DevelopmentDocsRoot.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryAuthority.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryEncoding.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerArchitecture.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerConfigFiles.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerDotnetApi.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerDotnetConfig.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerDotnetHttp.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerExtensionImport.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerPythonApi.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerPythonCli.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerPythonHttp.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerPythonNative.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerRegistry.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerTypeScriptCli.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerTypeScriptExports.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerTypeScriptHttp.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsCSharpMember.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsCSharpSyntax.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsCSharpTokens.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsCompleteGate.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsCoverageReport.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsEvidencePins.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsExtensionShape.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsFamilyCheck.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsFinding.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsInventory.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsInventorySnapshot.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsJson.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsJsonSchemaKeys.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsLedger.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsLedgerBatch.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsLedgerBindRefs.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsLedgerCommands.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsLedgerMutation.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsLedgerRules.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsPageCheck.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsPageDiataxis.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsPageFrontMatter.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsPageLinks.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsPageMarkdown.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsPageMetadata.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsPageOrphans.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsPagePlaceholder.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsParity.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsProfile.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsProfileCommands.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsProfileFamilies.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsProfileSourceRoot.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsPythonBindings.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsPythonCliArgparse.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsPythonCliClick.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsPythonCliTyper.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsPythonHttpSites.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsPythonNativeProtocol.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsPythonSyntax.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsPythonTokens.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsReceipt.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsReceiptRevision.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsReferenceFrontMatter.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsReferenceMarkers.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsReferencePlan.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsReferenceRender.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsReferenceReport.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsReferenceSplit.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsReferenceWriter.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsReviewCadence.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsScannerCommon.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsSchema.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsSchemaWalk.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsSourceText.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsStaleness.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsSurface.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsSurfaceDelta.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsSurfaceDeltaCommands.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsTomlKeys.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsTypeScriptCliSupport.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsTypeScriptHttpDeclaration.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsTypeScriptHttpSupport.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsTypeScriptSyntax.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsTypeScriptTokens.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsValidateCommands.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsValidation.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsYamlKeys.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/Invoke-DocsCommand.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/epic-wave/EpicCrossDependency.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/epic-wave/EpicWave.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/hook-payload/HookPayload.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/worktree-resolution/EpicScopeReadiness.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/worktree-resolution/EpicScopeResolution.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/worktree-resolution/HookTargetWorktree.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/worktree-resolution/WorktreeResolution.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/worktree-resolution/WorktreeTargetResolution.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/rules/orchestrator-state.md | harness | 9 | 0 | 9 | Cross-Surface References | 9 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/rules/parallel-orchestration.md | harness | 12 | 0 | 12 | Cross-Surface References | 12 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/rules/plan-acceptance-gates.md | harness | 9 | 0 | 9 | Cross-Surface References | 9 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md | harness | 11 | 0 | 11 | Cross-Surface References | 11 | PASS |
| extensions/drm-copilot/resources/claude-customizations/.claude/skills/test-execution-policy/SKILL.md | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/claude-customizations/config/blast-radius.json | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md | harness | 11 | 0 | 11 | Cross-Surface References | 11 | PASS |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/orchestrator-state/SKILL.md | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/SKILL.md | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/agent-target-worktree.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-merge-gate-release.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-worktree-removal-gate-planner.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/enforce-orchestration-preimplementation-gate-bookkeeping.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/enforce-orchestration-preimplementation-gate-commands.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/enforce-orchestration-preimplementation-gate-epic-resolution.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/enforce-orchestration-preimplementation-gate-release.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/feature-review-coverage-target.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/hook-cleanup-context.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/hook-epic-fan-in.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/hook-release-allowance-context.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/hook-release-pull-request-context.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/hook-target-worktree.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/validate-feature-review-coverage-freshness.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/codex-and-agents-customizations/AGENTS.md | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| extensions/drm-copilot/resources/lib/development-docs/DevelopmentDocsRoot.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/lib/discovery-validation/DiscoveryAuthority.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/lib/discovery-validation/DiscoveryEncoding.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/lib/epic-wave/EpicCrossDependency.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/resources/lib/epic-wave/EpicWave.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/src/lib/push-down/claude-customizations.ts | push-down | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/src/lib/push-down/push-down-privacy-lowercase.json | push-down | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/src/lib/push-down/push-down-privacy-lowercase.ts | push-down | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/src/lib/push-down/push-down-privacy-nfc-skip.json | push-down | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/src/lib/push-down/push-down-privacy-nfc-skip.ts | push-down | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/src/lib/validate/parallel-orchestrator-state-cohort-barrier.ts | extension | 1 | 0 | 1 | Files | 1 | PASS |
| extensions/drm-copilot/test/jest-config-resolution.test.ts | extension | 5 | 0 | 5 | Files | 11 | PASS |
| extensions/drm-copilot/test/lib/development-docs/no-vscode-import.test.ts | extension | 1 | 0 | 1 | Files | 1 | PASS |
| extensions/drm-copilot/test/lib/push-down/blast-radius-default-tolerance.test.ts | push-down | 0 | 1 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/test/lib/push-down/blast-radius-derive-tolerance-keys.test.ts | push-down | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/test/lib/push-down/ci-bundle-resource.test-helpers.ts | push-down | 2 | 1 | 3 | Cross-Surface References | 3 | PASS |
| extensions/drm-copilot/test/lib/push-down/claude-config-carriage.test.ts | push-down | 0 | 2 | 2 | Cross-Surface References | 2 | PASS |
| extensions/drm-copilot/test/lib/push-down/claude-customizations-release-allowance.test.ts | push-down | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/test/lib/push-down/claude-customizations.test.ts | push-down | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/test/lib/push-down/claude-layer.test.ts | push-down | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/test/lib/push-down/codex-bundle-publish.integration.test.ts | push-down | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/test/lib/push-down/config-carriage.test-helpers.ts | push-down | 4 | 0 | 4 | Cross-Surface References | 4 | PASS |
| extensions/drm-copilot/test/lib/push-down/push-down-bundle-manifest-completeness.test.ts | push-down | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| extensions/drm-copilot/test/lib/push-down/push-down-ci-bundle-sync.test.ts | push-down | 0 | 1 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/test/lib/push-down/push-down-ci-contract.test-helpers.ts | push-down | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/test/lib/push-down/push-down-ci-contract.test.ts | push-down | 2 | 1 | 3 | Cross-Surface References | 3 | PASS |
| extensions/drm-copilot/test/lib/push-down/push-down-ci-harness-inputs.test.ts | push-down | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/test/lib/push-down/push-down-privacy-guard.test.ts | push-down | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/test/lib/push-down/push-down-shared-layer.test.ts | push-down | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/test/lib/push-down/real-bundle-filesystem.test-helpers.ts | push-down | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/test/lib/validate/parallel-kickoff-fixtures.ts | extension | 1 | 0 | 1 | Files | 1 | PASS |
| extensions/drm-copilot/test/lib/validate/parallel-kickoff-template-seam.test.ts | extension | 1 | 0 | 1 | Files | 2 | PASS |
| extensions/drm-copilot/test/package-sync-ci-workflows-script.test.ts | extension | 3 | 0 | 3 | Files | 3 | PASS |
| extensions/drm-copilot/test/package-typecheck-script.test.ts | residual | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| extensions/drm-copilot/test/packaging/additive-index-scm-menus.test.ts | extension | 1 | 0 | 1 | Files | 5 | PASS |
| extensions/drm-copilot/test/packaging/additive-index-wiring.test.ts | extension | 2 | 1 | 3 | Files | 8 | PASS |
| extensions/drm-copilot/test/packaging/discovery-resources.test.ts | extension | 1 | 0 | 1 | Files | 6 | PASS |
| extensions/drm-copilot/test/packaging/push-down-integration-skill.test.ts | push-down | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| extensions/drm-copilot/test/tools/generate-privacy-lowercase-data.test.ts | extension | 0 | 1 | 1 | Files | 1 | PASS |
| extensions/drm-copilot/test/tools/sync-ci-workflow-bundle.test.ts | extension | 0 | 2 | 2 | Files | 2 | PASS |
| jest.config.cjs | extension | 1 | 0 | 1 | Files | 1 | PASS |
| packages/mcp-server/README.md | extension | 1 | 0 | 1 | Files | 11 | PASS |
| packages/mcp-server/esbuild-mcp-server.cjs | extension | 4 | 0 | 4 | Files | 4 | PASS |
| packages/mcp-server/prepack.cjs | extension | 0 | 1 | 1 | Files | 1 | PASS |
| packages/mcp-server/tsconfig.json | extension | 2 | 0 | 2 | Files | 2 | PASS |
| quality-tiers.yml | extension | 1 | 0 | 1 | Files | 1 | PASS |
| run-node-tool.cjs | extension | 0 | 1 | 1 | Files | 1 | PASS |
| scripts/ci/PushDownPrivacyScan.psm1 | residual | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| scripts/ci/Wait-PinnedMcpServerVersion.ps1 | residual | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| scripts/dev-tools/Invoke-FullRelease.ps1 | release | 5 | 0 | 5 | Cross-Surface References | 5 | PASS |
| scripts/dev-tools/Invoke-MarketplacePublish.ps1 | release | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| scripts/dev-tools/Invoke-ReleaseTagPush.ps1 | release | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| scripts/dev-tools/ProcessReductionChain.psm1 | residual | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| scripts/dev-tools/SideloadedExtensionPublish.psm1 | release | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| scripts/dev_tools/_epic_orchestrator_state_wave_barrier.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| scripts/dev_tools/_orchestrator_state_light_cycle.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| scripts/dev_tools/_orchestrator_state_promotion_tools.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| scripts/dev_tools/codex_native_converter/README.md | python | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| scripts/dev_tools/generate_codex_agent_variants.py | python | 0 | 1 | 1 | Cross-Surface References | 1 | PASS |
| scripts/dev_tools/push_down_claude_blast_radius_derive.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| scripts/dev_tools/push_down_claude_blast_radius_derive_core.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| scripts/dev_tools/push_down_claude_blast_radius_derive_manifests.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| scripts/dev_tools/push_down_claude_blast_radius_overlay.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| scripts/dev_tools/push_down_claude_customizations.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| scripts/dev_tools/push_down_claude_destination_writes.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| scripts/dev_tools/push_down_claude_gitignore_merge.py | push-down | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| scripts/dev_tools/push_down_claude_routing_merge.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| scripts/dev_tools/push_down_codex_and_agents_customizations.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| scripts/dev_tools/quality_tiers_contract.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| scripts/dev_tools/skill_bundle_contract.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| scripts/dev_tools/skill_bundle_contract_cli.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| scripts/harness-generation/HarnessGeneration.psm1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| scripts/harness-generation/HarnessInstructions.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| scripts/harness-generation/sources/rules/orchestrator-state.json | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| scripts/harness-generation/sources/rules/orchestrator-state.md | harness | 8 | 0 | 8 | Cross-Surface References | 8 | PASS |
| scripts/harness-generation/sources/rules/parallel-orchestration.json | harness | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| scripts/harness-generation/sources/rules/parallel-orchestration.md | harness | 9 | 0 | 9 | Cross-Surface References | 9 | PASS |
| scripts/harness-generation/sources/rules/plan-acceptance-gates.json | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| scripts/harness-generation/sources/rules/plan-acceptance-gates.md | harness | 7 | 0 | 7 | Cross-Surface References | 7 | PASS |
| scripts/harness/HarnessInventory.psm1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| scripts/powershell/Publish-DrmCopilotExtension.ps1 | release | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/fixtures/blast_radius/combination/combination-contract-only.json | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/fixtures/blast_radius/derivation-cr-only.json | residual | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| tests/fixtures/blast_radius/derivation-directory-shaped-rejected.json | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/fixtures/blast_radius/derivation-file-shaped-tokens.json | residual | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| tests/fixtures/blast_radius/historical-runs/backlog-2026-09-26.json | residual | 58 | 0 | 58 | Cross-Surface References | 58 | PASS |
| tests/fixtures/blast_radius/historical-runs/epic-655-followups.json | residual | 14 | 0 | 14 | Cross-Surface References | 14 | PASS |
| tests/fixtures/blast_radius/historical-runs/followups-2026-09-27.json | residual | 49 | 0 | 49 | Cross-Surface References | 49 | PASS |
| tests/fixtures/blast_radius/scheduling/scheduling-1164-committed-minutes.json | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/fixtures/blast_radius/scheduling/scheduling-1164-separable-fallthrough.json | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/fixtures/blast_radius/verification-integrity/verification-integrity-485-486-487.json | residual | 78 | 0 | 78 | Cross-Surface References | 78 | PASS |
| tests/fixtures/blast_radius/write-intent/write-intent-shared-surface-read-citation.json | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/fixtures/blast_radius_overlay/conflict-tolerance-recalibrated-override.json | residual | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/fixtures/blast_radius_overlay/shared-surfaces-demote-already-append-only.json | residual | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/fixtures/discovery_authority/authority-vectors.json | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/fixtures/discovery_host/controlled-operations.json | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/fixtures/discovery_host/host-workflow.json | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/fixtures/discovery_host/sentinel-consumption.json | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/fixtures/discovery_host/tool-authorizations.json | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/ci/PushDownPrivacy.RepoGate.Tests.ps1 | residual | 8 | 0 | 8 | Cross-Surface References | 8 | PASS |
| tests/scripts/ci/PushDownPrivacyScan.Tests.ps1 | residual | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/ci/Wait-PinnedMcpServerVersion.Tests.ps1 | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/claude-hooks/EpicStateIsolation.Compliance.Helpers.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/claude-hooks/EpicStateIsolation.Discovery.Helpers.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/claude-hooks/EpicStateIsolation.HookReference.Helpers.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/claude-hooks/enforce-batch-budget.RouteImportFailure.Tests.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/claude-hooks/enforce-completion-consistency-codex.Tests.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/claude-hooks/enforce-completion-consistency.HelperImportFailure.Tests.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/claude-hooks/enforce-discovery-artifact-gate.HelperImportFailure.Tests.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.Parity.Tests.ps1 | harness | 5 | 0 | 5 | Cross-Surface References | 5 | PASS |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-bookkeeping.Parity.Tests.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-classify.Parity.Tests.ps1 | harness | 4 | 0 | 4 | Cross-Surface References | 4 | PASS |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-commands.Parity.Tests.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-helpers.Parity.Tests.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-operands.Cases.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-operands.Parity.Tests.ps1 | harness | 4 | 0 | 4 | Cross-Surface References | 4 | PASS |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-targets.Parity.Tests.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Classification.Cases.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.CommandExemption.Tests.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Tests.ps1 | harness | 1 | 1 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/claude-hooks/enforce-test-execution-policy.Tests.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/claude-hooks/hook-cleanup-context.Parity.Tests.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/claude-hooks/hook-dependency-guard.Tests.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/claude-hooks/hook-docs-estate-context.Parity.Tests.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/claude-hooks/hook-docs-only-diff.Tests.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/claude-hooks/hook-epic-fan-in.Tests.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/claude-hooks/hook-release-allowance-context.Parity.Tests.ps1 | harness | 15 | 0 | 15 | Cross-Surface References | 15 | PASS |
| tests/scripts/claude-hooks/release-merge.Parity.Tests.ps1 | harness | 9 | 0 | 9 | Cross-Surface References | 9 | PASS |
| tests/scripts/claude-hooks/release-pull-request.Parity.Tests.ps1 | harness | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| tests/scripts/claude-hooks/test-execution-command-form.Tests.ps1 | harness | 4 | 0 | 4 | Cross-Surface References | 4 | PASS |
| tests/scripts/claude-hooks/test-execution-policy.Registration.Tests.ps1 | harness | 6 | 0 | 6 | Cross-Surface References | 6 | PASS |
| tests/scripts/claude-hooks/test-execution-policy.RepoConfig.Tests.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/claude-hooks/validate-agent-memory-committed.Tests.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/claude-hooks/validate-bash.CdChainGuidance.Tests.ps1 | harness | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| tests/scripts/claude-hooks/validate-bash.Tests.ps1 | harness | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| tests/scripts/claude-hooks/validate-feature-review-coverage.RunScope.Tests.ps1 | harness | 5 | 0 | 5 | Cross-Surface References | 5 | PASS |
| tests/scripts/claude-hooks/validate-feature-review-coverage.Tests.ps1 | harness | 8 | 0 | 8 | Cross-Surface References | 8 | PASS |
| tests/scripts/claude-hooks/validate-feature-review-coverage.ThresholdsGuard.Tests.ps1 | harness | 5 | 0 | 5 | Cross-Surface References | 5 | PASS |
| tests/scripts/claude-lib/blast-radius/BlastRadius.KeyPartition.Tests.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/claude-lib/blast-radius/BlastRadius.Manifest.Tests.ps1 | harness | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| tests/scripts/claude-lib/blast-radius/BlastRadius.Parity.Tests.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/claude-lib/blast-radius/BlastRadius.Regression452.Tests.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/claude-lib/blast-radius/BlastRadius.TruthTable.Tests.ps1 | harness | 4 | 0 | 4 | Cross-Surface References | 4 | PASS |
| tests/scripts/claude-lib/blast-radius/BlastRadiusExtraction.Path.Tests.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/claude-lib/blast-radius/BlastRadiusGenericContract.Tests.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/claude-lib/blast-radius/BlastRadiusTokenShape.Tests.ps1 | harness | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| tests/scripts/claude-lib/ci-gate/CiGate.Manifest.Tests.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/claude-lib/ci-gate/MergeConfirmationParser.Manifest.Tests.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/claude-lib/codex-routing/CodexRouting.Manifest.Tests.ps1 | harness | 4 | 0 | 4 | Cross-Surface References | 4 | PASS |
| tests/scripts/claude-lib/discovery-validation/DiscoveryValidation.Manifest.Tests.ps1 | harness | 6 | 0 | 6 | Cross-Surface References | 6 | PASS |
| tests/scripts/claude-lib/docs/Docs.Manifest.Tests.ps1 | harness | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| tests/scripts/claude-lib/docs/DocumentationEstateEpicTemplate.Tests.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/claude-lib/docs/DocumentationEstateOnboarding.Tests.ps1 | harness | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| tests/scripts/claude-lib/file-size-policy/FileSizePolicy.Manifest.Tests.ps1 | harness | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| tests/scripts/claude-lib/model-routing/ModelRouting.Manifest.Tests.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/claude-lib/orchestrator-state/OrchestratorState.Manifest.Tests.ps1 | harness | 4 | 0 | 4 | Cross-Surface References | 4 | PASS |
| tests/scripts/claude-lib/orchestrator-state/OrchestratorStateIssueAdoption.Parity.Tests.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/claude-lib/orchestrator-state/OrchestratorStatePromotionType.Parity.Tests.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/claude-lib/orchestrator-state/OrchestratorStateRemediationLoop.Parity.Tests.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/claude-lib/parallel-admission/ParallelAdmission.Manifest.Tests.ps1 | harness | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| tests/scripts/claude-lib/parallel-drift/ParallelDrift.Manifest.Tests.ps1 | harness | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| tests/scripts/claude-lib/project-file-merge/ProjectFileMerge.Manifest.Tests.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/claude-lib/review-verdict/ReviewVerdict.Manifest.Tests.ps1 | harness | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| tests/scripts/claude-lib/worktree-resolution/WorktreeResolution.Manifest.Tests.ps1 | harness | 4 | 0 | 4 | Cross-Surface References | 4 | PASS |
| tests/scripts/claude-runtime/DocsAuthoringRoles.Helpers.ps1 | harness | 5 | 0 | 5 | Cross-Surface References | 5 | PASS |
| tests/scripts/claude-runtime/EnforcementHooksNoPythonInvocation.ScanRoots.Helpers.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/claude-runtime/HookDependencyGraph.Helpers.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/claude-runtime/NestingDepthContract.Tests.ps1 | harness | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| tests/scripts/claude-runtime/agent-memory-skill-contract.Tests.ps1 | harness | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| tests/scripts/claude-runtime/child-ci-opt-out-skill-contract.Tests.ps1 | harness | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| tests/scripts/claude-runtime/child-worktree-resume-recovery-skill-contract.Tests.ps1 | harness | 4 | 0 | 4 | Cross-Surface References | 4 | PASS |
| tests/scripts/claude-runtime/claude-settings.Tests.ps1 | harness | 0 | 2 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/claude-runtime/concurrent-review-skill-contract.Tests.ps1 | harness | 6 | 0 | 6 | Cross-Surface References | 6 | PASS |
| tests/scripts/claude-runtime/copilot-layer-retirement.Tests.ps1 | harness | 5 | 0 | 5 | Cross-Surface References | 5 | PASS |
| tests/scripts/claude-runtime/cross-epic-skill-contract.Tests.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/claude-runtime/data/runtime-tier-ledger.json | harness | 48 | 0 | 48 | Cross-Surface References | 48 | PASS |
| tests/scripts/claude-runtime/data/runtime-tier-wording.json | harness | 31 | 0 | 31 | Cross-Surface References | 31 | PASS |
| tests/scripts/claude-runtime/docs-authoring-roles.Mirrors.Tests.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/claude-runtime/docs-authoring-roles.Registration.Tests.ps1 | harness | 7 | 0 | 7 | Cross-Surface References | 7 | PASS |
| tests/scripts/claude-runtime/docs-authoring-roles.Skills.Tests.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/claude-runtime/documentation-workflow.CommitStage.Tests.ps1 | harness | 4 | 0 | 4 | Cross-Surface References | 4 | PASS |
| tests/scripts/claude-runtime/documentation-workflow.EpicRouting.Tests.ps1 | harness | 5 | 0 | 5 | Cross-Surface References | 5 | PASS |
| tests/scripts/claude-runtime/early-start-skill-contract.Tests.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/claude-runtime/fable-policy-authority-wording.Tests.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/claude-runtime/fast-mode-skill-contract.Tests.ps1 | harness | 6 | 0 | 6 | Cross-Surface References | 6 | PASS |
| tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1 | harness | 4 | 0 | 4 | Cross-Surface References | 4 | PASS |
| tests/scripts/claude-runtime/hook-import-failure-exemptions.Guard.Tests.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/claude-runtime/hook-imported-modules-no-stdout.Tests.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/claude-runtime/legacy-discovery-agent-roles.Tests.ps1 | harness | 0 | 1 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/claude-runtime/less-evidence-contract.Tests.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/claude-runtime/light-remediation-skill-contract.Tests.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/claude-runtime/owner-directive-pass-down.Registration.Tests.ps1 | harness | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| tests/scripts/claude-runtime/owner-directives-skill-contract.Tests.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/claude-runtime/parallel-gate-wording.Tests.ps1 | harness | 48 | 0 | 48 | Cross-Surface References | 48 | PASS |
| tests/scripts/claude-runtime/parallel-orchestrate-run-closing.Tests.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/claude-runtime/parallel-scheduling-rule-wording.Tests.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/claude-runtime/planning-contract-wording.Tests.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/claude-runtime/policy-toolchain-naming.Tests.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/claude-runtime/pr-author-docs-estate-delegation-contract.Tests.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/claude-runtime/push-down-privacy-wording.Tests.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/claude-runtime/regeneration-path-skill-contract.Tests.ps1 | harness | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| tests/scripts/claude-runtime/review-verdict-skill-contract.Tests.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/claude-runtime/runtime-tier-wording.Tests.ps1 | harness | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| tests/scripts/claude-runtime/test-cadence-wording.Tests.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/claude-skills/epic-progress-report/EpicProgressReport.SkillContract.Tests.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/claude-skills/test-execution-policy/Invoke-TestSuite.Tests.ps1 | harness | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 | harness | 6 | 0 | 6 | Cross-Surface References | 6 | PASS |
| tests/scripts/codex-hooks/codex-batch-budget.RouteImportFailure.Tests.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/codex-hooks/codex-bundle-hook-probe.Tests.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/codex-hooks/codex-epic-runtime-contracts.Tests.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/codex-hooks/codex-validate-pr-author-output.Tests.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-command-exemption.Tests.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-epic-scope.Tests.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/codex-hooks/enforce-test-execution-policy.Tests.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/codex-hooks/epic-child-launch-hardening.Tests.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/codex-hooks/feature-review-coverage-thresholds.Tests.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1 | harness | 4 | 0 | 4 | Cross-Surface References | 4 | PASS |
| tests/scripts/codex-scripts/codex-routing-cli-common.Tests.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev-tools/Invoke-FullRelease.Tests.ps1 | release | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| tests/scripts/dev-tools/Invoke-FullReleaseFlow.Tests.ps1 | release | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev-tools/Invoke-MarketplacePublish.Tests.ps1 | release | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| tests/scripts/dev-tools/Invoke-ReleaseTagPush.Tests.ps1 | release | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/dev-tools/ProcessReductionChain.Tests.ps1 | residual | 10 | 0 | 10 | Cross-Surface References | 10 | PASS |
| tests/scripts/dev-tools/ProcessReductionLedger.Tests.ps1 | residual | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| tests/scripts/dev-tools/SideloadedExtensionPublish.Invoke.Tests.ps1 | release | 0 | 1 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev-tools/SideloadedExtensionPublish.Tests.ps1 | release | 7 | 0 | 7 | Cross-Surface References | 7 | PASS |
| tests/scripts/dev-tools/StageTimingDocumentation.Tests.ps1 | residual | 4 | 0 | 4 | Cross-Surface References | 4 | PASS |
| tests/scripts/dev-tools/new-claude-worktree-session.Tests.ps1 | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev-tools/new-potential-entry.CopyParity.Tests.ps1 | residual | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/dev-tools/new-potential-entry.TemplateRoot.Tests.ps1 | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev-tools/new-potential-entry.Tests.ps1 | residual | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/dev-tools/post-codex-worktree-session.Tests.ps1 | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev-tools/publish-sideloaded-extension.Tests.ps1 | extension | 1 | 1 | 2 | Files | 8 | PASS |
| tests/scripts/dev_tools/blast_radius_parity_test_support.py | python | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/dev_tools/merge_queue_documentation_expectations.py | python | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/dev_tools/pr_context/test_issue_reference_pattern.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/pr_context/test_verification_evidence.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/push_down_customizations_test_support.py | python | 2 | 1 | 3 | Cross-Surface References | 3 | PASS |
| tests/scripts/dev_tools/push_down_handoff_test_support.py | python | 0 | 1 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_bash_command_shape_surfaces.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_blast_radius_combination_threshold.py | python | 0 | 1 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_blast_radius_config.py | python | 2 | 1 | 3 | Cross-Surface References | 3 | PASS |
| tests/scripts/dev_tools/test_blast_radius_config_parity.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_blast_radius_config_tolerance_keys.py | python | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/dev_tools/test_blast_radius_contract_weight.py | python | 0 | 1 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_blast_radius_extraction_rules.py | python | 4 | 0 | 4 | Cross-Surface References | 4 | PASS |
| tests/scripts/dev_tools/test_blast_radius_mergeable_paths.py | python | 0 | 1 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_blast_radius_regression_452.py | python | 0 | 1 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_blast_radius_verification_integrity.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_check_quality_tiers.py | python | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/dev_tools/test_ci_gate_all_checks_contracts.py | python | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/dev_tools/test_ci_gate_epic_child_contracts.py | python | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/dev_tools/test_claude_planning_integrity_contracts.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_claude_rules_frontmatter.py | python | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/dev_tools/test_codex_agent_role_schema.py | python | 0 | 1 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_codex_agent_wrapper_contracts.py | python | 0 | 1 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_codex_core_manifest_closure.py | python | 0 | 1 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_codex_full_migration_inventory.py | python | 0 | 1 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_codex_handoff_contract_parity.py | python | 0 | 1 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_codex_model_policy_config_parity.py | python | 0 | 1 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_codex_model_routing_skill.py | python | 0 | 1 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_codex_orchestration_contracts.py | python | 0 | 1 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_codex_topology_policy_config_parity.py | python | 0 | 1 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_completion_gate_documentation_contracts.py | python | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/dev_tools/test_csharp_orchestration_contracts.py | python | 5 | 0 | 5 | Cross-Surface References | 5 | PASS |
| tests/scripts/dev_tools/test_dependabot_config_contract.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_discovery_documentation_contracts.py | extension | 7 | 0 | 7 | Files | 9 | PASS |
| tests/scripts/dev_tools/test_discovery_publication_contracts.py | python | 0 | 2 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/dev_tools/test_epic_cross_dependency_parity_corpus.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_epic_orchestrate_main_sync_contract.py | python | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/dev_tools/test_epic_run_kickoff_discovery_contract.py | python | 0 | 1 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_epic_skill_script_citations_shipped.py | python | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/dev_tools/test_epic_wave_barrier_early_start.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_evidence_timestamp_contracts.py | python | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/dev_tools/test_execution_environment_brief_contracts.py | python | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/dev_tools/test_host_environment_contracts.py | python | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/dev_tools/test_legacy_discovery_skills_contracts.py | python | 0 | 2 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/dev_tools/test_minor_audit_acceptance_criteria_contracts.py | python | 6 | 0 | 6 | Cross-Surface References | 6 | PASS |
| tests/scripts/dev_tools/test_orchestration_guardrail_contracts.py | python | 0 | 1 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_orchestration_routing_config_parity.py | python | 1 | 1 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/dev_tools/test_orchestrator_direct_command_contracts.py | python | 4 | 0 | 4 | Cross-Surface References | 4 | PASS |
| tests/scripts/dev_tools/test_orchestrator_state_blocked_reason_parity.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_orchestrator_state_issue_adoption_parity.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_orchestrator_state_promotion_type_parity.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_orchestrator_state_remediation_loop_parity.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_orchestrator_state_required_keys_docs.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_parallel_cohort_barrier_parity.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_parallel_drift_detection_quiesce.py | python | 5 | 0 | 5 | Cross-Surface References | 5 | PASS |
| tests/scripts/dev_tools/test_parallel_issue_combination_contracts.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_parallel_planner_no_scratch_worktree_contracts.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_parallel_state_scheduling_parity.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_plan_gate_document.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_plan_gate_document_docs.py | python | 0 | 2 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/dev_tools/test_plan_gate_document_parity.py | python | 1 | 2 | 3 | Cross-Surface References | 3 | PASS |
| tests/scripts/dev_tools/test_plan_gate_guideline_cutoff.py | python | 1 | 2 | 3 | Cross-Surface References | 3 | PASS |
| tests/scripts/dev_tools/test_plan_gate_parity.py | python | 1 | 2 | 3 | Cross-Surface References | 3 | PASS |
| tests/scripts/dev_tools/test_plan_gate_scratch.py | python | 1 | 1 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/dev_tools/test_plan_gate_scratch_docs.py | python | 1 | 1 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/dev_tools/test_plan_gate_scratch_whitespace.py | python | 5 | 1 | 6 | Cross-Surface References | 6 | PASS |
| tests/scripts/dev_tools/test_poshqc_bundled_parity.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_pr_context_freshness.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_push_down_claude_blast_radius_default_tolerance.py | python | 0 | 1 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_push_down_claude_blast_radius_derive_core.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_push_down_claude_blast_radius_derive_core_guard.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_push_down_claude_blast_radius_derive_manifests.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_push_down_claude_blast_radius_overlay.py | python | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/dev_tools/test_push_down_claude_blast_radius_overlay_demote.py | python | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/dev_tools/test_push_down_claude_config_carriage.py | python | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/dev_tools/test_push_down_claude_destination_writes.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_push_down_claude_exclusion_filter.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_push_down_claude_exclusion_parity.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_push_down_claude_gitignore_delivery.py | push-down | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_push_down_claude_gitignore_parity.py | push-down | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_push_down_claude_overlay_parity.py | python | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/dev_tools/test_push_down_claude_pack_end_to_end.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_push_down_claude_pack_manifest_completeness.py | python | 1 | 2 | 3 | Cross-Surface References | 3 | PASS |
| tests/scripts/dev_tools/test_push_down_claude_pack_selection.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_push_down_claude_parity.py | python | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py | python | 1 | 1 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_customizations.py | python | 0 | 4 | 4 | Cross-Surface References | 4 | PASS |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_pack_manifest_completeness.py | python | 1 | 1 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py | python | 0 | 2 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_virtual_paths.py | python | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/dev_tools/test_push_down_codex_pack_selection.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_push_down_copilot_customizations_helpers.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_push_down_issue_824_follow_ups.py | python | 5 | 0 | 5 | Cross-Surface References | 5 | PASS |
| tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py | python | 1 | 1 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/dev_tools/test_push_down_tier_rule_adoption_gate.py | python | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| tests/scripts/dev_tools/test_quality_tiers_contract.py | python | 5 | 0 | 5 | Cross-Surface References | 5 | PASS |
| tests/scripts/dev_tools/test_quality_tiers_contract_classification.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_scratch_location_contracts.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_single_pass_preflight_contracts.py | python | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| tests/scripts/dev_tools/test_skill_bundle_contract_repo.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_typescript_toolchain_instruction_contracts.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_validate_epic_orchestrator_state_wave_barrier.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/test_validate_epic_planner_state_planner_worktrees.py | python | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/dev_tools/typescript_twin_test_support.py | python | 1 | 1 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/harness-generation/HarnessAgentGeneration.Tests.ps1 | harness | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/harness-generation/HarnessGeneration.Tests.ps1 | harness | 6 | 0 | 6 | Cross-Surface References | 6 | PASS |
| tests/scripts/harness-generation/HarnessInstructions.Tests.ps1 | harness | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| tests/scripts/harness-generation/HarnessMcpConfig.Tests.ps1 | harness | 5 | 0 | 5 | Cross-Surface References | 5 | PASS |
| tests/scripts/harness-generation/HarnessRuleGeneration.Tests.ps1 | harness | 4 | 0 | 4 | Cross-Surface References | 4 | PASS |
| tests/scripts/harness-generation/HarnessSkillMirror.Tests.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/harness/HarnessInventory.Tests.ps1 | harness | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/powershell/PoshQC/PoshQC.McpTemplateLock.Tests.ps1 | residual | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/powershell/PoshQC/PoshQC.RunSettings.Tests.ps1 | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/powershell/PoshQC/PoshQC.ScanFolders.Tests.ps1 | residual | 3 | 0 | 3 | Cross-Surface References | 3 | PASS |
| tests/scripts/powershell/PoshQC/PoshQC.VendoredCoverage.RepoGate.Tests.ps1 | residual | 8 | 0 | 8 | Cross-Surface References | 8 | PASS |
| tests/scripts/powershell/Publish-DrmCopilotExtension.Tests.ps1 | release | 4 | 0 | 4 | Cross-Surface References | 4 | PASS |
| tests/scripts/workflows/HarnessSelfTestWorkflow.Tests.ps1 | residual | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/scripts/workflows/NpmAuditGateWorkflow.Tests.ps1 | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1 | residual | 1 | 0 | 1 | Cross-Surface References | 1 | PASS |
| tests/shell/parallel_bash_manifest_membership.bats | residual | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/shell/parallel_payload_only.bats | residual | 2 | 0 | 2 | Cross-Surface References | 2 | PASS |
| tests/unit/jest-config-resolution.test.ts | extension | 4 | 0 | 4 | Files | 12 | PASS |

## Recorded for the Gate

- `.dev/active Folders` decisions (D1a, X-8): 3 included (`0977-current-codex-model-routing`, `1069-refresh-host-tooling`, `1082-devcontainer-current-baseline`, each OPEN), 122 excluded (epic-child, closed, or unresolved), per the report section of rename-dry-run.2026-12-06T09-30.md.
- Ledger files the report lists in `## Cross-Surface References` (input to D-15): every path under `.dev/engineering/process-reductions/` in that section of rename-dry-run.2026-12-06T09-30.md.
- Unchanged by search: `tests/scripts/claude-runtime/copilot-layer-retirement.Tests.ps1` (writer tokens only), `tests/scripts/dev-tools/SideloadedExtensionPublish.Tests.ps1` (path literals follow X-3), `tests/scripts/dev_tools/test_orchestrator_direct_command_contracts.py` (PASS row above: no `resources/` path in `## Files`).
- Pending-integration deselection carried to every local gate: `tests/scripts/dev_tools/test_discovery_documentation_contracts.py::test_gateway_operations_and_modes_match_the_service_contract` (orchestrator-decision.2026-12-06T09-28.md).
