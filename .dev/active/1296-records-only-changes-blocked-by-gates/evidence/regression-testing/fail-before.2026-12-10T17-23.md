# Fail-Before: AC-19 Rows Against Today's Code

Timestamp: 2026-12-10T17-23
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.RecordsLeg.Tests.ps1 tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-records-leg.Tests.ps1 tests/scripts/claude-hooks/enforce-model-routing-receipt.RecordsLeg.Tests.ps1 tests/scripts/claude-hooks/hook-docs-only-diff.MergeExemption.Tests.ps1 tests/scripts/claude-hooks/enforce-epic-merge-gate.DocsOnly.Tests.ps1 tests/scripts/codex-hooks/enforce-epic-merge-gate-docs-only.Tests.ps1
EXIT_CODE: 1 (expected; [expect-fail] task)
Output Summary:
- Run 2026-12-10T17-14 (six files, six shards): shard failure counts 1, 1, 1, 1, 3, 2; nine failures in total, and every failure is one of the nine named rows below. Every other test in the six files passed (interception probes and all pre-existing rows).
- The Codex row name was first written with a bare `<F>`, which Pester expands as a template (reported as `.dev/active/$null`). The name was escaped (`` `<F> ``) and the Codex file was re-run alone at 2026-12-10T17-20 (an earlier attempt at 17-19 exited 75, a lock-busy queue timeout, not a failure): 2 failed (the two Codex rows, now named `.dev/active/<F>`), 1 passed.
- Rows and observed outcomes:
  1. Claude preimplementation gate, `admits a directory operand add of .dev/potential`: deny, `PREIMPLEMENTATION_GATE_BLOCKED` base text with no leg suffix.
  2. Claude preimplementation gate, `admits a pathless commit -F over a records-only staged index`: deny, `PREIMPLEMENTATION_GATE_BLOCKED` base text.
  3. Claude preimplementation gate, `admits the receipt Write beneath a checkpoint-free root with a records-only diff`: deny, `PREIMPLEMENTATION_GATE_BLOCKED` base text.
  4. Codex preimplementation gate, `admits a directory operand add of .dev/active/<F>`: deny, `PREIMPLEMENTATION_GATE_BLOCKED` base text.
  5. Codex preimplementation gate, `admits a pathless commit -F over a records-only staged index`: deny, `PREIMPLEMENTATION_GATE_BLOCKED` base text.
  6. Model-routing gate, `admits a checkpoint-free pr-author delegation with a records-only diff`: deny, `MODEL_ROUTING_RECEIPT_BLOCKED` base text with no suffix.
  7. `hook-docs-only-diff.MergeExemption.Tests.ps1`, `denies an --admin flag`: `Get-DocsOnlyMergeExemption` returned `Exempt = $true` for `gh pr merge 5 --merge --admin` (allowed).
  8. `enforce-epic-merge-gate.DocsOnly.Tests.ps1`, `denies an --admin flag`: the merge gate returned `allow` for the `--admin` merge.
  9. Codex `enforce-epic-merge-gate-docs-only.Tests.ps1`, `denies an --admin flag`: the Codex merge gate returned no decision (allow) for the `--admin` merge.
- Fixture decision (recorded deviation): `git -C <root> add -- .dev/active/<F>` alone is already unclassified today, because `.dev/active/` is an issue #539 exempt tree, so a row with only that operand would pass before the fix. Row 4 therefore adds `.dev/active/<F>` together with the `.dev/potential` directory operand (`git -C /synthetic-worktrees/records-item add -- .dev/active/1296-records-only-changes-blocked-by-gates .dev/potential`), which is classified and denied today; the row name is unchanged.
