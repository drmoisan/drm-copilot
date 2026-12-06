# Code Review: drm-harness-extension-and-mcp-identity (#1256)

**Review Date:** 2026-12-06
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1256-drm-harness-extension-and-mcp-identity`
**Feature Folder Selection Rule:** Named by the caller and matching the branch issue number 1256.
**Base Branch:** `epic/drm-harness-rename-integration` (merge base `e866c466fe6eab1524b2ce60a8773a327213a9ba`)
**Head Branch:** `feature/drm-harness-extension-and-mcp-identity-1256` (head `1ad990ecf380e5f38d0d0f35b414be546260525b`)
**Review Type:** Initial review (concurrent with the final QA loop)

---

## Executive Summary

The branch has two parts. The tool-produced part (commit `6c5d51b5a`) moves `extensions/drm-copilot` to `extensions/drm-harness` with `git mv`, rewrites identity tokens in the extension surface, and rewrites old-folder path forms in every other surface; the lock-file commit `95c3dfa71` follows it. The hand-written part adds five TypeScript modules under `src/legacy-identity/` (identity map, pure migration planner, migration adapter, alias registrar, activation entry), wires the entry into `activate`, adds the coverage map, the README note, the guard marker, the tool data rows X-10 to X-13 and D-19, and updates the activation test doubles.

Evidence reviewed: the full diff; a path-set comparison of the apply commit against the apply report (884 non-identical paths in the commit; the only paths not in the report are the report file itself and the `package.json` delete-plus-add pairing of ED-9); the five new modules and their tests; the `extension.ts` diff; surface ownership of every pending-integration file; a re-run of the harness-generation drift check and the rename guard.

The design is small, typed, and host-injected, and the tests cover every scenario the spec names. Two defects block merge: the README deprecation note misstates what happens when the previous extension is installed after the new one activates, and the new TypeScript files have no recorded coverage figure.

**What changed:**
Five new production modules (67 to 156 lines), 11 lines of wiring in `src/extension.ts` (460 lines total), one `require` in `jest.config.cjs`, a five-entry coverage map, eleven new or updated test files, a nine-line README section, a two-key marker, and tool output across about 2600 paths.

**Top 3 risks:**
1. The README tells users that installing the previous extension after the new one keeps the aliases unregistered; in fact the aliases are registered in that session and the previous extension fails to activate (CR-1).
2. The new modules have per-file thresholds but no coverage run on the head (CR-2).
3. 31 tests are verified only by integration CI; one of them (`extension.push-down-claude-customizations.test.ts`) calls `activate`, which now also registers `drmCopilotExtension.*` aliases, so its behavior after the push-down child's rewrite is observable only in integration CI (CR-5).

**PR readiness recommendation:** **No-Go** until CR-1, CR-2, and CR-3 are resolved. CR-3 (PowerShell repo-wide coverage unmeasured at the head) was added after the `validate-feature-review-coverage` stop hook read the P3 selection-run coverage file.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocker | `extensions/drm-harness/README.md` | line 45, section `Deprecated command ids` | The sentence "When the previous extension is still installed after the new extension activates, the aliases are not registered, because the previous extension owns those ids" is inaccurate. `registerLegacyCommandAliases` checks `getExtension("DanMoisan.drm-copilot")` once at activation; if the previous extension is installed later, the aliases are already registered and the previous extension's activation fails on its own command ids in that session. The note omits that failure, which `spec.md` `## Constraints & Risks` requires it to document. | Replace the sentence with two statements: (a) when the previous extension is installed when the new extension activates, the aliases are not registered and the previous extension keeps its ids; (b) when the previous extension is installed after the new extension activates, its activation fails on its own command ids until the window is reloaded, and uninstalling it is the remedy. Keep the tokens `installed after the new extension activates` and `removed in the next release`, and keep every line naming the old prefix inside the section with the word `deprecated`. | User-facing documentation must state the behavior the code implements; the spec names this README note as the place the failure is documented. | `src/legacy-identity/command-aliases.ts` (single check at activation); `spec.md` line "If the old extension is installed after the new one activates, the old extension's activation fails on its own ids in that session; the README deprecation note documents this." |
| Blocker | `extensions/drm-harness/src/legacy-identity/*.ts`, `extensions/drm-harness/src/extension.ts` | whole files | No per-file line or branch coverage figure exists at the reviewed head for the five new modules or the modified `src/extension.ts` (AC-35). Task checks and phase gates ran Jest without `--coverage`; the only coverage summary under `extensions/drm-harness/coverage/` is from Phase 0. | Produce the coverage figures at the head (the final QA confirmation pass, or a jest-extension coverage run over the branch's test selection through the launcher) and record per-file line and branch percentages against `jest.legacy-identity-coverage.json` and the `src/extension.ts` entry. | Coverage verification is mandatory for every changed language; thresholds are 85% lines and 75% branches. | `phase-gate.P2.2026-12-06T11-22.md`, `phase-gate.P3.2026-12-06T11-50.md` (no coverage flags); no `evidence/qa-gates/final-*` file at review time. |
| Blocker | `artifacts/pester/powershell-coverage.xml` (PowerShell coverage population) | repo-wide figure | No full-suite PowerShell coverage run exists at the reviewed head. The only local file was written by the P3 selection run and reads 25.53% lines over the whole population; the `validate-feature-review-coverage` stop hook reads it as the repo-wide figure. All PowerShell changes are equal-line token substitutions (764/764), so a regression from the 97.04% baseline is not expected, but the figure is unmeasured. | Record the repo-wide PowerShell line coverage from the final-QC full Pester run at the remediated head, so that `artifacts/pester/powershell-coverage.xml` holds full-suite data, and cite the evidence file. | Repo-wide coverage per language must come from a full-suite run; the line floor is 85%. | `evidence/baseline/pester.2026-12-06T09-01.md` (97.04%); `phase-gate.P3.2026-12-06T11-50.md` (selection run). |
| Info | `extensions/drm-harness/src/extension.ts` | line 428 | `void legacyIdentity.migration` discards a promise that rejects when `inspect` throws or a memento `update` rejects; the rejection then surfaces as an unhandled rejection in the extension host log. | No change required for this item; the spec mandates `void` and the adapter documents when it rejects. A later change could attach a handler that writes the rejection to the output channel. | Behavior is spec-conformant and pinned by `activate returns while the migration promise is pending`. | `spec.md` `### Activation wiring`; `settings-migration.ts` TSDoc of `runSettingsMigration`. |
| Info | `extensions/drm-harness/src/legacy-identity/settings-migration.ts` | `migrateScope` | Copies within one scope run sequentially and a failed copy does not stop later copies; the marker is written only when all succeed. This matches the spec and the retry test. | None. | Confirms AC-25 and AC-26 semantics. | `settings-migration.test.ts` AC-25, AC-26 cases. |
| Info | `extensions/drm-harness/test/extension.push-down-claude-customizations.test.ts` | whole file (pending nodes 5 to 11) | The file calls `activate` through the updated harness and looks up `drmCopilotExtension.pushDownClaudeCustomizations`; after #1256 that id is also registered as an alias. The file is excluded locally as push-down-owned and pending integration; its post-rewrite behavior is verified only by integration CI. | No change in this item; confirm the file passes in integration CI after the push-down child (#1253) rewrites its ids. | Ownership and token were verified (push-down surface; `drmCopilotExtension.` at lines 184 to 293). | `pending-integration.2026-12-06T10-33.md`; `activation-callers.2026-12-06T11-28.md`. |
| Info | `.dev/active/1256-drm-harness-extension-and-mcp-identity/spec.md` | AC-36 | AC-36 is checked, but one `activate` caller is pending integration and two integration-lane callers run only in CI. | Treat AC-36 as confirmed only after integration CI. | Accuracy of the AC record. | `activation-callers.2026-12-06T11-28.md`. |
| Warning | `.claude/lib/epic-wave/EpicCrossDependency.psm1` | file length | 780 logical lines (tool token substitution only). | None in this item. | 700-line advisory tier. | `@(Get-Content).Count` |
| Warning | `extensions/drm-harness/resources/claude-customizations/.claude/lib/epic-wave/EpicCrossDependency.psm1` | file length | 780 logical lines (moved with the folder). | None in this item. | 700-line advisory tier. | `@(Get-Content).Count` |
| Warning | `extensions/drm-harness/resources/lib/epic-wave/EpicCrossDependency.psm1` | file length | 780 logical lines (moved with the folder). | None in this item. | 700-line advisory tier. | `@(Get-Content).Count` |
| Warning | `extensions/drm-harness/resources/claude-customizations/.claude/lib/regeneration/Invoke-RegenerationPath.ps1` | file length | 792 logical lines (moved with the folder). | None in this item. | 700-line advisory tier. | `@(Get-Content).Count` |
| Warning | `extensions/drm-harness/resources/claude-customizations/.claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1` | file length | 711 logical lines (moved with the folder). | None in this item. | 700-line advisory tier. | `@(Get-Content).Count` |
| Warning | `extensions/drm-harness/src/lib/push-down-integration/workflow-yaml-reader.ts` | file length | 712 logical lines (moved with the folder). | None in this item. | 700-line advisory tier. | `@(Get-Content).Count` |

No covered file in the diff exceeds 800 logical lines, and `config/file-size-baseline.json` is unchanged (empty `files` map). `src/extension.ts` is 460 lines and `extensions/drm-harness/jest.config.cjs` is below 700, as the spec requires.

---

## Implementation Audit

### Tool-produced sweep

#### What changed well

- The apply commit's non-identical path set equals the apply report's `## Files` and `## Cross-Surface References` lists (882 paths) plus the report file and the ED-9 `package.json` pairing artifact. No hand edit is mixed into the sweep apart from the one regenerated ledger line that `ledger-regeneration.2026-12-06T09-53.md` records.
- Bundle mirrors under `extensions/drm-harness/resources/` received the same rewrites as their sources; the reviewer's `Invoke-HarnessGeneration.ps1 -Check` reports no drift.
- Python, PowerShell, and Bash changes are equal-line token substitutions (211/211, 764/764, and 1/1 or 2/2 lines), so no executable structure changed outside the extension TypeScript.
- Protected spans hold: `drmoisan/drm-copilot` remains in `packages/mcp-server/package.json` and the README, as CC-d requires.
- The rename guard re-run passes with the extension marker: `PRODUCT_RENAME_GUARD_PASS: enforced=extension; full=false`.

### Legacy-identity modules (TypeScript)

#### What changed well

- `legacy-identity-map.ts` derives both pair lists from suffix arrays, so an alias can never drift from its new id; the map test pins the suffix set to `contributes.commands` (AC-27).
- `settings-migration-plan.ts` is pure, imports nothing from `vscode`, and returns discriminated `copy`/`skip` operations with typed reasons.
- `settings-migration.ts` catches only the `update` call, logs key and target, and leaves the scope marker unset; other failures propagate, as the plan's review checklist states.
- `command-aliases.ts` returns the forwarded command's promise, starts the warning with `void`, and skips registration entirely when the previous extension is present.
- `legacy-identity-activation.ts` takes a structural host type, so `extension.ts` passes `vscode` and tests pass doubles without casts.
- No `any`, no type assertion, no suppression, no new dependency.

#### Notes

- `runSettingsMigration` treats any defined marker value as present (`!== undefined`), which tolerates a future marker value change.
- In a multi-root workspace the folder-level report line repeats only until the workspace marker is written, which happens on the first activation with no failed copy.

### Tests

#### What changed well

- Every AC from AC-18 to AC-33 and US-AC-1 to US-AC-11 has a test whose title names it.
- No timer, wall-clock, or temporary-file API in any new test; the migration promise is awaited directly.
- The shared doubles in `test/legacy-identity/activation-test-doubles.ts` remove duplication across the nine callers.

#### Notes

- `readme-deprecation-note.test.ts` pins the fixed tokens but not the meaning of the conflict sentence; CR-1 is therefore not caught by a test. The remediation may add an assertion for the corrected statement.

---

## Remediation Triggers

- CR-1 (Blocker): README conflict-case sentence; see Findings Table row 1.
- CR-2 (Blocker): TypeScript coverage figures absent at the head; see Findings Table row 2.
- CR-3 (Blocker): PowerShell repo-wide coverage has no full-suite figure at the head (selection-run file reads 25.53%); see Findings Table row 3.
