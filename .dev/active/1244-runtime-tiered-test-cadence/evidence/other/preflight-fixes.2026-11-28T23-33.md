# Preflight Fixes

Timestamp: 2026-11-28T23-33
Plan: .dev/active/1244-runtime-tiered-test-cadence/plan.2026-11-28T17-43.md

## Fixes

1. `## Standing Constraints`, new-wording bullet | validator-blind citation gap | The bullet named only the spec SF-8 tokens. The canonical check of `tests/scripts/claude-runtime/test-cadence-wording.Tests.ps1` also forbids the tokens of `$runClassForbidden`, `$script:PerTaskSweepToken`, and `$script:CadenceSweepToken` inside `## Test Cadence (Mandatory)`, which will hold the new `### Runtime Tiers` subsection. The bullet now names those arrays. The assertion is unchanged.
2. [P1-T8] | ambiguous anchor | `scripts/harness-generation/sources/agents/atomic-planner.md` holds `## Plan Structure` and `## Requirements` twice: the Claude sections `plan-structure` and `requirements`, and the Codex sections `plan-structure-2` and `requirements-2`. Spec SF-4 lists `.codex/agents/atomic-planner.toml` and its variants as generated outputs, and spec LG-4 names both sections. The task now states that both sets of sections receive the sentences.
3. [P1-T11] | stale anchor | `python-coverage-combine` has no step named for the coverage JSON. The JSON is written by step `Combine Python shard coverage`, and the task now names that step.
4. [P1-T11] | example path token | Replaced the ellipsis path tokens with the four script file names and their two folders.
5. `## Pre-Mortem`, Evidence bullet | placeholder path token | Replaced `FEATURE/evidence/<kind>/` with "the canonical kind folders of `FEATURE/evidence/`".
