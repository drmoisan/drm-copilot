# Remediation Inputs: #1256 feature review (initial review)

- Timestamp: 2026-12-06T11-52
- Branch: `feature/drm-harness-extension-and-mcp-identity-1256` at `1ad990ecf380e5f38d0d0f35b414be546260525b`
- Base: `epic/drm-harness-rename-integration`, merge base `e866c466fe6eab1524b2ce60a8773a327213a9ba`
- Run context: epic #1249 child, `child_ci: integration_only`, `review_mode: concurrent` (final QA loop [P4-T1] to [P4-T3] running in the same worktree); no child pull request and no child CI run.

Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: light
Remediation-Mode: light

## Source audit artifacts

- `.dev/active/1256-drm-harness-extension-and-mcp-identity/policy-audit.2026-12-06T11-52.md` (PA-1, PA-2, PA-3)
- `.dev/active/1256-drm-harness-extension-and-mcp-identity/code-review.2026-12-06T11-52.md` (CR-1, CR-2, CR-3; Info and Warning rows are non-blocking)
- `.dev/active/1256-drm-harness-extension-and-mcp-identity/feature-audit.2026-12-06T11-52.md` (FA-1, FA-2, FA-3; AC-35 open)
- PR context: `artifacts/pr_context.summary.txt`, `artifacts/pr_context.appendix.txt` (head `1ad990ecf`)

## Remediation-required findings

### F1 (PA-1, CR-1, FA-1) - README deprecation note misstates the previous-extension conflict case

- Severity: Blocking
- Remediability: autonomous
- Remediability-Evidence: the fix is a one-sentence README correction inside the existing `Deprecated command ids` section plus an assertion in the existing README test; it needs no external system, owner decision, or CI result.
- Finding-Scope: contained
- File/location: `extensions/drm-harness/README.md` line 45; `extensions/drm-harness/test/legacy-identity/readme-deprecation-note.test.ts`.
- Problem: the sentence says the aliases are not registered when the previous extension is installed after the new extension activates. `registerLegacyCommandAliases` checks `getExtension("DanMoisan.drm-copilot")` once at activation, so in that session the aliases are registered and the previous extension's activation fails on its own command ids. `spec.md` `## Constraints & Risks` requires the README note to document that failure.
- Action: state (a) when the previous extension is installed when the new extension activates, the aliases are not registered; (b) when the previous extension is installed after the new extension activates, its activation fails on its own command ids in that session; reload the window or uninstall the previous extension. Keep the tokens `removed in the next release` and `installed after the new extension activates` in the section; keep every line that names the old prefix inside the section with the word `deprecated`; add no other old-name token. Optionally add a README test assertion that the section states the previous extension's activation fails.
- Verification: `readme-deprecation-note.test.ts` passes; a post-edit `-Surface extension` dry run lists no README rewrite; `Invoke-ProductRenameGuard.ps1` exits 0.

### F2 (PA-2, CR-2, FA-2) - TypeScript coverage not measured at the head for the new modules

- Severity: Blocking
- Remediability: autonomous
- Remediability-Evidence: the figures are produced on the branch by a jest-extension coverage run through the launcher (the final QA confirmation pass already running, or a selection run over the branch's test files); no external system or owner decision is involved.
- Finding-Scope: contained
- File/location: `extensions/drm-harness/src/legacy-identity/command-aliases.ts`, `legacy-identity-activation.ts`, `legacy-identity-map.ts`, `settings-migration-plan.ts`, `settings-migration.ts`, and `extensions/drm-harness/src/extension.ts`; thresholds in `extensions/drm-harness/jest.legacy-identity-coverage.json` and `jest.config.cjs`.
- Problem: task checks and phase gates P2 and P3 ran Jest without `--coverage`; no per-file line or branch figure exists at the reviewed head, so AC-35 cannot be evaluated.
- Action: record per-file line and branch coverage for the six files at the remediated head in an evidence file under `evidence/qa-gates/`, read from the final-QC coverage run or a launcher run `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage <branch test selection>`. If any file is below 85% lines or 75% branches, add tests for the uncovered paths. Check off AC-35 when every threshold passes.
- Verification: evidence file lists each of the six files at or above 85% lines and 75% branches; the Jest run exits 0 with the coverage thresholds applied.

### F3 (PA-3, CR-3, FA-3) - PowerShell repo-wide coverage has no full-suite figure at the head

- Severity: Blocking
- Remediability: autonomous
- Remediability-Evidence: the figure is produced on the branch by the full Pester run of the final QA loop through the launcher, which writes `artifacts/pester/powershell-coverage.xml`; no external system or owner decision is involved.
- Finding-Scope: contained
- File/location: `artifacts/pester/powershell-coverage.xml` (currently the P3 selection-run output, 25.53% lines over the whole population); baseline 97.04% in `evidence/baseline/pester.2026-12-06T09-01.md`.
- Problem: repo-wide coverage must come from a full-suite run; none exists at the head, and the `validate-feature-review-coverage` stop hook reads the selection-run file as the repo-wide figure.
- Action: run the full Pester suite with coverage through the launcher in the final QA loop (`sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester`) at the remediated head, so the coverage file holds full-suite data, and record the repo-wide line figure in an evidence file under `evidence/qa-gates/`. Do not run a Pester selection afterwards without re-running the full suite, because a selection overwrites the same file.
- Verification: the evidence file records repo-wide PowerShell line coverage at or above 85% (baseline 97.04%) at the final head, and `artifacts/pester/powershell-coverage.xml` is that run's output.

## Light Fix Tasks

- [ ] [P0-T1] Correct the previous-extension conflict sentence in `extensions/drm-harness/README.md` (finding F1) and extend `extensions/drm-harness/test/legacy-identity/readme-deprecation-note.test.ts` to assert the corrected statement; run the README test, a `-Surface extension` dry run, and the rename guard.
- [ ] [P0-T2] Record per-file line and branch coverage for `extensions/drm-harness/src/legacy-identity/*.ts` and `extensions/drm-harness/src/extension.ts` at the remediated head (finding F2) under `evidence/qa-gates/`, add tests for any file below threshold, and check off AC-35 in `spec.md` when every threshold passes.
- [ ] [P0-T3] Record the repo-wide PowerShell line coverage from a full Pester run at the remediated head (finding F3) in an evidence file under `evidence/qa-gates/`, leaving `artifacts/pester/powershell-coverage.xml` as that full-suite run's output.

## Non-blocking items

- Code review Info: `void legacyIdentity.migration` in `src/extension.ts` line 428 leaves a rejection unhandled in the extension host log; spec-mandated.
- Code review Info: AC-36 is checked while one `activate` caller (`extension.push-down-claude-customizations.test.ts`) is pending integration and two integration-lane callers run only in CI; confirm on integration CI.
- Code review Warning rows: six tool-moved files at 711 to 792 logical lines (advisory tier only).
- All 31 pending-integration nodes meet the orchestrator criterion; no action.

## Do not do

- Do not edit any swept content, any file under `tests/scripts/product-rename/`, or any file owned by another surface.
- Do not check off AC-40 to AC-43, US-AC-15, or US-AC-16 before integration CI succeeds.
- Do not run the full test suite for this remediation; use the README test, the coverage selection, and the guard.
