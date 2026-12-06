# Task Check [P3-T2]

Timestamp: 2026-12-06T11-28
Command: node SCRATCH/exec/issue-1256-p3t2.cjs <extension test dir> <nine files> (mechanical edit); sh SCRATCH/exec/issue-1256-tcprep.sh <worktree> SCRATCH/exec p3t2 write (prettier --write then --check on the nine files; eslint on them; npm --prefix extensions/drm-harness run typecheck, which includes `typecheck:test` over the test tree; launcher suite jest-extension over the seven non-integration files)
EXIT_CODE: 0
Output Summary:
- Changed files: the nine expected updated files listed in activation-callers.2026-12-06T11-28.md (each gains the doubles import, `getConfiguration`, `workspaceFile`, `ConfigurationTarget`, `extensions.getExtension`, `commands.executeCommand`, and the two context mementos).
- prettier --write reformatted the inserted import blocks before the check; prettier --check 0 ("All matched files use Prettier code style!"), eslint 0, tsc 0 (the two integration-lane files are type-checked by `typecheck:test`).
- jest-extension: 7 suites, 51 tests passed (the seven non-integration files). The two integration-lane files (`extension.integration.test.ts`, `extension.collect-commit-context.integration.test.ts`) run in CI.
- No new or updated test creates a temporary file: a search of the nine files, the `test/legacy-identity/` files, the wiring test, and the harness for `tmpdir`, `mkdtemp`, `os.tmp`, and `writeFileSync(` returned no match.

## Selection and Rule

Rule: every derived non-integration activation caller updated in this task (AC-36); the harness importers ran in the [P3-T1] check after the harness update.
