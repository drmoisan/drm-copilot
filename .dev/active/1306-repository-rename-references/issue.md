# repository-rename-references (Issue #1306)

- Date captured: 2026-12-11
- Author: repository owner
- Status: Promoted -> .dev/active/1306-repository-rename-references/ (Issue #1306)

- Issue: #1306
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1306
- Last Updated: 2026-12-11
- Work Mode: minor-audit

## Problem / Why

The GitHub repository was renamed from `drmoisan/drm-copilot` to `drmoisan/drm-harness` (rename runbook Stage 2). Live files still name the old repository:

- npm refuses the next release unless `repository.url` matches the new name exactly.
- Reference-mode push-down callers would call reusable workflows in the old repository, and GitHub does not forward `uses:` references.
- The legacy-name scanner and the product rename guard exempt the old repository name, which was correct only until the rename.

## Proposed Behavior

Every live reference names `drmoisan/drm-harness`. The scanner reports a destination file that still names the old repository, and the guard reports the old name everywhere except records and test fixtures. Records and fixtures that use the old name as sample data stay unchanged.

## Acceptance Criteria

- [ ] `repository.url`, `bugs.url`, and `homepage` in `extensions/drm-harness/package.json` and `packages/mcp-server/package.json` name `drmoisan/drm-harness`.
- [ ] `CI_HARNESS_REPOSITORY` is `drmoisan/drm-harness`, and reference-mode callers render it in `uses:` lines and in the `harness_repository` input.
- [ ] The three `.devcontainer` files, the push-down `reference` mode text in the extension README, and the four copies of the `execution-environment` skill name `drmoisan/drm-harness`, and the harness generation check reports no drift.
- [ ] The legacy-name scanner reports a `uses:` line that names the old repository and does not report one that names the current repository.
- [ ] Validate rule V4 accepts a reference-mode job that names the repository by its current or its old name, and rejects an unrelated repository.
- [ ] The protected span of the old repository name in `scripts/product-rename/rename-mapping.json` applies only to `.dev/**`, `extensions/*/test/**`, and `tests/**`, the guard reports the old name elsewhere, and the guard passes on the repository.
- [ ] The extension changelog states the change and the destination action.
- [ ] The extension and Pester suites pass, and no release is published and no tag is pushed.

## Constraints & Risks

- Test fixtures that use the old name as sample data stay unchanged; two orchestration-handoff fixtures are bound by hashes.
- A destination caller that was edited by hand keeps the old repository name until its owner changes it.

## Test Conditions to Consider

- [ ] Scanner, V4, caller rendering, and mapping parity (Jest)
- [ ] Mapping, rewrite, and guard behavior of the limited span (Pester)

## Next Step

- [ ] Promote to GitHub issue (feature request template)
- [ ] Create `.dev/active/repository-rename-references/` folder from the template
