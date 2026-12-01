# epic-fast-mode-direct-child-merge (Issue #1246)

- Date captured: 2026-11-28
- Author: Dan Moisan
- Status: Promoted -> .dev/active/1246-epic-fast-mode-direct-child-merge/ (Issue #1246)

- Issue: #1246
- Issue URL: https://github.com/drmoisan/drm-copilot/issues/1246
- Last Updated: 2026-11-28
- Work Mode: full-feature

## Problem / Why

Owner instruction, 2026-11-28: "For epics specifically, there should be a toggle for fast mode. In fast mode, CI should not be required into the integration branch. only the final merge into main should require CI."

Owner decision 2026-11-28: fast mode skips child pull requests entirely. The child pushes its branch after final QC and feature review, and the epic orchestrator merges it into the integration branch directly, as was done once for #1220 under the 2026-11-24 waiver. `child_ci: integration_only` (#1233, reduction 0015) still opens a child PR, and `.github/workflows/ci.yml` runs on every pull request into `epic/**`.

## Proposed Behavior

- A toggle: manifest key `fast_mode: true` and a `--fast` argument to `/epic-plan` and `/epic-run`; default off.
- Under fast mode: the child records final-QC evidence and a concurrent review, pushes, and opens no PR; the epic orchestrator merges the child head into the integration branch with `git merge --no-ff`, verifies the local QC record and review at that head (the #1233 `local_qc_gate` checks), and records the merge commit. No child CI runs.
- The integration PR to `main` is unchanged and requires a full green `CI` run.
- `fast_mode: true` implies `child_ci: integration_only`.

## Acceptance Criteria (early draft)

- [ ] The toggle is parsed from the manifest and the skill argument and recorded in the epic checkpoint and each child checkpoint.
- [ ] The merge gate admits a direct child merge into the integration branch only under fast mode and only with a verified `local_qc_gate` and review at the merged head; it denies otherwise.
- [ ] Validators (Python, TypeScript, PowerShell) and the completion-consistency hooks accept a child with no PR under fast mode.
- [ ] The integration PR to `main` still requires green CI.
- [ ] A process-reduction ledger entry records the change with revert steps.

## Constraints & Risks

- Builds on #1233; reuse its `local_qc_gate` record and merge-gate helper.
- PowerShell for hooks; existing Python validators are extended, no new Python.
- Claude, Codex, Copilot, and bundle surfaces stay in parity through the generator.

## Test Conditions to Consider

- [ ] Fast mode on and off; missing local QC record; review at a stale head.
- [ ] Integration PR gate unchanged.

## Next Step

- [ ] Promote to GitHub issue (feature request template)
