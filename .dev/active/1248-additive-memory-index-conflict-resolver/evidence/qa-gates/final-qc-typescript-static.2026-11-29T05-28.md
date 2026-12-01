# Final QC TypeScript Static (issue #1248)

Timestamp: 2026-11-29T05-28
Command: SCRATCH/issue-1248-static.sh (working directory extensions/drm-copilot): npx prettier --check "src/**/*.ts" "test/**/*.ts" "*.json" "*.cjs"; npx eslint --no-error-on-unmatched-pattern src test; npx tsc -p ./ --noEmit; npx tsc -p tsconfig.jest.json --noEmit
EXIT_CODE: 0
Output Summary:
- Format (prettier --check): EXIT_CODE 0; findings 0 ("All matched files use Prettier code style!").
- Lint (eslint src test): EXIT_CODE 0; findings 0.
- Type check (tsc -p ./ --noEmit): EXIT_CODE 0; findings 0.
- Type check of tests (tsc -p tsconfig.jest.json --noEmit): EXIT_CODE 0; findings 0.
- Porcelain status before and after the run is identical (no file rewritten). Baseline evidence/baseline/typescript-static.2026-11-29T03-18.md also recorded 0 findings for every step.
