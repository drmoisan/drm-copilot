# Task Check: P1-T10

Timestamp: 2026-11-29T04-48
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_single_pass_preflight_contracts.py -q; sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-runtime/test-cadence-wording.Tests.ps1 tests/scripts/claude-runtime/planning-contract-wording.Tests.ps1
EXIT_CODE: 1
Output Summary:
- Changed files (added lines only): .dev/templates/bug/plan.yyyy-MM-ddTHH-mm.md, .dev/templates/feature/plan.yyyy-MM-ddTHH-mm.md, .dev/templates/refactor/plan.yyyy-MM-ddTHH-mm.md, each with one paragraph beginning `**Runtime tier rule:**` as the last paragraph before `## Pre-Mortem` (WT-69 to WT-71, WP-05, DEC-35).
- Order note: the P1-T11 workflow step and pack-manifest edits were written to disk while the P1-T9 Pester selection ran, before these template edits; the two tasks change disjoint files, and P1-T11 is verified and checked off after this task.
- Format, lint, type check: not applicable (Markdown).
- Selection and rule: #1244 member plan row H (test_single_pass_preflight_contracts.py, test-cadence-wording.Tests.ps1, planning-contract-wording.Tests.ps1; the other row H tests use in-memory or mocked template text, and Invoke-ParallelAdmission.Integration.Tests.ps1 runs only in the CI integration lane).
- pytest (exit 1): 11 passed, 1 failed: test_single_pass_preflight_contracts.py::test_plan_templates_carry_premortem_skeleton, whose skeleton assertion holds and whose bundle byte-identity assertion fails until P1-T13 re-copies the three feature-templates copies (derivation-window class).
- Pester (exit 1; 2 workers, shard-1 and shard-2 JUnit files): 280 tests, 279 passed, 1 failed: "Test cadence wording.TCW-BUNDLE-AGENTS-MD is byte-identical to its bundle copy" (TCW-BUNDLE-*, permitted until P1-T13). Every planning-contract wording assertion passed.
