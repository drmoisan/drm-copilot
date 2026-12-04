# Static Baseline: TypeScript (extensions/drm-copilot)

Timestamp: 2026-12-04T02-37
Command: npx prettier --check "src/**/*.ts" "test/**/*.ts" "*.json" "*.cjs"; npx eslint --no-error-on-unmatched-pattern src test; npx tsc -p ./ --noEmit; npx tsc -p tsconfig.jest.json --noEmit (run in extensions/drm-copilot through SCRATCH/issue-1270-static-ts.sh)
EXIT_CODE: 0
Output Summary:
- prettier --check: EXIT_CODE 0; "All matched files use Prettier code style!"; findings 0
- eslint: EXIT_CODE 0; findings 0 (no output)
- tsc (tsconfig.json): EXIT_CODE 0; errors 0
- tsc (tsconfig.jest.json): EXIT_CODE 0; errors 0
