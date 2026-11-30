# Task Check: P7-T7

Timestamp: 2026-11-29T17-12
Command: git rm -q of the four bundle workflows; git ls-files extensions/drm-copilot/resources/ci-workflows/workflows/; git check-ignore -v on a derived path; sh SCRATCH/issue-1244-ts-check.sh p7t7a and p7t7b (folder absent); sh SCRATCH/issue-1244-sync.sh (npm run sync:ci-workflows); sh SCRATCH/issue-1244-p7t7c.sh (launcher jest-extension, folder present)
EXIT_CODE: 0
Output Summary:
- Changed files: the four `extensions/drm-copilot/resources/ci-workflows/workflows/harness-*.yml` copies removed from git (staged deletions `D`), `.gitignore` (lines G02 to G05 appended under a comment naming issue #1247), `extensions/drm-copilot/test/package-sync-ci-workflows-script.test.ts` (rows G02 to G05 in the ignore-line `test.each`, the `.gitignore` completeness check, and its in-memory negative case; table G file paths are now repository-relative).
- `git ls-files extensions/drm-copilot/resources/ci-workflows/workflows/` prints nothing; `git check-ignore -v` reports `.gitignore` line `/extensions/drm-copilot/resources/ci-workflows/workflows/` for the derived folder.
- Selection rule: the P7-T6 Jest selection plus `package-sync-ci-workflows-script.test.ts` and `test/packaging/mcp-server-prepack.test.ts` (both read the changed paths).
- Folder absent: first pass Prettier rewrote the test file (layout only), ESLint and typecheck exit 0, Jest 16 suites, 194 tests passed; second pass clean with the same result.
- After `npm run sync:ci-workflows` (exit 0, four files written and ignored, so `git status` shows only the staged deletions): Jest 16 suites, 194 tests passed.
