# Executor Decisions (#1256)

Timestamp: 2026-12-06T08-41
Plan: .dev/active/1256-drm-harness-extension-and-mcp-identity/plan.2026-11-28T21-25.md

Append-only record of plan-to-tool deviations and autonomous-mode decisions made during execution.

- ED-1 ([P0-T1]): the worktree held no `node_modules` in the root or in `extensions/drm-copilot`. Recommended option taken: `npm ci` (lock-faithful local dependency installation, no lock change, no publish) in both packages before the TypeScript baselines. Recorded under D-7 as part of the git-ignored remainder once the folder moves.
- ED-2 ([P0-T1]): `config/poshqc-scan.json` names `tests/powershell`, which does not exist in the tree; the PowerShell static baseline scans the existing folders `scripts` and `tests/scripts`. The same scope is used in [P4-T1].
- ED-3 ([P0-T1]): the PowerShell format baseline runs Invoke-PoshQCFormat with an injected recording -WriteFile so that pre-existing drift is recorded without rewriting files; the PoshQC MCP tools return no output (execution-environment brief).

Appended 2026-12-06T09-06:

- ED-4 ([P1-T1], plan-to-tool, trivial rename): the merged #1250 tests name the D-20 groups as Describe `Committed rename-mapping.json (rule R1)` (plan: `Tests (committed load, rule R1)`), Describe `Committed rename-surfaces.json (rule R3)` (plan: `Tests (committed data, rule R3)`), and, in Describe `Committed product rename data against the tracked tree`, the It cases suffixed `(rule R7)` (plan: `Surface rows`), `(rule R8)` (plan: `Advisories (rule R8)`), `(rule R10)` (four cases), and `(rule R6)` (plan: `Marker set (rule R6)`). The executor counts each group by those titles in the JUnit output.
- ED-6 ([P1-T2], appended 2026-12-06T09-15): the merged #1250 report has eight `##` sections plus the header block; the plan's "all nine sections" is read as those nine parts (trivial reconciliation). The cross-child row for `test_gateway_operations_and_modes_match_the_service_contract` is FAIL because #1251 is not merged into the integration branch; the halting rule applies (premise-falsified.2026-12-06T09-15.md), [P1-T2] stays unchecked, and no apply is run. The completed work ([P1-T1] data edits and every record) is committed so the run can resume from [P1-T2] after #1251 merges.
- ED-5 ([P1-T1]): the D-19 two-space pair also matches two push-down test files under `extensions/drm-copilot/test/lib/push-down/` and one extension test under `test/tools/`, which the plan's representative count omitted; each match is an old-folder segment, so the decision of D-19 is unchanged.
