# drm-harness-residual-sweep-and-guard-enforcement - Plan

- **Issue:** #1257
- **Parent (optional):** epic #1249 (drm-harness-rename), wave 3, complexity C2
- **Owner:** drmoisan
- **Last Updated:** 2026-11-28T21-25
- **Status:** Draft
- **Version:** 0.2

## Required References

- General Coding Standards: [`.github/instructions/general-code-change.instructions.md`](../../../.github/instructions/general-code-change.instructions.md)
- General Unit Test Policy: [`.github/instructions/general-unit-test.instructions.md`](../../../.github/instructions/general-unit-test.instructions.md)
- Tool routes, launchers, CI shape, and command-text restrictions: the `execution-environment` skill (not restated here).

**All work must comply with these policies; do not duplicate their content here.**

## Conventions

- Execution is deferred under owner decision D4: this plan runs only on the integration branch after fan-in of the other seven children.
- `SCRATCH` is `<session scratchpad>/issue-1257/`; every helper script lives there. Artifacts record the token `SCRATCH`, never a host path.
- Tool and guard names are provisional until the tool child's spec exists. P0-T1 records the real script names, parameter names, marker convention, and full-enforcement switch, and each later task reads them from that record. The spelling `-Surface residual` is stable. Each tool or guard invocation appears in exactly one task (dry run in P1-T1, apply in P2-T1, zero-change run in P3-T1, guard in P3-T3), so a parameter rename is a single trivial fix.
- Base for scope diffs: the merge base of `origin/epic/drm-harness-rename-integration` and `HEAD`, resolved with `git merge-base` before each diff. No hand edit of swept content, no tool change, no new Python, no `gh` write verb.
- Evidence files are named `<name>.<timestamp>.md` under `<FEATURE>/evidence/<kind>/` (`<FEATURE>` is this feature folder), each carries `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:`, and each is new (append-only). A consumer reads the lexicographically greatest match of `<name>.*.md`.

## Implementation Plan (Atomic Tasks)

### Phase 0 — Preconditions and Baselines
- [ ] [P0-T1] Verify and record execution preconditions in `<FEATURE>/evidence/baseline/preconditions.<timestamp>.md`.
  - Checks: the branch is the integration branch, `git status --porcelain` is empty, the other seven children's `.dev/active` folders are present, and the rename tool and guard scripts exist.
  - Record: the tool and guard parameter names, marker path convention, and full-enforcement switch, read from the tool child's `spec.md`; the runbook path from the tool's exclusion table; the guard and marker-related test suites (read by P3-T4); and the extension child's P4 server-key decision, read from its spec or research, as it governs the `transport_aliases` entries of `config/orchestration-handoff-registry.json`.
  - Acceptance: the artifact contains every recorded item. A missing tool, guard, fan-in child, or decision ends the run as BLOCKED with the finding reported to the tool child; nothing proceeds.
- [ ] [P0-T2] Capture static baselines, one artifact per language, in `<FEATURE>/evidence/baseline/static-powershell.<timestamp>.md`, `static-python.<timestamp>.md`, and `static-typescript.<timestamp>.md`.
  - PowerShell: the PoshQC format check and `Invoke-ScriptAnalyzer` with `scripts/powershell/PoshQC/settings/pssa.settings.psd1`. Python: Black check mode, Ruff check, Pyright. TypeScript: the root and `extensions/` lint and `tsc --noEmit` scripts.
  - Acceptance: each artifact records each step's command, exit code, and finding count as observed on the integration branch, not assumed clean.
- [ ] [P0-T3] Run one `Phase 0 baseline` per test gate through the test-execution launcher, writing `<FEATURE>/evidence/baseline/gate-pester.<timestamp>.md`, `gate-pytest.<timestamp>.md`, and `gate-jest.<timestamp>.md`.
  - Gates: one `Invoke-PoshQCParallelTest` through the launcher `pester` suite, one `pytest -n auto` run with coverage and a terminal report (`--cov-report=term-missing`) plus the JSON report for branch figures, one Jest coverage run through its normal parallel workers. Integration and golden lanes are excluded; a launcher exit 75 is re-run after the holder finishes and recorded as a queue timeout.
  - Acceptance: each artifact records pass and fail counts, repo-wide coverage, and the per-file coverage table, and names every failing test (suites that fail between waves under D-R3 are recorded as observed, with their cause).

### Phase 1 — Dry Run and Precondition Check
Phase 1 changes no tracked file (evidence only), so it carries no `[phase-gate]` task; the Phase 2 gate covers it.
- [ ] [P1-T1] Run the whole-tree dry run of the tool with `-Surface residual`, recording `<FEATURE>/evidence/other/dry-run-report.<timestamp>.md`.
  - Acceptance: the report lists every file with occurrence counts and every path rename the tool would make, and lists each `.dev/active` folder with its issue state (read at run time with read-only `gh issue view`) and its include or exclude decision; a folder with no `Issue: #N` binding or a failed lookup is reported as excluded. The run leaves `git status --porcelain` empty.
- [ ] [P1-T2] Check the halt condition against the greatest `dry-run-report.*.md`, recording `<FEATURE>/evidence/other/halt-check.<timestamp>.md` with a PASS or STOP outcome.
  - Acceptance for PASS: the report shows no unmapped old-name form (`DRM_COPILOT`, `DRM Copilot`, `drmcopilotextension`, `mcp_drmcopilotext_`, `drmcopilotshell`) outside exclusions, and shows the exclusions for `.dev/active/*/evidence/**` (D-R6), the epic's own records (P2), the `drmoisan/drm-copilot` slug (D-R4), and the runbook path recorded in P0-T1, and the registry entries are consistent with the recorded P4 decision.
  - STOP outcome: the finding is recorded, the run ends before P2-T1, and no hand edit and no tool change is made; the finding goes to the tool child's owner.

### Phase 2 — Apply and Regeneration
- [ ] [P2-T1] Apply the tool with `-Surface residual` over the whole residual surface (every path no other child claims, including `schemas/`, `examples/`, `tests/fixtures/`, `config/`, `docs/`, `.devcontainer/`, other workflows, root files, and the open `.dev/active/` folders), and commit the tool's output as one commit (path renames through `git mv`).
  - Acceptance: `git status --porcelain` is empty after the commit, and the commit holds only tool output. Existing tests that assert swept content are not edited by hand: each is rewritten by the tool or unchanged, and the Phase gate and final QA decide (see Test Plan for the named suites and dispositions).
- [ ] [P2-T2] Regenerate and verify generated outputs, recording `<FEATURE>/evidence/regression-testing/generation-checks.<timestamp>.md`.
  - When the greatest dry-run report shows `schemas/discovery` or `.dev/discovery/templates` changed, run `scripts/dev_tools/build_discovery_runtime.py` with `--stage-only`, commit the regenerated staged resources, manifest, and build identity file, then run it with `--check` (existing Python, no new Python). Then run `scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check`.
  - Acceptance: the `--check` run exits 0, the generator `-Check` run exits 0 and reports no drift, and `git status --porcelain` is empty. Tests asserting this: `tests/scripts/dev_tools/test_build_discovery_runtime.py` (unchanged) and `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1` (unchanged).
- [ ] [P2-T3] Verify the exclusion invariants and identifier decisions, recording `<FEATURE>/evidence/regression-testing/exclusion-invariants.<timestamp>.md`.
  - Run `git diff --name-status <merge-base> HEAD -- <paths>` anchored on the merge base, with `git status --porcelain` as the companion, for `.dev/completed/`, `.dev/archive/`, `.dev/potential/promoted/`, `.dev/epics/drm-harness-rename/`, any `.dev/potential/` file named `2026-11-29-drm-harness-*` that is still present, the eight children's folders (derived from the `feature_folder` slugs in the epic manifest), `.dev/active/*/evidence/`, the runbook path, and each closed-issue or excluded folder derived from the greatest dry-run report.
  - Acceptance: each listing is empty. A second diff of the apply commits shows `urn:drm-copilot:` and `drm-copilot.dev` identifiers renamed (D-R2) and `drmoisan/drm-copilot` slug URLs unchanged (D-R4), and the commit holds no issue-body edit.
- [ ] [P2-T4] Verify the execution-environment brief against the swept `ci.yml`, recording `<FEATURE>/evidence/regression-testing/brief-parity.<timestamp>.md`.
  - Checks: `tests/scripts/workflows/CiRequiredGateWorkflow.Tests.ps1` and `tests/scripts/dev_tools/test_execution_environment_brief_contracts.py` pass, and the four brief copies are byte-identical and name the swept `ci.yml` job names.
  - Acceptance: when the harness child already rewrote the brief, no edit is made. Otherwise the brief is edited through its source and `Invoke-HarnessGeneration.ps1` in all four copies, and the checks are re-run to pass. Any ruleset edit is recorded as an owner action.
- [ ] [P2-T5] [phase-gate] Run the Phase 2 gate: stages 1 to 6 across the repository, with the unit stage over the union of the selections in the Test Plan, plus `Invoke-PoshQCLeakScan -Root` through a `sh` launcher script in `SCRATCH`; record `<FEATURE>/evidence/qa-gates/phase-gate.P2.<timestamp>.md` with the union and its rule.
  - Acceptance: one clean pass, no new failure against the `Phase 0 baseline` artifacts, and the key-consistency suites pass for renamed test files (`config/file-size-baseline.json`, `config/poshqc-shard-weights.json`, `config/poshqc-leak-allowlist.json`). The leak scan exits 0 with no stale allowlist entry.

### Phase 3 — Enforcement
- [ ] [P3-T1] Run the tool over the whole tree and record `<FEATURE>/evidence/regression-testing/zero-change-run.<timestamp>.md`.
  - Acceptance: the run reports zero remaining changes and `git status --porcelain` is empty.
- [ ] [P3-T2] Add the residual marker at the path convention recorded in P0-T1, set full-enforcement mode as data (marker presence, or the tool child's defined switch), and commit; the commit is recorded in `<FEATURE>/evidence/other/marker-commit.<timestamp>.md`.
  - Acceptance: only the marker and the recorded switch file are added; `git diff --name-status HEAD~1 HEAD` lists no shared guard configuration file, `git status --porcelain` is empty, and P3-T1 precedes this task.
- [ ] [P3-T3] Run the guard in full-enforcement mode locally and record `<FEATURE>/evidence/regression-testing/guard-full-enforcement.<timestamp>.md`.
  - Acceptance: the guard exits 0. The guard CI job result is pending integration CI.
- [ ] [P3-T4] [phase-gate] Run the Phase 3 gate: stages 1 to 6, with the unit stage over the guard and marker-related suites the tool child recorded in P0-T1; record `<FEATURE>/evidence/qa-gates/phase-gate.P3.<timestamp>.md`.
  - Acceptance: one clean pass; a language with an empty union records "no selected tests".

### Phase 4 — Final QA
- [ ] [P4-T1] Run the final static loop (format, lint, type check) for each language and write `<FEATURE>/evidence/qa-gates/final-static-powershell.<timestamp>.md`, `final-static-python.<timestamp>.md`, and `final-static-typescript.<timestamp>.md`.
  - Acceptance: each artifact records every step's command, exit code, and finding count, with no more findings than the matching P0-T2 artifact; a step that changes a file restarts the loop.
- [ ] [P4-T2] Run the final Pester gate (one `Invoke-PoshQCParallelTest` run through the launcher) and write `<FEATURE>/evidence/qa-gates/final-gate-pester.<timestamp>.md`.
  - Acceptance: zero failures, no new failing test against `gate-pester.*.md`, no repo-wide or per-file coverage drop (renamed files compare by mapped name), line coverage thresholds met.
- [ ] [P4-T3] Run the final pytest gate (one `pytest -n auto` run with coverage, terminal report, and JSON report) and write `<FEATURE>/evidence/qa-gates/final-gate-pytest.<timestamp>.md`.
  - Acceptance: zero failures, no coverage drop against `gate-pytest.*.md`, line at or above 85% and branch at or above 75% read from the JSON report.
- [ ] [P4-T4] Run the final Jest gate (coverage run through its normal parallel workers) and write `<FEATURE>/evidence/qa-gates/final-gate-jest.<timestamp>.md`.
  - Acceptance: zero failures, no coverage drop against `gate-jest.*.md`, every per-file threshold in `extensions/` Jest configuration met.
- [ ] [P4-T5] Verify acceptance criteria and update `spec.md` and `user-story.md` per the `acceptance-criteria-tracking` skill, writing `<FEATURE>/evidence/qa-gates/ac-verification.<timestamp>.md`.
  - Acceptance: each criterion is checked off only against a cited evidence file from this plan. Criteria that depend on CI (guard CI job, full CI on the integration PR, Linux-only and case-sensitive path checks) stay unchecked and are marked pending integration CI (`child_ci: integration_only`).
- [ ] [P4-T6] Run the self-review against the three templates under `.dev/templates/policy_audit/` over the branch diff from the merge base and write `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md`.
  - Acceptance: one PASS, FAIL, or N/A row per checklist item. A FAIL row is fixed and the Phase 4 loop re-run before the file is rewritten as a new file; the plan does not complete with a FAIL row.

## Pre-Mortem

- Review checklists: the review could fail the diff for rewriting finished-work records, `evidence/**`, the epic home, or a hand-edited generated file. P2-T3 asserts each exclusion by a merge-base diff, P2-T2 asserts no generator drift, and P3-T2 shows that only the marker and recorded switch are added.
- Coverage: no production code is added, so changed-line coverage obligations do not arise. A drop could come only from moved or renamed tests; P4-T2 to P4-T4 compare each gate with its `Phase 0 baseline` artifact by mapped file name.
- Mirror parity: `schemas/docs/v1` against the harness copy and the handoff schema against its bundle copy must match byte for byte after the sweep (covered by the contract suites in the P2-T5 union and the final gates). The brief's CI-shape text in all four copies is checked in P2-T4, which edits through the brief's source and the generator only if the harness child did not already rewrite it.
- File size: renamed legacy files need `config/file-size-baseline.json` keys renamed by the tool, or `tests/scripts/ci/FileSizePolicy.RepoGate.Tests.ps1` reads a moved file as new above the hard limit; that suite is in the P2-T5 union and the final Pester gate.
- Test isolation: the three gates are one `Invoke-PoshQCParallelTest` run, one `pytest -n auto` run, and Jest through its normal parallel workers, each re-run only after a fix; no serial, single-process, shuffled, or reversed run is used. Task checks and phase gates run selections only. A leak found by a gate is fixed on both sides, and `Invoke-PoshQCLeakScan` runs in P2-T5.
- CI-only behavior: the guard CI job, `CI Required Gate`, Linux hook suites, Windows and Linux Jest, and case-sensitive path resolution cannot be proven locally; P4-T5 leaves them unchecked as pending integration CI.
- Evidence: every artifact is new and timestamped from the clock at write time, none is rewritten, and none records an absolute path; the feature folder is excluded from the sweep by P2 and D-R6, so evidence cannot be rewritten by the tool.

## Test Plan

- Unit stage selection for the P2-T5 union (cited by current names; the sweep may rename a file, in which case the renamed path is used):
  - Pester: `tests/scripts/ci/FileSizePolicy.RepoGate.Tests.ps1`, `tests/scripts/powershell/PoshQC/PoshQC.ShardWeights.Tests.ps1`, `PoshQC.LeakAllowlist.Tests.ps1` and `PoshQC.LeakScan.Tests.ps1` in the same folder, `tests/scripts/workflows/CiRequiredGateWorkflow.Tests.ps1`, `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`, `tests/scripts/harness/HarnessParityMatrix.RepoGate.Tests.ps1`, `tests/scripts/claude-lib/docs/DocsSchema.Tests.ps1`, `tests/scripts/claude-hooks/test-execution-policy.RepoConfig.Tests.ps1`, `tests/scripts/dev-tools/Enter-DrmCopilotShell.Tests.ps1`.
  - pytest: `tests/scripts/dev_tools/test_orchestration_handoff_schema.py`, `test_quality_tiers_contract.py`, `test_build_discovery_runtime.py`, `test_host_environment_contracts.py`, `test_execution_environment_brief_contracts.py`.
  - Jest (under the extension folder, renamed by the extension child before this child runs): `test/lib/validate/orchestration-handoff-contract.test.ts` and `semantic-mcp-identity.test.ts`.
- Dispositions for P2-T1: each suite above asserts swept constants. It is unchanged by hand and expected to pass on the tool's rewrite, or it is a D-R3 failure recorded in `gate-*.md` and fixed by the owning child, never by this child.
- Integration: pending integration CI. Manual or CLI: tool dry run, tool apply, zero-change run, and guard run.
- Coverage evidence: `evidence/baseline/gate-*.md` (baselines), `evidence/qa-gates/final-gate-*.md` (post-change and per-file comparison).

## Open Questions / Notes

- Decisions recorded in research apply as stated: R1, D-R2, D-R3, D-R4, D-R5, D-R6, D-R7.
