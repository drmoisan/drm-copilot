# Task Check [P3-T1] (issue #1245)

Timestamp: 2026-11-29T05-07
Changed files:
- .claude/skills/epic-progress-report/SKILL.md (frontmatter description; intro sentence; `-Mode` row of `## Inputs`; `## Report Formats` stamp and Next lines, variants, push-text bullet, ET heading and elapsed line, next-steps table and its contents bullet, the Eastern-time sentence; `Example (fictional):` block removed; `## Calculation Rules` next-step and title rules; `## Scheduling Prompts` push note; `## Decisions` D and E bullets joined, `Issue #1245 decisions` with F1 to F16). 496 physical lines.
- tests/scripts/claude-skills/epic-progress-report/EpicProgressReport.SkillContract.Tests.ps1 (the five updated contract tests the task names).
Selection: tests/scripts/claude-skills/epic-progress-report through the launcher `pester` suite, and tests/scripts/dev_tools/test_epic_skill_script_citations_shipped.py through the launcher `pytest` suite (plan Conventions).

## Format and analyzer (changed PowerShell file)

Command: Invoke-Formatter (check mode) and Invoke-ScriptAnalyzer with scripts/powershell/PoshQC/settings/pssa.settings.psd1 (SCRATCH/issue-1245-check-files.ps1)
EXIT_CODE: 0
Output Summary: FORMAT_DIFF_COUNT: 0; ANALYZER_TOTAL: 0. SKILL.md is Markdown (no formatter in scope).

## Pester selection

Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-skills/epic-progress-report
EXIT_CODE: 1
Output Summary: 504 passed, 1 failed (shard logs). The only failure is EF-1, `mirrors every skill-folder file byte-identically in the bundle`, `[expect-fail]` until [P3-T2], message "Expected strings to be the same, because .claude/skills/epic-progress-report/SKILL.md must be byte-identical in the bundle, but they were different." (hash mismatch of a changed source file). `lists every skill-folder file exactly once in core.json`, `stays under 500 lines`, `describes a five-line TL;DR every 20 minutes (issue #1153, AC-45)`, `states the report format fragments`, `states the calculation rule values`, `states the push-notification text rule, local cron time and jitter`, `states the step model, default durations and decisions`, and the unaffected contract tests pass.

## pytest contract file

Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_epic_skill_script_citations_shipped.py
EXIT_CODE: 0
Output Summary: 8 passed (24 workers).

Result: green in the EF-1 form; this is the last task check that accepts EF-1.
