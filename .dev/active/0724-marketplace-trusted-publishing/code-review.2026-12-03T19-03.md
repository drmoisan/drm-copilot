# Code Review: marketplace-trusted-publishing (#724), reaudit after remediation cycle 1

**Review Date:** 2026-12-03
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/0724-marketplace-trusted-publishing`
**Base Branch:** `main`
**Head Branch:** `bug/marketplace-trusted-publishing-724` (head `9a44f1d128d24f0e7c4f37c12a8735b1e56daf52`)
**Review Type:** Reaudit after remediation cycle 1 (CI-failure cycle)

---

## Executive Summary

The branch replaces PAT authentication in the `publish` job of `.github/workflows/publish-extension.yml` with Marketplace Trusted Publishing, updates `README.md` and `extensions/drm-copilot/PUBLISHING.md`, and adds a seven-case Pester suite. The prior review (head `d8ec28f60`) found no blocking issue. CI then failed in the NPM Audit Gate for all three manifests on advisories published after the last green run on `main`. Remediation cycle 1 (commit `9a44f1d12`) updates only the three lockfiles. I read the lockfile diff in full and the resolved entries at the head.

**What changed in this cycle:**
- `package-lock.json` and `extensions/drm-copilot/package-lock.json`: cross-spawn 7.0.6 to 7.1.2, minimatch 11.0.3 to 11.0.10, glob 14.0.3 to 14.0.7, `@isaacs/nonrecursive-glob-match` 1.0.3 to 1.1.0 (glob's dependency), glob's declared minimatch range `^11.0.2` to `^11.0.5`, and one transitive `engines.node` string `18 || 20 || >=22` to `20 || >=22`. Each file changes 15 lines in and 15 out.
- `packages/mcp-server/package-lock.json`: cross-spawn 7.0.6 to 7.1.2 only (3 lines in, 3 out).
- No `package.json`, no `config/npm-audit-exceptions.json`, and no source or test file changed. Integrity hashes were replaced together with each version and resolved URL.

**Top 3 risks:**
1. The lockfiles were regenerated on Windows; the Linux CI run at the new head is the final confirmation of the audit gate (pending-CI).
2. The `engines.node` tightening of one transitive package excludes Node 18; the repository's workflows run Node 20 or later and no `package.json` declares a Node engine, so no consumer is affected.
3. Live Marketplace publishing is proven only by the next tagged release (owner-configured trust policy; unchanged risk from the prior review).

**PR readiness recommendation:** **Go** - no blocking finding; AC-7 awaits the PR runs.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Info | `package-lock.json`, `extensions/drm-copilot/package-lock.json` | one transitive `engines.node` entry | The node engine string tightens from `18 \|\| 20 \|\| >=22` to `20 \|\| >=22`. | None. | Repository workflows use Node 20 and later; no `package.json` pins a Node engine. | `git diff` of both lockfiles; `publish-extension.yml` uses `node-version: "20"`. |
| Info | `config/npm-audit-exceptions.json` | picomatch entry | The audit gate reports the picomatch exception as unused. | None in this item. | Not touched by the branch; informational output of the gate. | `evidence/qa-gates/self-review.2026-12-03T19-01.md`. |
| Info | `.dev/active/0724-marketplace-trusted-publishing/evidence/other/preflight-fixes.2026-12-03T17-52.md` | filename stamp | Known deviation D-5: stamp 17-52 differs from the recorded write time 17:49Z. | None. Evidence is append-only. | A rewrite would breach the append-only rule. | File status `A` in the branch diff. |
| Info | `.github/workflows/publish-extension.yml` | publish step | `vsce` is unpinned (spec decision D-3). | None. | Recorded and accepted in `spec.md` Risks. | `spec.md` Risks. |

No Blockers or Major findings.

---

## Implementation Audit

### Dependency remediation audit

#### What changed well

- The fix is lockfile-only and non-breaking. No `--force` was used and no `package.json` range changed (`git diff --name-only 7946c1f07..HEAD` lists no `package.json`).
- No waiver was added: `config/npm-audit-exceptions.json` is absent from the diff, and the required change in the inputs file prohibited one.
- Patched versions meet the stated floors: cross-spawn 7.1.2 (floor 7.1.2), minimatch 11.0.10 (floor 11.0.10), glob 14.0.7 (floor 14.0.7). Each lockfile has exactly one `node_modules/` entry for each of these packages, so no older copy remains. The mcp-server lockfile has no minimatch or glob entry.
- The change is the minimal set: the dependency of glob moved with it (`@isaacs/nonrecursive-glob-match` 1.1.0, declared `^1.1.0` in glob 14.0.7), which is consistent with the registry metadata for glob 14.0.7.
- Verification used the repository's own gate (`scripts/ci/Invoke-NpmAuditGate.ps1`) rather than a bare `npm audit`: before-fix records fail with exit 1, after-fix records pass with exit 0, in each manifest.

#### Install and build safety

- `npm ci` and the compile or build steps pass for all three manifests (`task-check.R1-P1-T5` to `T7`); `git status --porcelain` was identical before and after, so `sync:ci-workflows` rewrote no bundle workflow.
- The cycle selection (Pester audit-gate suites, three Jest push-down suites that name `package-lock.json`) passes: 111 and 65 tests, 0 failures (`task-check.R1-P1-T8`).

### PowerShell implementation audit (unchanged files)

- `tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1` is unchanged since the prior review: `Set-StrictMode -Version Latest`, `$script:` state only, text partitions guarded against an empty match. The prior PASS holds.

### Workflow and documentation audit (unchanged files)

- The workflow, `README.md`, and `PUBLISHING.md` are unchanged since the prior review (`git diff --name-status d8ec28f60..HEAD` shows no modification of them). Permissions are scoped to the `publish` job, `--oidc` is present once, no `VSCE_PAT` or `--pat` remains in `.github/`, and no `environment:` key exists. The prior PASS holds.
- Tonality: the new evidence prose is factual and neutral.

---

## Test Quality Audit

No test file changed in the cycle. The seven-case suite keeps its discrimination record (`evidence/regression-testing/fail-before.2026-12-03T18-09.md`: 3 pass, 4 fail before the fix). For the lockfile change the discriminating evidence is the before and after gate records: `audit-gate-before-*` (exit 1) against `task-check.R1-P1-T1` to `T3` (exit 0).

### Reviewed test and QA artifacts

- `evidence/qa-gates/phase-gate.R1-P1.2026-12-03T19-00.md` - remediation gate, EXIT_CODE 0, one pass, no restart.
- `evidence/qa-gates/self-review.2026-12-03T19-01.md` - cycle self-review, no FAIL row.
- `evidence/remediation-baseline/audit-gate-before-root.2026-12-03T18-52.md` and the extension and mcp-server counterparts - expected-fail records.
- `evidence/other/task-check.R1-P1-T1.2026-12-03T18-53.md` to `T8` - per-task results.
- `evidence/other/scope-check.R1.2026-12-03T18-54.md` - cycle scope is the three lockfiles.
- `evidence/qa-gates/final-qc-pester.2026-12-03T18-32.md` and `coverage-comparison.2026-12-03T18-33.md` - full gate at the earlier head, unaffected by lockfile-only changes.

### Quality assessment prompts

- **Determinism:** unchanged tests; lockfile content is fixed text.
- **Isolation:** unchanged.
- **Speed:** cycle selection ran in about 109 s wall-clock for Pester.
- **Diagnostics:** the gate prints the advisory id and package range on failure.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | No credential in the lockfile diff; integrity values are public registry hashes. |
| No unsafe subprocess or command construction | PASS | The cycle removes a critical command-injection advisory in cross-spawn (GHSA-ghv9-86vm-4v8m); the workflow run line is a fixed command. |
| Input validation at boundaries | N/A | No input boundary. |
| Error handling remains explicit | PASS | No code change. |
| Configuration / path handling is safe | PASS | `id-token: write` scoped to the `publish` job; no absolute path or host data in evidence (search found none). |
| Dependency supply chain | PASS | Every changed `resolved` URL is on `registry.npmjs.org` and carries an `sha512` integrity value; no other package entry changed. |
| No new Python | PASS | No `.py` path in the branch diff. |
| Evidence append-only and stamped | PASS | Only the three lockfiles have status `M` since the prior reviewed head; evidence files are status `A`; each `Timestamp` field equals its filename stamp apart from the recorded D-5 observation. |
| Lockfile-only scope | PASS | `scope-check.R1` and my diff read: no `package.json`, config, source, or test change. |

---

## Research Log

No external research was required. This reviewer had no shell, so no `npm audit` was run; the audit result is read from the evidence artifacts `task-check.R1-P1-T1` to `T3`, and the resolved versions were read from the lockfiles in the tree. I did not re-verify the registry advisory data.

---

## Verdict

The change is ready for normal PR flow. There is no blocking finding. F-1 of the prior cycle is resolved in the tree and in the evidence. The outstanding items are CI-dependent: the green NPM Audit Gate and `publish-extension.yml` runs at the head (AC-7).
