# Pending-CI Record (P11-T10)

Timestamp: 2026-11-30T12-46
Command: none (record of the CI-dependent criteria of the combined #1244, #1246, #1247 item; no check is run before the pull request exists)
EXIT_CODE: 0
Output Summary:
- The criteria below are CI-dependent. Each is verified only from the `CI` run on the pull-request head, stays unchecked until then, and is checked off at S9 by the item's own orchestrator run (acceptance-criteria-tracking, `### CI-Dependent Criteria`).
- S9 fills this record by writing a new artifact `.dev/active/1247-bundled-ci-workflows-generated-and-exercised/evidence/qa-gates/ci-run.<timestamp>.md` with the run URL, the conclusion of each job named below, `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:`. This record is not edited; the S9 artifact supersedes it.

## Pending Criteria and Their Jobs

| Criterion (source) | Job or check that verifies it |
|---|---|
| "Verify packaged harness workflows" succeeds on the `ubuntu-latest` leg (#1247 spec `## Acceptance Criteria`) | `drm-copilot-extension-tests / drm-copilot Extension Tests (ubuntu-latest)`, step "Verify packaged harness workflows" |
| A source-only harness workflow edit passes CI with no bundle change (#1247) | `CI Required Gate` on the PR-head run |
| The harness self-test variants succeed (#1247) | `harness-self-test / dotnet-modern`, `harness-self-test / dotnet-legacy`, `harness-self-test / python`, `harness-self-test / typescript`, `harness-self-test / powershell-reference`, `harness-self-test / powershell-copy`, `harness-self-test / verify` |
| `verify` confirms artifact `dotnet-coverage` holds `coverage.xml` with `LINE` and `BRANCH` counters (#1247) | `harness-self-test / verify` (the `dotnet-coverage` counter check) |
| D8: `harness-self-test` selects every stem on the PR head and every job and `CI Required Gate` succeed (#1247) | the same PR-head `CI` run, with the `select` job output showing every stem selected |
| The `setup-dotnet` v6 and `setup-msbuild` v3 runs are recorded (#1247, #1226 bump) | `harness-self-test / dotnet-modern` (setup-dotnet v6) and `harness-self-test / dotnet-legacy` (setup-msbuild v3) |
| `modified-workflow-needs-green-run` is satisfied (#1247) | the green PR-head `CI` run |
| #1244 AC-14 (BL-6): the combine job uploads artifact `python-coverage`, and the branch-head CI run is green | `quality-checks7 / Code Quality & Tests (3.13)` (job `python-coverage-combine`), artifact `python-coverage` |
