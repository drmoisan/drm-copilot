# Executor Decisions (#1256, resumed run)

Timestamp: 2026-12-06T09-34
Plan: .dev/active/1256-drm-harness-extension-and-mcp-identity/plan.2026-11-28T21-25.md
Continues: executor-decisions.2026-12-06T08-41.md (ED-1 to ED-6 remain in force).

Append-only record of plan-to-tool deviations and autonomous-mode decisions made during the resumed execution from [P1-T2].

- ED-7 ([P1-T2], orchestrator decision): per orchestrator-decision.2026-12-06T09-28.md the cross-child row `tests/scripts/dev_tools/test_discovery_documentation_contracts.py::test_gateway_operations_and_modes_match_the_service_contract` is recorded as `PENDING-INTEGRATION (orchestrator-decision.2026-12-06T09-28.md)` instead of FAIL (contract-check-pre-apply.2026-12-06T09-34.md). Every local gate that would run that test passes `--deselect` with exactly that node id after the suite name to the launcher, and its gate artifact records the node id and the decision file. The test is not edited, not tagged `[expect-fail]`, and not protected.
