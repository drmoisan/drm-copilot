# Task Check: Light Remediation Cycle 1, [P0-T1] (Issue #1248)

Timestamp: 2026-11-29T06-45
Plan: .dev/active/1248-additive-memory-index-conflict-resolver/remediation-inputs.2026-11-29T06-30.md (Remediation-Mode: light)
Finding: F1 - Cleanup additive index pass does not handle an empty cherry-pick

## Changed Files

- `.claude/skills/cleanup-merged-worktrees/SKILL.md` (`## End-to-End Workflow`, step 3, paragraph "Additive index pass (issue #1248)"): added the empty cherry-pick handling (`cherry-pick --continue` non-zero with `git -C <consolidation root> diff --cached --quiet HEAD` exit 0 runs `git -C <consolidation root> cherry-pick --skip` and continues with the `SKIPPED-BRANCH` commits; any other non-zero exit runs `cherry-pick --abort` and keeps the `CONFLICT` record). The former "Otherwise" sentence now names its condition explicitly (`refused` or `untouched` non-empty, or an unmerged path remains), with unchanged meaning.
- `extensions/drm-copilot/resources/claude-customizations/.claude/skills/cleanup-merged-worktrees/SKILL.md`: byte-identical copy.
- `extensions/drm-copilot/test/packaging/additive-index-wiring.test.ts` (`checkCleanup`, used by the AC-49 case): two pins added, `git -C <consolidation root> diff --cached --quiet HEAD` and `git -C <consolidation root> cherry-pick --skip`.

## Selection

Rule: the inputs file's Verification section and the light-cycle task-check rule (contract tests that read the changed Markdown paths, plus the changed test file).

- Jest: `additive-index-wiring.test.ts`
- Pester: `tests/scripts/claude-hooks/cleanup-merged-worktrees.SkillText.Tests.ps1`
- pytest: `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py`

## Commands

| Command | EXIT_CODE | Result |
|---|---|---|
| `npx prettier --check test/packaging/additive-index-wiring.test.ts` (in `extensions/drm-copilot`, via `sh SCRATCH/issue-1248-static.sh`) | 0 | "All matched files use Prettier code style!"; 0 findings |
| `npx eslint test/packaging/additive-index-wiring.test.ts` (same script) | 0 | 0 findings |
| `npx tsc -p tsconfig.jest.json --noEmit` (same script) | 0 | 0 errors |
| `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest additive-index-wiring.test.ts` | 0 | 1 suite, 10 passed, 0 failed |
| `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/cleanup-merged-worktrees.SkillText.Tests.ps1` | 0 | 12 passed, 0 failed (shard-1 log) |
| `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py` | 0 | 14 passed (`-n auto`, 24 workers) |
| `pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` (via `sh SCRATCH/issue-1248-harness.sh`) | 0 | "harness-generation: no drift" |
| `git hash-object` of both skill copies | 0 | both `15ad37a1afebef0518c513c1fa38a62f43788225` |

Output Summary: all task-check commands exit 0; the two skill copies share one blob id. A task check is not a gate and measures no coverage.
