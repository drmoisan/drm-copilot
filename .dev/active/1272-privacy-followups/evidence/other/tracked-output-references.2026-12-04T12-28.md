# Tracked-Output Reference Search (P1-T1)

Timestamp: 2026-12-04T12-28
Command: git -C <worktree> grep -n -e testResults.xml -e apply-artifacts-debug -e debug-artifacts -- . ':!.dev'
EXIT_CODE: 0
Output Summary:
- 4 matches, all inside the files being removed: line 7 (`Artifact root:`) of virtual/apply-artifacts-debug/conversion-report.md, virtual/debug-artifacts/conversion-report.md, virtual/debug-artifacts-2/conversion-report.md, and virtual/debug-artifacts-3/conversion-report.md.
- No match outside the 17 files being removed.
- By-design writers (D1), left unchanged:
  - Pester 5 default TestResult.OutputPath is testResults.xml (a Pester run with test results enabled and no explicit path writes it at the current directory).
  - scripts/dev_tools/codex_native_converter/README.md example commands use `--destination-root virtual/...` (the `apply` examples of that README).
- Decision: the ignore entries /testResults.xml and /virtual/ are added and the writers are not changed.

Command: git -C <worktree> ls-files testResults.xml virtual
EXIT_CODE: 0
Output Summary:
- 17 paths: testResults.xml plus 16 files under virtual/ (apply-artifacts-debug/, debug-artifacts/, debug-artifacts-2/, debug-artifacts-3/, each with conversion-report.md, mapping-catalog.json, validation-results.json, proposed-tree/AGENTS.md).
