# Acceptance Criteria Verification ([P4-T2])

Timestamp: 2026-12-06T13-04
Command: read of the evidence named per row; git diff --name-status -M e866c466fe6eab1524b2ce60a8773a327213a9ba HEAD (merge base of origin/epic/drm-harness-rename-integration and HEAD) and git status --porcelain; pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check; sha256sum of the four execution-environment brief copies
EXIT_CODE: 0
Output Summary:
- Head verified: 2d2e7c6531e571143bba475517bbce624a0af6ba (the final QA head; clean tree).
- spec.md AC-1 to AC-45: 41 PASS, 4 pending integration CI (AC-40 to AC-43, as the spec marks them); none FAIL.
- Supersedes ac-verification.2026-12-06T12-36.md for the pass-4 head (README conflict sentence fixed, task-check.P4-T3.2026-12-06T12-44.md); ac-verification.2026-12-06T12-33.md miscounted its summary line.
- user-story.md US-AC-1 to US-AC-16: 14 PASS, 2 pending integration CI (US-AC-15, US-AC-16); none FAIL.
- AC-38: the diff from the merge base adds no `.py` file (additions list: 67 entries, none ends in `.py`); `git status --porcelain` is empty.
- AC-39: `Invoke-HarnessGeneration.ps1 -Check` exit 0, "harness-generation: no drift".
- X-15: no path under `tests/scripts/product-rename/` appears in the diff from the merge base or in `git status --porcelain`.
- Brief byte identity: the four `execution-environment` SKILL.md copies (`.claude/skills/`, `.agents/skills/`, and the two bundle copies under `extensions/drm-harness/resources/`) share SHA-256 8f9f09a933f6421f4d5f47602883b5660184ca843a09ab4394d230353eee26d9.
- Pending-integration nodes (31) are listed in pending-integration.2026-12-06T10-33.md; they are the gate items of the epic integration pull request, not FAIL rows here.

## spec.md

| AC | Result | Test or evidence |
|---|---|---|
| AC-1 | PASS | rename-dry-run.2026-12-06T09-30.md and rename-dry-run-record.2026-12-06T09-34.md (before apply) |
| AC-2 | PASS | rename-dry-run-post-apply.2026-12-06T11-39.md and, after the README fix, rename-dry-run-post-apply.2026-12-06T12-43.md (no `legacy-identity` or README row) and rename-guard.2026-12-06T11-41.md (guard pass with the files present; marker without `exclude`) |
| AC-3 | PASS | contract-check-pre-apply.2026-12-06T09-34.md (`## Cross-Surface References` rows) |
| AC-4 | PASS | contract-check-pre-apply.2026-12-06T09-34.md (root `package.json` in `## Files`) |
| AC-5 | PASS | contract-check-pre-apply.2026-12-06T09-34.md (X-1 spans; no X-1 rewrite) |
| AC-6 | PASS | rename-apply-record.2026-12-06T09-53.md (`git ls-files extensions/drm-copilot` empty; renames, ED-9) |
| AC-7 | PASS | rename-apply-record.2026-12-06T09-53.md; `extensions/drm-harness/package.json` name `drm-harness`, publisher `DanMoisan` |
| AC-8 | PASS | test `contributes.commands holds no legacy id` and `alias suffix set equals the contributes.commands suffix set` (every id has `drmHarnessExtension.`) |
| AC-9 | PASS | test `settings key suffix set equals the contributes.configuration.properties suffix set` |
| AC-10 | PASS | rename-apply-record.2026-12-06T09-53.md (`packages/mcp-server/package.json` name and bin) |
| AC-11 | PASS | rename-apply-record.2026-12-06T09-53.md (`serverInfo`, provider id and label) |
| AC-12 | PASS | lock-regeneration.2026-12-06T09-56.md |
| AC-13 | PASS | rename-apply-record.2026-12-06T09-53.md (root `name` and `displayName`) |
| AC-14 | PASS | rename-dry-run-post-apply.2026-12-06T11-39.md (`Files changed` 0, `Occurrences` 0, `Path renames` 0, `None.`) |
| AC-15 | PASS | test `extension guard marker holds only schema_version and surface`; rename-guard.2026-12-06T11-41.md (`PRODUCT_RENAME_GUARD_PASS: enforced=extension`) |
| AC-16 | PASS | rename-apply-record.2026-12-06T09-53.md (workflow file, `name:`, job ids kept; path lines name `extensions/drm-harness`) |
| AC-17 | PASS | test `legacy transport ids are rejected` (D-2) |
| AC-18 | PASS | planner case `AC-18: an old Global value with no new value produces a Global copy` |
| AC-19 | PASS | planner case `AC-19: an old Workspace value with no new value produces a Workspace copy (single-folder workspace)` |
| AC-20 | PASS | planner case `AC-20: a new value with no old value produces no copy` |
| AC-21 | PASS | planner case `AC-21: both values set produces skip with reason new-key-set` |
| AC-22 | PASS | planner case `AC-22: a multi-root folder value produces skip folder-window-scope and a report line` |
| AC-23 | PASS | planner case `AC-23: present markers produce only skip already-migrated` |
| AC-24 | PASS | adapter test `AC-24 and US-AC-7: never writes an old drmCopilotExtension. key` |
| AC-25 | PASS | adapter test `AC-25: writes each marker under its exact key ...` |
| AC-26 | PASS | adapter test `AC-26 and US-AC-6: logs a rejected update ...` |
| AC-27 | PASS | test `alias suffix set equals the contributes.commands suffix set` |
| AC-28 | PASS | registrar test `AC-28 and US-AC-8: every alias forwards its arguments ...` |
| AC-29 | PASS | registrar test `AC-29 and US-AC-9: every alias shows a non-modal warning ...` |
| AC-30 | PASS | registrar test `AC-30: every alias writes an output-channel line` |
| AC-31 | PASS | test `contributes.commands holds no legacy id` |
| AC-32 | PASS | registrar test `AC-32: registers no alias and writes exactly one reason line ...` |
| AC-33 | PASS | `extension.test.ts` tests `activates with the legacy extension absent` and `activates with the legacy extension present` |
| AC-34 | PASS | tests `coverage map keys equal the src/legacy-identity module set` and `coverage map is merged into the jest coverageThreshold map` (five entries at 85/75) |
| AC-35 | PASS | final-qc-jest-extension.2026-12-06T13-04.md (every threshold passed, including `./src/extension.ts` and the five legacy-identity entries; the only failing tests are pending nodes) |
| AC-36 | PASS | activation-callers.2026-12-06T11-28.md and task-check.P3-T2.2026-12-06T11-28.md (non-integration callers pass; no temporary file) |
| AC-37 | PASS | the six README tests (task-check.P3-T3.2026-12-06T11-34.md; conflict test strengthened in task-check.P4-T3.2026-12-06T12-44.md, which also states the activation failure required by spec `## Constraints & Risks`) |
| AC-38 | PASS | diff from the merge base adds no `.py` file; `git status --porcelain` empty |
| AC-39 | PASS | `Invoke-HarnessGeneration.ps1 -Check`: exit 0, "harness-generation: no drift" (D-6) |
| AC-40 | pending integration CI | `vsce package` in CI |
| AC-41 | pending integration CI | `npm pack` in CI |
| AC-42 | pending integration CI | extension test job on Windows and Ubuntu |
| AC-43 | pending integration CI | NPM Audit Gate |
| AC-44 | PASS | tool-data-edits.2026-12-06T09-06.md and the D-20 rule groups of the [P1-T1] selection |
| AC-45 | PASS | ledger-regeneration.2026-12-06T09-53.md; final-qc-pester.2026-12-06T13-04.md (`PRC-LEDGER-CHAIN-HOLDS` and `PRC-LEDGER-SUBCHAIN-HOLDS` PASS) |

## user-story.md

| AC | Result | Test or evidence |
|---|---|---|
| US-AC-1 | PASS | adapter test `US-AC-1: copies an old Global value ... at ConfigurationTarget.Global`; activation tests |
| US-AC-2 | PASS | adapter test `US-AC-2: copies an old Workspace value ... at ConfigurationTarget.Workspace` |
| US-AC-3 | PASS | adapter test `US-AC-3: leaves the new value unchanged when both values are set` |
| US-AC-4 | PASS | adapter test `US-AC-4: reports a multi-root folder value and writes no folder-level value` |
| US-AC-5 | PASS | adapter test `US-AC-5: a second run after a successful migration performs no update` |
| US-AC-6 | PASS | adapter test `AC-26 and US-AC-6: ... retries on the next run` |
| US-AC-7 | PASS | adapter test `AC-24 and US-AC-7: never writes an old drmCopilotExtension. key` |
| US-AC-8 | PASS | registrar test `AC-28 and US-AC-8` |
| US-AC-9 | PASS | registrar test `AC-29 and US-AC-9` |
| US-AC-10 | PASS | test `contributes.commands holds no legacy id` |
| US-AC-11 | PASS | `extension.test.ts` test `activates with the legacy extension present`; activation test `runs the settings migration when the legacy extension is installed` |
| US-AC-12 | PASS | README tests `readme states removal in the next release` and `every readme line naming the legacy prefix contains deprecated` |
| US-AC-13 | PASS | spec.md section `## MCP Server-Key Transition (Planner Decision P4)` (decision, rationale, consequences for push-down, harness, release, runbook) |
| US-AC-14 | PASS | spec.md section `## Downstream Identity Contract` (folder, extension id, npm package, server key, command prefix, settings prefix) |
| US-AC-15 | pending integration CI | extension package built in CI |
| US-AC-16 | pending integration CI | MCP package built in CI |
