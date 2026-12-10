# Static Baseline: TypeScript (P0-T1)

Timestamp: 2026-12-10T16-11
Command: sh SCRATCH/issue-1286-ts-static.sh (runs, in `extensions/drm-harness/`, `npx prettier --check "src/**/*.ts" "test/**/*.ts" "*.json" "*.cjs"`, `npx eslint --no-error-on-unmatched-pattern src test`, `npx tsc -p ./ --noEmit`, `npx tsc -p tsconfig.jest.json --noEmit`)
EXIT_CODE: 0
Output Summary:
- Step 1, Prettier check: EXIT_CODE: 0. Output: `All matched files use Prettier code style!` Finding count: 0.
- Step 2, ESLint: EXIT_CODE: 0. Finding count: 0.
- Step 3, tsc (production project): EXIT_CODE: 0. Finding count (`error TS`): 0.
- Step 4, tsc (test project `tsconfig.jest.json`): EXIT_CODE: 0. Finding count: 0.
