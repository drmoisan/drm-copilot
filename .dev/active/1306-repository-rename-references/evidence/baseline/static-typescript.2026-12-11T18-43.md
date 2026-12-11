# Static baseline: TypeScript (tree without the draft)

Timestamp: 2026-12-11T18-43
Command: npx prettier --check "src/**/*.ts" "test/**/*.ts" "*.json" "*.cjs"; npx eslint --no-error-on-unmatched-pattern src test; npx tsc -p ./ --noEmit; npx tsc -p tsconfig.jest.json --noEmit (run in extensions/drm-harness)
EXIT_CODE: 0
Output Summary: all four steps passed.

| Step | Command | Exit code | Finding count |
|---|---|---|---|
| Prettier check | npx prettier --check (src, test, *.json, *.cjs) | 0 | 0 (All matched files use Prettier code style) |
| ESLint | npx eslint --no-error-on-unmatched-pattern src test | 0 | 0 (empty output) |
| tsc | npx tsc -p ./ --noEmit | 0 | 0 |
| tsc (jest config) | npx tsc -p tsconfig.jest.json --noEmit | 0 | 0 |
