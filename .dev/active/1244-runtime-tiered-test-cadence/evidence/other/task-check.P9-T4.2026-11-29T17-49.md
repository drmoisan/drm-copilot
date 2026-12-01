# Task Check: P9-T4

Timestamp: 2026-11-29T17-49
Command: npm run format:check (root); npm run lint (root); node SCRATCH/issue-1244-tsfixture-parse.cjs <fixture folder> (parses each inline script without running it)
EXIT_CODE: 0
Output Summary:
- Created `tests/fixtures/harness-ci/typescript/package.json` (`private: true`, no dependencies, inline `node -e` scripts `format`, `lint`, `typecheck`, and `test:unit:coverage`, the last writing `coverage/lcov.info`) and `tests/fixtures/harness-ci/typescript/package-lock.json` (lockfile version 3, no dependency). The folder holds no `.js`, `.cjs`, `.mjs`, or `.ts` file.
- Root `format:check`: "All matched files use Prettier code style!" (exit 0), the same result as the P0-T3 root artifact; root `lint`: exit 0 with no finding, as in P0-T3.
- The four inline scripts parse as JavaScript; the lcov literal carries `\n` escapes, so the written file has one record line per field. The coverage script is not run locally (the test-execution hook routes test scripts to the launcher); it runs in `harness-self-test / typescript` (pending-CI).
- Selection rule: no repository test reads the fixture folder; the root format and lint scripts cover `tests/**/*.json`.
