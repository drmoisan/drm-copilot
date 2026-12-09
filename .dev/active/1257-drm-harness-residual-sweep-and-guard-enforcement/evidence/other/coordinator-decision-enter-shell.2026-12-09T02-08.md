# Coordinator Decision: Enter-DrmHarnessShell.ps1 defaults (CR-2)

Timestamp: 2026-12-09T02-08
Source: coordinator delegation for the resumed run of cycle 1, made under the standing autonomous-mode instruction. It is task direction, not a new owner directive.

Decision: take option 1 of `evidence/qa-gates/remediation-gate.2026-12-07T17-14.md`. This supersedes the P1-T4 sentence of `remediation-plan.2026-12-06T22-05.md` that `scripts/dev-tools/Enter-DrmHarnessShell.ps1` stays unchanged.

Change:
- The defaults of RepoRootPath and VirtualEnvironmentPath are resolved in the script body when the parameter is not bound, tested with `$PSBoundParameters.ContainsKey`.
- A supplied value is forwarded unchanged, including an explicitly supplied empty string.
- The VirtualEnvironmentPath default is derived from the script location, never from a supplied RepoRootPath, as before.
- Parameter names, types, and order are unchanged.

Not changed: coverage settings, coverage exclusions, and thresholds.
