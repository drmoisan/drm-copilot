# Tracked-Output Removal (P1-T1)

Timestamp: 2026-12-04T12-29
Command: git -C <worktree> rm -q -r -- testResults.xml virtual (first attempt without -r exited 128 and removed nothing); .gitignore appended with a comment line and the entries /testResults.xml and /virtual/
EXIT_CODE: 0
Output Summary:
- 17 paths removed from the index and the working tree; no history rewrite.

Command: git -C <worktree> ls-files testResults.xml virtual
EXIT_CODE: 0
Output Summary:
- Prints nothing (0 paths).

Command: git -C <worktree> check-ignore -v testResults.xml virtual/probe.md
EXIT_CODE: 0
Output Summary:
- .gitignore:81:/testResults.xml -> testResults.xml
- .gitignore:82:/virtual/ -> virtual/probe.md

Command: git -C <worktree> check-ignore -v tests/virtual/probe.md tests/testResults.xml
EXIT_CODE: 1
Output Summary:
- No output: neither root-anchored pattern applies to the nested paths (exit 1 means no path is ignored).

Command: git -C <worktree> status --porcelain
EXIT_CODE: 0
Output Summary:
- 17 `D ` entries (testResults.xml and the 16 virtual/ files) and ` M .gitignore`.
- `.dev/` entries: untracked `<FEATURE>/evidence/` files written by this plan, and ` M` of the plan file itself, which carries the plan's own task check-offs (required by the execution protocol, not a scope change).

Task check (P1-T1):
- Changed files: .gitignore, testResults.xml (deleted), 16 virtual/ files (deleted).
- Selection rule: the test files that read the root .gitignore; extensions/drm-copilot/test/package-sync-ci-workflows-script.test.ts (it reads the .gitignore lines containing resources/ci-workflows or harness-ci; the appended comment names neither token). No test reads the removed files.
- Command: sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension test/package-sync-ci-workflows-script.test.ts
- EXIT_CODE: 0 (1 suite, 15 tests passed).
- Static: .gitignore has no formatter or linter; no PowerShell or TypeScript file changed.
