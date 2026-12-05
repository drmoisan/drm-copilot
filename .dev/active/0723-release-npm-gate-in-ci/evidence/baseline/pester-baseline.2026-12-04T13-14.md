# Baseline: full Pester suite (P0-T2)

Timestamp: 2026-12-04T13-14
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester (launcher pester suite; Invoke-PoshQCParallelTest with coverage, integration and golden lanes excluded)
EXIT_CODE: 0
Pass type: full
Tier: CURRENT
Duration seconds: 810 (launcher wall clock 2026-12-04T13:00:31Z to 13:14:01Z; Invoke-PoshQCParallelTest reported workers=8, wall-clock=738.13s)
Output Summary:
- Source: artifacts/pester/pester-junit.xml (merged; all 8 shards exited 0) and artifacts/pester/powershell-coverage.xml
- Tests: 32620 total; 32602 passed; 0 failed; 0 errors; 18 skipped; 22 disabled
- Failing tests: none
- Repo-wide line coverage: 96.96% (49803 covered, 1561 missed)
- scripts/dev-tools/Invoke-ReleaseTagPush.ps1: 97.40% (75 covered, 2 missed: the two-line Invoke-GitExe body)
- scripts/dev-tools/Invoke-ReleaseVerification.ps1: 86.15% (56 covered, 9 missed: the Invoke-GhExe, Invoke-NpmExe, and Invoke-Sleep bodies and the standalone entry block)
- scripts/dev-tools/Invoke-ReleaseVerificationHelpers.ps1: 100.00% (29 covered, 0 missed)
- New file: scripts/ci/Wait-PinnedMcpServerVersion.ps1 (no pre-change run; judged against the threshold)
