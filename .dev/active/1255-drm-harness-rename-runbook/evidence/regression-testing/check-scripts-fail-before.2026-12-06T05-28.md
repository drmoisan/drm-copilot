# Check Scripts Fail Before Authoring (P0-T3, expect-fail)

Timestamp: 2026-12-06T05-28
Command: sh SCRATCH/issue-1255-check-<name>.sh docs/drm-harness-rename-runbook.md (name = structure, facts, hostpath, tone), run before the runbook exists
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: Each of the four scripts printed `FAIL: runbook missing` and exited 1 against the absent runbook. This is the named expected failure.

| Script | Exit code |
|---|---|
| issue-1255-check-structure.sh | 1 |
| issue-1255-check-facts.sh | 1 |
| issue-1255-check-hostpath.sh | 1 |
| issue-1255-check-tone.sh | 1 |
