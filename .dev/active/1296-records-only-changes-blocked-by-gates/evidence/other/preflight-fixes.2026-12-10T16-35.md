# Preflight Fixes

Timestamp: 2026-12-10T16-35
Plan: .dev/active/1296-records-only-changes-blocked-by-gates/plan.2026-12-10T10-42.md

Each entry is a trivial in-place correction of task or preamble text. No task was added, removed, or reordered.

1. `## Premise Corrections and Design Decisions` DD-2 | prefilter omission | The lexical prefilter named only record-root operands and Write paths, which excluded the receipt Write that the spec prefilter names (`#### Deny codes and suffixes`). The prefilter now also passes when the Write path is `artifacts/pr_body_<N>.receipt.json`.
2. [P2-T2] | executor-selected evidence | The AST row `defines no records-path constant of its own` did not name the constants. It now asserts the absence of `$script:PotentialRoot`, `$script:PotentialTemplate`, `$script:TemplateRoot`, and `$script:ActiveFolderPattern`, and states that `$script:FeatureRoot` (read by `Test-ReviewVerdictFeatureFolder`) and the Review-mode rule `Test-ReviewVerdictRecordsOnlyPath` stay.
3. [P3-T2] | test isolation | The PC-3 mock rule covered only rows that fail. It now also covers rows that reach the leg's default git, listing, or checkpoint seam, so that no existing row starts a real git process while still passing. No expected text changes.
4. [P3-T3] | test isolation | Same correction as entry 3 for the `Get-ModelRoutingRecordsOnlyDecision` mock rule.
5. [P3-T3] | missing load in the task's own new file | `enforce-model-routing-receipt.ps1` imports neither `hook-records-only-context.ps1` nor `DevelopmentDocsRoot.psm1` (its `WorktreeTargetResolution.psm1` import is nested and exports nothing to the gate). The task text now states that the new sibling dot-sources the shared file and imports `DevelopmentDocsRoot.psm1` in the guarded form.
6. [P3-T3] | task-check selection | The selection omitted the contract tests that read the new hook file. It now adds the extended [P3-T1] parity suite, `hook-dependency-guard-completeness.Tests.ps1`, `enforcement-hooks-no-python-invocation.Tests.ps1`, and `test_push_down_pack_manifest_dependency_closure.py`.
7. [P4-T2] | stale target citation | The orchestrator-state rule has no Copilot instruction output. Its targets in `scripts/harness-generation/sources/rules/orchestrator-state.json` are `.claude/rules/orchestrator-state.md` and the Codex skill `.agents/skills/orchestrator-state/SKILL.md`, each rendered from a fixed `sections` list. The task now names both targets and their bundles and states that a new section id is added to both `sections` lists.
