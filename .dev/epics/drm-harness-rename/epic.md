---
epic: drm-harness-rename
integration_branch: epic/drm-harness-rename-integration
created_at: 2026-11-29T02:13:11Z
child_ci: integration_only
# Planning manifest. issue_num values 90001-90008 are placeholders that are back-filled from
# each child's promotion receipt during fan-in; depends_on uses feature_folder hints until then.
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
  - issue_num: 90001
    feature_folder: drm-harness-rename-tool-and-guard
    depends_on: []
  - issue_num: 90007
    feature_folder: drm-harness-rename-runbook
    depends_on: []
  - issue_num: 90002
    feature_folder: drm-harness-extension-and-mcp-identity
    depends_on: [drm-harness-rename-tool-and-guard]
  - issue_num: 90004
    feature_folder: drm-harness-python-discovery-runtime
    depends_on: [drm-harness-rename-tool-and-guard]
  - issue_num: 90003
    feature_folder: drm-harness-harness-sources-regeneration
    depends_on: [drm-harness-rename-tool-and-guard, drm-harness-extension-and-mcp-identity]
  - issue_num: 90005
    feature_folder: drm-harness-push-down-compatibility
    depends_on: [drm-harness-rename-tool-and-guard, drm-harness-extension-and-mcp-identity]
  - issue_num: 90006
    feature_folder: drm-harness-release-and-deprecation
    depends_on: [drm-harness-extension-and-mcp-identity]
  - issue_num: 90008
    feature_folder: drm-harness-residual-sweep-and-guard-enforcement
    depends_on: [drm-harness-harness-sources-regeneration, drm-harness-python-discovery-runtime, drm-harness-push-down-compatibility, drm-harness-release-and-deprecation]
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

## Decomposition and Waves

| Wave | Feature | Complexity | Rationale |
| --- | --- | --- | --- |
| 0 | drm-harness-rename-tool-and-guard | C3 | New PowerShell tool with mapping, surfaces, exclusions, run-time issue-state lookup, dry-run report, `git mv` path renames, and a CI guard with per-surface enforcement. |
| 0 | drm-harness-rename-runbook | C1 | Documentation only: repository rename, local folder rename, memory directory move, session cutover. |
| 1 | drm-harness-extension-and-mcp-identity | C3 | Extension id and folder move, command ids, settings keys, one-time settings migration, deprecated command aliases, npm package name, server-key transition decision. |
| 1 | drm-harness-python-discovery-runtime | C2 | Distribution and import package rename with all callers; mechanical through the tool plus lock regeneration. |
| 2 | drm-harness-harness-sources-regeneration | C3 | Largest surface; hook matchers for renamed tool names must each be covered by tests; regeneration into the renamed extension folder. |
| 2 | drm-harness-push-down-compatibility | C3 | New conversion of destination `.mcp.json`, hook matchers, and permission rules, reported through `.push-down-integration-needed.json`. |
| 2 | drm-harness-release-and-deprecation | C2 | Workflows and token scope for the new listings; ordered publish-then-deprecate procedure (#723, #724 context). |
| 3 | drm-harness-residual-sweep-and-guard-enforcement | C2 | Sweeps the remainder and open `.dev/active` folders, then turns the guard to full enforcement. |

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
