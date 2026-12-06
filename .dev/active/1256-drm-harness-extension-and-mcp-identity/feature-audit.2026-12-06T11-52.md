# Feature Audit: drm-harness-extension-and-mcp-identity (#1256)

**Audit Date:** 2026-12-06
**Feature Folder:** `.dev/active/1256-drm-harness-extension-and-mcp-identity`
**Base Branch:** `epic/drm-harness-rename-integration`
**Head Branch:** `feature/drm-harness-extension-and-mcp-identity-1256`
**Work Mode:** `full-feature`
**Audit Type:** Initial acceptance review (concurrent with the final QA loop)

---

## Scope and Baseline

- **Base branch:** `origin/epic/drm-harness-rename-integration` (merge-base commit `e866c466fe6eab1524b2ce60a8773a327213a9ba`)
- **Head branch/commit:** `feature/drm-harness-extension-and-mcp-identity-1256` (commit `1ad990ecf380e5f38d0d0f35b414be546260525b`)
- **Merge base:** `e866c466fe6eab1524b2ce60a8773a327213a9ba`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt` (generated 2026-12-06 11:51:28 UTC for head `1ad990ecf`) and the branch diff `e866c466f..1ad990ecf` (2699 files)
  - Secondary: `artifacts/pr_context.appendix.txt`
  - Feature evidence: `.dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/{baseline,other,qa-gates}/`
  - Reviewer re-runs (check-only): `Invoke-HarnessGeneration.ps1 -Check`, `Invoke-ProductRenameGuard.ps1`, `validate_evidence_locations.py`, surface ownership through `Get-ProductRenameSurfaceMap`
- **Feature folder used:** `.dev/active/1256-drm-harness-extension-and-mcp-identity`
- **Requirements source:** `spec.md` and `user-story.md` (`issue.md` carries `- Work Mode: full-feature`)
- **Scope note:** the full branch diff against the integration branch was audited. Test results were read from the phase-gate evidence; the review did not run test suites because the final QA loop ([P4-T1] to [P4-T3]) runs concurrently in the same worktree. No final-QC artifact existed under `evidence/qa-gates/` at 2026-12-06T12-04.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `.dev/active/1256-drm-harness-extension-and-mcp-identity/spec.md` - primary (45 criteria, AC-1 to AC-45)
- `.dev/active/1256-drm-harness-extension-and-mcp-identity/user-story.md` - secondary (16 criteria, US-AC-1 to US-AC-16)

Criteria AC-40 to AC-43, US-AC-15, and US-AC-16 are marked "pending integration CI" in the source files and are verified on the epic integration pull request under `child_ci: integration_only`.

---

## Acceptance Criteria Evaluation

### spec.md

| AC | Status | Evidence |
|---|---|---|
| AC-1 dry-run report recorded before apply | PASS | `evidence/other/rename-dry-run.2026-12-06T09-30.md` precedes `rename-apply.2026-12-06T09-35.md`. |
| AC-2 post-apply dry run lists no legacy-identity file or README; guard passes | PASS | `rename-dry-run-post-apply.2026-12-06T11-39.md` (0 files); guard re-run by reviewer exit 0. |
| AC-3 cross-surface rewrites in the same run as the directory rename | PASS | `rename-apply.2026-12-06T09-35.md` `## Cross-Surface References` and `## Path Renames`. |
| AC-4 root `package.json` `name`/`displayName` assigned to extension | PASS | Apply report `## Files`; extension row `include` lists `package.json`. |
| AC-5 X-1 spans held; no CC-d rewrite | PASS | `contract-check-pre-apply.2026-12-06T09-34.md`; `drmoisan/drm-copilot` unchanged in `packages/mcp-server/package.json`. |
| AC-6 no `extensions/drm-copilot` path; renames recorded | PASS | Diff: 2027 renames; `package.json` pairs at `-M30%` (ED-9). |
| AC-7 name `drm-harness`, publisher `DanMoisan` | PASS | `rename-apply-record.2026-12-06T09-53.md`. |
| AC-8 every command has `drmHarnessExtension.` | PASS | 40 commands, 0 without the prefix (apply record). |
| AC-9 every setting has `drmHarnessExtension.` | PASS | 3 keys (apply record). |
| AC-10 MCP package name and single bin | PASS | `@danmoisan/drm-harness-mcp`, bin `drm-harness-mcp`. |
| AC-11 serverInfo and provider id/label | PASS | Provider id `drmHarnessMcpProvider`, label `drm-harness Repo Automation`. |
| AC-12 lock-file root names | PASS | `lock-regeneration.2026-12-06T09-56.md`. |
| AC-13 root `name`/`displayName` | PASS | Apply record. |
| AC-14 second dry run zero changes | PASS | `rename-dry-run-post-apply.2026-12-06T11-39.md`: Files changed 0. |
| AC-15 marker and guard | PASS | `enforced/extension.json` has two keys; guard re-run: `PRODUCT_RENAME_GUARD_PASS: enforced=extension; full=false`. |
| AC-16 workflow file name, `name:`, job ids kept; paths updated | PASS | `_drm-copilot-extension-tests.yml` not renamed; path lines rewritten by the tool. |
| AC-17 `semantic-mcp-identity.ts` rejects old transport ids | PASS | Test rewritten to `drm-harness`; the eight old-id parity cases fail against the harness-owned fixture (pending nodes 21 to 28), which is the expected effect of no dual acceptance. |
| AC-18 to AC-23 planner cases | PASS | `settings-migration-plan.test.ts` table cases named AC-18 to AC-23; P2 and P3 gates green. |
| AC-24 to AC-26 adapter cases | PASS | `settings-migration.test.ts`. |
| AC-27 alias suffix set equals commands | PASS | `legacy-identity-map.test.ts`. |
| AC-28 to AC-30 registrar forwarding, warning, output line | PASS | `command-aliases.test.ts`. |
| AC-31 no old id in `contributes.commands` | PASS | Apply record: 0 ids with `drmCopilotExtension.`. |
| AC-32 old extension installed: no alias, reason line | PASS | `command-aliases.test.ts` AC-32 case. |
| AC-33 activation with old extension present and absent | PASS | `extension.test.ts` lines 51 and 66. |
| AC-34 coverage map entries and merge | PASS | Five entries at `lines: 85, branches: 75`, one per new file; `jest.config.cjs` spreads `legacyIdentityCoverageThresholds`. Checked off by this review. |
| AC-35 coverage gate passes every per-file threshold | FAIL | No coverage run at the head (blocking finding FA-2). |
| AC-36 every `activate` caller passes with doubles; no temp files | PARTIAL (pending integration CI) | Seven local callers pass at P3; `extension.push-down-claude-customizations.test.ts` is pending integration (push-down-owned), and two integration-lane callers run only in CI. Already checked by the executor; left unchanged and noted. |
| AC-37 README note tokens and placement | PASS | Tokens present, prefix lines inside the section with `deprecated`. The conflict sentence misstates behavior (blocking finding FA-1, against the spec Constraints & Risks requirement, not against AC-37's text). |
| AC-38 no `.py` file added | PASS | `git diff -M --diff-filter=A -- '*.py'`: 0 files. Checked off by this review. |
| AC-39 harness generation `-Check` no drift | PASS | Reviewer re-run at the head: `harness-generation: no drift`. Checked off by this review. |
| AC-40 `vsce package` (pending integration CI) | PENDING CI | Not run on this head. |
| AC-41 `npm pack` (pending integration CI) | PENDING CI | Not run on this head. |
| AC-42 extension test job Windows and Ubuntu (pending integration CI) | PENDING CI | Not run on this head. |
| AC-43 NPM Audit Gate (pending integration CI) | PENDING CI | Not run on this head. |
| AC-44 X-10 to X-13 rows; #1250 rule cases pass; no #1250 test edited | PASS | `tool-data-edits.2026-12-06T09-06.md`; 0 paths under `tests/scripts/product-rename/` in the diff. |
| AC-45 ledger records regenerated in the apply commit; chain tests pass | PASS | `ledger-regeneration.2026-12-06T09-53.md`; commit `6c5d51b5a` subject carries the 13 `reduction:` tokens; P2 gate `PRC-LEDGER-CHAIN-HOLDS` and `PRC-LEDGER-SUBCHAIN-HOLDS` PASS. |

### user-story.md

| AC | Status | Evidence |
|---|---|---|
| US-AC-1 to US-AC-7 | PASS | `settings-migration.test.ts` cases titled with each id. |
| US-AC-8, US-AC-9 | PASS | `command-aliases.test.ts`. |
| US-AC-10 | PASS | No old id in `contributes.commands`. |
| US-AC-11 | PASS | `extension.test.ts` "activates with the legacy extension present"; `command-aliases.test.ts` AC-32. |
| US-AC-12 | PASS | README states the ids are deprecated and `removed in the next release`. |
| US-AC-13 server-key decision, rationale, consequences | PASS | `spec.md` `## MCP Server-Key Transition (Planner Decision P4)` names decision, rationale, and consequences for push-down, harness, release, runbook, and this child. Checked off by this review. |
| US-AC-14 identity contract values | PASS | `spec.md` `## Downstream Identity Contract` lists folder, extension id, npm package, server key, command prefix, settings prefix. Checked off by this review. |
| US-AC-15 (pending integration CI) | PENDING CI | Not run on this head. |
| US-AC-16 (pending integration CI) | PENDING CI | Not run on this head. |

### Pending-integration nodes

All 31 nodes of `pending-integration.2026-12-06T10-33.md` were re-checked: each test file or data file it reads resolves through `Get-ProductRenameSurfaceMap` to release, push-down, harness, residual, or python, and each holds the stated pre-rename token on the head. No node fails the criterion of `orchestrator-decision.2026-12-06T10-29.md`. Details are in section 8 of the policy audit.

---

## Summary

- Blocking findings:
  - FA-1: `extensions/drm-harness/README.md` line 45 states that the aliases are not registered when the previous extension is installed after the new extension activates; the code registers them in that session and the previous extension's activation fails, which the spec requires the note to document.
  - FA-2: TypeScript per-file coverage for the five new modules and `src/extension.ts` is not measured at the reviewed head (AC-35).
  - FA-3: PowerShell repo-wide coverage has no full-suite figure at the reviewed head; the only local file is the P3 selection run at 25.53% lines (baseline 97.04%). No AC names it, but it is a policy gate (policy audit PA-3).
- CI-dependent criteria: AC-40 to AC-43, US-AC-15, US-AC-16, and the CI part of AC-36.
- Hand-edit scope: confirmed within the plan's preamble; the apply commit matches the tool report.
- Verdict: REMEDIATION_REQUIRED.

---

## Acceptance Criteria Check-off

Newly checked off by this review:
- `spec.md`: AC-34, AC-38, AC-39
- `user-story.md`: US-AC-13, US-AC-14

Left unchecked: AC-35 (FAIL), AC-40 to AC-43 and US-AC-15, US-AC-16 (pending integration CI). AC-36 was already checked by the executor and is recorded above as pending integration CI; this review did not change it.

### Acceptance Criteria Status
- Source: `.dev/active/1256-drm-harness-extension-and-mcp-identity/spec.md`, `.dev/active/1256-drm-harness-extension-and-mcp-identity/user-story.md`
- Total AC items: 61 (spec 45, user story 16)
- Checked off (delivered): 54 (spec 40, user story 14)
- Remaining (unchecked): 7
- Items remaining: AC-35 (coverage gate), AC-40 (`vsce package`), AC-41 (`npm pack`), AC-42 (extension test job), AC-43 (NPM Audit Gate), US-AC-15 (installs as `DanMoisan.drm-harness`), US-AC-16 (MCP package builds)
