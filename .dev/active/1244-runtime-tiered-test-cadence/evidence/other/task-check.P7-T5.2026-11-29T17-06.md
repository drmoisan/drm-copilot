# Task Check: P7-T5

Timestamp: 2026-11-29T17-06
Command: sh SCRATCH/issue-1244-ts-check.sh p7t5 (Prettier --write on the changed files, extension ESLint, extension typecheck, launcher jest-extension over the selection)
EXIT_CODE: 0
Output Summary:
- Changed files: `packages/mcp-server/prepack.cjs` (exports `DERIVED_FILES`, the four `{ bundlePath, sourcePath }` pairs, `DESTINATION_DIR`, and `copyDerivedFiles(seams)`, which copies each source byte for byte into `packages/mcp-server/resources/` after the existing tree copy and throws an error naming a missing source; the copies still run only under the `require.main` guard), `extensions/drm-copilot/test/packaging/mcp-server-prepack.test.ts` (list-parity case, in-memory missing-source case, in-memory positive case `copyDerivedFiles writes each derived file byte-for-byte under resources/ci-workflows/workflows`; the case `exports shouldCopy and performs no copy when required` now also asserts no `writeFileSync` and no `mkdirSync` call on load).
- Selection rule: the tests that name `prepack.cjs`: `test/packaging/mcp-server-prepack.test.ts` and `test/packaging/discovery-resources.test.ts` (its case `ships the shared server bundle and the resources from the npm package` unchanged).
- Prettier: `prepack.cjs` unchanged; the test file rewritten (layout only). ESLint exit 0; typecheck exit 0.
- Jest: 2 suites, 17 tests passed.
