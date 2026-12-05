# Task Check: R2 P1-T4

Timestamp: 2026-12-05T08-30
Plan: remediation-plan.2026-12-05T07-21.md
Command: sh SCRATCH/issue-1272-r2-ts-task-static.sh src/tools/generate-privacy-lowercase-data.ts test/tools/generate-privacy-lowercase-data.test.ts (twice, see below); sh SCRATCH/issue-1272-r2-sel.sh r2-t4 none 'test/tools/generate-privacy-lowercase-data\.test\.ts'
EXIT_CODE: 0
Output Summary:
- Changed files: extensions/drm-copilot/src/tools/generate-privacy-lowercase-data.ts (198 lines: `main` gains the `readAgeSource` and `nfcSeams` parameters, new exports `resolveNfcSkipDataPath` and `readAgeSourceArgument`, SHA-256 through `node:crypto`, both files written after every check; TSDoc updated) and extensions/drm-copilot/test/tools/generate-privacy-lowercase-data.test.ts (347 lines).
- Existing-case dispositions: `writes the serialized data to the data path and returns 0 for the pinned version` and `writes through node:fs by default for the pinned version` updated to pass the stub age source and stub seams and to expect both writes; `writes nothing and returns 1 for %s` (version rows), `returns 1 and reports the message when the write fails`, and `reports a non-Error throw as text` updated to pass the stub age source and seams; `reports through console.error by default`, `resolveDataPath`, `isGeneratorScriptEntry`, and `readRuntimeUnicodeVersion` unchanged. Added: `resolveNfcSkipDataPath`, `readAgeSourceArgument` (default reader through node:fs; absent and empty path), `writes nothing and returns 1 for` a missing age source, a wrong header, and a listed-set mismatch, and `writes the SHA-256 of the age source as age_source_sha256`.
- Static pass 1: Prettier check exit 1 (the test file); the write pass rewrote the test file; check 2 exit 0; ESLint exit 0; tsc -p ./ exit 0; tsc -p tsconfig.jest.json exit 0. The check restarted from step 1 after the rewrite.
- Static pass 2 (clean): Prettier check exit 0 before and after the write pass (both unchanged); ESLint exit 0; both type checks exit 0. Non-ASCII lines: 0.
- Selection and rule: the mirrored test of the changed generator, test/tools/generate-privacy-lowercase-data.test.ts; no other test imports the generator.
- jest-extension (attempt 3 after two queue timeouts, exit 75): exit 0; 1 suite, 18 passed, 0 failed; Jest time 3.3 s. Root jest (attempt 1): exit 0; 18 passed, 0 failed; Jest time 3.5 s.
