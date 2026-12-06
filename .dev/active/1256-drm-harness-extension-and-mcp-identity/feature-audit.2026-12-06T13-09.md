# Feature Audit: drm-harness-extension-and-mcp-identity (#1256)

**Audit Date:** 2026-12-06
**Feature Folder:** `.dev/active/1256-drm-harness-extension-and-mcp-identity`
**Base Branch:** `epic/drm-harness-rename-integration`
**Head Branch:** `feature/drm-harness-extension-and-mcp-identity-1256`
**Work Mode:** `full-feature`
**Audit Type:** Re-audit after remediation cycle 1 (light)

---

## Scope and Baseline

- **Base branch:** `origin/epic/drm-harness-rename-integration` (merge-base commit `e866c466fe6eab1524b2ce60a8773a327213a9ba`)
- **Head branch/commit:** `feature/drm-harness-extension-and-mcp-identity-1256` (reviewed code head `2d2e7c6531e571143bba475517bbce624a0af6ba`; branch tip `29cb957b044bfda121064978ea8373fc67764398`, whose two later commits add feature-folder evidence and AC check-offs only)
- **Merge base:** `e866c466fe6eab1524b2ce60a8773a327213a9ba`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt` (collected at `1ad990ecf`) plus the code diff `1ad990ecf..2d2e7c653` (`extensions/drm-harness/README.md` and `extensions/drm-harness/test/legacy-identity/readme-deprecation-note.test.ts` only), which together cover the full range `e866c466f..2d2e7c653`
  - Secondary: `artifacts/pr_context.appendix.txt`
  - Feature evidence: `.dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/qa-gates/` final-QC pass 4 (`*.2026-12-06T13-04.md`, `final-qc-summary.2026-12-06T13-06.md`) and `evidence/other/task-check.P4-T3.2026-12-06T12-44.md`
  - Reviewer checks (no test-suite runs): `Invoke-HarnessGeneration.ps1 -Check`, `Invoke-ProductRenameGuard.ps1`, `validate_evidence_locations.py`, Pester JUnit and coverage XML re-read, root `coverage/coverage-summary.json` cross-read
- **Feature folder used:** `.dev/active/1256-drm-harness-extension-and-mcp-identity`
- **Requirements source:** `spec.md` and `user-story.md` (`issue.md` carries `- Work Mode: full-feature`)
- **Prior review:** `remediation-inputs.2026-12-06T11-52.md` (F1, F2, F3), left unchanged.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `.dev/active/1256-drm-harness-extension-and-mcp-identity/spec.md` - primary (45 criteria, AC-1 to AC-45)
- `.dev/active/1256-drm-harness-extension-and-mcp-identity/user-story.md` - secondary (16 criteria, US-AC-1 to US-AC-16)

Criteria AC-40 to AC-43, US-AC-15, and US-AC-16 are marked "pending integration CI" in the source files and are verified on the epic integration pull request under `child_ci: integration_only`. The `spec.md` `## Definition of Done` checklist is not an AC section and is not tracked here.

---

## Remediation Verification

| Prior finding | Status | Evidence |
|---|---|---|
| F1 (PA-1, CR-1, FA-1) README conflict sentence | RESOLVED | `README.md` lines 45 and 46 state both cases; line 46 states that the previous extension's activation fails on its own command ids in that session and gives the remedy, matching `spec.md` line 138 and `command-aliases.ts` line 49. README test strengthened. Post-fix dry run 0 files; guard exit 0 (re-run by this review). |
| F2 (PA-2, CR-2, FA-2) TypeScript per-file coverage | RESOLVED | `final-qc-jest-extension.2026-12-06T13-04.md`: five new modules 100% lines, branches 100% (`settings-migration.ts` 96%); `src/extension.ts` 97.17/88.46; every `coverageThreshold` entry passed. |
| F3 (PA-3, CR-3, FA-3) PowerShell repo-wide coverage | RESOLVED | `final-qc-pester.2026-12-06T13-04.md`: full suite, 97.04% lines (51409/52978), equal to baseline; reviewer re-read the merged XML counter. |
| Pending-node accounting of raw launcher exits | VERIFIED | Pester: 4 failures re-derived from `artifacts/pester/pester-junit.xml` are nodes 1 to 4. Jest (extension and root): 14 failures in 3 suites, consistent with nodes 17 to 30 (4 + 8 + 2), and the artifact states the list is identical to the P1 failure-to-list table (no unmatched failure). Nodes 5 to 16 excluded by file. pytest: exit 0, node 31 deselected. No failing node outside the 31-node list. |

---

## Acceptance Criteria Evaluation

### spec.md

| AC | Status | Evidence |
|---|---|---|
| AC-1 dry-run report recorded before apply | PASS | `rename-dry-run.2026-12-06T09-30.md` precedes `rename-apply.2026-12-06T09-35.md`. |
| AC-2 post-apply dry run lists no legacy-identity file or README; guard passes | PASS | `rename-dry-run-post-apply.2026-12-06T12-43.md` (after the README fix): 0 files; guard re-run exit 0. |
| AC-3 cross-surface rewrites in the same run as the directory rename | PASS | Apply report `## Cross-Surface References` and `## Path Renames`. |
| AC-4 root `package.json` `name`/`displayName` assigned to extension | PASS | Apply report `## Files`. |
| AC-5 X-1 spans held; no CC-d rewrite | PASS | `contract-check-pre-apply.2026-12-06T09-34.md`. |
| AC-6 no `extensions/drm-copilot` path; renames recorded | PASS | 2027 renames; ED-9 pairing. |
| AC-7 name `drm-harness`, publisher `DanMoisan` | PASS | `rename-apply-record.2026-12-06T09-53.md`. |
| AC-8 every command has `drmHarnessExtension.` | PASS | Apply record. |
| AC-9 every setting has `drmHarnessExtension.` | PASS | Apply record. |
| AC-10 MCP package name and single bin | PASS | `@danmoisan/drm-harness-mcp`, bin `drm-harness-mcp`. |
| AC-11 serverInfo and provider id/label | PASS | Prior review. |
| AC-12 lock-file root names | PASS | `lock-regeneration.2026-12-06T09-56.md`. |
| AC-13 root `name`/`displayName` | PASS | Apply record. |
| AC-14 second dry run zero changes | PASS | `rename-dry-run-post-apply.2026-12-06T12-43.md`. |
| AC-15 marker and guard | PASS | Guard re-run: `PRODUCT_RENAME_GUARD_PASS: enforced=extension; full=false`. |
| AC-16 workflow file name, `name:`, job ids kept; paths updated | PASS | Prior review. |
| AC-17 `semantic-mcp-identity.ts` rejects old transport ids | PASS | Prior review; nodes 21 to 28 fail as expected against the harness-owned fixture. |
| AC-18 to AC-23 planner cases | PASS | Final QC pass 4. |
| AC-24 to AC-26 adapter cases | PASS | Final QC pass 4. |
| AC-27 alias suffix set equals commands | PASS | `legacy-identity-map.test.ts`. |
| AC-28 to AC-30 registrar forwarding, warning, output line | PASS | `command-aliases.test.ts`. |
| AC-31 no old id in `contributes.commands` | PASS | Apply record. |
| AC-32 old extension installed: no alias, reason line | PASS | `command-aliases.test.ts`. |
| AC-33 activation with old extension present and absent | PASS | `extension.test.ts`. |
| AC-34 coverage map entries and merge | PASS | Five entries; `jest.config.cjs` merges them; the entries were enforced in the final-QC coverage run. |
| AC-35 coverage gate passes every per-file threshold | PASS | `final-qc-jest-extension.2026-12-06T13-04.md`: no coverage-threshold failure; per-file figures above. Already checked by the executor; verified by this review. |
| AC-36 every `activate` caller passes with doubles; no temp files | PASS with CI note | Local callers pass in final QC. `extension.push-down-claude-customizations.test.ts` is pending integration and two integration-lane callers run only in CI. Already checked by the executor; confirm on integration CI. |
| AC-37 README note tokens and placement | PASS | Tokens `removed in the next release` and `installed after the new extension activates` present; prefix lines 40 and 42 inside the section with `deprecated`; README test passes. |
| AC-38 no `.py` file added | PASS | Zero added `.py` files. |
| AC-39 harness generation `-Check` no drift | PASS | Re-run at branch tip: `harness-generation: no drift`. |
| AC-40 `vsce package` (pending integration CI) | PENDING CI | Not run on this head. |
| AC-41 `npm pack` (pending integration CI) | PENDING CI | Not run on this head. |
| AC-42 extension test job Windows and Ubuntu (pending integration CI) | PENDING CI | Not run on this head. |
| AC-43 NPM Audit Gate (pending integration CI) | PENDING CI | Not run on this head. |
| AC-44 X-10 to X-13 rows; #1250 rule cases pass; no #1250 test edited | PASS | `tool-data-edits.2026-12-06T09-06.md`; 0 paths under `tests/scripts/product-rename/`. |
| AC-45 ledger records regenerated; chain tests pass | PASS | `final-qc-pester.2026-12-06T13-04.md`: `PRC-LEDGER-CHAIN-HOLDS` and `PRC-LEDGER-SUBCHAIN-HOLDS` PASS. |

### user-story.md

| AC | Status | Evidence |
|---|---|---|
| US-AC-1 to US-AC-7 | PASS | `settings-migration.test.ts`; final QC pass 4. |
| US-AC-8, US-AC-9 | PASS | `command-aliases.test.ts`. |
| US-AC-10 | PASS | No old id in `contributes.commands`. |
| US-AC-11 | PASS | `extension.test.ts`; `command-aliases.test.ts` AC-32. |
| US-AC-12 | PASS | README states the ids are deprecated and `removed in the next release`. |
| US-AC-13 server-key decision, rationale, consequences | PASS | `spec.md` `## MCP Server-Key Transition (Planner Decision P4)`. |
| US-AC-14 identity contract values | PASS | `spec.md` `## Downstream Identity Contract`. |
| US-AC-15 (pending integration CI) | PENDING CI | Not run on this head. |
| US-AC-16 (pending integration CI) | PENDING CI | Not run on this head. |

### Pending-integration nodes

The 31 nodes of `pending-integration.2026-12-06T10-33.md` were verified against the orchestrator's criterion in the prior review. This review found every final-QC failure inside that list (Remediation Verification table). `repo-automation-command-registration-admin.ts` and `push-down-apply.ts` show coverage drops attributed to nodes 5 to 16. These are recorded in the policy audit section 8 for confirmation on integration CI; no change is required in this item.

---

## Summary

- Findings requiring remediation: none. F1, F2, and F3 are resolved.
- CI-dependent criteria: AC-40 to AC-43, US-AC-15, US-AC-16, and the CI part of AC-36.
- Hand-edit scope: the only code change since the prior review is the README bullet split and its test; both lie inside the plan's hand-written scope.
- Verdict: PASS.

---

## Acceptance Criteria Check-off

Newly checked off by this review: none. Every criterion evaluated PASS was already checked in the source files. The executor checked off AC-35 after the final-QC coverage run, and this review verified it. AC-34, AC-38, AC-39, US-AC-13, and US-AC-14 were checked off by the prior review.

Left unchecked: AC-40 to AC-43, US-AC-15, US-AC-16 (pending integration CI), as instructed.

### Acceptance Criteria Status
- Source: `.dev/active/1256-drm-harness-extension-and-mcp-identity/spec.md`, `.dev/active/1256-drm-harness-extension-and-mcp-identity/user-story.md`
- Total AC items: 61 (spec 45, user story 16)
- Checked off (delivered): 55 (spec 41, user story 14)
- Remaining (unchecked): 6
- Items remaining: AC-40 (`vsce package`), AC-41 (`npm pack`), AC-42 (extension test job on Windows and Ubuntu), AC-43 (NPM Audit Gate), US-AC-15 (installs as `DanMoisan.drm-harness`), US-AC-16 (MCP package builds as `@danmoisan/drm-harness-mcp`)
