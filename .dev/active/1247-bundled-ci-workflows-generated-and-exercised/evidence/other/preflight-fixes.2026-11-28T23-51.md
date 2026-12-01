# Preflight Fixes (Round Two)

Timestamp: 2026-11-28T23-51
Plan: .dev/active/1247-bundled-ci-workflows-generated-and-exercised/plan.2026-11-28T17-43.md
Validator: `env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.validate_orchestration_artifacts plan <plan>` exited 0 before these fixes and is re-run after them.
Prior record: `evidence/other/preflight-fixes.2026-11-28T23-31.md` (round one; not edited).

Each fix edits task text only. No task was added, removed, or reordered.

1. [P0-T1] | unsatisfiable baseline reference whose correction keeps the assertion | P3-T4 acceptance compares root ESLint and Prettier results with the P0-T1 baseline, but P0-T1 captured the extension TypeScript toolchain only. P0-T1 now also captures the root `format:check` and `lint` scripts of the root `package.json` as `root-ts-format` and `root-ts-lint`. The P3-T4 assertion is unchanged.
2. [P4-T2] | stale anchor | "the legacy cadence statement" referred to an existing README statement; `.github/workflows/README.md` has none. The text now states that a new legacy .NET cadence statement is added, with the cadence the spec acceptance criterion names.
