# drm-harness-rename-tool-and-guard — Spec

- **Issue:** #1250
- **Parent (optional):** epic #1249 (`drm-harness-rename`), wave 0, complexity C3
- **Owner:** drmoisan
- **Last Updated:** 2026-11-29
- **Status:** Draft
- **Version:** 0.2
- **Design input:** `research/research.2026-11-29T03-00.md` (this folder); epic manifest `.dev/epics/drm-harness-rename/epic.md` (Surface Table, Shared Design, D1a, P1-P5)

## Overview

Epic #1249 renames the product from `drm-copilot` to `drm-harness`. The owner requires that the sweep be produced at execution time by a deterministic rename tool with an explicit mapping table and exclusion list, so that files added by in-flight work are covered and plans do not go stale. A CI guard then prevents the old name from reappearing in surfaces that have been renamed.

This child ships the tool, the guard, their data, their tests, and the guard CI job. It renames nothing in the product tree. With no marker files present, the guard passes on the current tree.

The interface in `## API / CLI Surface` and `## Data & State` is the cross-child contract. The six surface children (extension, python, harness, push-down, release, residual) cite it in their plans; a change to it after this child merges is a contract change for those children.

## Behavior

- `scripts/product-rename/Invoke-ProductRename.ps1` reads the tracked path list, classifies every tracked path into exactly one surface, applies the exclusion rules, and either reports (dry run) or performs (apply) the content rewrites and path renames of one selected surface.
- Content rewrite uses the versioned mapping table `scripts/product-rename/rename-mapping.json`: ordinal, case-sensitive, longest match first, with protected spans masked.
- Path renames use `git mv`, deepest unit first.
- Each `.dev/active/<folder>` is resolved to an issue number, and the issue state is read at run time through `gh issue view <N> --json state` (read-only) behind an injectable adapter. Open issues are included; closed, unresolved, mismatched, and failed lookups are excluded (fail closed). No GitHub issue body is edited.
- `scripts/product-rename/Invoke-ProductRenameGuard.ps1` scans the surfaces that have a marker file under `scripts/product-rename/enforced/` and fails on any old-name token. A reserved marker `full.json` switches to full enforcement. The guard excludes `.dev/**` and needs no network and no `gh` token.
- A reusable workflow `.github/workflows/_product-rename-guard.yml` runs the guard on every CI run, and `ci-required-gate` requires its success.

## Inputs / Outputs

- Inputs:
  - The tracked path list from `git ls-files -z`, with modes from `git ls-files -s -z` (mode `120000` is a symlink and is skipped).
  - `scripts/product-rename/rename-mapping.json` and `scripts/product-rename/rename-surfaces.json`.
  - Marker files under `scripts/product-rename/enforced/` (guard only).
  - Issue state from `gh issue view <N> --json state` (tool only).
  - File bytes through the store seam.
- Outputs:
  - The Markdown report (tool), on the success output stream or at `-ReportPath`.
  - Content rewrites and `git mv` renames (tool, apply mode only).
  - Guard finding lines and one summary line (guard).
  - Named error lines on the error stream, and the exit codes in `### Exit Codes and Named Errors`.
- Config keys and defaults: held in the two JSON data files; the runbook path default `docs/runbooks/drm-harness-rename.runbook.md` is held as data (`runbook_path`), not as code.
- Versioning: both data files carry `schema_version: 1`; the mapping file also carries an integer `mapping_version`, which the report prints. A loader rejects any other `schema_version`.

## API / CLI Surface

### Surface Names

The surface names are exactly the names of the epic Surface Table:

| Surface | Owner child | Invocable with `-Surface` | Marker allowed |
| --- | --- | --- | --- |
| `tool` | `drm-harness-rename-tool-and-guard` | no (permanently excluded) | no |
| `runbook` | `drm-harness-rename-runbook` | no (permanently excluded) | no |
| `extension` | `drm-harness-extension-and-mcp-identity` | yes | yes |
| `harness` | `drm-harness-harness-sources-regeneration` | yes | yes |
| `python` | `drm-harness-python-discovery-runtime` | yes | yes |
| `push-down` | `drm-harness-push-down-compatibility` | yes | yes |
| `release` | `drm-harness-release-and-deprecation` | yes | yes |
| `residual` | `drm-harness-residual-sweep-and-guard-enforcement` | yes | yes |

Surface names are compared ordinally and case-sensitively.

### `Invoke-ProductRename.ps1`

`[CmdletBinding(SupportsShouldProcess)]`. All parameters are named.

| Parameter | Type | Default | Rules |
| --- | --- | --- | --- |
| `-Surface` | `[string]` | none | One invocable surface name. Validated in code (not `ValidateSet`) so that a bad value yields a named error. `tool` or `runbook` gives `PRODUCT_RENAME_SURFACE_NOT_INVOCABLE`; any other unknown value gives `PRODUCT_RENAME_SURFACE_UNKNOWN`. |
| `-DryRun` | `[switch]` | dry run is the default mode when neither `-DryRun` nor `-Apply` is given | Performs every read, including issue lookups; writes no file and runs no `git mv`. Without `-Surface`, it reports every invocable surface. |
| `-Apply` | `[switch]` | off | Mutually exclusive with `-DryRun` (both given gives `PRODUCT_RENAME_USAGE_INVALID`). Requires `-Surface`. Honors `-WhatIf` and `-Confirm`. |
| `-ReferenceScope` | `[switch]` | off | Requires `-Surface`. Applies only the selected surface's `reference_rewrites` (see `### Reference Scope`) instead of the full mapping. Valid with dry run or apply. |
| `-ReportPath` | `[string]` | none: the report is written to the success output stream | A repository-relative path with `/` separators. An absolute path, a drive-qualified path, a `\`, or a `..` segment gives `PRODUCT_RENAME_REPORT_PATH_INVALID`. The report is written through the store seam; the path is not itself rewritten in the same run. Callers use `<FEATURE>/evidence/other/rename-dry-run.<timestamp>.md`. |
| `-Repository` | `[string]` | none: `gh` resolves the repository from the checkout | `<owner>/<name>`; when given, `--repo <value>` is appended to each lookup. Any other shape gives `PRODUCT_RENAME_USAGE_INVALID`. |

Parameter rules, all yielding `PRODUCT_RENAME_USAGE_INVALID` unless stated:

- `-DryRun` and `-Apply` together.
- `-Apply` without `-Surface`.
- `-ReferenceScope` without `-Surface`.

Example invocations:

```text
pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRename.ps1 -DryRun
pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRename.ps1 -Surface python -DryRun -ReportPath .dev/active/<n>-<slug>/evidence/other/rename-dry-run.<timestamp>.md
pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRename.ps1 -Surface python -Apply
pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRename.ps1 -Surface extension -ReferenceScope -DryRun
```

Apply sequence:

1. Load and validate both data files and the tracked path list; run the collision check over every tracked path.
2. Refuse a dirty tree: a non-empty `git status --porcelain=v1 -z` gives `PRODUCT_RENAME_TREE_DIRTY`.
3. Resolve `.dev/active` folders and read issue states.
4. Rewrite the content of every non-excluded text file the selected surface claims; write a file only when its bytes changed.
5. Perform the selected surface's path renames deepest-first with `git mv -- <old> <new>`, creating the destination parent directory through the store seam first.
6. Emit the report.

A failing `git mv` stops the run with `PRODUCT_RENAME_MOVE_FAILED: <old> -> <new>`, followed by one `applied: <old> -> <new>` line per move already performed, so the operator can recover through `git status`.

### `Invoke-ProductRenameGuard.ps1`

`[CmdletBinding()]`, no required parameters. It accepts no mode switch: enforcement is selected only by marker files, so that no child edits the workflow step to change enforcement (P3).

- Load and validate both data files, the tracked path list, and every marker; run the collision check.
- Scan set: in surface mode, every tracked path claimed by a surface that has a marker; in full mode (`full.json` present), every tracked path. From either set remove the permanent exclusions (`### Exclusion Rules`, X1 and X3 to X8), every path under `.dev/**` (guard-only rule G1, which replaces X2), and the marker `exclude` globs.
- Binary, non-UTF-8, UTF-16, and symlink files are skipped, as in the tool.
- Tokens are the mapping `from` values. At each position outside a protected span, the longest matching `from` is the reported token.
- The guard makes no `gh` call and no network call.

Finding line format, one per occurrence, sorted by path (ordinal), then line, then column:

```text
<path>:<line>:<column>: <token> (<surface>)
```

`<path>` is repository-relative with `/`; `<line>` and `<column>` are 1-based, with the column counted in characters of the decoded line; `<surface>` is the surface that claims the path.

Summary line, always last:

```text
PRODUCT_RENAME_GUARD_PASS: enforced=<comma-separated surfaces or none>; full=<true|false>
PRODUCT_RENAME_GUARD_FINDINGS: <n> findings in <m> files; enforced=<...>; full=<true|false>
```

### Exit Codes and Named Errors

A named error is written to the error stream as one line `<CODE>: <detail>`, and the script exits with the code below. Issue-lookup failures are not errors; they are reported states.

| Exit | Code | Script | Condition |
| --- | --- | --- | --- |
| 0 | none | both | Tool run completed (dry run or apply); guard found no token. |
| 1 | `PRODUCT_RENAME_GUARD_FINDINGS` | guard | One or more finding lines. |
| 2 | `PRODUCT_RENAME_USAGE_INVALID` | tool | Invalid parameter combination or `-Repository` shape. |
| 2 | `PRODUCT_RENAME_SURFACE_UNKNOWN` | tool | `-Surface` is not a surface name. |
| 2 | `PRODUCT_RENAME_SURFACE_NOT_INVOCABLE` | tool | `-Surface tool` or `-Surface runbook`. |
| 2 | `PRODUCT_RENAME_REPORT_PATH_INVALID` | tool | `-ReportPath` is not a safe repository-relative path. |
| 2 | `PRODUCT_RENAME_MARKER_INVALID` | guard | A marker file breaks a rule in `### Marker Files`. |
| 3 | `PRODUCT_RENAME_MAPPING_INVALID` | both | `rename-mapping.json` breaks a rule M1 to M5. |
| 3 | `PRODUCT_RENAME_SURFACES_INVALID` | both | `rename-surfaces.json` breaks a rule S1 to S5. |
| 4 | `PRODUCT_RENAME_SURFACE_COLLISION` | both | A tracked path is claimed by two or more surfaces; detail `<path>: <surface>, <surface>[, ...]`, one line per path. |
| 5 | `PRODUCT_RENAME_TREE_DIRTY` | tool | Apply mode with a dirty working tree. |
| 6 | `PRODUCT_RENAME_MOVE_FAILED` | tool | A `git mv` returned non-zero. |
| 6 | `PRODUCT_RENAME_WRITE_FAILED` | tool | A store write or directory creation failed. |
| 7 | `PRODUCT_RENAME_GIT_FAILED` | both | `git ls-files` or `git status` returned non-zero. |

### Seams

- `Invoke-GitExe -GitArgs <string[]>`: the only git call site. Uses: `ls-files -z`, `ls-files -s -z`, `status --porcelain=v1 -z`, `mv -- <old> <new>`.
- `Invoke-GhExe -GhArgs <string[]>`: the only gh call site, in the tool only. Its single permitted shape is `issue view <N> --json state`, optionally followed by `--repo <owner>/<name>`. No `edit`, `comment`, `close`, `create`, or `api` argument is ever produced.
- Store: a hashtable of scriptblocks `{ ReadBytes, WriteBytes, EnsureDirectory }` keyed by repository-relative path. The default store resolves paths against the repository root derived from the script location and uses `[System.IO.File]::ReadAllBytes` and `WriteAllBytes`. Tests pass a store backed by an in-memory `Dictionary[string, byte[]]`.
- Both entry scripts end with a dot-source guard `if ($MyInvocation.InvocationName -ne '.') { ... }`, as in `scripts/ci/Invoke-CiChangeScope.ps1`, so tests dot-source them and mock the wrappers with parameter parity.

### Report Format

Markdown, LF line endings, one trailing newline. Sections appear in this fixed order and are always present; a section with no rows contains the single line `None.`

1. `# Product Rename Report`, followed by the lines `- Mode: dry-run|apply`, `- Surface: <name>|all`, `- Scope: full-mapping|reference`, `- Mapping version: <mapping_version>`.
2. `## Summary`: a two-column table `| Metric | Value |` with rows `Files changed`, `Occurrences`, `Path renames`, `.dev/active folders included`, `.dev/active folders excluded`, `Skipped files`.
3. `## Files`: `| Path | Surface | Occurrences | Detail |`, one row per file with at least one occurrence. `Detail` lists `` `<from>` x<count> `` per mapping source in mapping order, separated by `; `. In reference scope this section is `None.`
4. `## Path Renames`: `| Old | New | Unit | Status |`. `Unit` is `file` or `directory`. `Status` is `planned` (dry run), `applied` (apply), or `deferred-to-owner:<surface>` when the move unit is a directory that another surface's `directory_renames` names.
5. `## .dev/active Folders`: `| Folder | Issue | State | Decision | Reason |`, one row per directory directly under `.dev/active/`, on every run regardless of `-Surface`. `Issue` is `#<N>` or `-`. `State` is one of `OPEN`, `CLOSED`, `LOOKUP_FAILED`, `UNRESOLVED`, `MISMATCH`. `Decision` is `include` or `exclude`. `Reason` is one of `open`, `closed`, `lookup-failed`, `unresolved`, `mismatch`, `epic-child`, `override`.
6. `## Skipped Files`: `| Path | Reason |`, with `Reason` one of `BINARY`, `NOT_UTF8`, `UNSUPPORTED_ENCODING`, `SYMLINK`.
7. `## Cross-Surface References`: `| Path | Owner Surface | Reference | Occurrences |`; `None.` outside reference scope.
8. `## Hash-Coupled Advisories`: `| Path Glob | Owner Surface | Note |`, from `hash_coupled_advisories`.
9. `## .dev Areas Outside D1a`: `| Area | Files With Tokens |`, one row per `dev_areas_outside_d1a` entry, counting tracked files with at least one token that no exclusion rule removes.

Rows are sorted ordinally by their first column (folders by folder name). Every path is repository-relative with `/`. The report contains no absolute path, drive letter, `\`, host name, user name, or timestamp, so two runs on the same tree produce byte-identical reports.

## Data & State

### Mapping Table (`rename-mapping.json`)

```json
{
  "schema_version": 1,
  "mapping_version": 1,
  "entries": [ { "from": "@danmoisan/drm-copilot-mcp", "to": "@danmoisan/drm-harness-mcp" } ],
  "protected_spans": [ { "kind": "literal", "value": "drmoisan/drm-copilot" } ]
}
```

The committed `entries`, in this order:

| From | To |
| --- | --- |
| `@danmoisan/drm-copilot-mcp` | `@danmoisan/drm-harness-mcp` |
| `drmcopilotextension` | `drmharnessextension` |
| `DanMoisan.drm-copilot` | `DanMoisan.drm-harness` |
| `danmoisan.drm-copilot` | `danmoisan.drm-harness` |
| `drmCopilotExtension` | `drmHarnessExtension` |
| `mcp__drm-copilot__` | `mcp__drm-harness__` |
| `drmcopilotext` | `drmharnessext` |
| `DRM-COPILOT` | `DRM-HARNESS` |
| `DRM_COPILOT` | `DRM_HARNESS` |
| `DRM Copilot` | `DRM Harness` |
| `drm-copilot` | `drm-harness` |
| `drm_copilot` | `drm_harness` |
| `drmCopilot` | `drmHarness` |
| `DrmCopilot` | `DrmHarness` |
| `drmcopilot` | `drmharness` |

Load rules (each failure gives `PRODUCT_RENAME_MAPPING_INVALID: <rule>: <detail>`):

- M1. Every `from` is non-empty and unique, and contains one base form: `drm-copilot`, `drm_copilot`, `drmCopilot`, `DrmCopilot`, `drmcopilot`, `DRM_COPILOT`, `DRM-COPILOT`, `DRM Copilot`.
- M2. Consistency: each entry's `to` equals the result of rewriting its `from` with the base-form entries alone.
- M3. Idempotency: no `to` contains any `from`.
- M4. `schema_version` is `1` and `mapping_version` is a positive integer.
- M5. The file order equals the canonical order (length of `from` descending, then ordinal), and no `from` or `to` contains CR or LF.

Rewrite algorithm: scan the decoded text left to right; at each position outside a protected span, replace the longest `from` that starts there and continue after it. Matching is ordinal and case-sensitive (`DRM-copilot` is not a token). An occurrence that overlaps a protected span is left unchanged and is not counted. By M2, the output does not depend on entry order.

Protected spans: `drmoisan/drm-copilot` (the repository slug, including URLs and `uses:` lines), kept until owner decision D3.

### Surface Table (`rename-surfaces.json`)

```json
{
  "schema_version": 1,
  "surfaces": [
    { "name": "extension", "owner_child": "drm-harness-extension-and-mcp-identity", "invocable": true,
      "fallback": false, "include": ["extensions/*/**"], "exclude": ["extensions/*/resources/**"],
      "directory_renames": ["extensions/drm-copilot"],
      "reference_rewrites": [ { "from": "extensions/drm-copilot/", "to": "extensions/drm-harness/" } ] }
  ],
  "lock_files": ["package-lock.json", "extensions/*/package-lock.json", "packages/mcp-server/package-lock.json", "poetry.lock"],
  "permanent_exclusions": [".dev/completed/**", ".dev/archive/**", ".dev/potential/promoted/**", ".dev/epics/drm-harness-rename/**"],
  "epic_child_slugs": ["drm-harness-rename-tool-and-guard"],
  "runbook_path": "docs/runbooks/drm-harness-rename.runbook.md",
  "folder_issue_overrides": {},
  "hash_coupled_advisories": [ { "path": "packages/discovery-runtime/src/*/_build_manifest.json", "owner": "python", "note": "records sha256 of package files" } ],
  "dev_areas_outside_d1a": [".dev/potential/", ".dev/epics/", ".dev/research/", ".dev/parallel/", ".dev/engineering/"]
}
```

The example shows the shape only; the committed values are the tables below.

Glob vocabulary: `Test-GlobMatch` from `.claude/lib/blast-radius/BlastRadiusGlob.psm1` (ordinal, case-sensitive, whole-string; `**` crosses `/`, `*` and `?` do not). The extension folder is written `extensions/*/`, so every glob matches both `extensions/drm-copilot/` and `extensions/drm-harness/`.

Claim rule: a path is claimed by a non-fallback surface when it matches one of its `include` globs and none of its `exclude` globs. A path claimed by none is claimed by `residual` (`fallback: true`, empty `include`). Content ownership and location ownership are separate: a directory rename moves every file under the directory, and each surface rewrites the content of its own files at their new location.

Committed surface rows (`include` / `exclude`):

| Surface | include | exclude |
| --- | --- | --- |
| tool | `scripts/product-rename/**`, `tests/scripts/product-rename/**`, `.github/workflows/_product-rename-guard.yml`, `tests/scripts/workflows/ProductRenameGuardWorkflow.Tests.ps1` | none |
| runbook | the `runbook_path` value | none |
| extension | `extensions/*/**`, `packages/mcp-server/**`, `.vscode/**`, `.github/workflows/_drm-copilot-extension-tests.yml`, `.github/workflows/_drm-harness-extension-tests.yml`, `.github/workflows/ci.yml`, `.github/workflows/_npm-audit-gate.yml`, `.github/workflows/README.md`, `.github/dependabot.yml`, `package.json`, `package-lock.json`, `jest.config.cjs`, `run-node-tool.cjs`, `.gitignore`, `quality-tiers.yml`, `tests/unit/**`, `tests/scripts/workflows/**` | `extensions/*/resources/**`, `extensions/*/src/lib/push-down/**`, `extensions/*/src/lib/push-down-integration/**`, `extensions/*/src/**/*push-down*`, `extensions/*/test/lib/push-down/**`, `extensions/*/test/lib/push-down-integration/**`, `extensions/*/test/**/*push-down*`, `extensions/*/PUBLISHING.md`, `extensions/*/CHANGELOG.md`, `tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1`, `tests/scripts/workflows/VerifyPublishedReleasesWorkflow.Tests.ps1`, `tests/scripts/workflows/ProductRenameGuardWorkflow.Tests.ps1` |
| harness | `scripts/harness-generation/**`, `scripts/harness/**`, `.claude/**`, `.agents/**`, `.codex/**`, `.github/agents/**`, `.github/instructions/**`, `.github/codex/**`, `.github/hooks/**`, `.github/copilot-instructions.md`, `.mcp.json`, `AGENTS.md`, `CLAUDE.md`, `extensions/*/resources/**`, `config/harness-parity-matrix.json`, `config/harness-parity-matrix.schema.json`, `tests/scripts/claude-hooks/**`, `tests/scripts/codex-hooks/**`, `tests/scripts/copilot-hooks/**`, `tests/scripts/claude-lib/**`, `tests/scripts/claude-runtime/**`, `tests/scripts/claude-skills/**`, `tests/scripts/codex-scripts/**`, `tests/scripts/harness-generation/**`, `tests/scripts/harness/**` | `extensions/*/resources/ci-workflows/**` |
| python | `packages/discovery-runtime/**`, `tests/discovery_runtime/**`, `pyproject.toml`, `poetry.lock`, `scripts/dev_tools/**`, `tests/scripts/dev_tools/**` | none |
| push-down | `extensions/*/src/lib/push-down/**`, `extensions/*/src/lib/push-down-integration/**`, `extensions/*/src/**/*push-down*`, `extensions/*/test/lib/push-down/**`, `extensions/*/test/lib/push-down-integration/**`, `extensions/*/test/**/*push-down*`, `extensions/*/resources/ci-workflows/**`, `.github/workflows/harness-*.yml`, `scripts/ci/Set-CiRequiredChecks.ps1`, `tests/scripts/ci/Set-CiRequiredChecks.Tests.ps1` | none |
| release | `.github/workflows/publish-*.yml`, `.github/workflows/verify-published-releases.yml`, `extensions/*/PUBLISHING.md`, `extensions/*/CHANGELOG.md`, `scripts/powershell/Publish-*Extension.ps1`, `tests/scripts/powershell/Publish-*Extension.Tests.ps1`, `scripts/dev-tools/Invoke-FullRelease*.ps1`, `scripts/dev-tools/Invoke-MarketplacePublish.ps1`, `scripts/dev-tools/Invoke-ReleaseReconciliation.ps1`, `scripts/dev-tools/Invoke-ReleaseTagPush.ps1`, `scripts/dev-tools/Invoke-ReleaseVerification*.ps1`, `scripts/dev-tools/SideloadedExtensionPublish.psm1`, `scripts/dev-tools/publish-sideloaded-extension.ps1`, `tests/scripts/dev-tools/Invoke-FullRelease*.Tests.ps1`, `tests/scripts/dev-tools/Invoke-MarketplacePublish.Tests.ps1`, `tests/scripts/dev-tools/Invoke-ReleaseReconciliation.Tests.ps1`, `tests/scripts/dev-tools/Invoke-ReleaseTagPush*.Tests.ps1`, `tests/scripts/dev-tools/Invoke-ReleaseVerification*.Tests.ps1`, `tests/scripts/dev-tools/SideloadedExtensionPublish*.Tests.ps1`, `tests/scripts/dev-tools/publish-sideloaded-extension.Tests.ps1`, `tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1`, `tests/scripts/workflows/VerifyPublishedReleasesWorkflow.Tests.ps1` | none |
| residual | (fallback: every tracked path no other surface claims) | n/a |

Ownership decisions encoded in the table (TG-D3):

- A path an epic Surface Table row names keeps that owner. Paths no epic row names are assigned by this child.
- Joined to extension because the extension change breaks or pins them: `.github/workflows/ci.yml`, `.github/workflows/_npm-audit-gate.yml`, `.github/workflows/README.md`, `.github/dependabot.yml`, `.gitignore`, `quality-tiers.yml`. Root `package.json`, `jest.config.cjs`, and `run-node-tool.cjs` are owned whole-file by extension.
- Joined to push-down: `.github/workflows/harness-*.yml` and `scripts/ci/Set-CiRequiredChecks.ps1` with its test (byte-pinned to `extensions/*/resources/ci-workflows/**`, which is push-down data, not generator output). Wiring files named `*push-down*` under `extensions/*/src/` and `extensions/*/test/` are push-down.
- Joined to harness: `scripts/harness/**`, `.github/hooks/**`, `.github/copilot-instructions.md`.
- The two release workflow tests are excluded from extension's `tests/scripts/workflows/**` and included in release; the guard workflow test is excluded from extension and included in tool.
- Every other unnamed path is residual, including `schemas/**`, `examples/**`, `tests/fixtures/**`, `config/**` other than the parity matrix files, `docs/**` other than the runbook, `.devcontainer/**`, root `README.md`, the tracked root `testResults.xml`, non-release `scripts/dev-tools/**`, `scripts/ci/**` other than `Set-CiRequiredChecks.ps1`, other workflows, and open `.dev/**` records.

`directory_renames`: extension `extensions/drm-copilot`; python `packages/discovery-runtime/src/drm_copilot_discovery`. The target of a rename is the mapping applied to the source.

`reference_rewrites` (committed initial values; each `to` must equal the mapping applied to its `from`): extension `extensions/drm-copilot/` and `drm-copilot-extension-tests`; python `drm_copilot_discovery`. A surface child that needs another reference edits only its own row.

`epic_child_slugs`: `drm-harness-rename-tool-and-guard`, `drm-harness-rename-runbook`, `drm-harness-extension-and-mcp-identity`, `drm-harness-python-discovery-runtime`, `drm-harness-harness-sources-regeneration`, `drm-harness-push-down-compatibility`, `drm-harness-release-and-deprecation`, `drm-harness-residual-sweep-and-guard-enforcement`. Epic children are identified by these static slugs, not by issue number or the sub-issue API (GitHub records no sub-issues for #1249).

`hash_coupled_advisories` (report only; the owner regenerates): `packages/discovery-runtime/src/*/_build_manifest.json` (python), `tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py` (python; pins byte hashes of harness files), `examples/discovery/v2/**/scn-*.feature` (residual; named by content hash).

Load rules (each failure gives `PRODUCT_RENAME_SURFACES_INVALID: <rule>: <detail>`):

- S1. `schema_version` is `1`; every surface name of `### Surface Names` appears exactly once and no other name appears.
- S2. Exactly one surface has `fallback: true`, and it is `residual`; `tool` and `runbook` have `invocable: false`.
- S3. Every glob is non-empty, uses `/`, and is not absolute.
- S4. Every `reference_rewrites` pair satisfies the mapping consistency rule M2.
- S5. `epic_child_slugs`, `lock_files`, and `permanent_exclusions` are non-empty string arrays; `folder_issue_overrides` values are positive integers or the string `exclude`.

Collision rule: the collision check runs over every tracked path on every invocation of either script, not only over the selected surface.

### Exclusion Rules

Evaluated before rewrite and move. An excluded path is never rewritten and never moved.

| Rule | Paths |
| --- | --- |
| X1 | `.dev/completed/**`, `.dev/archive/**`, `.dev/potential/promoted/**` (D1a) |
| X2 | `.dev/active/<folder>/**` whose decision is `exclude` (D1a; see `### .dev/active Resolution`) |
| X3 | `.dev/epics/drm-harness-rename/**` (P2) |
| X4 | `.dev/active/<digits>-<slug>/**` and `.dev/potential/*-<slug>.md` for each `epic_child_slugs` value (P2) |
| X5 | every path claimed by `tool` or `runbook` (P2) |
| X6 | `lock_files`: never rewritten by the tool; the owning child regenerates them |
| X7 | protected spans inside any file (D3) |
| X8 | marker `exclude` globs (guard only) |
| G1 | `.dev/**` (guard only; replaces X2 so the guard needs no `gh`) |

`.dev` areas outside the D1a enumeration (`dev_areas_outside_d1a`) are not excluded; they stay sweepable by residual, and the report lists them (TG-D10).

### .dev/active Resolution

For each directory directly under `.dev/active/`, in this order:

1. `folder_issue_overrides` entry: a number is used as the issue; `exclude` gives state `UNRESOLVED`, decision `exclude`, reason `override`.
2. A name matching `^\d{4}-\d{2}-\d{2}-` takes the trailing `-(\d+)$` number.
3. Otherwise a leading `^(\d+)-` number, with leading zeros removed.
4. Otherwise state `UNRESOLVED`, decision `exclude`, reason `unresolved`.
5. When the folder's `issue.md` exists and has a `- Issue: #<N>` line whose number differs from the resolved number: state `MISMATCH`, decision `exclude`, reason `mismatch`.
6. Otherwise look up the state: `OPEN` gives `include`/`open`; `CLOSED` gives `exclude`/`closed`; a non-zero exit, empty output, non-JSON output, or a `state` value other than `OPEN` or `CLOSED` gives `LOOKUP_FAILED`, `exclude`, `lookup-failed`.
7. A folder whose name matches X4 has decision `exclude` and reason `epic-child`, whatever its state.

Each distinct issue number is looked up once per run (in-memory cache), in ascending numeric order. With the committed data, `0004-epic-1019-main-sync` resolves to #4, which is closed, so it is excluded with no override.

### Encoding and Bytes

- Files are read and written as bytes; `Get-Content` and `Set-Content` are not used.
- A NUL byte in the first 8000 bytes: skip, `BINARY`.
- A UTF-16 BOM (`FF FE` or `FE FF`): skip, `UNSUPPORTED_ENCODING`.
- A UTF-8 BOM (`EF BB BF`) is removed before decoding and restored on write.
- Decoding uses `[System.Text.UTF8Encoding]::new($false, $true)`; a decode failure: skip, `NOT_UTF8`.
- Mode `120000`: skip, `SYMLINK`.
- No mapping value contains CR or LF (M5), so CRLF, LF, mixed endings, and a missing final newline are preserved byte for byte.
- A file is written only when its rewritten bytes differ from its current bytes.

### Path Renames

For each tracked, non-excluded path of the selected surface, the move unit is the path prefix that ends at the shallowest segment containing a token. A directory unit is moved only by the surface whose `directory_renames` names it; otherwise it is reported as `deferred-to-owner:<surface>`. File units are moved by the surface that claims the file. Distinct units are moved deepest-first (segment count descending, then ordinal), so a shallower move never invalidates a deeper pending move.

### Idempotency

By M3 and write-only-if-changed, a dry run after an apply of the same surface reports zero files, zero occurrences, and zero path renames, and a second apply writes nothing and runs no `git mv`.

### Marker Files

- Directory: `scripts/product-rename/enforced/`, tracked through `.gitkeep`. This child ships no marker.
- Surface marker: `scripts/product-rename/enforced/<surface>.json`, `<surface>` one of `extension`, `harness`, `python`, `push-down`, `release`, `residual`. Each surface child adds only its own file.
- Full-enforcement marker: `scripts/product-rename/enforced/full.json`, added last by the residual child.
- Format, schema version 1, no other key permitted:

```json
{ "schema_version": 1, "surface": "push-down", "exclude": ["extensions/*/src/lib/push-down/legacy-server-names.ts"] }
{ "schema_version": 1, "surface": "full" }
```

`PRODUCT_RENAME_MARKER_INVALID: <marker path>: <rule>` is raised when:

- the file is not valid JSON, has an unknown key, or has a `schema_version` other than `1`;
- `surface` differs from the file stem;
- the stem is `tool`, `runbook`, or not a marker-allowed name, or the file is neither `.gitkeep` nor a `.json` file;
- `exclude` is present and is not an array of strings, is present in `full.json`, or contains a glob that matches a tracked path the declaring surface does not claim.

## Constraints & Risks

Standing constraints:

- No new Python. The tool and guard are PowerShell 7.4; bash is acceptable; TypeScript is used only for MCP and extension surfaces.
- Parallel-only test runs: one `Invoke-PoshQCParallelTest` run per test stage; no serial, single-process, shuffled, or reversed runs.
- The full test suite runs only at the Phase 0 baseline and in the final QA loop; task checks and phase gates run targeted selections.
- Evidence is append-only; an evidence file is never back-dated, edited, or deleted.
- No absolute path in any artifact, report, or test expectation.
- Hooks are never bypassed.
- Generated harness files change only through their sources and `scripts/harness-generation/Invoke-HarnessGeneration.ps1`.
- Unit tests use no temporary files, no `TestDrive:`, no `Set-Location`, no `$env:` writes, and no global state. They inject the gh, git, and store adapters and make no network call. The one repository-gate test reads the local tracked path list through the tool's git wrapper (local and read-only, no network).
- Line coverage >= 85% for each new PowerShell file; Pester measures no branch coverage, so no branch gate applies.
- File-size tiers 500 (guidance), 700 (advisory), and above 800 lines (blocked) apply to every new file.

Risks:

- Cross-surface identifiers (`extensions/drm-copilot/`, `drm-copilot-extension-tests`) appear in files of several surfaces. Mitigation: reference scope (`### Reference Scope`); each surface child's planner decides whether to use it.
- A byte-pinned mirror pair not identified by research (for example under `extensions/*/resources/templates/`) could split across two surfaces. Mitigation: a child that finds one moves the path into its twin's surface by editing the surface table, and the collision repository-gate test re-verifies the table.
- Two wave-1 children editing their own `reference_rewrites` rows could conflict textually in `rename-surfaces.json`. Mitigation: one surface object per line block, and each child edits only its own row.
- Hash-coupled files are invalidated by a text rewrite and cannot be detected by the tool. Mitigation: listed as advisories in every report.
- The entry scripts' top-level guarded call and default seams are not exercised by unit tests and could lower per-file coverage. Mitigation: keep the entry scripts to wiring only and test the default wrapper bodies with a local command double.
- The Linux runner is case-sensitive and checks out LF. Mitigation: all fixtures are in-memory byte arrays with `/` paths and exact casing.
- `git mv` into a missing directory: the tool creates the destination parent through the store seam before each file-level move.

### Reference Scope

`-Surface <name> -ReferenceScope` applies only that surface's `reference_rewrites` pairs (ordinal literal replacement, protected spans masked) to every tracked, non-excluded text file of any surface other than `tool` and `runbook`. Exclusions X1 to X7 apply. The full mapping is not applied and no path is renamed. Edits are reported only in `## Cross-Surface References`, with the owner surface of each edited file.

## Implementation Strategy

New files:

| Path | Role |
| --- | --- |
| `scripts/product-rename/ProductRename.Mapping.psm1` | Pure: mapping load and M1-M5, protected spans, rewrite and occurrence count, byte and encoding decisions |
| `scripts/product-rename/ProductRename.Surface.psm1` | Pure: surface load and S1-S5, claim and collision check, exclusion decision, `.dev/active` resolution, move units, marker validation |
| `scripts/product-rename/ProductRename.Report.psm1` | Pure: report rendering and guard finding lines |
| `scripts/product-rename/Invoke-ProductRename.ps1` | Entry: parameters, `Invoke-GitExe`, `Invoke-GhExe`, default store, apply sequence |
| `scripts/product-rename/Invoke-ProductRenameGuard.ps1` | Entry: guard, `Invoke-GitExe`, default store |
| `scripts/product-rename/rename-mapping.json` | Mapping data |
| `scripts/product-rename/rename-surfaces.json` | Surface, exclusion, slug, advisory data |
| `scripts/product-rename/enforced/.gitkeep` | Marker directory |
| `.github/workflows/_product-rename-guard.yml` | Reusable guard workflow |
| `tests/scripts/product-rename/ProductRename.Mapping.Tests.ps1` | Mapping module tests |
| `tests/scripts/product-rename/ProductRename.Surface.Tests.ps1` | Surface module tests |
| `tests/scripts/product-rename/ProductRename.Report.Tests.ps1` | Report module tests |
| `tests/scripts/product-rename/Invoke-ProductRename.Tests.ps1` | Tool entry tests (mocked wrappers, in-memory store) |
| `tests/scripts/product-rename/Invoke-ProductRenameGuard.Tests.ps1` | Guard entry tests |
| `tests/scripts/product-rename/ProductRename.RepoGate.Tests.ps1` | Committed data against the tracked tree; guard result on the current tree |
| `tests/scripts/workflows/ProductRenameGuardWorkflow.Tests.ps1` | Text invariants of `_product-rename-guard.yml` and the `ci.yml` caller |

Each production file is planned under 500 lines. Glob matching imports `.claude/lib/blast-radius/BlastRadiusGlob.psm1`.

Changed files:

- `.github/workflows/ci.yml`: an ungated caller job `product-rename-guard` (`uses: ./.github/workflows/_product-rename-guard.yml`, no `needs:`, no `if:`), added to the `ci-required-gate` `needs:` list.
- `.github/workflows/_product-rename-guard.yml` content: `on: workflow_call` and `workflow_dispatch`; one job `product-rename-guard` named `Product Rename Guard`; `runs-on: ubuntu-latest`; `permissions: contents: read`; `actions/checkout` with `persist-credentials: false`; one `shell: pwsh` step running `./scripts/product-rename/Invoke-ProductRenameGuard.ps1`. Check context: `product-rename-guard / Product Rename Guard`.
- `tests/scripts/workflows/CiRequiredGateWorkflow.Tests.ps1`: WG02 expects 12 jobs besides the gate (message "twelve").
- `.github/workflows/README.md`: a reusable-workflow row for `_product-rename-guard.yml` and the job in the docs-only gate sentence.
- `.agents/skills/execution-environment/SKILL.md` `## CI Shape and Required Checks`: the job and check name; then `Invoke-HarnessGeneration.ps1` regenerates `.claude/skills/execution-environment/SKILL.md`, and the two bundle copies under `extensions/drm-copilot/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md` and `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md` end byte-identical to the source. A bundle copy the generator does not write is copied from the source.
- `quality-tiers.yml`: a T4 entry for `scripts/product-rename`.
- Not changed: `scripts/ci/CiRequiredGate.psm1` (a needed job outside the skippable set must already be `success`).

Dependency changes: none. Logging: named error lines and the report only. Rollout: the guard ships with no marker, so it is inert until a surface child adds its marker.

## Acceptance Criteria

- [ ] AC-01 Mapping: the committed `rename-mapping.json` loads, and a fixture breaking each of M1 to M5 fails with `PRODUCT_RENAME_MAPPING_INVALID` naming the rule; every row of the mapping table is rewritten to its target, longest match first and case-sensitive (`DRM-copilot` unchanged); and `drmoisan/drm-copilot` inside URLs and `uses:` lines is neither rewritten nor counted (`ProductRename.Mapping.Tests.ps1`).
- [ ] AC-02 Bytes: UTF-8 BOM, CRLF, LF, mixed endings, and a missing final newline are preserved byte for byte; binary, non-UTF-8, UTF-16, and symlink inputs are skipped and reported as `BINARY`, `NOT_UTF8`, `UNSUPPORTED_ENCODING`, and `SYMLINK` (`ProductRename.Mapping.Tests.ps1`, `Invoke-ProductRename.Tests.ps1`).
- [ ] AC-03 Determinism: two dry runs on the same in-memory tree produce byte-identical reports, and after an apply a second run reports zero files, zero occurrences, and zero path renames and writes no file (`Invoke-ProductRename.Tests.ps1`).
- [ ] AC-04 Collision: a path claimed by two surfaces makes both scripts exit 4 with `PRODUCT_RENAME_SURFACE_COLLISION: <path>: <surface>, <surface>`, and a path no surface claims is classified `residual` (`ProductRename.Surface.Tests.ps1`, `Invoke-ProductRename.Tests.ps1`).
- [ ] AC-05 Committed surface table: `rename-surfaces.json` passes S1 to S5 and yields zero collisions over the tracked path list and over the same list with `extensions/drm-copilot/` replaced by `extensions/drm-harness/`, and each path reassigned by TG-D3 resolves to its stated surface (`ProductRename.RepoGate.Tests.ps1`).
- [ ] AC-06 Exclusions: a path under each rule X1 to X7 is never rewritten and never moved in apply mode (`ProductRename.Surface.Tests.ps1`, `Invoke-ProductRename.Tests.ps1`).
- [ ] AC-07 Issue state: `.dev/active` folders resolve by the override, dated, leading-number, unresolved, and mismatch rules; `OPEN` is included, `CLOSED` is excluded, and a non-zero exit, empty output, non-JSON output, or unknown state is `LOOKUP_FAILED` and excluded; each issue is looked up once in ascending order; every gh argument list is `issue view <N> --json state` with `--repo` only when `-Repository` is given, and none contains `edit`, `comment`, `close`, `create`, or `api` (`ProductRename.Surface.Tests.ps1`, `Invoke-ProductRename.Tests.ps1`).
- [ ] AC-08 The dry-run report lists each `.dev/active` folder with its issue state and its include or exclude decision (`ProductRename.Report.Tests.ps1`, `Invoke-ProductRename.Tests.ps1`).
- [ ] AC-09 Report format: the sections appear in the order of `### Report Format`, an empty section renders `None.`, the output contains no drive letter, no leading `/` path, and no `\`, and a dry run records zero store writes and zero `git mv` calls (`ProductRename.Report.Tests.ps1`, `Invoke-ProductRename.Tests.ps1`).
- [ ] AC-10 CLI contract: each parameter rule and each tool exit code in `### Exit Codes and Named Errors` is produced by its triggering input, including `PRODUCT_RENAME_SURFACE_NOT_INVOCABLE` for `tool` and `runbook` and dry run as the default mode (`Invoke-ProductRename.Tests.ps1`).
- [ ] AC-11 Apply: a dirty tree exits 5 with `PRODUCT_RENAME_TREE_DIRTY` before any write; path renames are issued as `git mv -- <old> <new>` deepest-first after the destination parent is created, a directory unit of another surface is reported `deferred-to-owner:<surface>`, and a failing move exits 6 with `PRODUCT_RENAME_MOVE_FAILED` and the list of applied moves (`Invoke-ProductRename.Tests.ps1`).
- [ ] AC-12 Reference scope: `-ReferenceScope` applies only the selected surface's `reference_rewrites` across every non-excluded surface other than `tool` and `runbook`, renames no path, and reports the edits only in `## Cross-Surface References`; every report lists the hash-coupled advisories (`Invoke-ProductRename.Tests.ps1`, `ProductRename.Report.Tests.ps1`).
- [ ] AC-13 Guard modes: the guard exits 1 with finding lines in the format of `### Invoke-ProductRenameGuard.ps1` for a token in a marked surface, exits 0 for a clean marked surface and for a token in an unmarked surface, scans every non-excluded path when `full.json` is present, never reports `.dev/**` paths or protected spans, and makes no gh call (`Invoke-ProductRenameGuard.Tests.ps1`).
- [ ] AC-14 Markers: a stem mismatch, a `tool` or `runbook` marker, an unknown stem, an unknown key, an `exclude` in `full.json`, and an `exclude` glob matching a path outside the declaring surface each exit 2 with `PRODUCT_RENAME_MARKER_INVALID` (`Invoke-ProductRenameGuard.Tests.ps1`, `ProductRename.Surface.Tests.ps1`).
- [ ] AC-15 No product rename: `scripts/product-rename/enforced/` contains only `.gitkeep`, the guard exits 0 on the current tree (`ProductRename.RepoGate.Tests.ps1`), and `git diff --name-status main...HEAD` lists no rename entry and changes no file outside the paths named in `## Implementation Strategy`.
- [ ] AC-16 CI wiring: `ProductRenameGuardWorkflow.Tests.ps1` asserts the triggers, permissions, runner, checkout credentials, and run line of `_product-rename-guard.yml` and the ungated caller in `ci.yml`; WG02 in `CiRequiredGateWorkflow.Tests.ps1` passes with 12; the `quality-tiers.yml` T4 entry passes the tier-classification check; and the execution-environment brief source, its generated copy, and both bundle copies are byte-identical (`test_brief_copies_are_byte_identical`, `HarnessGeneration.RepoGate.Tests.ps1`, `Invoke-HarnessGeneration.ps1 -Check`).
- [ ] AC-17 Coverage: line coverage is >= 85% for each new PowerShell production file in `artifacts/pester/powershell-coverage.xml` of the final QA parallel run.
- [ ] AC-18 The guard CI job `product-rename-guard / Product Rename Guard` runs on pull requests and reports `success` on the integration PR (pending integration CI, `child_ci: integration_only`).

## Definition of Done

- [ ] Acceptance criteria documented and mapped to tests or deterministic checks
- [ ] Behavior matches acceptance criteria on Windows and on the Linux CI runner
- [ ] Tests added under `tests/scripts/product-rename/` and `tests/scripts/workflows/`
- [ ] Edge cases and error handling covered by tests
- [ ] Workflows README and execution-environment brief updated through their sources
- [ ] Toolchain pass completed (format, analyze, test) with one parallel run per test stage
