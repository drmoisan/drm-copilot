# Phase gate P1

Timestamp: 2026-12-03T18-09
Command: run_poshqc_format (repository); run_poshqc_analyze plus direct Invoke-ScriptAnalyzer (tests/scripts/workflows); launcher pester -TestPath tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- Union rule: the phase has one task with a test selection, so the union is the new file tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1. Python and Jest: no selected tests.
- Format: ok, no tracked-file rewrite (porcelain shows only the intended new and edited files). Lint: ok, direct analyzer 0 findings.
- Unit stage: 3 passed, 4 failed; the only failures are the four expected-fail cases of P1-T2, each confirmed failing:
  publish job declares permissions contents read; publish job declares permissions id-token write; publish step runs vsce publish --oidc; workflow contains neither --pat nor VSCE_PAT.
- Architecture and contract checks: no mirrored, bundled, or generated file changed in this phase.
