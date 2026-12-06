# Executor Decisions (#1256, resumed run)

Timestamp: 2026-12-06T09-34
Plan: .dev/active/1256-drm-harness-extension-and-mcp-identity/plan.2026-11-28T21-25.md
Continues: executor-decisions.2026-12-06T08-41.md (ED-1 to ED-6 remain in force).

Append-only record of plan-to-tool deviations and autonomous-mode decisions made during the resumed execution from [P1-T2].

- ED-7 ([P1-T2], orchestrator decision): per orchestrator-decision.2026-12-06T09-28.md the cross-child row `tests/scripts/dev_tools/test_discovery_documentation_contracts.py::test_gateway_operations_and_modes_match_the_service_contract` is recorded as `PENDING-INTEGRATION (orchestrator-decision.2026-12-06T09-28.md)` instead of FAIL (contract-check-pre-apply.2026-12-06T09-34.md). Every local gate that would run that test passes `--deselect` with exactly that node id after the suite name to the launcher, and its gate artifact records the node id and the decision file. The test is not edited, not tagged `[expect-fail]`, and not protected.

Appended 2026-12-06T09-53:

- ED-8 ([P1-T3], D-15 classification and D-7): the plan's `region unchanged` test ("pre-apply Current lines occur unchanged in the post-apply file") misclassifies records of older entries whose regions later entries already changed (a first pass flagged 428 records). Recommended option taken: classify each member by the D-15 replacement rule itself (a member is `regenerated` when the replacements the apply made in its file change its post-apply record; otherwise `tool-updated` when the tool rewrote the record, else `region unchanged`), and confirm with the chain tests, which pass with zero errors after regenerating the one member. D-7: the tool moved the whole directory, so the git-ignored `node_modules` and `coverage` folders moved to `extensions/drm-harness/` and nothing remains at `extensions/drm-copilot/`.
- ED-9 ([P1-T3], AC-6): `extensions/drm-harness/package.json` differs from its pre-apply text in enough lines (command ids) that git's default rename detection (50 percent) reports it as a delete and an add; at `-M30%` it pairs as `R049`. The tool moved it with `git mv` like every other file; AC-6 is read with that note.
- ED-10 ([P1-T3], D-18): the D-18 reader search for the apply runs SCRATCH/exec/issue-1256-readers2.ps1, the single-pass form of the earlier helper (same forms: joined, package-relative, ancestor of at least three segments, split quoted segments; support-module importers added), because the earlier helper's per-path scan does not finish in reasonable time over 524 paths.
- ED-11 ([P1-T3] and [P1-T4] task checks): the D-18 rows of [P1-T3] (1038 test files) and of [P1-T4] run once in the [P1-T5] unit stage, which immediately follows [P1-T4] and holds the same files; the [P1-T3] task check runs its two named Pester files.
- ED-12 ([P1-T5] and later Pester unit stages): `Invoke-PoshQCParallelTest` hands every shard the resolved file list on its own `pwsh -Command` line, and the 661-file Pester union exceeds the Windows command-line limit both at the launcher and at each shard. Recommended option taken: the Pester union runs as three scoped launcher runs of about 220 files each (each run parallel through `Invoke-PoshQCParallelTest`, one after another under the machine lock); no file is run twice and none is dropped. The gate artifact records each part's file count and result.

Appended 2026-12-06T10-27:

- ED-13 ([P1-T5] pytest unit stage): the launcher's pytest route rejects the 192-file union with "The command line is too long." (the Windows command interpreter limit), so the union runs as two halves of 96 files, each one `pytest -n auto` launcher run with the recorded `--deselect`; no file is run twice or dropped. That first rejected run ran no test and is not counted. A first Pester part run whose list file had CRLF line endings resolved one file only and is likewise not counted (the lists were converted to LF and every part was re-run).
- ED-14 ([P1-T5]): the unit stage fails with 30 tests that passed at the Phase 0 baseline; none qualifies for the pending-integration class of orchestrator-decision.2026-12-06T09-28.md. The halting rule is applied (premise-falsified.2026-12-06T10-27.md); [P1-T5] stays unchecked and no hand edit is made.
