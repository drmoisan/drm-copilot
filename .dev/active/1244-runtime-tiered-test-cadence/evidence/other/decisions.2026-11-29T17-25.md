# Autonomous Decisions (#1247, CD-11)

Timestamp: 2026-11-29T17-25
Command: decision record (no command run); finding from a search of every upload-artifact `name:` value under .github/workflows/
EXIT_CODE: 0
Output Summary:
- One decision, 1247-AD-1, taken with the recommended option in autonomous mode.

## 1247-AD-1 — Unique Python artifact name in the CI run (P8-T1, P9-T9)

- Finding: #1244 (P1-T11) added the step `Upload combined Python coverage` to job `python-coverage-combine` of `.github/workflows/_quality-checks.yml`, which uploads an artifact named `python-coverage` in every full `CI` run. The #1247 self-test calls `.github/workflows/harness-python.yml` from the same `CI` run (through `harness-self-test`), and that harness also uploads `python-coverage`. Artifact names must be unique per workflow run (#1247 spec D4, verified there from the `actions/upload-artifact` README), so one of the two uploads would fail and `CI Required Gate` would go red. The two member specs were written in parallel and neither saw the other's artifact. No other upload name collides (`dotnet-coverage`, `powershell-coverage`, `typescript-coverage`, `shell-coverage`, the shard and PoshQC names are distinct).
- Options considered: (a) rename the #1244 artifact, which changes the #1244 wording token WT-73, `config/test-cadence.json` (`perFileCoverageArtifact`), the brief, and ledger 0016, all already landed; (b) give `harness-python.yml` the same destination-preserving `artifact_name` input that D4 gives `harness-dotnet.yml` and `harness-powershell.yml` (default `python-coverage`, so destination behavior is unchanged) and have the self-test pass `python-coverage-self-test`; (c) `overwrite: true`, which makes the downloaded content depend on job finish order.
- Decision (recommended option): (b). It follows the D4 pattern and rationale exactly, changes no landed #1244 surface, and keeps destination defaults unchanged.
- Normative-table changes, applied in the tasks that implement the tables: table I gains row I14 (`harness-python.yml`, `artifact_name`, `string`, `python-coverage`), whose `artifact_name` rule also covers that file's upload step; the self-test table's Python row passes `artifact_name: python-coverage-self-test` and names that artifact; row W11 (the `python` job) carries that `with:` value, and row W19 downloads `python-coverage-self-test`. The #1247 spec tables are updated in the same tasks with a reference to this decision.
