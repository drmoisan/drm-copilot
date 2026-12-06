# Static Baseline - TypeScript [P0-T2]

Timestamp: 2026-12-06T20-25
Command: root: npm run -s format:check; npm run -s lint; npm run -s typecheck. extensions/drm-harness (sh SCRATCH/issue-1257-static-ext.sh): npx prettier --check "src/**/*.ts" "test/**/*.ts" "*.json" "*.cjs"; npm run -s lint; npm run -s typecheck
EXIT_CODE: 0
Output Summary: Root: Prettier check exit 0 (All matched files use Prettier code style!), ESLint exit 0, tsc --noEmit exit 0. Extension: Prettier check exit 0 (All matched files use Prettier code style!), ESLint exit 0, typecheck (tsc -p ./ --noEmit and tsc -p tsconfig.jest.json --noEmit) exit 0. Observed on the child branch at the integration tip.

| Package | Step | Exit code | Finding count |
| --- | --- | --- | --- |
| root | Prettier check | 0 | 0 |
| root | ESLint | 0 | 0 |
| root | tsc --noEmit | 0 | 0 |
| extensions/drm-harness | Prettier check | 0 | 0 |
| extensions/drm-harness | ESLint | 0 | 0 |
| extensions/drm-harness | tsc --noEmit (source and test configs) | 0 | 0 |
