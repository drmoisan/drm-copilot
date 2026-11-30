# docs-init-pyproject-blank-lines (Spec)

- **Issue:** #1262
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-11-30T07-54
- **Status:** Draft
- **Version:** 0.1

## Context
`docs-init` fails with `DOCS_CLI_RUNTIME` in any repository whose `src/` directory lists no files and whose root `pyproject.toml` contains a blank line. `Get-DocsProfileTomlKeyValue` in `.claude/lib/docs/DocsProfileSourceRoot.psm1` declares `$Line` as a mandatory `[string[]]` without `[AllowEmptyString()]`, so each blank source line fails parameter binding. `docs-init` is the first step of `documentation-workflow`, so the workflow cannot start in an affected repository.

Environment:
- OS/version: Windows 11, PowerShell 7.6.10
- Python version: not applicable (PowerShell defect)
- Command/flags used: `pwsh -NoProfile -File .claude/lib/docs/Invoke-DocsCommand.ps1 -Command init -RepositoryId <repository-id> -Profile docs/documentation-estate/docs-profile.json`
- Data source or fixture: destination repository with harness payload version 2.0.1, no files under `src/`, a root `pyproject.toml` with blank lines, and no documentation profile yet.

Impact / Severity:
- [x] Blocker
- [ ] High
- [ ] Medium
- [ ] Low

Owner priority 2026-11-30: highest-priority fix; all other orchestrations are paused until it merges.


## Repro & Evidence
Steps to Reproduce:
1. In a repository with no files under `src/` and a root `pyproject.toml` that contains blank lines, with no documentation profile, push down harness payload 2.0.1.
2. Run the init dry run command above.
3. Observe exit code 3.

Expected:
`init` previews the planned files and selects the package directory named by `pyproject.toml` as the source root.

Actual:
Exit code 3; no files are written.

```text
error DOCS_CLI_RUNTIME: The command failed: Cannot bind argument to parameter 'Line' because it is an empty string.
init: exit=3 errors=1 warnings=0 infos=0
Invoke-DocsCommand.ps1: exit 3 (DOCS_CLI_RUNTIME)
```

Logs / Screenshots:
- [x] Attached minimal logs or screenshot
- Snippet:

```text
Get-DocsProfilePyprojectPackage   DocsProfileSourceRoot.psm1: line 102
Get-DocsProfileSourceRootDefault  DocsProfileSourceRoot.psm1: line 132
Invoke-DocsInitCommand            DocsProfileCommands.psm1: line 184
Invoke-DocsCommandCli             Invoke-DocsCommand.ps1: line 614
```


## Scope & Non-Goals
- In scope:
- Out of scope / non-goals:
- Explicitly excluded systems, integrations, or datasets:

## Root Cause Analysis
- Line 68 of `.claude/lib/docs/DocsProfileSourceRoot.psm1`: `[Parameter(Mandatory = $true)] [AllowEmptyCollection()] [string[]] $Line,` lacks `[AllowEmptyString()]`. The lines produced by `ConvertTo-DocsSourceLine` include an empty string for every blank line.
- Introduced by #1173 (source-root detection fallback to `pyproject.toml`); present in release v2.0.1; unchanged on main at `638a6e79b`.
- `tests/scripts/claude-lib/docs/DocsProfileSourceRoot.Tests.ps1` has no case with a blank line in the pyproject text, so the path was never exercised.
- The bundle copy `extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsProfileSourceRoot.psm1` carries the same defect.
- Defect-class scan of `.claude/lib/**/*.ps*1` for mandatory `[string[]]` line or text parameters without `[AllowEmptyString()]` found one other declaration: `Test-DocsScannerPunct -Text` in `.claude/lib/docs/DocsScannerCommon.psm1` (punctuator texts, probably never empty; assess and decide).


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

- [ ] Add `[AllowEmptyString()]` to `$Line` in `Get-DocsProfileTomlKeyValue`, in the source module and the bundle copy (byte-identical).
- [ ] Pester: `Get-DocsProfileSourceRootDefault` with pyproject text containing blank lines (and CRLF line endings), an empty `src/`, and an existing package directory returns the package directory; cover both `tool.poetry.packages` include and `project.name` forms.
- [ ] Pester: an end-to-end `init` dry run through `Invoke-DocsCommand.ps1` on that fixture context exits 0.
- [ ] Assess the defect class in the other docs modules and fix any instance where an empty string can reach a mandatory string parameter.

- Regression tests to add or update:
- Unit tests (pytest) for the fixed behavior and boundaries:
- Edge cases and negative scenarios (invalid inputs, missing data, boundary values):
- Error handling and logging verification:
- Coverage impact and targets for changed lines/modules:
- Toolchain commands to run (format → lint → type-check → test):
- Manual validation steps (if required):


## Acceptance Criteria
- [x] Repro steps now produce the expected behavior in all documented environments.
- [x] Regression test(s) added and passing (list file path and test name). Files: tests/scripts/claude-lib/docs/DocsProfileSourceRoot.Tests.ps1 (Describe "Get-DocsProfileSourceRootDefault blank pyproject lines": four "selects the <Name> package directory for <Eol> text with blank lines" cases, "does not throw on a blank pyproject line (issue 1262)", "retains src when src lists a file and pyproject text has blank lines"); DocsProfileCommands.Tests.ps1 ("previews planned writes and exits 0 when pyproject.toml has blank lines and src lists no file (issue 1262)"); Invoke-DocsCommand.Tests.ps1 ("exits 0 for init on a pyproject.toml with blank lines and no src file (issue 1262)").
- [x] Edge cases and invalid inputs are handled with correct errors or fallbacks.
- [x] No unintended behavior changes outside the defined scope.
- [ ] Required logs/telemetry updated and validated (if applicable). N/A: the change is a parameter attribute and updates no log or telemetry.
- [ ] Performance constraints met or explicitly waived with rationale. N/A: the change is a parameter attribute and touches no performance path.
- [x] Full toolchain pass completed (format → lint → type-check → test).
- [ ] Docs/config references updated to match the new behavior. N/A: no document or configuration reference describes the changed parameter binding.

## Risks & Mitigations
- Technical or operational risks:
- Mitigations and rollbacks:

## Rollout & Follow-up
- Release/rollout steps:
- Post-fix monitoring or clean-up tasks:
- Links: issue, PRs, related docs
