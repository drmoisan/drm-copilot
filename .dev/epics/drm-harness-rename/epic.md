---
epic: drm-harness-rename
integration_branch: epic/drm-harness-rename-integration
created_at: 2026-11-29T02:13:11Z
child_ci: integration_only
# FINAL RESOLVED MANIFEST (2026-11-29). All issue_num values are real issues; every child
# cleared preflight and is fanned in to the integration branch; depends_on uses issue_num
# values. Kickoff: epic-kickoff.md in this folder. Execution is held under D4.
intent:
  epic_type: enabler
  business_outcome_hypothesis: The product is identified everywhere as drm-harness (extension DanMoisan.drm-harness, npm package @danmoisan/drm-harness-mcp, MCP server key drm-harness, Python runtime drm_harness_discovery), existing users and destination repositories convert without manual edits, and the old name cannot reappear outside the exclusion list.
  leading_indicators:
    - The rename tool's dry-run report on main lists every file and occurrence it would rewrite, and each .dev/active folder with its issue state and include or exclude decision.
    - The CI guard fails a fixture that reintroduces drm-copilot in an enforced surface and passes the renamed tree.
    - Every enforcement hook test that matches an MCP tool name passes with mcp__drm-harness__ names.
  nfrs:
    - No new Python; the rename tool and guard are PowerShell 7.4 or bash; TypeScript only for the extension and MCP surfaces.
    - The sweep is produced by running the deterministic rename tool at execution time, not by hand edits.
    - Generated harness files change only through their sources and Invoke-HarnessGeneration.ps1.
    - Line coverage >= 85% on new PowerShell (no branch gate); line >= 85% and branch >= 75% on new TypeScript; files stay within the 500/700/800 line tiers.
    - Parallel-only test runs; full suite only at Phase 0 baseline and final QA; evidence append-only; no absolute paths in artifacts.
features:
  - issue_num: 1250
    feature_folder: 1250-drm-harness-rename-tool-and-guard
    depends_on: []
  - issue_num: 1255
    feature_folder: 1255-drm-harness-rename-runbook
    depends_on: []
  - issue_num: 1256
    feature_folder: 1256-drm-harness-extension-and-mcp-identity
    depends_on: [1250]
  - issue_num: 1251
    feature_folder: 1251-drm-harness-python-discovery-runtime
    depends_on: [1250]
  - issue_num: 1252
    feature_folder: 1252-drm-harness-harness-sources-regeneration
    depends_on: [1250, 1256]
  - issue_num: 1254
    feature_folder: 1254-drm-harness-release-and-deprecation
    depends_on: [1256]
  - issue_num: 1253
    feature_folder: 1253-drm-harness-push-down-compatibility
    depends_on: [1250, 1256, 1252]
  - issue_num: 1257
    feature_folder: 1257-drm-harness-residual-sweep-and-guard-enforcement
    depends_on: [1252, 1251, 1253, 1254]
---

# Epic: rename drm-copilot to drm-harness

Epic issue: #1249. Source: `.dev/potential/promoted/2026-11-28-rename-drm-copilot-to-drm-harness.md`.

## Goal

Rename the product from `drm-copilot` to `drm-harness` in every tracked surface except records of
finished work, with compatibility paths for existing users and destination repositories, new
Marketplace and npm listings, deprecation of the old listings, and a runbook for the repository,
local folder, and Claude Code memory directory moves.

## Owner Decisions (2026-11-28, verbatim)

D1 full rename (extension id and folder, npm package @danmoisan/drm-harness-mcp, MCP server key drm-harness so tools become mcp__drm-harness__*, command ids, settings keys, Python runtime drm_harness_discovery; .dev/ history unchanged). D2 publish new listings DanMoisan.drm-harness and @danmoisan/drm-harness-mcp, deprecate the old Marketplace extension in favor of the new one, npm deprecate the old package. D3 the owner renames the GitHub repository after the code rename merges; include a runbook for the repo rename, local folder rename, and Claude Code memory directory move. D4 planning only now: do NOT start execution; /epic-run happens only after #1248 and the 2026-11-28 four-item parallel run have merged, with no other work in flight.

D1a: the rename tool's exclusion list covers records of finished work only. That means `.dev/completed/`, `.dev/archive/`, `.dev/potential/promoted/`, and any `.dev/active/<folder>` whose GitHub issue is closed at execution time. The tool rewrites the `.dev/active/` folders of issues that are still open at execution time, including their plans, so those plans stay valid after the rename. The tool determines open and closed status at run time with `gh issue view` (read-only), not from a list frozen at planning time. GitHub issue bodies are not edited.

## Planner Decisions (autonomous mode, recorded 2026-11-29)

- P1. An eighth child, the residual sweep and full guard enforcement, owns every path no other
  surface claims and runs last. Reason: the surface children cannot each sweep the shared
  remainder (`schemas/`, `examples/`, `tests/fixtures/`, `config/`, `docs/`, root files, the
  open `.dev/active/` folders under D1a) without overlapping.
- P2. The epic's own records are excluded from the sweep while the epic runs: `.dev/epics/drm-harness-rename/`
  and the `.dev/active/` folders of this epic's eight children. Their text describes the mapping
  itself (for example "replace `drm-copilot` with `drm-harness`"), and rewriting it would make the
  plans unexecutable. After the children close they fall under D1a's closed-issue exclusion. The
  tool's own mapping table, its tests and fixtures, the guard fixtures, and the runbook (which must
  name the old repository) are also permanent exclusions.
- P3. Surface ownership is enforced by the tool, not by convention: the tool holds one surface
  table, rejects a path claimed by two surfaces, and each child runs the tool only with its own
  `-Surface` value. Each child marks its surface enforced by adding its own marker file, so no two
  children edit the same guard configuration file.
- P4. The MCP server-key transition (whether the server also answers under `drm-copilot` for a
  period) is decided in the extension and MCP identity child's research; the push-down child
  consumes that decision.
- P5. Publishing (D2) happens after the integration PR merges to `main`, because the listings must
  be built from `main`. The release child prepares the workflows, verifies token scope, and records
  the ordered publish-then-deprecate procedure; the operator or a post-merge run executes it.

## Shared Design

- Mapping table (owned by the tool child): `drm-copilot` to `drm-harness`, `drmCopilotExtension`
  to `drmHarnessExtension`, `drmCopilot` to `drmHarness`, `DrmCopilot` to `DrmHarness`,
  `drm_copilot` to `drm_harness`, `mcp__drm-copilot__` to `mcp__drm-harness__`,
  `@danmoisan/drm-copilot-mcp` to `@danmoisan/drm-harness-mcp`, `DanMoisan.drm-copilot` to
  `DanMoisan.drm-harness`. Ordered longest-first; case-sensitive; research confirms completeness
  (for example upper-case `DRM_COPILOT` environment variable names).
- Exclusion list: D1a plus P2, lock files regenerated by their package manager rather than edited,
  and external URLs that must keep `drmoisan/drm-copilot` until D3.
- Path renames use `git mv` through the tool, so history follows the files.
- Dry-run report: every file and occurrence count the tool would rewrite, every path rename, and
  every `.dev/active` folder with its issue state and include or exclude decision.
- Execution-time harness: the epic runs on `main`'s harness (`mcp__drm-copilot__*` tools and
  hooks) until the integration PR merges; the new names take effect for the session only after
  merge, reinstall, and restart, which the runbook covers.

## Surface Table (initial; the tool child encodes it and may only move unclaimed paths to residual)

A test path belongs to the surface of the production path it mirrors.

| Surface | Owner child | Paths |
| --- | --- | --- |
| tool | tool-and-guard | the tool, its mapping table, the guard, their tests, the guard CI job |
| extension | extension-and-mcp-identity | `extensions/drm-copilot/**` except `resources/**`, push-down modules, `PUBLISHING.md`, `CHANGELOG.md`; `packages/mcp-server/**`; `.vscode/**`; `.github/workflows/_drm-copilot-extension-tests.yml`; root `package.json`, `jest.config.cjs`, `run-node-tool.cjs` references to the extension folder |
| harness | harness-sources-regeneration | `scripts/harness-generation/**`, `.claude/**`, `.agents/**`, `.codex/**`, `.github/agents/**`, `.github/instructions/**`, `.github/codex/**`, `.mcp.json`, `AGENTS.md`, `CLAUDE.md`, `extensions/*/resources/**` (regenerated), `config/harness-parity-matrix.json`, and their mirrored tests under `tests/scripts/` |
| python | python-discovery-runtime | `packages/discovery-runtime/**`, `tests/discovery_runtime/**`, `pyproject.toml`, `poetry.lock` (regenerated), `scripts/dev_tools/**` and their tests |
| push-down | push-down-compatibility | the extension's push-down and push-down-integration modules and their tests, plus the destination conversion logic |
| release | release-and-deprecation | `.github/workflows/publish-*.yml`, `.github/workflows/verify-published-releases.yml`, the extension `PUBLISHING.md` and `CHANGELOG.md`, release scripts |
| runbook | rename-runbook | the new runbook document (permanently excluded from the guard) |
| residual | residual-sweep-and-guard-enforcement | every other tracked path, including `schemas/`, `examples/`, `tests/fixtures/`, `config/`, `docs/`, `.devcontainer/`, other workflows, root files, and open-issue `.dev/active/` folders under D1a |

## Cross-Child Contracts (reconciled by epic-planner, 2026-11-29)

Preparation surfaced contracts that the rename tool (#1250) must deliver and that other children
verify fail-closed from the tool's dry-run report at execution time. These decisions supersede the
initial Surface Table where they differ. The #1250 tool data (`rename-mapping.json`,
`rename-surfaces.json`, exclusions) must encode every row.

| ID | Decision | Source | Consumers |
| --- | --- | --- | --- |
| X-1 | Frozen persisted identifiers (protected spans, never rewritten by tool or flagged by guard): `urn:drm-copilot:` (all URNs, including `urn:drm-copilot:discovery:`), `https://drm-copilot.dev/schemas/` and `drm-copilot.dev/schemas/`, `semantic-tool:drm-copilot.`, the user-state segments `drm-copilot/discovery` and `drm-copilot/test-execution` in every spelling (including the PowerShell array forms `'drm-copilot', 'discovery'` and `'drm-copilot', 'test-execution'`), `drm-copilot.generation`, `drm-copilot.migration-v1`, and the repository slug `drmoisan/drm-copilot` (until D3). Reason: existing discovery artifacts, handoff records, authority records, and user state in destination repositories must keep validating. This overrides #1257 decision D-R2 (rename URNs and schema ids). | #1251 D-A, #1252 AD1/AD2, #1256 CC-d, #1257 D-R4 | #1250, #1251, #1252, #1256, #1257 |
| X-2 | Additional mapping rows: `DRM_COPILOT` to `DRM_HARNESS`, `DRM Copilot` to `DRM Harness`, `drmcopilotextension` to `drmharnessextension` (including the Copilot agent tool prefix `drmcopilotextension/`), `mcp_drmcopilotext_` to `mcp_drmharnessext_`, `drmcopilotshell` to `drmharnessshell`. | #1256 CC-c, #1257 R1, #1251 H-3 | all sweeping children |
| X-3 | Moved-path follow-through: the extension surface's `-ReferenceScope` rewrites cover every literal form of the old folder path (`extensions/drm-copilot`, backslash forms, and the quoted segment pair `"extensions"`,`"drm-copilot"`) in every non-excluded tracked file, reported in their own dry-run section, in the same run as the directory `git mv`. This also resolves #1257 D-R3 (residual folder-reference files flip with the move). | #1256 CC-b, #1257 D-R3 | #1256, #1257 |
| X-4 | Permanent path exclusions (tool and guard): `extensions/*/src/legacy-identity/**`, `extensions/*/test/legacy-identity/**`, `extensions/*/src/lib/push-down/legacy-name-mapping.ts` and its test `extensions/*/test/lib/push-down/legacy-name-mapping.test.ts`, the runbook path recorded by #1255, `.dev/active/*/evidence/**` (evidence append-only), and P2 records. Exclusions apply to dry run, apply, and guard alike. | #1256 CC-a, #1253 PD5, #1257 D-R6/D-R7 | #1253, #1256, #1257 |
| X-5 | Line-scoped protected spans: a protected-span entry may carry `paths` and `line_contains` qualifiers so a deliberate old-name literal survives later sweeps and the guard without protecting other occurrences of the same string. Rows: (a) value `drm-copilot CI Required Gate`, paths `scripts/ci/Set-CiRequiredChecks.ps1`, `extensions/*/resources/ci-workflows/Set-CiRequiredChecks.ps1`, `tests/scripts/ci/Set-CiRequiredChecks.Tests.ps1`, line_contains `Legacy` (the #1253 legacy literal's line names `Legacy`, for example `$legacyRulesetName`; the `RulesetName` defaults are renamed); (b) value `drmCopilotExtension.`, path `extensions/*/README.md`, line_contains `deprecated` (the #1256 deprecation note). | #1253 PD5a, #1256 CC-a / AC-37 | #1253, #1256 |
| X-6 | Surface assignments added to the table: push-down takes `.github/workflows/harness-*.yml`, `extensions/*/resources/ci-workflows/**`, `scripts/ci/Set-CiRequiredChecks.ps1` and its test, `tests/fixtures/push_down/**`, `scripts/dev_tools/push_down_claude_gitignore_merge.py` and its three tests (PD1); harness takes the AD3 coupled sets listed in #1252 spec AD3; python takes `tests/schemas/discovery/**` (#1251 H-2); extension takes root `package.json` `name` and `displayName` (#1256 CC-e) and `tests/scripts/dev_tools/test_discovery_documentation_contracts.py` together with the CLI reference document it reads (ordering finding: the test strips the `drmCopilotExtension.` prefix, so it must flip with the command ids); residual takes `.github/workflows/_drm-copilot-extension-tests.yml`, `.github/workflows/ci.yml`, `scripts/ci/CiRequiredGate.psm1`, and `tests/scripts/workflows/**`, so the file name, workflow `name:`, job ids, and callers rename together in the last wave (#1256 CC-f); path strings inside them still follow the folder move through X-3. | #1253 PD1, #1252 AD3, #1251 H-2, #1256 CC-e/CC-f | all |
| X-7 | MCP server key: hard cutover, no `drm-copilot` alias (`MCP_SERVER_KEY_ALIASES` empty). | #1256 P4 decision, #1253 PD3 | #1252, #1253 |
| X-8 | `.dev/active` issue binding is read from the `Issue: #N` line of `issue.md`; no binding or a failed `gh issue view` excludes the folder and reports it (fail closed). | #1257 D-R5, D1a | #1250, #1257 |
| X-9 | New edge: #1253 depends on #1252 (its tests run against the regenerated bundle). | #1253 PD2 | waves |
| X-10 | Extension `reference_rewrites` gain the pathlib form `"extensions" / "drm-copilot"` (used by tracked Python tests under `tests/scripts/dev_tools/`). | #1256 G-1 | #1256 |
| X-11 | Extension `reference_rewrites` drop `drm-copilot-extension-tests` (the job and workflow file rename in the residual wave under X-6), and `extensions/*/test/package-typecheck-script.test.ts` moves to the residual surface so it flips with the workflow file it reads. | #1256 G-2 | #1256, #1257 |
| X-12 | Protected spans for historical built-artifact names that records and residual documents assert: `drm_copilot_discovery-2.0.0-py3-none-any.whl`, `drm-copilot.vsix`, `danmoisan-drm-copilot-mcp-1.1.22.tgz`. | #1256 G-3 | #1256, #1257 |
| X-13 | `tests/scripts/dev-tools/publish-sideloaded-extension.Tests.ps1` moves to the extension surface, because it asserts the extension manifest `name` and `displayName` that the extension sweep changes in wave 1. | #1256 G-4 | #1256, #1254 |

| X-14 | Extension `reference_rewrites` gain split-form folder-path pairs (one-line rewrite pairs for path spellings split across lines, including the pyright `exclude` entry in `pyproject.toml`, its check in `test_pyright_config_alignment.py`, and `packages/mcp-server/prepack.cjs`), applied by #1256 in its Phase 1 data edits. | #1256 D-19 | #1256 |
| X-15 | #1250's committed-data tests are rule-based (#1250 spec `### Committed-Data Test Rules (Revision 0.4)`, rules R1 to R10): a surface child adds its marker, its own surface rows, and its protected spans without editing any #1250 test. | #1256 D-14 / D-17, #1250 revision 0.4 | all surface children |

X-10 to X-13 were found by the #1256 revision after #1250 was prepared. #1250's design lets a
surface child edit its own surface rows and add a twin path to its surface (`rename-surfaces.json`,
one row block per surface), so #1256 applies X-10 to X-13 as tool data edits in its own Phase 1
before its dry run, verified by the #1250 collision and data-validation tests. #1250's plan is not
revised for them.

Children whose prepared plans conflict with these rows and need one revision: #1250 (encode X-1 to
X-6 and X-8 in its data and tests; plus its own round-two defect), #1256 (cite X-3 to X-6 and fix
its two round-two defects), #1257 (X-1 overrides its D-R2 rename of URNs and schema ids).

## Decomposition and Waves

| Wave | Feature | Complexity | Rationale |
| --- | --- | --- | --- |
| 0 | drm-harness-rename-tool-and-guard | C3 | New PowerShell tool with mapping, surfaces, exclusions, run-time issue-state lookup, dry-run report, `git mv` path renames, and a CI guard with per-surface enforcement. |
| 0 | drm-harness-rename-runbook | C1 | Documentation only: repository rename, local folder rename, memory directory move, session cutover. |
| 1 | drm-harness-extension-and-mcp-identity | C3 | Extension id and folder move, command ids, settings keys, one-time settings migration, deprecated command aliases, npm package name, server-key transition decision. |
| 1 | drm-harness-python-discovery-runtime | C2 | Distribution and import package rename with all callers; mechanical through the tool plus lock regeneration. |
| 2 | drm-harness-harness-sources-regeneration | C3 | Largest surface; hook matchers for renamed tool names must each be covered by tests; regeneration into the renamed extension folder. |
| 3 | drm-harness-push-down-compatibility | C3 | New conversion of destination `.mcp.json`, hook matchers, and permission rules, reported through `.push-down-integration-needed.json`. |
| 2 | drm-harness-release-and-deprecation | C2 | Workflows and token scope for the new listings; ordered publish-then-deprecate procedure (#723, #724 context). |
| 4 | drm-harness-residual-sweep-and-guard-enforcement | C2 | Sweeps the remainder and open `.dev/active` folders, then turns the guard to full enforcement. |

Edges are contracts only: the surface children consume the tool; the harness, push-down, and
release children consume the renamed extension folder and package identity; the residual child
runs after every sweeping surface so the guard can enforce the whole tree. The runbook has no
upstream contract.

## Non-Goals

- Renaming the GitHub repository (owner action under D3, after merge).
- Editing GitHub issue bodies or records of finished work.
- Executing any part of this epic before D4's conditions hold.

## Child CI

`child_ci: integration_only`. Child acceptance criteria that depend on CI are marked pending
integration CI; the integration PR into `main` requires the full green CI run.
