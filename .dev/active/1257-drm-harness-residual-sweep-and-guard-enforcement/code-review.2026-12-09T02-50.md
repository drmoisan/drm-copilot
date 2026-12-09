# Code Review: drm-harness residual sweep and guard enforcement (#1257), re-audit after remediation cycle 1

**Review Date:** 2026-12-09 (UTC)
**Base:** `epic/drm-harness-rename-integration` (merge base `06332e613e1d90897fd2a067253747cfbc2a1348`)
**Head:** `5f9e6b6ed370954ffbb2e2ebe3678f921972232e`
**Feature Folder:** `.dev/active/1257-drm-harness-residual-sweep-and-guard-enforcement`

## Executive Summary

CR-1 to CR-5 and the earlier Minor documentation finding are closed. No Blocker remains. CR-6 and CR-7 are UNVERIFIED and non-blocking for this child under a coordinator decision. Two Minor findings and three Info rows are recorded.

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|----------|------|----------|---------|----------------|-----------|----------|
| Deferred (UNVERIFIED) | .github/workflows/ci.yml; .github/workflows/_drm-harness-extension-tests.yml | renamed workflow and job | CR-6: no green run of the modified workflows exists on this branch. | Require a green `ci.yml` run, including `drm-harness-extension-tests`, on the integration PR head. | modified-workflow-needs-green-run, deferred by the epic coordinator. | `gh run list` is empty; coordinator-decision-cr6-cr7.2026-12-07T16-39.md |
| Deferred (UNVERIFIED) | .devcontainer/post-create.sh; tests/shell/*.bats | shell-coverage job | CR-7: no Bats + kcov CI result exists. | Require a green shell-coverage job on the integration PR head. | Same decision. | pending-integration.2026-12-07T17-03.md. The reviewer's local run of the two changed bats files passed 6 of 6, for information only |
| Minor | scripts/product-rename/enforced/residual.json; full.json | commits 461118915, 2b7ea5334 | CR-8: the markers were committed after a dry run that still reported the extension changelog, so the order in spec criterion S15 was not followed. | None on this branch; keep the deviation recorded. | A later commit cannot change the order. Guard and dry run are both clean at the head. | zero-change-run.2026-12-06T21-18.md; reviewer runs at head |
| Minor | scripts/bash/shell_qc_lib.sh; .devcontainer/post-create.sh | discovery roots | CR-9: post-create.sh is outside the shell-coverage discovery roots, so a green job for CR-7 will not measure its changed lines. Pre-existing. | Decide separately whether `.devcontainer/` joins the roots. | The deferral should not be read as later coverage of this file. A pytest contract case, shfmt, and shellcheck check it today. | `discover_shell_scripts` roots and kcov include pattern; pending-integration.2026-12-07T17-03.md |
| Info | extensions/drm-copilot/package.json (on main) | merge with origin/main | Main changed this manifest, which the epic moved. A trial merge reports a modify/delete conflict there, while the lockfile change merges into `extensions/drm-harness/`. | In the integration main sync, port the dependency change to `extensions/drm-harness/package.json` so manifest and lockfile agree. | Not caused by this branch. A conflicting pull request gets no CI run, which would delay CR-6 and CR-7. | `git merge-tree` run by the reviewer |
| Info | scripts/dev-tools/DrmHarnessPromptSupport.ps1 | line 165 | One swept line is uncovered. The file is at 35/40 lines (87.5%), as before. | None required. | Above the threshold, no regression. | powershell-coverage.xml |
| Info | tests/scripts/dev_tools/test_host_environment_contracts.py | new test function | One Python test was added to an existing module, although the spec says no new Python. | None. | The previous remediation inputs named this pytest suite as an option for the CR-5 test; there is no new module or production Python. | branch diff |

No covered file reaches 700 logical lines; the largest is ProductRename.Mapping.psm1 at 586.

## Closure of the Previous Findings

| Finding | Status | Verification |
|---|---|---|
| CR-1 ledger replay | Closed | Both PRC-LEDGER nodes are `Passed` in the JUnit report of the full run. Recording #1252 in entry 0017 alone also cleared the errors of 0015 and 0010 |
| CR-2 entry-script coverage | Closed | 9/9 lines. Five cases, including bound empty values, which a truthiness check would fail |
| CR-3 zero-change run | Closed | Reviewer dry run at head: 0, 0, 0, with no failed lookup |
| CR-4 count defect | Closed | Ordinal dictionary; fail-before run recorded. The report module reads the counts by key and does not merge them again |
| CR-5 workspace path | Closed | The profile line is written from the resolved `WORKSPACE_DIR`; the reviewer ran the `printf` form with a Codespaces path and it produced the expected line |
| TROUBLESHOOTING.md volume name | Closed | Text now uses `${localWorkspaceFolderBasename}-workspace` |

## Language Notes

- PowerShell: the `.venv` default still derives from the script location, not from a supplied root.
- Python: the added test is typed and reads one repository file.
- TypeScript: one swept test file.
- Workflows: file name, `name:`, job id, `uses:`, `needs:`, and the CiRequiredGate.psm1 job list agree.

## Readiness Recommendation

Go for the merge into the integration branch. The integration pull request into main must not merge until CR-6 and CR-7 are green.
