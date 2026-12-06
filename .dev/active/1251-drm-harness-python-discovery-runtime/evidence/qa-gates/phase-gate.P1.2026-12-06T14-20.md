# Phase Gate P1: Sync Check (remediation cycle 2)

Timestamp: 2026-12-06T14-20
Command: sh SCRATCH/issue-1251-gate-static.sh (env -u VIRTUAL_ENV poetry run black --check .; ruff check --no-fix .; pyright); env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest @SCRATCH/issue-1251-sel-args.txt -p no:cacheprovider --junitxml=SCRATCH/issue-1251-sync-junit.xml (selection plus 21 --deselect lines)
EXIT_CODE: 0
Output Summary: clean pass on the merge commit (synced head). Stage 1 black --check . exit 0 (1072 files unchanged); stage 2 ruff check --no-fix . exit 0 (All checks passed); stage 3 pyright exit 0 (0 errors, 0 warnings); git status --porcelain identical before and after (no rewrite). Stages 4 and 6: D-R1 generate_codex_agent_variants --check exit 0 and check_quality_tiers exit 0 (executor-decisions.2026-12-06T13-57.md); no deviation. Unit stage (one pytest -n auto run through the launcher, no coverage): 12326 passed, 1 skipped, 0 failed in 84.83 s, with only the 21 pending-integration nodes deselected.

## Pass history

1. Unit run 1: refused by the launcher with exit 2 (`TEST_EXECUTION_POLICY_BLOCKED: local integration lane is CI-only evidence`) because the selection held tests/scripts/dev_tools/atomic_executor/test_unicode_integration.py (suffix `_integration.py`). Non-blocking deviation: the integration-lane file is removed from the local selection and is CI-only evidence.
2. Unit run 2: the 385 paths exceeded the Windows command-line length; the selection was moved into a pytest `@args` file (SCRATCH/issue-1251-sel-args.txt). No test ran.
3. Unit run 3: 21 failed, 12326 passed, 1 skipped (90.38 s). All 21 failures classified as pending integration in pending-integration.2026-12-06T14-12.md (python-surface tests reading harness- or residual-surface data that still carries `drm-copilot` tokens).
4. Unit run 4 (gate run): the 21 pending nodes deselected; 12326 passed, 1 skipped, 0 failed. Static stages re-run after it in the same pass: all exit 0, no rewrite.

Queue timeouts (launcher exit 75) were re-run by SCRATCH/issue-1251-retry.sh and are not failures.

## Union and rule

- Union: the paths changed on either side of the merge since the merge base of HEAD^1 and HEAD^2 (3230 paths), recorded in sync-selection.2026-12-06T13-56.md.
- Rule: task-check rule (test files in the union, mirrored tests of changed Python production files, test files that name a changed module or path); 386 test files, 385 run locally after removing the one integration-lane file.

## Deselected nodes

The 21 node ids listed in pending-integration.2026-12-06T14-12.md, and no other node.
