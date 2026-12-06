# Orchestrator Decision: Cross-Child Ordering Deadlock with #1251

Timestamp: 2026-12-06T09-28
Command: git fetch origin feature/drm-harness-python-discovery-runtime-1251; git show FETCH_HEAD:.dev/active/1251-drm-harness-python-discovery-runtime/evidence/other/pending-integration-ci.2026-12-06T09-24.md
EXIT_CODE: 0
Output Summary: The [P1-T2] halt (premise-falsified.2026-12-06T09-15.md) waits for python child #1251 to merge first. The #1251 branch records 327 new test failures as pending integration CI because they read paths and tokens that only this child's apply rewrites (for example `extensions/drm-harness/resources/...` parameters and the `drm-copilot` token). Each child therefore waits on the other, and the plan's wave-1 ordering premise cannot be satisfied by waiting.

## Decision (autonomous mode, recommended option taken)

- Resume execution at [P1-T2] without waiting for #1251.
- The [P1-T2] cross-child row `tests/scripts/dev_tools/test_discovery_documentation_contracts.py::test_gateway_operations_and_modes_match_the_service_contract` is reclassified from halting to `pending integration CI`: it passes only when both #1256 and #1251 are in the integration branch, and the integration pull request CI is its gate.
- That test is not hand-edited, not tagged `[expect-fail]`, and its swept content is not protected. Local gates that would run it deselect exactly that node, and each gate artifact records the deselection by node id and this decision file.
- Every other [P1-T2] contract row and every other halting condition of the plan is unchanged; any other failure still applies the halting rule.
- A local failure that is traced to #1251 not yet being merged (a python-surface path or module that only #1251 renames) is classified the same way only when the failing node names that python-surface path or module; each such node is listed by id with its evidence.

## Rejected options

- Keep waiting for #1251: does not terminate, because #1251 waits on this child.
- Protect line 221 with a span: the test would then name `drm_copilot_discovery` after #1251 merges and fail in integration.
- Plan revision through atomic-planner: the plan's design is unchanged; only the ordering premise of one row changes, which is a scheduling decision.
