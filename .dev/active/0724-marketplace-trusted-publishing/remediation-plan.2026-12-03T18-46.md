# marketplace-trusted-publishing - Remediation Plan R1 (CI failure cycle 1)

- **Issue:** #724
- **Last Updated:** 2026-12-03T18-46
- **Status:** Draft
- **Remediation-Mode:** proportionate
- **Branch:** bug/marketplace-trusted-publishing-724
- **Inputs:** `<FEATURE>/remediation-inputs.2026-12-03T18-46.md` (finding F-1, NPM Audit Gate fails in all three manifests).

## Required References

- Policies: `.claude/rules/general-code-change.md`, `.claude/rules/general-unit-test.md`, `.claude/rules/typescript.md`, `.claude/rules/tonality.md`.
- Tool routes, the test-execution launcher, command-text restrictions, and hook context: the `execution-environment` skill. This plan does not restate them.
- Cadence: `## Test Cadence (Mandatory)` of the `atomic-plan-contract` skill, Remediation gate bullet.

## Conventions

- `<FEATURE>` is `.dev/active/0724-marketplace-trusted-publishing`. Evidence goes to `<FEATURE>/evidence/<kind>/` as `<name>.<timestamp>.md`, stamped with the UTC write time read from the clock; every artifact is a new append-only file, records `Timestamp:`, `Command:`, `EXIT_CODE:`, `Output Summary:`, and records no absolute path.
- SCRATCH resolves to `<session scratchpad>/issue-724/`; the audit-gate and npm helper scripts live there as `sh` files that hold literal paths. Evidence records the token `SCRATCH`.
- The three manifests are the repository root, `extensions/drm-copilot`, and `packages/mcp-server`. Each is addressed with `npm --prefix <abs>` forms; no `cd` precedes a read command.
- Audit gate command (verified in `scripts/ci/Invoke-NpmAuditGate.ps1` and `.github/workflows/_npm-audit-gate.yml`): with the manifest as working directory, the step runs `Invoke-NpmAuditGate.ps1 -AuditLevel moderate -ExceptionsPath <repository root>/config/npm-audit-exceptions.json` (the workflow passes the workspace-rooted path because the working directory is the manifest). The script runs `npm audit --omit=dev --audit-level=moderate`, then `npm audit --json`, applies the exceptions, and exits 0 only on a passing decision. The success-case summary read from `Get-NpmAuditGateResult` in `scripts/ci/NpmAuditGate.psm1` begins with the line `NPM Audit Gate: PASS`; a failing run begins with `NPM Audit Gate: FAIL`. The helper `sh` file changes into the manifest internally and calls the script through PowerShell 7 with `-File`; "the audit gate" below means this command.
- `config/npm-audit-exceptions.json` is not edited. Its single entry (picomatch, dev scope) is unrelated to this cycle's advisories and stays as is.

## Test Selection (union for the cycle)

- Pester (launcher `pester` suite with `-TestPath`): `tests/scripts/ci/NpmAuditGate.Tests.ps1`, `tests/scripts/ci/Invoke-NpmAuditGate.Tests.ps1`, `tests/scripts/workflows/NpmAuditGateWorkflow.Tests.ps1`. Rule: tests that name the audit gate module, script, or workflow, which is the only repository code that consumes the lockfile resolution.
- Jest (launcher `jest-extension` suite): `test/lib/push-down/claude-config-carriage.test.ts`, `test/lib/push-down/push-down-ci-harness-inputs.test.ts`, `test/lib/push-down/claude-exclusion-manifest.test.ts`, which name `package-lock.json`.
- Pins on dependency versions: a search of `tests/`, `extensions/drm-copilot/test/`, and the mcp-server sources for `minimatch`, `cross-spawn`, and the lockfile name found no assertion on a resolved version of minimatch, glob, or cross-spawn. The `package-lock.json` hits are strings in file lists (push-down exclusion and carriage helpers, a workflow cache path) and a Python analyzer fixture string (`tests/discovery_runtime/analyzer/test_dependencies.py`); none reads a lockfile from disk. Disposition of every named and hit test: unchanged, because none asserts lockfile contents.
- The `package.json` ranges (`minimatch ^11.0.3`, `glob ^14.0.3`) already admit the fixed releases, so no `package.json` edit is planned.

## Implementation Plan (Atomic Tasks)

### Phase 0 — Remediation Baseline (static)

- [x] [P0-T1] Run the audit gate in the root manifest before any change and record `<FEATURE>/evidence/remediation-baseline/audit-gate-before-root.<timestamp>.md`.
  - Acceptance: `EXIT_CODE: 1` and the summary line `NPM Audit Gate: FAIL` with the cross-spawn, minimatch, and glob advisories named in `Output Summary:`; write the record with `ExpectedExitCode: 1`; `git status --porcelain` is empty before the run.
- [x] [P0-T2] Run the audit gate in `extensions/drm-copilot` before any change and record `<FEATURE>/evidence/remediation-baseline/audit-gate-before-extension.<timestamp>.md`.
  - Acceptance: `EXIT_CODE: 1`, the line `NPM Audit Gate: FAIL`, `ExpectedExitCode: 1`, advisories named.
- [x] [P0-T3] Run the audit gate in `packages/mcp-server` before any change and record `<FEATURE>/evidence/remediation-baseline/audit-gate-before-mcp-server.<timestamp>.md`.
  - Acceptance: `EXIT_CODE: 1`, the line `NPM Audit Gate: FAIL`, `ExpectedExitCode: 1`, the cross-spawn advisory named.
- [x] [P0-T4] Write `<FEATURE>/evidence/remediation-baseline/phase-0-citation.<timestamp>.md` citing the orchestration's existing `Phase 0 baseline` artifacts instead of re-running any suite.
  - Acceptance: the record names `<FEATURE>/evidence/baseline/pester-baseline.*.md` (the lexicographically greatest match, which carries the Pester pass count 32478, zero failures, and repo-wide line coverage 96.95 percent) and `<FEATURE>/evidence/baseline/powershell-static.*.md` as the comparison sources, and states that no test suite is re-run in this cycle and that no production source file changes, so no per-file baseline applies.

### Phase 1 — Lockfile Fix, Verification, Remediation Gate, and Self-Review

- [x] [P1-T1] Update `package-lock.json` at the repository root with `npm --prefix <abs root> audit fix` (no `--force`), then run the audit gate there; record `<FEATURE>/evidence/other/task-check.R1-P1-T1.<timestamp>.md`.
  - Acceptance: a `git status --porcelain` observation before and after (exit 0 alone does not prove a rewrite) shows `package-lock.json` as the only modified tracked path of the manifest and `package.json` unmodified; the resolved versions of cross-spawn, minimatch, and glob in the lockfile are at least 7.1.2, 11.0.10, and 14.0.7; the audit gate exits 0 with the line `NPM Audit Gate: PASS`.
- [x] [P1-T2] Update `extensions/drm-copilot/package-lock.json` with `npm --prefix <abs extension> audit fix` (no `--force`), then run the audit gate there; record `<FEATURE>/evidence/other/task-check.R1-P1-T2.<timestamp>.md`.
  - Acceptance: same observations as P1-T1 for this manifest, with its `package.json` unmodified and the audit gate exit 0 with `NPM Audit Gate: PASS`.
- [x] [P1-T3] Update `packages/mcp-server/package-lock.json` with `npm --prefix <abs mcp-server> audit fix` (no `--force`), then run the audit gate there; record `<FEATURE>/evidence/other/task-check.R1-P1-T3.<timestamp>.md`.
  - Acceptance: same observations, with cross-spawn at least 7.1.2 (the advisory affecting this manifest), its `package.json` unmodified, and the audit gate exit 0 with `NPM Audit Gate: PASS`. The `overrides` of this `package.json` are not edited unless `audit fix` cannot resolve the advisory without one; if so, the task records the reason and the minimal override as a decision in `## Notes`.
- [x] [P1-T4] Verify the cycle's change set and write `<FEATURE>/evidence/other/scope-check.R1.<timestamp>.md`.
  - Acceptance: `git diff --name-only` from the merge base of `origin/main` and `HEAD`, together with `git status --porcelain`, lists for this cycle only the three lockfiles and files under `<FEATURE>/`; `config/npm-audit-exceptions.json` and every `package.json` are absent from the cycle's paths.
- [x] [P1-T5] Run `npm --prefix <abs root> ci` and `npm --prefix <abs root> run compile` and record `<FEATURE>/evidence/other/task-check.R1-P1-T5.<timestamp>.md`.
  - Acceptance: both exit 0; `git status --porcelain` is identical before and after the compile.
- [x] [P1-T6] Run `npm --prefix <abs extension> ci` and `npm --prefix <abs extension> run compile` and record `<FEATURE>/evidence/other/task-check.R1-P1-T6.<timestamp>.md`.
  - Acceptance: both exit 0; the compile script runs `sync:ci-workflows`, which can rewrite tracked workflow bundle files, so `git status --porcelain` before and after shows no new tracked change.
- [x] [P1-T7] Run `npm --prefix <abs mcp-server> ci` and `npm --prefix <abs mcp-server> run build` and record `<FEATURE>/evidence/other/task-check.R1-P1-T7.<timestamp>.md`.
  - Acceptance: both exit 0; `git status --porcelain` shows no new tracked change from the build.
- [x] [P1-T8] Run the cycle's test selection (`## Test Selection`) and record `<FEATURE>/evidence/other/task-check.R1-P1-T8.<timestamp>.md` with the selection, the rule, and each command's exit code.
  - Acceptance: the three Pester files pass through the launcher `pester` suite with `-TestPath`, and the three Jest files pass through the launcher `jest-extension` suite; zero failures; a launcher exit 75 is recorded as a queue timeout and the run repeated.
- [x] [P1-T9] [phase-gate] Run the remediation gate in phase-gate form and record `<FEATURE>/evidence/qa-gates/phase-gate.R1-P1.<timestamp>.md` with `Plan: remediation-plan.2026-12-03T18-46.md`.
  - Stages 1 to 3 (format, lint, type check): the TypeScript steps of the root (`format:check`, `lint`, `typecheck`) and of the extension (`lint` and the type check of its compile), because the lockfile change can alter the resolved versions of the tools they run; a PowerShell or Python source file does not change, so those two languages record "no changed file" with a reference to the original plan's final-QC static artifact. Stages 4 and 6 (architecture-boundary and contract checks): the repository's checks that read the touched manifests, or "none defined" with the reason when no script exists. Stage 5 (unit): the union of the P1-T8 selection, run through the launcher.
  - Coverage mode: the cycle changes no production source file (only lockfiles, which are outside every coverage population), so the per-file coverage of changed files is recorded as not applicable with that reason, and the comparison source is the `Phase 0 baseline` named in P0-T4.
  - Acceptance: one clean pass of every stage with zero failures and no auto-fix rewrite; a failure or rewrite is fixed and the gate restarts from stage 1; the artifact lists the union and the rule that produced it.
- [x] [P1-T10] Walk the policy-audit, code-review, and feature-audit templates under `.dev/templates/policy_audit/` against the diff from the merge base of `origin/main` and `HEAD`, and write `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md` with `Plan: remediation-plan.2026-12-03T18-46.md`.
  - Acceptance: one PASS, FAIL, or N/A row per checklist item and one row for F-1 that names the P1-T1 to P1-T3 audit-gate evidence; the pre-mortem below is walked with one PASS or FAIL line per label; no FAIL row (a FAIL is fixed, the gate re-run, and the self-review rewritten as a new file).

## Pre-Mortem

- Review checklists: F-1 has implementing tasks P1-T1 to P1-T3, install and compile proof P1-T5 to P1-T7, and a self-review row in P1-T10; P1-T4 shows no waiver, `package.json`, or exception-file change was made to pass the gate.
- Coverage: no production source file changes; the change set is three lockfiles. The gate (P1-T9) records coverage as not applicable with the reason and compares nothing against the repo-wide baseline that P0-T4 cites; the Phase 0 baseline is not re-run.
- Mirror parity: no mirrored or bundled file is edited and no fact of the execution-environment brief changes, so no brief-update task is needed; the P1-T6 `git status --porcelain` observation confirms that `sync:ci-workflows` rewrites no bundle workflow.
- File size: no source or test file is created or edited; lockfiles are generated data.
- Test isolation: the selection runs through the launcher (one `Invoke-PoshQCParallelTest` selection, Jest through its normal parallel workers), each re-run only after a fix; no pytest file is selected; the tests read fixtures in memory and create no file. No suite is re-run serially.
- CI-only behavior: CI runs `npm ci` and the gate on Linux with Node 26.13.0, so P1-T1 to P1-T3 verify the gate command against the lockfile that CI will install; a lockfile regenerated on Windows can differ in optional platform packages, which P1-T4 and the porcelain observations catch only partly, and the PR's own `NPM Audit Gate` run is the final confirmation (orchestrator-owned).
- Evidence: every artifact is a new file with a clock-read UTC stamp and no absolute path; the before-fix records carry `ExpectedExitCode: 1`; the gate and self-review carry a `Plan:` field so they are not confused with the original plan's artifacts.

## Notes

- Decision: no `config/npm-audit-exceptions.json` entry is added, because each advisory has a patched release (cross-spawn 7.1.2, minimatch 11.0.10, glob 14.0.7).
- Decision: a lockfile has no mirrored test file, so the selection is the gate-consuming Pester suites plus the Jest push-down tests that name the lockfile; none asserts a resolved dependency version, so each keeps its current assertions.
