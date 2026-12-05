# Task Check: P3-T5 coverage fix (final QA loop restart)

Timestamp: 2026-12-05T03-21
Command: sh SCRATCH/issue-1272-ts-task-static.sh (in extensions/drm-copilot: prettier --check, prettier --write, prettier --check, eslint, tsc -p ./ --noEmit, tsc -p tsconfig.jest.json --noEmit, non-ASCII count over the guard and its test); sh SCRATCH/issue-1272-retry-suite.sh tc-p3t5-jest jest-extension test/lib/push-down/push-down-privacy-guard.test.ts
EXIT_CODE: 0
Output Summary:
- Cause: the first full Jest gate of [P3-T5] showed push-down-privacy-guard.ts at 42/45 branches against 31/33 at baseline; the new uncovered branch is the "otherwise kept" arm of lowerPrivacyCodePoint (D3 step 3), which no current code point reaches because U+0130 is overridden first.
- Changed file: extensions/drm-copilot/test/lib/push-down/push-down-privacy-guard.test.ts (import of jest from @jest/globals; new case "keeps a code point whose lowercase is more than one code point", which stubs String.prototype.toLowerCase for A only, asserts that normalizePrivacyComparableText("Ab") returns "Ab", and restores the stub in a finally block). No production file changed.
- Selection and rule: the changed test file itself (mirrored test of the guard).
- Format: prettier --check exit 0 before and after; prettier --write reported both files unchanged. Lint: eslint exit 0. Type check: tsc -p ./ exit 0; tsc -p tsconfig.jest.json exit 0. Non-ASCII characters: 0 in both files (the count step exits 1 on zero matches by design).
- Jest selection: exit 0; 1 suite, 66 tests passed, 0 failed.
