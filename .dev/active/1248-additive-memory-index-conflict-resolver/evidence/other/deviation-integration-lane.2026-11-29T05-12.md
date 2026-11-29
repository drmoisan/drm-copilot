# Non-Blocking Deviation: Integration-Lane File in a Local Selection (issue #1248)

Timestamp: 2026-11-29T05-12
Task: P3-T4 (and the Phase 3 gate and final Pester selection that reuse the same search rule)
Detail: the task-selection search returned tests/scripts/codex-hooks/codex-pretooluse-integration.Tests.ps1, whose name carries the integration-lane suffix of config/test-execution-policy.json. The launcher refuses an integration-lane path locally, so the file is excluded from every local selection of this plan. It runs in CI in the poshqc shard jobs, which are its evidence.
Impact: none on the local gates; the CI run of the pull request covers the file.
