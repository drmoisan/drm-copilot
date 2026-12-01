# Preflight Fixes

Timestamp: 2026-11-29T02-10
Plan: .dev/active/1244-runtime-tiered-test-cadence/plan.2026-11-28T20-37.md
Directive: PREFLIGHT VALIDATION ONLY (combined plan #1244, #1246, #1247)
Validators: installed MCP `validate_orchestration_artifacts` (plan) ok; branch Python CLI `scripts/dev_tools/validate_orchestration_artifacts.py plan` exit 0. Both were run before and after the fixes.

## Fixes (trivial, task text only; no task added, removed, or reordered)

1. P1-T9 | unsatisfiable-literal acceptance vs Standing Constraints | The acceptance "those tests pass" covered `test-cadence-wording.Tests.ps1` (`TCW-BUNDLE-*`) and the push-down resource contract tests. Those tests are in the derivation window that `## Standing Constraints` permits to fail until P1-T13, because the P1-T6 to P1-T8 bundle copies are written by P1-T13. Added the exception: the derivation-window failures are named in the task check, and the P1-T14 gate requires them to pass. The asserted end state is unchanged.
2. P3-T2 | ambiguous manifest literal | "list the two runtime paths after the ... entry of" both `core.json` files now names `.claude/hooks/enforce-epic-merge-gate-direct.ps1` after `.claude/hooks/enforce-epic-merge-gate-release.ps1` in the Claude manifest and `.codex/hooks/enforce-epic-merge-gate-direct.ps1` after `.codex/hooks/enforce-epic-merge-gate-release.ps1` in the Codex manifest. Each manifest lists only its own runtime tree; the anchor entries were confirmed in both files.
3. P8-T3 | task text vs Pre-Mortem `CI-only behavior` | The Pre-Mortem states that the P7 to P10 gates run the five ledger tests with no expected failure. P8-T3 did not name them. Added the five ledger tests to its Pester unit stage.
4. P10-T2 | task text vs Pre-Mortem `CI-only behavior` | Same as fix 3: added the five ledger tests to the P10-T2 unit stage.
5. CD-11 | ambiguous wording | "appended ... above DEC-62" now reads "each taking the next free number above DEC-62", which matches the #1244 member plan's numbering rule.
6. CD-5 | citation correction | The no-new-Python rule of #1246 is AC-15 (and spec `## Constraints`), not AC-28. AC-28 covers the toolchain, coverage, and 700-line rules. Changed "#1246 AC-28" to "#1246 AC-15" in the Python sentence.
7. P11-T9 (a) | citation correction | Same correction as fix 6 for the `.py` check: "#1246 AC-28" changed to "#1246 AC-15". P11-T8 keeps its #1246 AC-28 citation, because AC-28 holds the coverage threshold.
8. `## Rule-to-Test Traceability` | incomplete renumbering parenthetical | The parenthetical mapping member #1244 IDs omitted P0-T4, P0-T5, P1-T14, P1-T16, P2-T7, and P3-T1 to P3-T6, which the member traceability tables cite. Completed it from `## Task Renumbering`.

## Substantive defects returned (not fixed in place)

- Member acceptance criteria rescoped by plan text only. CD-4 and CD-5 read #1244 AC-25 (no epic-orchestrate change in the branch diff), AC-26 (shared files show added lines only), AC-28 (no Python file added), rules SF-6, SF-7, and DG-7, the #1244 user-story criterion "the frozen epic surfaces are unchanged", and #1246 AC-15 (no new Python file) as limited to each member's own tasks. As written, the combined branch diff fails each one: #1246 P5-T2 edits `.claude/skills/epic-orchestrate/SKILL.md`, #1247 P1-T12 removes brief lines, and #1247 P9-T3 adds `tests/fixtures/harness-ci/python/tests/check_greeting.py`. No task records the rescoping in the specs. The spec `## Combined Scope` section does not amend these criteria, and P0-T8 appends only the DEC-32 line. The correction changes requirement text, so it is returned to the planner.
