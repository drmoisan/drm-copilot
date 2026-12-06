# Preflight Fixes

Timestamp: 2026-12-05T03-23
Plan: .dev/active/1273-agent-memory-commit-points/plan.2026-12-04T07-33.md
Round: final preflight (decision D-12) after the planner revision of P3-T3 and P7-T6
Signal: PREFLIGHT: ALL CLEAR

## Verification of the two returned defects

- P3-T3: the task now adds the `$script:ValidatorRows` entry for `.claude/hooks/validate-agent-memory-committed.ps1` to `tests/scripts/claude-hooks/subagentstop-uncaught-error.Tests.ps1` and states the throw-path behavior (envelope dot-source alone in its `try` body for U2; the validation from `Read-SubagentStopEnvelope` onward inside a `try` whose `catch` calls `Exit-SubagentStopBlock` with the `validate-agent-memory-committed:` prefix and the error's first line for U1). Checked against the U1 and U2 test bodies in the current tree. Resolved.
- P7-T6: the porcelain row now requires that the listing names only paths in the plan's file set and under the feature folder, with no requirement of an empty listing after a commit that no task makes. Resolved.

## Fix 1

- Location: [P3-T1]
- Defect class: hidden discovery pin not cited (validator-blind; existing test unchanged)
- Change: the task now names `tests/scripts/claude-lib/ClaudeLibModuleConvention.Tests.ps1` as an existing test with disposition "unchanged", states the module convention it asserts for every disk-discovered `.claude/lib/**/*.psm1` file (the `Set-StrictMode -Version Latest` line followed by the module-scope `$ErrorActionPreference = 'Stop'` line, the token `imports its siblings with -ErrorAction Stop` in the leading help block, and `-ErrorAction Stop` on column-0 `Import-Module` lines), and adds the suite to the task's acceptance list.
- Reason: the suite discovers modules from disk, so the task-check selection rule (tests that import or name the changed file) would not select it, and a module written without the convention would first fail in the final Pester gate. The task outcome and its other acceptance conditions are unchanged.
