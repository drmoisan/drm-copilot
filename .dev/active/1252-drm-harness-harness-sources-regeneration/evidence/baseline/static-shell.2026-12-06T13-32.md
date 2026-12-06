# Phase 0 Static Baseline: Shell

Timestamp: 2026-12-06T13-24
Command: shfmt -d .github/codex/codex-web-maintenance.sh .github/codex/codex-web-setup.sh ; shellcheck .github/codex/codex-web-maintenance.sh .github/codex/codex-web-setup.sh (run through sh SCRATCH/issue-1252-static.sh p0)
EXIT_CODE: 1
Head: f1fd45a0877b48b035f22f6ef6063551f65e08d6
Output Summary: shfmt diff exit 1 with 2 findings (pre-existing): both files differ from shfmt default output (codex-web-maintenance.sh lacks a final newline; codex-web-setup.sh uses two-space indentation where shfmt emits tabs; 466 changed diff lines in total). ShellCheck exit 0, 0 findings. The two files are outside the discovery roots of scripts/bash/shell_qc_lib.sh (tools, scripts, .claude/lib/bash, .claude/skills, .codex), so CI shell QC does not check them; the shfmt-clean twin .codex/codex-web-setup.sh is in scope.

| Step | Exit code | Findings |
| --- | --- | --- |
| shfmt -d (2 files) | 1 | 2 files with diffs (pre-existing) |
| shellcheck (2 files) | 0 | 0 |

