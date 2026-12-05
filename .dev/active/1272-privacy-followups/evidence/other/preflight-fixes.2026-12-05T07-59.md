# Preflight Fixes: remediation plan R2 (design cycle 2), confirming pass

Timestamp: 2026-12-05T07-59
Plan: remediation-plan.2026-12-05T07-21.md
Command: single-pass preflight review of the entire plan against the tree; plan validation through the installed MCP validator and the branch-current Python CLI (plan subcommand)
EXIT_CODE: 0
Output Summary:
- Both validators passed the plan before and after the fix below (15 canonical tasks, 87 physical lines, seven Pre-Mortem labels present).
- One trivial defect was fixed in task text only; no task was added, removed, or reordered.
- No substantive defect remained after the revision resolving D-A to D-D.

## Fixes

1. [P1-T2] Literal-formatting defect. The sentence "both assertions fail before the fix because the sources still use `\s`" covered the empty-flags assertions as well, but every shipped `flags` value in `config/push-down-privacy-patterns.json` and the guard constants is already empty, so those assertions pass before the fix. Reworded to state that the class assertions fail before the fix and the empty-flags assertions already hold. The acceptance of the task (which lists only the class assertions as failing in both suites) is unchanged.

## Verification Performed During Preflight (no task executed)

- The trim set holds 26 entries in both `PRIVACY_TRIM_CODE_POINTS` and `$script:PrivacyTrimCodePoint`, as P1-T2 asserts.
- Test names cited by P1-T2, P1-T4, P1-T6, P1-T7, and P1-T8 exist at HEAD in the named suites; `privacy pattern constants` is a Jest case and `declares PD1 to PD4 as regex patterns with a source and flags` is a Pester case, matching the per-suite wording of P1-T2.
- Task ordering holds: the B-witness vectors and the Pester case are added in P1-T2 from the P1-T1 record, pass on the local runtimes by the definition of B, and the data file imported by `push-down-privacy-nfc-skip.ts` appears only at P1-T6, after P1-T5 generates it.
- The citation `[P3-T6]` of `plan.2026-12-04T06-32.md` exists.
