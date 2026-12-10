# Pass-After: AC-19 Rows After the Fix

Timestamp: 2026-12-10T19-02
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the 105-file Phase 3 union, which contains the six files of the fail-before run>
EXIT_CODE: 0
Output Summary:
- Run 2026-12-10T18-57 to 19-01: 6147 tests, 0 failures, 0 errors, read from artifacts/pester/pester-junit.xml.
- The nine rows of the fail-before evidence (2026-12-10T17-23), each found in the JUnit report with no failure element:
  1. Claude preimplementation gate, `admits a directory operand add of .dev/potential`: passed (allow).
  2. Claude preimplementation gate, `admits a pathless commit -F over a records-only staged index`: passed (allow).
  3. Claude preimplementation gate, `admits the receipt Write beneath a checkpoint-free root with a records-only diff`: passed (allow).
  4. Codex preimplementation gate, `admits a directory operand add of .dev/active/<F>`: passed (allow).
  5. Codex preimplementation gate, `admits a pathless commit -F over a records-only staged index`: passed (allow).
  6. Model-routing gate, `admits a checkpoint-free pr-author delegation with a records-only diff`: passed (allow).
  7. `hook-docs-only-diff.MergeExemption.Tests.ps1`, `denies an --admin flag`: passed (Exempt false, DOCS_ONLY_EXEMPTION_PR_UNRESOLVED naming --admin, no process call).
  8. `enforce-epic-merge-gate.DocsOnly.Tests.ps1`, `denies an --admin flag`: passed (deny).
  9. Codex `enforce-epic-merge-gate-docs-only.Tests.ps1`, `denies an --admin flag`: passed (deny).
- Fixes: rows 1 to 5 by [P3-T1] and [P3-T2], row 6 by [P3-T3], rows 7 to 9 by [P3-T4].
