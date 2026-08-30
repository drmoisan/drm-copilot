# bash-lane-assertion-newline-edges-divergence (Spec)

- **Issue:** #609
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-08-30T18-35
- **Status:** Draft
- **Version:** 0.1

## Context
The bash lane-assertion `--edges` parser silently discards every token after the first newline, which diverges from the Python authority and is not declared in the feature's own exhaustive divergence list. Follow-up to #599, finding R-1 of `docs/features/active/2026-08-29-remove-remaining-python-invocations-599/remediation-inputs.2026-08-30T17-17.md`.

Environment:
- OS/version: Windows 11 Pro 10.0.26200; bash lane executed under the repository shell toolchain
- Python version: repository Poetry environment (Python authority lane)
- Command/flags used: `--edges` with a value containing an embedded newline, against both the bash and Python lane-assertion entry points
- Data source or fixture: `tests/fixtures/parallel_manifest_payload/parallel.md`

Impact / Severity:
- [ ] Blocker
- [x] High
- [ ] Medium
- [ ] Low

Severity Major. This does not block merge of `feature/remove-remaining-python-invocations-599-r2` on its own: the defect is in documentation completeness and test coverage, not in a shipped capability, and the diagnostic is advisory-only. None of the 33 acceptance criteria on that branch fail.

Bounding context (do not over-scope):

- The diagnostic is advisory-only, always exits 0, feeds nothing, and never influences scheduling.
- Both documented invocation forms — `parallel-plan/SKILL.md:321` and `parallel-planner.md:189` — pass single-line, space-separated strings.
- Pre-existing precedent: `.claude/lib/bash/compute-cohorts.sh` with `--keys "101 202 303" --edges 101:202\n202:303'` yields `[[101,303],[202]]`, not a valid partition.
- This feature does not introduce a regression.


## Repro & Evidence
Steps to Reproduce:
1. Run the bash lane against `tests/fixtures/parallel_manifest_payload/parallel.md` with `--edges 999:998\n101:202'`.
2. Run the Python authority (`scripts/dev_tools/parallel_lane_assertion.py`) against the same manifest with the same `--edges` value.
3. Compare the reported derived conflict component counts.

Expected:
Both lanes tokenize the `--edges` value identically, or the difference is declared as a numbered divergence class in `spec.md` and pinned by a test. `spec.md:328-366` presents the divergence set as exhaustive, and `spec.md:484-485` states that without such a declaration a deliberate behavior difference "would be indistinguishable from a porting defect."

Actual:
The two lanes disagree, and the difference is undeclared and untested:

```
--edges 999:998\n101:202'
  bash   -> Lane assertion: 2 derived conflict component(s); 0 disagreement(s).
  python -> Lane assertion: 1 derived conflict component(s); 0 disagreement(s).
```

The class-3 whitespace justification at `spec.md:352-358` is factually incomplete: it holds for space and tab, not for newline. Neither parity lane nor the unit suite covers the newline input in any direction.

Logs / Screenshots:
- [x] Attached minimal logs or screenshot
- Snippet: see the two-lane reproduction output under **Actual Behavior**.


## Scope & Non-Goals
- In scope:
- Out of scope / non-goals:
- Explicitly excluded systems, integrations, or datasets:

## Root Cause Analysis
Location: `.claude/lib/bash/parallel-lane-assertion.sh:86` and its byte-identical mirror at `extensions/drm-copilot/resources/claude-customizations/.claude/lib/bash/parallel-lane-assertion.sh:86`.

```bash
read -ra tokens <<<"$text"
```

`read` consumes exactly one line, so every `--edges` token after the first newline is silently discarded. The Python authority uses `str.split()` (`scripts/dev_tools/parallel_lane_assertion.py:425`), which treats `\n` as an ordinary whitespace separator.

Cross-references: policy-audit PA-1, code-review CR-1, and the feature-audit "Gap Against the Feature's Own Claim", all at timestamp `2026-08-30T17-17` under `docs/features/active/2026-08-29-remove-remaining-python-invocations-599/`.


## Proposed Fix

### Design summary (what changes where):

### Boundaries and invariants to preserve:

### Dependencies or blocked work:

### Implementation strategy (what changes, not sequencing):
	
#### Files/modules to change:

#### Functions/classes/CLI commands impacted:

#### Data flow and validation changes:

#### Error handling and logging updates:

#### Rollback/feature-flag considerations (if applicable):

### Technical specifications (interfaces/contracts):

#### Inputs/outputs and formats:

#### Required configuration keys and defaults:

#### Backward-compatibility expectations:

#### Performance constraints (latency/throughput/memory):

## Assumptions, Constraints, Dependencies
- Assumptions (environment, data, access):
- Constraints (budget, performance, compatibility):
- External dependencies (services, libraries, releases):

## Data / API / Config Impact
- User-facing or API changes:
- Data or migration considerations:
- Logging/telemetry updates (if any):
- Compatibility notes (CLI flags, config schemas, versioning):

## Test Strategy
Seeded from issue:

**Option A (recommended) — declare and pin it.** A documentation and test change only; it leaves the port consistent with its siblings and matches how this feature already handles its other known divergences.

- [x] Unit coverage areas
  1. Add a `Divergence class 6 (new) — newline inside the --edges value` entry to the `### Declared divergences from the Python reference` section of `spec.md`.
  2. Correct the class-3 whitespace paragraph at `spec.md:352-358` to scope its "cannot observe" claim to space and tab, and cross-reference class 6.
  3. Mirror the declaration into the header comment of `tests/shell/parallel_lane_assertion_parity.bats` and `tests/scripts/dev_tools/test_parallel_lane_assertion_bash_parity.py`, which `spec.md:330-331` requires of every lane reading the shared corpus.
  4. Add a bash-only unit case in `tests/shell/parallel_lane_assertion.bats` in the same shape as the existing class-3 case at `:395-429`, including a control assertion, pinning that a newline-separated `--edges` value drops trailing tokens.
  5. Confirm the input appears in no file under `tests/fixtures/parallel_lane_assertion/`.

**Option B — close the divergence.**

- [ ] Integration scenario to retest
  1. Change `pla_parse_edges` to split on all whitespace, for example by iterating lines of the here-string and appending each line's tokens.
  2. Add a convergence fixture to `tests/fixtures/parallel_lane_assertion/` whose `edges` value carries a newline and whose `expected_stdout` is identical to the single-line equivalent.
  3. Consider whether `.claude/lib/bash/compute-cohorts.sh` should change likewise. If left alone, the two entry points disagree on tokenizing — a new consistency cost that must be recorded.

- [x] Manual verification notes — mandatory follow-through for either option:
  - If `.claude/lib/bash/parallel-lane-assertion.sh` is edited, re-copy it byte-identically to the bundle mirror. The repository-to-bundle copy has no automation; the only guards are `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py::test_bundled_claude_payload_contains_all_repo_runtime_contracts` and the `cmp -s` case in `tests/shell/parallel_bash_manifest_membership.bats:56-71`.
  - Restart the shell toolchain from stage 1 per `.claude/rules/shell.md`: `shell-qc.sh format` -> `shell-qc.sh check` -> `shell-qc.sh test --coverage`.
  - Re-record the coverage gate under `<FEATURE>/evidence/qa-gates/` at a new timestamp. Do not write evidence under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`.
  - If `spec.md` gains a class 6, no acceptance criterion changes. Do not add a phantom acceptance criterion.

**Scope boundary.** Remediation is confined to R-1. Do not re-open closed acceptance criteria, do not alter `scripts/dev_tools/parallel_lane_assertion.py` (it remains the repository authority and is an explicit non-goal), and do not touch the declared non-goals: `.claude/rules/parallel-orchestration.md`, `.claude/skills/parallel-remove/SKILL.md`, or the drift-detection invocation at `.claude/skills/parallel-orchestrate/SKILL.md:817`.

**Out of scope** (optional findings from the same remediation inputs, recorded for context, not required here): R-2 `pc_enforce_c_locale` runs at source time in `.claude/lib/bash/report-lane-assertion.sh:37`; R-3 the file-wide `SC2034` suppression at `.claude/lib/bash/parallel-lane-assertion.sh:26-30` could be narrowed to per-declaration; R-4 (informational) quadratic membership scans in `pla_count_distinct` (`:280-295`) and the `pc_contains_word` guards in `pla_derive_components` (`:227-230`), immaterial at documented scale with no action recommended.

- Regression tests to add or update:
- Unit tests (pytest) for the fixed behavior and boundaries:
- Edge cases and negative scenarios (invalid inputs, missing data, boundary values):
- Error handling and logging verification:
- Coverage impact and targets for changed lines/modules:
- Toolchain commands to run (format → lint → type-check → test):
- Manual validation steps (if required):


## Acceptance Criteria
- [ ] Repro steps now produce the expected behavior in all documented environments.
- [ ] Regression test(s) added and passing (list file path and test name).
- [ ] Edge cases and invalid inputs are handled with correct errors or fallbacks.
- [ ] No unintended behavior changes outside the defined scope.
- [ ] Required logs/telemetry updated and validated (if applicable).
- [ ] Performance constraints met or explicitly waived with rationale.
- [ ] Full toolchain pass completed (format → lint → type-check → test).
- [ ] Docs/config references updated to match the new behavior.

## Risks & Mitigations
- Technical or operational risks:
- Mitigations and rollbacks:

## Rollout & Follow-up
- Release/rollout steps:
- Post-fix monitoring or clean-up tasks:
- Links: issue, PRs, related docs
