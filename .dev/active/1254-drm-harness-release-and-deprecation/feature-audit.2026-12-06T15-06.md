# Feature Audit: drm-harness release surface and deprecation procedure (#1254)

---

**Audit Date:** 2026-12-06
**Feature Folder:** `.dev/active/1254-drm-harness-release-and-deprecation`
**Base Branch:** `origin/epic/drm-harness-rename-integration`
**Head Branch:** `feature/drm-harness-release-and-deprecation-1254`
**Work Mode:** `full-feature`
**Audit Type:** Re-review after the coordinator deferral (prior audit `feature-audit.2026-12-06T14-47.md` at `6082967994cb416b04a4c331604405644e25a2d9`; only feature-folder records changed since)

---

## Scope and Baseline

- **Base branch:** `origin/epic/drm-harness-rename-integration` (commit `9c174e78a545781ddd76a1835ca65cd977c701ab`)
- **Head branch/commit:** `feature/drm-harness-release-and-deprecation-1254` (commit `63075272e1c4ca7cdec1874fd9d664bce6a3be5b`)
- **Merge base:** `9c174e78a545781ddd76a1835ca65cd977c701ab`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt` (generated 2026-12-06 15:03:54 UTC for head `63075272e1c4ca7cdec1874fd9d664bce6a3be5b`)
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt`
  - Feature evidence: `.dev/active/1254-drm-harness-release-and-deprecation/evidence/**` (baseline, other, qa-gates)
  - Additional evidence: `artifacts/pester/powershell-coverage.xml`; `evidence/other/coordinator-deferral.2026-12-06T15-03.md`; `evidence/other/pending-integration.2026-12-06T14-59.md`; GitHub Actions run 47661901917 failed-job log and release workflow run lists (re-read by this review); prior review guard re-run and read-only npm registry queries (code unchanged since)
- **Feature folder used:** `.dev/active/1254-drm-harness-release-and-deprecation`
- **Requirements source:** `spec.md` and `user-story.md`
- **Work mode resolution note:** `issue.md` carries `- Work Mode: full-feature`, so `spec.md` and `user-story.md` are the AC sources. The `issue.md` "Acceptance Criteria (early draft)" section is not authoritative under this mode and was not evaluated.
- **Scope note:** Epic child of #1249 with `child_ci: integration_only` and fast mode: no child pull request exists, and criteria that need `pull_request` runs of the modified workflows are verified on the integration pull request. The `## Definition of Done` checklist in `spec.md` is not an acceptance-criteria section and is not counted.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `.dev/active/1254-drm-harness-release-and-deprecation/spec.md` — primary source (15 items)
- `.dev/active/1254-drm-harness-release-and-deprecation/user-story.md` — secondary source (8 items)

### From spec.md

1. The release surface was rewritten by running the rename tool in dry-run and then apply mode with the release surface selected; the dry-run report and the applied report are recorded as evidence, and no swept file contains a hand edit.
2. `publish-extension.yml`, `publish-mcp-npm.yml`, and `verify-published-releases.yml` reference `extensions/drm-harness` and `@danmoisan/drm-harness-mcp` where they reference the extension folder or package, and `scripts/dev-tools/run-actionlint.ps1` passes for each of them (local gate; output recorded as evidence).
3. `publish-extension.yml` publishes with `vsce publish --oidc`, the publish job grants `id-token: write`, and the file contains no `VSCE_PAT` reference; the new `PublishExtensionWorkflow.Tests.ps1` passes and asserts each of these.
4. `test_workflow_npm_token_guard.py` passes, and no workflow references `NPM_TOKEN` or `NODE_AUTH_TOKEN`.
5. The reconciliation floor excludes tags with a version less than or equal to the floor, reads the floor from `packages/mcp-server/package.json` at execution time, and is not hard-coded in the script, workflow, or tests; `Invoke-ReleaseReconciliation.Tests.ps1` covers floor equal to a tag, floor above all tags, empty tag list, invalid version string, and mixed tags, and passes.
6. `VerifyPublishedReleasesWorkflow.Tests.ps1` asserts that the registry sweep passes the floor to the reconciliation script, and passes.
7. Every test listed in section B7 has its recorded disposition applied, and each targeted Pester selection for the changed files passes; PowerShell line coverage of changed files is at least 85%, read from the coverage output.
8. The runbook in this feature folder lists the ordered publish, verify, and deprecate steps with a verification check per step, the recovery path for a red verify step, the first-publish window, the token-scope findings with an owner action per finding, the #723 context note, the #724 decision, and the handoff after the repository rename.
9. The runbook contains the npm deprecation command and message and the Marketplace deprecation request text specified in B5, and neither text appears in any file of the release surface.
10. `PUBLISHING.md` contains a new-name-only pointer section that refers to issue #1254, and its CI/CD section describes the existing workflows.
11. `CHANGELOG.md` has Keep a Changelog entries for the rename, the migration, the deprecated aliases, and the planned deprecation of the old listings, consistent with the merged extension child; the released `[0.0.1]` section is unchanged from its pre-sweep content.
12. No match of the old-name token set remains in the release surface outside the tool's exclusion mechanism; the release surface marker exists as the merged tool child specifies, and the guard passes for the release surface (guard output recorded as evidence).
13. No publish, tag push, `npm deprecate`, Marketplace deprecation request, or token change was performed by this child; no evidence artifact contains an absolute path or a secret value.
14. The mirror check is recorded: either a routed change request to the harness child or the evidence entry "no mirror update".
15. Workflow behavior of the modified publish and verify workflows on the integration PR (`pull_request` runs, packaging and tests) is green — pending integration CI.

### From user-story.md

16. The release workflows, release scripts, `PUBLISHING.md`, and `CHANGELOG.md` were rewritten by the rename tool (dry-run then apply) and reference the new extension folder and package; actionlint passes locally.
17. `publish-extension.yml` uses Marketplace Trusted Publishing (`--oidc`, `id-token: write`) with no `VSCE_PAT` reference, pinned by a new Pester suite.
18. The daily reconciliation ignores tags at or below the last pre-rename version, with the floor read from `packages/mcp-server/package.json` at execution time and boundary cases covered by tests.
19. The runbook in this feature folder gives the ordered publish, verify, and deprecate procedure with a verification check per step, the recovery path for a red verify step, the token-scope findings with an owner action each, and the exact npm and Marketplace deprecation texts.
20. `PUBLISHING.md` points to issue #1254 for the one-time procedure using new names only, and `CHANGELOG.md` describes the rename, the migration, the deprecated aliases, and the planned deprecation of the old listings.
21. No old-name token remains in the release surface outside the tool's exclusion mechanism, the release surface marker exists, and the guard passes for it.
22. No publish, tag push, deprecation, or token change was performed by this child.
23. Workflow behavior on the integration PR is green — pending integration CI.

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | Tool sweep dry-run then apply; reports recorded; no hand edit of swept files | PASS | `evidence/other/rename-dryrun.2026-12-06T13-27.md` + report (16 files, 78 occurrences, 2 renames, no cross-surface references); `rename-apply.2026-12-06T13-44.md` + report (apply changed exactly the dry-run set) | `git diff --name-status 9c174e78a..HEAD`; `md5sum` of the `[0.0.1]` section at base and head | One tool-rewritten line in the released `[0.0.1]` section was restored to its base text (executor decision 4). The section is byte-identical to the base (`301f899513093947d1924974ccd02159` at both), so the final diff contains no hand edit of swept content. |
| 2 | Three workflows reference the new folder and package; actionlint passes for each | PASS | Diff of the three workflows; `evidence/other/actionlint.*.md`; `evidence/qa-gates/final-static-powershell.2026-12-06T14-20.md` | `git grep -n drm-copilot HEAD -- .github/workflows/publish-*.yml .github/workflows/verify-published-releases.yml` (no match) | `publish-extension.yml` folder paths were already post-move on the base. |
| 3 | `--oidc`, `id-token: write`, no `VSCE_PAT`; suite passes and asserts each | PASS | `PublishExtensionWorkflow.Tests.ps1` (existing OIDC, permission, `VSCE_PAT`, tag-guard cases plus the added `needs` case); final full Pester gate 0 failed | read of the workflow and suite | The OIDC change and the suite already existed on the base (issue #724); the suite was extended rather than created (executor decision 5). The criterion's end state holds. |
| 4 | Token guard passes; no `NPM_TOKEN`/`NODE_AUTH_TOKEN` in workflows | PASS | `evidence/qa-gates/final-pytest-guard.2026-12-06T14-35.md` (70 passed) | `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_workflow_npm_token_guard.py` (read from evidence) | |
| 5 | Floor excludes tags at or below the floor; floor from the manifest at execution; not hard-coded in script, workflow, or tests; named cases covered and passing | PASS | `Select-TagVersionAboveFloor` (`-le $floor` dropped); `config/release-reconciliation-floor.json` = `2.0.4`; base manifest `version` = `2.0.4`; `evidence/other/floor-source.2026-12-06T14-01.md`; 11 floor cases in `Invoke-ReleaseReconciliation.Tests.ps1` | `git show 9c174e78a:packages/mcp-server/package.json`; read of the test file | "At execution time" is read as the child's execution, as spec B4 states ("read from that file at execution time on the integration base"); a run-time manifest read would rise with every bump (runbook decision). The value lives only in the data file. |
| 6 | Verify suite asserts the floor is passed and passes | PASS | `VerifyPublishedReleasesWorkflow.Tests.ps1` case "passes the version floor read from the data file to the reconciliation script"; final gate 0 failed | read of the test file | |
| 7 | B7 dispositions applied; targeted selections pass; changed-file line coverage at least 85% | PASS | Phase gates P1 (207 tests), P2 (78), P3 (492), all 0 failed; coverage from `artifacts/pester/powershell-coverage.xml`: 91.35%, 90.70%, 100%, 97.86%, 93.97% | awk over the coverage file | `CiChangeScopeWorkflow.Tests.ps1` recorded as unaffected in the plan; the packaging test renamed with the script. |
| 8 | Runbook: ordered steps with checks, recovery path, first-publish window, token findings with owner actions, #723 note, #724 decision, post-rename handoff | PASS | `release-and-deprecation.runbook.md` steps 1-12, decisions section, token table | read of the runbook | |
| 9 | Runbook holds the npm and Marketplace deprecation texts; neither appears in the release surface | PASS | Runbook steps 10 and 11 (verbatim npm command per B5) | `git grep -lE "This package was renamed|npm deprecate|Please mark DanMoisan" HEAD -- . ":!.dev"` (no match) | |
| 10 | `PUBLISHING.md` new-name pointer to #1254; CI/CD section describes existing workflows | PASS | `## First Release of the Renamed Listings`; `## CI/CD` describes `publish-extension.yml`, the tag push script, and `verify-published-releases.yml` | read of the file | |
| 11 | CHANGELOG entries for rename, migration, aliases, planned deprecation, consistent with the extension child; `[0.0.1]` unchanged | PASS | `[Unreleased]` `### Added` and `### Changed` bullets; wording matches `.dev/active/1256-drm-harness-extension-and-mcp-identity/spec.md` (migration once per scope without overwriting, aliases forward and warn, skipped while the old extension is installed, removed in the next release) | `md5sum` comparison of the `[0.0.1]` section | |
| 12 | No old-name token in the release surface outside the exclusion; marker exists; guard passes | PASS | `scripts/product-rename/enforced/release.json`; reviewer guard re-run `PRODUCT_RENAME_GUARD_PASS: enforced=extension,release; full=false`; CI job `product-rename-guard` success | `sh SCRATCH/r1254-guard.sh` (runs the guard; exit 0) | The exclusion is the whole `extensions/*/CHANGELOG.md` file. |
| 13 | No publish, tag push, deprecation, or token change; no absolute path or secret in evidence | PASS | Latest release workflow runs predate the branch; no new remote tags; new npm package absent (E404); old package not deprecated; feature-folder search for absolute paths returned no match | `gh run list --workflow ...`; `git ls-remote --tags origin ...`; `npm view ...` | Decision D2 verified. Registry and tag queries are from the prior review; this review re-read the release workflow run lists (all runs predate the branch) and confirmed no code or workflow change since. |
| 14 | Mirror check recorded | PASS | `evidence/other/mirror-check.2026-12-06T14-13.md` ("no mirror update") | read of the artifact | |
| 15 | Modified workflows green on the integration PR | UNVERIFIED | No run of the three workflows exists on this head; deferred to the integration pull request into `main` by the coordinator decision of 2026-12-06T15:02:07Z (`evidence/other/coordinator-deferral.2026-12-06T15-03.md`) | `gh run list --workflow <file> --limit 1` | Pending integration CI; left unchecked; not blocking under the deferral. |
| 16 | Tool rewrote workflows, scripts, PUBLISHING, CHANGELOG; new folder and package; actionlint passes | PASS | Same evidence as rows 1 and 2 | as rows 1-2 | |
| 17 | Trusted Publishing with no `VSCE_PAT`, pinned by a new Pester suite | PASS | Same evidence as row 3 | as row 3 | The suite pre-existed and was extended. |
| 18 | Reconciliation ignores tags at or below the last pre-rename version; floor from the manifest at execution; boundary cases tested | PASS | Same evidence as row 5 | as row 5 | |
| 19 | Runbook procedure, checks, recovery path, token findings, exact deprecation texts | PASS | Same evidence as rows 8 and 9 | as rows 8-9 | |
| 20 | PUBLISHING pointer and CHANGELOG entries | PASS | Same evidence as rows 10 and 11 | as rows 10-11 | |
| 21 | No old-name token outside the exclusion; marker exists; guard passes | PASS | Same evidence as row 12 | as row 12 | |
| 22 | No publish, tag push, deprecation, or token change | PASS | Same evidence as row 13 | as row 13 | |
| 23 | Workflow behavior on the integration PR is green | UNVERIFIED | Same as row 15 | as row 15 | Pending integration CI; left unchecked. |

---

## Summary

**Overall Feature Readiness:** READY (child scope; two criteria pending integration CI)

Every criterion that can be verified on this branch passes. The two remaining criteria (spec item 15, user-story item 8) need the integration pull request runs; under the coordinator deferral recorded at 2026-12-06T15:02:07Z (`evidence/other/coordinator-deferral.2026-12-06T15-03.md`) they are pending integration CI, unchecked, and not blocking for this child. No remediation is required.

**Criteria summary:**
- **PASS:** 21 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 2 criteria
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. Spec item 15 and user-story item 8: the `pull_request` runs of `publish-extension.yml`, `publish-mcp-npm.yml`, and `verify-published-releases.yml`, and the `CI` run, on the integration pull request into `main`.
2. Cross-surface CI failures owned by other rename children (5 TypeScript suites, 1 Python test) must be cleared before the integration pull request can be green; they are not attributable to this branch. This review re-verified each failing node of run 47661901917 against the branch diff (no failing test file is changed by the branch or reads a file the branch changes; the `orchestration-handoff-authority-service-binding.test.ts` mismatch comes from mixed tokens already in the base test file).

**Recommended follow-up verification steps:**

1. On the integration pull request, confirm green `pull_request` runs of the three release workflows and of `CI`, then check off spec item 15 and user-story item 8 at that gate.
2. Before the first release, confirm that the residual child has swept `scripts/ci/Wait-PinnedMcpServerVersion.ps1` (it still defaults to the old package name and is run by the `publish-extension.yml` gate step).

---

## Acceptance Criteria Check-off

Per the acceptance-criteria tracking rules:
- Criteria evaluated as **PASS** may be checked off in the authoritative source file(s) if they are represented as markdown checkboxes and are not already checked.
- Criteria evaluated as **PARTIAL**, **FAIL**, or **UNVERIFIED** must remain unchecked.
- If the source uses prose or numbered requirements instead of checkbox items, do not rewrite the source file; record status only in this audit.

### AC Status Summary

- Source: `.dev/active/1254-drm-harness-release-and-deprecation/spec.md`, `.dev/active/1254-drm-harness-release-and-deprecation/user-story.md`
- Total AC items: 23
- Checked off (delivered): 21
- Remaining (unchecked): 2
- Items remaining: spec.md "Workflow behavior of the modified publish and verify workflows on the integration PR (`pull_request` runs, packaging and tests) is green — pending integration CI."; user-story.md "Workflow behavior on the integration PR is green — pending integration CI."

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `.dev/active/1254-drm-harness-release-and-deprecation/spec.md` | 15 | 14 | 1 | Checkbox-backed; item 15 pending integration CI |
| `.dev/active/1254-drm-harness-release-and-deprecation/user-story.md` | 8 | 7 | 1 | Checkbox-backed; item 8 pending integration CI |

No source-file checkbox change was made by this review: every criterion evaluated PASS was already checked by the executor, and each was independently re-verified above. The two UNVERIFIED criteria remain unchecked as pending integration CI; their check-off belongs to the integration pull request green gate.
