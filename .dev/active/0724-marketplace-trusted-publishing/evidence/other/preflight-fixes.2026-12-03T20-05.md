# Preflight Fixes (second remediation plan)

Timestamp: 2026-12-03T20-05
Plan: plan.2026-12-03T15-02.md

- Fix 1 ([P1-T1], [P1-T2], [P1-T3], [P1-T5], case counts): the plan stated eleven cases in the edited test file and seven unchanged cases. The file holds seven `It` cases today (counted in the tree); adding the three named cases gives ten. Of those ten, four fail before the workflow fix (the updated case plus the three new ones) and six pass. Task text now reads ten cases, with "minus none" removed, and "other six cases pass". Class: trivial (arithmetic or count correction, no assertion changed).
- Fix 2 ([P1-T1], updated case `publish step runs vsce publish --oidc`): the verb "accepts" was changed to "requires" for the pinned package spec in the run-line pattern, so that the case fails before the workflow fix, as [P1-T2] states. Class: trivial (wording aligned to the plan's own stated fail-before result).

Verified against the tree: `@vscode/vsce` 4.1.1 declares engines node ">= 22" (also 4.1.0), is the registry latest, and the range `^4.1.1` excludes the 4.1.2 prereleases. Plan validator (MCP and Python CLI `plan` subcommand): ok, before and after the fixes.
