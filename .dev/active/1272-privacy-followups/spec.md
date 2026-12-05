# privacy-followups (Spec)

- **Issue:** #1272
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-04T06-32
- **Status:** Draft
- **Version:** 0.1

## Context
Three follow-ups left by #1270 (PR #1271): tracked debug and test-output files that hold home-directory paths, a test comment that misstates what the repository privacy gate scans, and a difference between the TypeScript and PowerShell privacy guards in how they compare the git user name.

Environment:
- OS/version: any.
- Python version: not applicable.
- Command/flags used: `scripts/ci/PushDownPrivacyScan.psm1`, `extensions/drm-copilot/src/lib/push-down/push-down-privacy-guard.ts`.
- Data source or fixture: the repository tree at main `19da8dc70`.

Impact / Severity:
- [ ] Blocker
- [ ] High
- [x] Medium
- [ ] Low


## Repro & Evidence
Steps to Reproduce:
1. `git ls-files testResults.xml virtual/` lists 17 tracked files: a root Pester NUnit output and 16 files under `virtual/` (`apply-artifacts-debug/`, `debug-artifacts/`, `debug-artifacts-2/`, `debug-artifacts-3/`).
2. Read the header comment of `tests/scripts/ci/PushDownPrivacy.RepoGate.Tests.ps1` and compare it with `Get-PushDownPrivacyFileList` in `scripts/ci/PushDownPrivacyScan.psm1`.
3. Compare the git-user-name match in the two guards.

Expected:
1. No tracked file holds an absolute home-directory path; generated debug and test-output files are not tracked and are ignored.
2. The test comment describes the file set the gate actually scans.
3. Both guards report the same PD5 (git user name) result for the same text and name, including non-ASCII names.

Actual:
1. `testResults.xml` and the `virtual/` debug outputs are tracked and contain home-directory paths. No production file, test, script, or config references them; only historical `.dev/` records mention them, and those records are append-only evidence that must not be edited.
2. The comment says the gate "reads tracked files only", while the gate enumerates every file on disk under the payload roots.
3. The TypeScript guard trims and lower-cases with `toLowerCase()` and uses `includes`; the PowerShell guard trims and uses `IndexOf(..., OrdinalIgnoreCase)`. Case folding and possibly trimming differ for some non-ASCII characters, so the guards can disagree.

Logs / Screenshots:
- [ ] Attached minimal logs or screenshot
- Snippet: not attached.


## Scope & Non-Goals
- In scope:
- Out of scope / non-goals:
- Explicitly excluded systems, integrations, or datasets:

## Root Cause Analysis
- Item 1: remove the 17 files from the tree with `git rm` and add `.gitignore` entries so they are not re-added (`/testResults.xml`, `/virtual/`). Check first that no tool writes there by design; if one does, keep the ignore entry and leave the tool. Git history still contains the old blobs; rewriting history is out of scope.
- Item 2: correct the comment, or make the gate scan tracked files only if that is the intended contract; choose the option that matches the CI design recorded in `.dev/active/1270-push-down-privacy-leaks/`.
- Item 3: define one normalization (for example Unicode NFC plus invariant case folding, with the same trim set) in both guards, add the rule to `config/push-down-privacy-patterns.json` or the shared vector corpus, and add synthetic non-ASCII vectors that both test suites run.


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

- [x] Unit coverage areas: shared vector corpus cases with non-ASCII synthetic names, run by both Jest and Pester.
- [x] Integration scenario to retest: the repository privacy gate passes on the tree after the files are removed.
- [ ] Manual verification notes

- Regression tests to add or update:
- Unit tests (pytest) for the fixed behavior and boundaries:
- Edge cases and negative scenarios (invalid inputs, missing data, boundary values):
- Error handling and logging verification:
- Coverage impact and targets for changed lines/modules:
- Toolchain commands to run (format → lint → type-check → test):
- Manual validation steps (if required):


## Acceptance Criteria
- [x] Repro steps now produce the expected behavior in all documented environments.
- [x] Regression test(s) added and passing (list file path and test name).
- [x] Edge cases and invalid inputs are handled with correct errors or fallbacks.
- [x] No unintended behavior changes outside the defined scope.
- [x] Required logs/telemetry updated and validated (if applicable).
- [x] Performance constraints met or explicitly waived with rationale.
- [x] Full toolchain pass completed (format → lint → type-check → test).
- [x] Docs/config references updated to match the new behavior.

## Risks & Mitigations
- Technical or operational risks:
- Mitigations and rollbacks:

## Rollout & Follow-up
- Release/rollout steps:
- Post-fix monitoring or clean-up tasks:
- Links: issue, PRs, related docs
