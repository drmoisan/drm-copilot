# Ledger Chain Errors [P1-T1]

Timestamp: 2026-12-07T16-43
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1
EXIT_CODE: 1
Output Summary: Run before the ledger change. Tests passed 3, failed 2 (PRC-LEDGER-CHAIN-HOLDS and PRC-LEDGER-SUBCHAIN-HOLDS). Both nodes report the same three errors, all on one path.

| Entry | Path | Region |
| --- | --- | --- |
| 0017-epic-fast-mode.md | tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py | Current text of the revert block was not found |
| 0015-epic-child-ci-opt-out.md | tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py | Current text of the revert block was not found |
| 0010-early-dependent-starts.md (stored patch) | tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py | Current text of the hunk at +219 was not found |

Entries 0015 and 0010 are applied after 0017 in the chain, so their errors can follow from the first one. The region is the `PINNED_FROZEN_SURFACE_HASHES` comment paragraphs and digests, and 0017 is the highest-numbered entry that records it.
