# Remediation Inputs: #1252 feature review (initial review)

- Timestamp: 2026-12-06T17-05
- Branch: `feature/drm-harness-harness-sources-regeneration-1252` at `9610fdb313620d34bdfbe1b3495f1aa9e45ecde1` (reviewed code head `fab8a83d5`)
- Base: `origin/epic/drm-harness-rename-integration`, merge base `9c174e78a545781ddd76a1835ca65cd977c701ab`
- Run context: epic #1249 child, surface `harness`, `child_ci: integration_only`; no child pull request and no child CI run.

Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: light

## Source audit artifacts

- `.dev/active/1252-drm-harness-harness-sources-regeneration/policy-audit.2026-12-06T17-05.md` (PA-1)
- `.dev/active/1252-drm-harness-harness-sources-regeneration/code-review.2026-12-06T17-05.md` (CR-1; Warning and Info rows are non-blocking)
- `.dev/active/1252-drm-harness-harness-sources-regeneration/feature-audit.2026-12-06T17-05.md` (all 24 AC PASS)
- PR context: `artifacts/pr_context.summary.txt`, `artifacts/pr_context.appendix.txt` (head `9610fdb31`)

## Remediation-required findings

### F1 (PA-1, CR-1) - bats suite reading the changed `.github/codex` scripts was not run and two cases are unrecorded

- Severity: Blocking
- Remediability: autonomous
- Remediability-Evidence: the fix runs existing bats files through a `sh` script on the branch and appends evidence and a pending-integration addendum in the feature folder; it edits no product file and needs no external system, owner decision, or CI result.
- Finding-Scope: contained
- File/location: `.github/codex/codex-web-setup.sh`, `.github/codex/codex-web-maintenance.sh`; tests `tests/shell/test_codex_web_setup_source_safety.bats` (case `codex-web-setup.sh naming banner uses drm-copilot`), `tests/shell/test_codex_web_setup_pypi_connectivity.bats` (case `codex-web-maintenance.sh naming banner uses drm-copilot`), `tests/shell/test_codex_web_setup_apt_helpers.bats`; record `evidence/other/pending-integration.2026-12-06T15-12.md`; `evidence/qa-gates/self-review.2026-12-06T16-50.md` row 3C.
- Problem: the harness sweep renamed both banners, so the two cases fail at the head (`grep -c` returns 0 for both old banners). The bats files were in no task check, phase gate, or final QA run; the two cases are not in the pending-integration record; no kcov line-coverage figure exists for the two changed scripts; the self-review states the scripts have no bats tests.
- Action: (1) run the three `tests/shell/test_codex_web_setup_*.bats` files with kcov through a `sh` script under SCRATCH (WSL route), and record exit code, case results, and kcov line coverage of both scripts in a new `evidence/qa-gates/bats-codex-web.<timestamp>.md`; (2) append an addendum to the pending-integration record (append-only, clock timestamp) listing the two failing cases as residual-owned (`tests/shell/**` is claimed by no surface, so the `residual` fallback owns it), token `drm-copilot setup:` / `drm-copilot [maintenance]` versus the renamed harness-owned banners; also correct the coverage-note count (290, not 291); (3) write a new append-only evidence note correcting self-review row 3C. Do not edit the bats files or the scripts. If WSL cannot run bats or kcov, record the attempt, its exit code, and the static `grep` result, and list the shell-coverage job as pending integration CI.
- Verification: the evidence file shows every non-listed bats case passing; the two cases appear in the pending-integration addendum; kcov line coverage for the two scripts is recorded or its unavailability is documented with the attempted command and exit code.

## Light Fix Tasks

- [x] [P0-T1] Run `tests/shell/test_codex_web_setup_*.bats` with kcov through a SCRATCH `sh` script against `.github/codex/codex-web-setup.sh` and `.github/codex/codex-web-maintenance.sh` (finding F1), record results and per-script kcov line coverage in `evidence/qa-gates/`, append the two residual-owned banner cases (and the 290 count correction) to `evidence/other/pending-integration.2026-12-06T15-12.md` as a timestamped addendum, and add an append-only note correcting self-review row 3C.

## Non-blocking items

- Code review Warning: no Jest run at the final QA loop; run the `jest-extension` tests that read `extensions/drm-harness/resources/` in the same cycle and list any rename-token failure as pending integration.
- Code review Info: receipt writer const `drm-harness-docs` changes validation of receipts written by the previous product; confirm at epic level.
- Code review Info: the brief names renamed CI contexts that the residual-owned workflows do not yet produce.
- Code review Info: integration tip advanced by the python (#1251) and release (#1254) merges; merge is clean; sync and re-run the 20 deselected pytest nodes and the four group D Pester cases before the integration PR.
- All 322 recorded pending-integration nodes are correctly classified; no reclassification is needed.

## Do not do

- Do not edit swept content, any file under `tests/shell/`, or any file owned by another surface.
- Do not edit or delete existing evidence; append only.
