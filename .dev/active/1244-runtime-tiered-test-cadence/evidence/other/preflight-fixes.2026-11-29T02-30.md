# Preflight Fixes

Timestamp: 2026-11-29T02-30
Plan: .dev/active/1244-runtime-tiered-test-cadence/plan.2026-11-28T20-37.md
Directive: PREFLIGHT VALIDATION ONLY (round two, confirming preflight of the combined plan #1244, #1246, #1247)
Validators: installed MCP `validate_orchestration_artifacts` (plan) ok; branch Python CLI `scripts/dev_tools/validate_orchestration_artifacts.py plan` exit 0. Both were run before and after the fix.

## Fixes (trivial, task text only; no task added, removed, or reordered)

1. P11-T9 | literal-formatting (observation source) | Checks (a3) and (a4) read the status codes `A` and `M` from the merge-base diff, but the task's command list named only `git diff --name-only` and `git diff --numstat`, neither of which prints a status code. Added `git diff --name-status $(git merge-base origin/main HEAD)` to the command list as the source of those codes. The asserted conditions are unchanged.

## Round-one defect resolution

The round-one substantive defect (member acceptance criteria rescoped in plan text only) is resolved: decisions CS-1 to CS-5 are recorded in `## Combined Scope` of the #1244 spec, CS-6 in `## Combined Scope` of the #1246 spec, and a scope note (CS-5) in the #1244 user story. CD-4, CD-5, P11-T9, P11-T11, the traceability table, and the Pre-Mortem cite them. Each P11-T9 check, (a1) to (a4) and (c), evaluates its criterion over a named file set that matches its decision and can fail.
