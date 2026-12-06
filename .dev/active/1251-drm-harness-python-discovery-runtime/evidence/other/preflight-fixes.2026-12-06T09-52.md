# Preflight Fixes - Remediation Cycle 1 (Issue #1251)

Timestamp: 2026-12-06T09-52
Plan: .dev/active/1251-drm-harness-python-discovery-runtime/remediation-plan.2026-12-06T09-40.md
Mode: proportionate remediation (combined preflight and execution)
Validators: installed MCP plan validator ok; branch-current Python CLI `plan` subcommand exit 0 (before and after the fixes).

## Fixes

1. [P0-T2] literal-formatting (unsatisfiable wording, meaning kept): the acceptance required `git status --porcelain` to be empty before and after, but the task itself writes three untracked evidence files, so the porcelain output cannot be empty afterwards. Changed to: porcelain before and after differs only by the three new untracked evidence files. The asserted property (no tracked file changes) is unchanged.
2. [P1-T5] literal-formatting (diff anchor, meaning kept): the acceptance measured the one-line change with `git diff -U0 <merge base> -- <FEATURE>/spec.md`, but `spec.md` already differs from the merge base on 12 lines, so that diff cannot show one changed line. Changed the measure to `git diff -U0 HEAD -- <FEATURE>/spec.md` run before the task commit (exactly one removed and one added line). The asserted property (only the S5 checkbox line changes) is unchanged.

## Design Check (no artifact beyond this note)

Remediation inputs F2 rules and their implementing task and failing check:
- Restore lock to merge-base content: P1-T1; `git diff --quiet <merge base> -- poetry.lock`.
- Regenerate with Poetry 2.3.2, no `--regenerate`, no hand edit: P1-T2; version and exit check in the P1-T2 evidence.
- Diff limited to name, `python-versions`, content-hash lines: P1-T3; line-prefix check of `git diff -U0`.
- `poetry check --lock` with 2.5.1 exits 0, install and `dev.discovery.init --help` exit 0: P1-T4 and P2-T1 stage 6.
- Stop rule on failure: Conventions stop rule, P1-T2 and P1-T3.
- Check off spec S5 with evidence path: P1-T5; `git grep` single-match check.
No gap found.
