# Final Static - TypeScript [P4-T1]

Timestamp: 2026-12-06T21-38
Command: root: npm run -s format:check; npm run -s lint; npm run -s typecheck. extensions/drm-harness (sh SCRATCH/issue-1257-static-ext.sh): npx prettier --check "src/**/*.ts" "test/**/*.ts" "*.json" "*.cjs"; npm run -s lint; npm run -s typecheck
EXIT_CODE: 0
Output Summary: Root Prettier exit 0 (All matched files use Prettier code style!), ESLint exit 0, tsc --noEmit exit 0. Extension Prettier exit 0 (All matched files use Prettier code style!), ESLint exit 0, typecheck exit 0. Matches the P0-T2 baseline (static-typescript.2026-12-06T20-25.md); no restart.

| Package | Step | Exit code | Finding count | Baseline |
| --- | --- | --- | --- | --- |
| root | Prettier check | 0 | 0 | 0 |
| root | ESLint | 0 | 0 | 0 |
| root | tsc --noEmit | 0 | 0 | 0 |
| extensions/drm-harness | Prettier check | 0 | 0 | 0 |
| extensions/drm-harness | ESLint | 0 | 0 | 0 |
| extensions/drm-harness | typecheck | 0 | 0 | 0 |
