# Feature Audit: drm-harness-harness-sources-regeneration (#1252)

- Timestamp: 2026-12-06T17-05
- Companion artifacts: `policy-audit.2026-12-06T17-05.md`, `code-review.2026-12-06T17-05.md`

## Scope and Baseline

- Base branch: `origin/epic/drm-harness-rename-integration` (tip `1736801ac`), merge base `9c174e78a545781ddd76a1835ca65cd977c701ab`.
- Head: `9610fdb313620d34bdfbe1b3495f1aa9e45ecde1`; reviewed code head `fab8a83d5`; code last changed at `7a2e16b34`.
- Work mode: `full-feature` (`issue.md` marker `- Work Mode: full-feature`); AC sources `spec.md` and `user-story.md`.
- Baseline: Phase 0 evidence under `evidence/baseline/` at `f1fd45a08` (tree equal to the merge base).
- Plan: `plan.2026-11-28T21-23.md`, 20 tasks, all checked.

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

| ID | Verdict | Evidence |
|---|---|---|
| S1 | PASS | `evidence/baseline/rename-dry-run.2026-12-06T13-30.md`; `rename-surfaces.json` harness paths include every AD3 path |
| S2 | PASS | Reviewer re-run: `harness-generation: no drift`, exit 0 |
| S3 | PASS | Reviewer re-run: exit 0 |
| S4 | PASS | Reviewer re-run: files 0, occurrences 0, path renames 0 |
| S5 | PASS | `scripts/product-rename/enforced/harness.json` = `{"schema_version": 1, "surface": "harness"}`; reviewer guard re-run `PRODUCT_RENAME_GUARD_PASS: enforced=extension,harness` |
| S6 | PASS | `.mcp.json` key `drm-harness`, args `@danmoisan/drm-harness-mcp`; `.codex/config.toml` `[mcp_servers.drm-harness]` with `@danmoisan/drm-harness-mcp@2.0.4`; `sweep-verification.2026-12-06T14-13.md` row (b) |
| S7 | PASS | `harness-generation.2026-12-06T14-09.md` (183 tests, 0 failed); bundle path literal in `HarnessGeneration.psm1` matches the tool output |
| S8 | PASS | `mcp-tool-name-matchers.Tests.ps1` covers every research section 4 row marked as needing a test; 47 tests pass (`local-qc.2026-12-06T16-48.md`) |
| S9 | PASS | Suite Describe `MCP tool lists name the renamed server`; reviewer grep finds 0 `mcp__drm-copilot__` in harness paths |
| S10 | PASS | Push-down resource contract tests pass in the final pytest run; the one deselected node in that file asserts the pre-rename server key, not file identity (D12, python-owned, renamed on the integration tip) |
| S11 | PASS | Reviewer `sha256sum`: all four copies `dbb493da...b788` |
| S12 | PASS | Reviewer diff scan: zero removed or added lines holding any AD1/AD2 token or `drmoisan/drm-copilot` |
| S13 | PASS | Diff of the expectations file; `hash-rebaseline.2026-12-06T14-19.md`; reviewer `sha256sum` equals the pinned values |
| S14 | PASS | Reviewer re-derivation: 471 of 474 modified files equal the tool output; the three others are the digest file and the D8 formatter rewrite of two non-generated scripts; generator `-Check` clean |
| S15 | PASS | Added non-feature files: the guard marker (JSON) and one Pester test only |
| S16 | PASS | All 17 changed production PowerShell files equal at baseline and post-change; reviewer confirmed three from merged shard reports |
| S17 | PASS | Every failure in the listed selections is a verified pending-integration node (policy audit section 8); Linux hook suites pending integration CI |
| U1 | PASS | Same as S2 and S3 |
| U2 | PASS | Same as S4 and S5 |
| U3 | PASS | Same as S8 and S17 |
| U4 | PASS | Same as S9 |
| U5 | PASS | Bundle `extensions/drm-harness/resources/` copies of the MCP sources carry `drm-harness` (tool output, parity checks pass) |
| U6 | PASS | Same as S10 |
| U7 | PASS | Same as S12 |

## Summary

All 24 acceptance criteria evaluate PASS. The blocking item of this review (policy audit PA-1, code review CR-1) is a test-execution and evidence gap for the bats suite that reads the two changed `.github/codex` scripts; it does not falsify any acceptance criterion, because no criterion names the shell suite. The review verdict is REMEDIATION_REQUIRED on that item alone.

## Acceptance Criteria Check-off

### Acceptance Criteria Status
- Source: `.dev/active/1252-drm-harness-harness-sources-regeneration/spec.md`, `.dev/active/1252-drm-harness-harness-sources-regeneration/user-story.md`
- Total AC items: 24 (spec 17, user story 7)
- Checked off (delivered): 24 (all were already checked by the executor; this review checks off no new item and unchecks none)
- Remaining (unchecked): 0
- Items remaining: none
