# Phase 0 baseline: pester (tree without the draft)

Timestamp: 2026-12-11T18-57
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester (one Invoke-PoshQCParallelTest run, 8 workers, wall-clock 723.29 s)
EXIT_CODE: 1
Output Summary: the baseline run fails with one test failing in shard 3; shards 1, 2, 4 to 8 exit 0. Totals summed from the per-shard JUnit files: 34451 tests, 34450 passed, 1 failed, 0 skipped. Because the run exited 1, the launcher wrote no merged JUnit or coverage file; the figures below are read from the per-shard files (artifacts/pester/parallel/shard-<i>/) and merged per line (a line is covered when any shard covers it). Repo-wide line coverage of the 520-file coverage population: 97.06% (52011 of 53586 lines). Tier CURRENT. Pass type: full.

## Failing test at baseline (the final gate compares against it)

- File-size policy repository gate.reports zero ratchet violations against config/file-size-baseline.json (tests/scripts/ci/FileSizePolicy.RepoGate.Tests.ps1). Cause: packages/mcp-server/resources/scripts/dev_tools/agentic_sync.py has 819 lines. That directory is gitignored generated state of the local checkout (git status --ignored lists packages/mcp-server/resources/), so the failure is environmental and unrelated to this change; CI has no such directory.

## Per-file line coverage, scripts/product-rename

| File | Lines | Covered | Line % |
|---|---|---|---|
| scripts/product-rename/Invoke-ProductRename.ps1 | 157 | 152 | 96.82 |
| scripts/product-rename/Invoke-ProductRenameGuard.ps1 | 64 | 63 | 98.44 |
| scripts/product-rename/ProductRename.Mapping.psm1 | 221 | 221 | 100.00 |
| scripts/product-rename/ProductRename.Report.psm1 | 129 | 128 | 99.22 |
| scripts/product-rename/ProductRename.Surface.psm1 | 286 | 286 | 100.00 |
