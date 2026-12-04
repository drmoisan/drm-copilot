# Static Baseline: TypeScript (P0-T2)

Timestamp: 2026-12-04T12-08
Command: sh SCRATCH/issue-1272-ts-static.sh (in extensions/drm-copilot: npx prettier --check "src/**/*.ts" "test/**/*.ts" "*.json" "*.cjs"; npx eslint --no-error-on-unmatched-pattern src test; npx tsc -p ./ --noEmit; npx tsc -p tsconfig.jest.json --noEmit)
EXIT_CODE: 0
Output Summary:
- Step 1 format check (prettier --check): exit 0; finding count 0; "All matched files use Prettier code style!"
- Step 2 lint (eslint src test): exit 0; finding count 0
- Step 3 type check (tsc -p ./ --noEmit): exit 0; error count 0
- Step 3b test type check (tsc -p tsconfig.jest.json --noEmit): exit 0; error count 0
