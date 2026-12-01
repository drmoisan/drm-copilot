# docs-init-pyproject-blank-lines (Issue #1262)

- Date captured: 2026-11-30
- Author: Dan Moisan
- Status: Promoted -> .dev/active/1262-docs-init-pyproject-blank-lines/ (Issue #1262)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #1262
- Issue URL: https://github.com/drmoisan/drm-copilot/issues/1262
- Last Updated: 2026-11-30
- Work Mode: full-bug

## Summary

`docs-init` fails with `DOCS_CLI_RUNTIME` in any repository whose `src/` directory lists no files and whose root `pyproject.toml` contains a blank line. `Get-DocsProfileTomlKeyValue` in `.claude/lib/docs/DocsProfileSourceRoot.psm1` declares `$Line` as a mandatory `[string[]]` without `[AllowEmptyString()]`, so each blank source line fails parameter binding. `docs-init` is the first step of `documentation-workflow`, so the workflow cannot start in an affected repository.

## Environment

- OS/version: Windows 11, PowerShell 7.6.10
- Python version: not applicable (PowerShell defect)
- Command/flags used: `pwsh -NoProfile -File .claude/lib/docs/Invoke-DocsCommand.ps1 -Command init -RepositoryId <repository-id> -Profile docs/documentation-estate/docs-profile.json`
- Data source or fixture: destination repository with harness payload version 2.0.1, no files under `src/`, a root `pyproject.toml` with blank lines, and no documentation profile yet.

## Steps to Reproduce

1. In a repository with no files under `src/` and a root `pyproject.toml` that contains blank lines, with no documentation profile, push down harness payload 2.0.1.
2. Run the init dry run command above.
3. Observe exit code 3.

## Expected Behavior

`init` previews the planned files and selects the package directory named by `pyproject.toml` as the source root.

## Actual Behavior

Exit code 3; no files are written.

```text
error DOCS_CLI_RUNTIME: The command failed: Cannot bind argument to parameter 'Line' because it is an empty string.
init: exit=3 errors=1 warnings=0 infos=0
Invoke-DocsCommand.ps1: exit 3 (DOCS_CLI_RUNTIME)
```

## Logs / Screenshots

- [x] Attached minimal logs or screenshot
- Snippet:

```text
Get-DocsProfilePyprojectPackage   DocsProfileSourceRoot.psm1: line 102
Get-DocsProfileSourceRootDefault  DocsProfileSourceRoot.psm1: line 132
Invoke-DocsInitCommand            DocsProfileCommands.psm1: line 184
Invoke-DocsCommandCli             Invoke-DocsCommand.ps1: line 614
```

## Impact / Severity

- [x] Blocker
- [ ] High
- [ ] Medium
- [ ] Low

Owner priority 2026-11-30: highest-priority fix; all other orchestrations are paused until it merges.

## Suspected Cause / Notes

- Line 68 of `.claude/lib/docs/DocsProfileSourceRoot.psm1`: `[Parameter(Mandatory = $true)] [AllowEmptyCollection()] [string[]] $Line,` lacks `[AllowEmptyString()]`. The lines produced by `ConvertTo-DocsSourceLine` include an empty string for every blank line.
- Introduced by #1173 (source-root detection fallback to `pyproject.toml`); present in release v2.0.1; unchanged on main at `638a6e79b`.
- `tests/scripts/claude-lib/docs/DocsProfileSourceRoot.Tests.ps1` has no case with a blank line in the pyproject text, so the path was never exercised.
- The bundle copy `extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsProfileSourceRoot.psm1` carries the same defect.
- Defect-class scan of `.claude/lib/**/*.ps*1` for mandatory `[string[]]` line or text parameters without `[AllowEmptyString()]` found one other declaration: `Test-DocsScannerPunct -Text` in `.claude/lib/docs/DocsScannerCommon.psm1` (punctuator texts, probably never empty; assess and decide).

## Proposed Fix / Validation Ideas

- [ ] Add `[AllowEmptyString()]` to `$Line` in `Get-DocsProfileTomlKeyValue`, in the source module and the bundle copy (byte-identical).
- [ ] Pester: `Get-DocsProfileSourceRootDefault` with pyproject text containing blank lines (and CRLF line endings), an empty `src/`, and an existing package directory returns the package directory; cover both `tool.poetry.packages` include and `project.name` forms.
- [ ] Pester: an end-to-end `init` dry run through `Invoke-DocsCommand.ps1` on that fixture context exits 0.
- [ ] Assess the defect class in the other docs modules and fix any instance where an empty string can reach a mandatory string parameter.

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
