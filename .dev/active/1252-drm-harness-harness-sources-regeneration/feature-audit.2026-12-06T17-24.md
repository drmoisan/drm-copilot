# Feature Audit: drm-harness-harness-sources-regeneration (#1252), re-audit after remediation cycle 1

- Timestamp: 2026-12-06T17-24
- Companion artifacts: `policy-audit.2026-12-06T17-24.md`, `code-review.2026-12-06T17-24.md`
- Prior audit: `feature-audit.2026-12-06T17-05.md` (all 24 AC PASS)

## Scope and Baseline

- Base branch: `origin/epic/drm-harness-rename-integration` (tip `1736801ac`), merge base `9c174e78a545781ddd76a1835ca65cd977c701ab`.
- Head: `69ae27bd1867f370def54e1ac0e163ca8f818ad8`; reviewed head `728c3529108a4dd9ca342aec3c7f4f4b2747bd2b`; code head `fab8a83d5`; code last changed at `7a2e16b34`.
- Work mode: `full-feature` (`issue.md` line 10 `- Work Mode: full-feature`); AC sources `spec.md` (`## Acceptance Criteria`, 17 items) and `user-story.md` (7 items). The five unchecked `spec.md` lines are under `## Definition of Done`, not the AC section.
- Baseline: Phase 0 evidence under `evidence/baseline/`; cycle 1 adds a merge-base kcov comparison for the `.github/codex` scripts.
- Cycle 1 scope: the light fix task [P0-T1] of `remediation-inputs.2026-12-06T17-05.md` (checked); feature-folder evidence only.

## Acceptance Criteria Inventory

| ID | Source | Criterion (abridged) |
|---|---|---|
| S1 | spec.md | Pre-apply dry run assigns every AD3 coupled-set path to `harness`; report saved |
| S2 | spec.md | `Invoke-HarnessGeneration.ps1 -Check` prints `harness-generation: no drift`, exit 0 |
| S3 | spec.md | `generate_codex_agent_variants.py --check` exit 0 |
| S4 | spec.md | Post-apply dry run: zero rewrites, zero path renames |
| S5 | spec.md | Guard marker exists at the guard-defined path; guard passes |
| S6 | spec.md | MCP server key `drm-harness`, package `@danmoisan/drm-harness-mcp` in the three MCP sources; matrix entries renamed |
| S7 | spec.md | Bundle path functions resolve under `extensions/drm-harness/resources/`; generator tests pass |
| S8 | spec.md | Matcher test file with positive, old-prefix negative, and foreign-server negative per research section 4 matcher |
| S9 | spec.md | Every `mcp__*` entry in settings allow and agent tool lists starts with `mcp__drm-harness__`, asserted by the new file |
| S10 | spec.md | Bundle copies byte-identical where the parity matrix and push-down resource contract tests require; tests pass |
| S11 | spec.md | Every `execution-environment/SKILL.md` copy is byte-identical to the `.agents` copy |
| S12 | spec.md | AD1/AD2 identifiers and `drmoisan/drm-copilot` unchanged |
| S13 | spec.md | Re-baselined digests with `RE-BASELINED by issue #1252`; contract test passes |
| S14 | spec.md | No generated file edited outside generators; only the three named hand edits |
| S15 | spec.md | No new Python file; no production PowerShell logic beyond the token rewrite |
| S16 | spec.md | Changed PowerShell file line coverage not reduced versus Phase 0 |
| S17 | spec.md | Listed Pester selections pass locally; Linux hook suites pending integration CI |
| U1 | user-story.md | Generator `-Check` and Codex variants `--check` pass |
| U2 | user-story.md | Dry run zero rewrites; marker exists; guard passes |
| U3 | user-story.md | Matcher tests; hook suites pass locally; Linux pending |
| U4 | user-story.md | Settings and agent tool lists use `mcp__drm-harness__` |
| U5 | user-story.md | Server key and package renamed in the three sources and their bundle copies |
| U6 | user-story.md | Bundle byte identity where required |
| U7 | user-story.md | AD1/AD2 identifiers unchanged |

## Acceptance Criteria Evaluation

No product file changed since `fab8a83d5` (`git diff --name-status fab8a83d5 HEAD` lists only feature-folder paths), so the prior reviewer re-runs and byte comparisons hold at the current head.

| ID | Verdict | Evidence |
|---|---|---|
| S1 | PASS | prior audit; `evidence/baseline/rename-dry-run.2026-12-06T13-30.md` |
| S2 | PASS | prior reviewer re-run, `harness-generation: no drift`; no generator input changed since |
| S3 | PASS | prior reviewer re-run, exit 0; no input changed since |
| S4 | PASS | prior reviewer re-run, 0 / 0 / 0; no product file changed since |
| S5 | PASS | `scripts/product-rename/enforced/harness.json`; prior guard re-run PASS |
| S6 | PASS | prior audit; bundled `.codex/config.toml` line 3 `[mcp_servers.drm-harness]` re-read by the reviewer |
| S7 | PASS | prior audit; `harness-generation.2026-12-06T14-09.md` |
| S8 | PASS | prior audit; 47 tests pass |
| S9 | PASS | prior audit |
| S10 | PASS | prior audit; the Jest selection of this cycle shows no harness-owned failure |
| S11 | PASS | prior audit; the reviewer re-read all four copies and each names `.github/drm-harness/ci-required-checks.json` |
| S12 | PASS | prior audit diff scan |
| S13 | PASS | prior audit |
| S14 | PASS | prior audit re-derivation (471 of 474 equal tool output; three recorded hand edits) |
| S15 | PASS | prior audit |
| S16 | PASS | prior audit; all 17 changed production PowerShell files equal to baseline |
| S17 | PASS | prior audit; every failure in every suite the branch ran, now including bats and Jest, is a listed pending-integration node (policy audit section 8) |
| U1 | PASS | Same as S2 and S3 |
| U2 | PASS | Same as S4 and S5 |
| U3 | PASS | Same as S8 and S17 |
| U4 | PASS | Same as S9 |
| U5 | PASS | prior audit |
| U6 | PASS | Same as S10 |
| U7 | PASS | Same as S12 |

## Summary

All 24 acceptance criteria evaluate PASS at the current head. Finding F1 of the prior review is resolved by the cycle 1 evidence: the bats selection ran with kcov, the two failing cases and six Jest failures are recorded as pending-integration nodes with ownership verified by `Get-ProductRenameSurfaceMap`, the self-review row 3C is corrected in a new note, and the local final-QC record names the reviewed head `728c35291`. No blocking finding remains; the review verdict is PASS.

## Acceptance Criteria Check-off

### Acceptance Criteria Status
- Source: `.dev/active/1252-drm-harness-harness-sources-regeneration/spec.md`, `.dev/active/1252-drm-harness-harness-sources-regeneration/user-story.md`
- Total AC items: 24 (spec 17, user story 7)
- Checked off (delivered): 24 (already checked; this re-audit checks off no new item and unchecks none)
- Remaining (unchecked): 0
- Items remaining: none
