# Phase Gate P1

Timestamp: 2026-12-06T13-55
Command: format (mcp run_poshqc_format), analyze (mcp run_poshqc_analyze plus direct Invoke-ScriptAnalyzer and Invoke-Formatter on each changed file), run-actionlint.ps1 over the three release workflows, then one Pester launcher run over the union (sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <union>)
EXIT_CODE: 0
Output Summary:
- Format: MCP format ran with no further file changes (git status unchanged); direct Invoke-Formatter on the 11 changed PowerShell files: all unchanged.
- Lint: direct Invoke-ScriptAnalyzer with the repository settings on the 11 changed PowerShell files: 0 findings each. MCP results carry no output and are not used for counts.
- actionlint: publish-extension.yml, publish-mcp-npm.yml, verify-published-releases.yml each exit 0.
- Type check, architecture-boundary, and contract checks: not applicable to PowerShell and workflow changes; no check defined for this phase.
- Unit stage: 207 tests, 0 failed, 0 skipped, launcher exit 0. This clears the 4 Phase 0 baseline failures.
- Task check for P1-T1 (evidence only, no tracked file changed) and P1-T2 (the tool apply) is covered by this gate run over the same selection.

Union (rule: the mechanically updated suites of the plan's Test Dispositions plus PublishMcpNpmWorkflow and the unchanged neighbors that name changed files):
tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1, PublishExtensionWorkflow.Tests.ps1, VerifyPublishedReleasesWorkflow.Tests.ps1; tests/scripts/dev-tools/Invoke-FullRelease.Tests.ps1, Invoke-MarketplacePublish.Tests.ps1, Invoke-ReleaseVerification.Tests.ps1, Invoke-ReleaseVerificationHelpers.Tests.ps1, SideloadedExtensionPublish.Tests.ps1, SideloadedExtensionPublish.Invoke.Tests.ps1, publish-sideloaded-extension.Tests.ps1, Invoke-ReleaseTagPush.Tests.ps1, Invoke-FullReleaseFlow.Tests.ps1, Invoke-ReleaseReconciliation.Tests.ps1; tests/scripts/powershell/Publish-DrmHarnessExtension.Tests.ps1.
Pending-integration deselections: none in this gate.
