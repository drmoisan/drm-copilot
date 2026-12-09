# Research: drm-harness-rename-tool-and-guard (Issue #1250)

- Epic: #1249 (`drm-harness-rename`), wave 0, complexity C3
- Mode: preparation research for spec and plan
- Timestamp note: the task-researcher has no clock tool (Read, Grep, Glob, WebFetch, Write only), and two time-service fetches failed. The filename stamp `2026-11-29T03-00` was not read from a clock; it is later than the plan scaffold stamp (`2026-11-28T21-22` America/New_York, which is `2026-11-29T02-22` UTC). The orchestrator may rename the file with a clock-read stamp.
- Evidence method: all counts below come from the Grep tool (ripgrep over the worktree, honoring `.gitignore`). Grep `count` mode reports matching lines, not individual matches. The worktree includes untracked, non-ignored files, so every count is a working-tree figure. Orchestrator to confirm against `git ls-files` where a count feeds an acceptance criterion.

## 1. Tool Location and Layout

### Layouts compared

| Location | Pattern | Ownership and distribution | Fit |
| --- | --- | --- | --- |
| `scripts/ci/` | Pure `<Name>.psm1` (no manifest) plus thin entry `Invoke-<Name>.ps1` that holds I/O behind scriptblock seams (`CiChangeScope.psm1` + `Invoke-CiChangeScope.ps1`, `CiRequiredGate.psm1` + `Invoke-CiRequiredGate.ps1`) | Residual surface; `scripts/ci/Set-CiRequiredChecks.ps1` is byte-pinned to the bundle copy `extensions/drm-copilot/resources/ci-workflows/Set-CiRequiredChecks.ps1` (`push-down-ci-contract.test.ts`) | Pattern is the right model; the folder itself is owned by another surface |
| `scripts/dev-tools/` | Mixed scripts and `.psm1` modules | Holds release scripts (release surface) and dev scripts (residual); several files are mirrored as `extensions/drm-copilot/resources/templates/*.ps1` | Shared with two surfaces; rejected |
| `scripts/powershell/` | `PoshQC/` module and `Publish-DrmCopilotExtension.ps1` | PoshQC is the QC module that CI side-checks out for destinations (`harness-powershell.yml`); publish script is release | Rejected |
| `.claude/lib/` | Runtime library folders | Harness surface; bundled and pushed down to destinations | Rejected (owned by harness, distributed) |
| New `scripts/product-rename/` | Same as `scripts/ci/` | Not bundled: `config/harness-parity-matrix.json` names only `scripts/harness-generation/sources/**` paths under `scripts/` (verified by Grep of `"scripts/` entries); no resource folder copies anything from a new `scripts/` subfolder | Recommended |

### Recommended layout

The folder name avoids both product names, so the tool's own paths never contain an old-name token and never need a path rename.

| Path | Role |
| --- | --- |
| `scripts/product-rename/ProductRename.Mapping.psm1` | Pure: mapping load and validation, protected spans, text rewrite and occurrence counting, binary and encoding decisions |
| `scripts/product-rename/ProductRename.Surface.psm1` | Pure: surface table load, glob classification, collision check, exclusion decision, `.dev/active` folder issue-number parsing |
| `scripts/product-rename/ProductRename.Report.psm1` | Pure: dry-run report and guard findings rendering (ordinal sort, repository-relative paths only) |
| `scripts/product-rename/Invoke-ProductRename.ps1` | Entry: store, git, and gh seams; `-Surface`, `-DryRun`/apply; dot-source guard `if ($MyInvocation.InvocationName -ne '.')` as in `Invoke-CiChangeScope.ps1` |
| `scripts/product-rename/Invoke-ProductRenameGuard.ps1` | Guard entry for CI and local runs |
| `scripts/product-rename/rename-mapping.json` | Versioned mapping table and protected patterns |
| `scripts/product-rename/rename-surfaces.json` | Surface table, permanent exclusions, epic child slugs |
| `scripts/product-rename/enforced/.gitkeep` | Marker directory (the `.gitkeep` convention exists, for example `scripts/bash/.gitkeep`) |
| `tests/scripts/product-rename/<Name>.Tests.ps1` | One test file per production file, mirrored path |
| `.github/workflows/_product-rename-guard.yml` | Reusable guard workflow |

Glob matching reuses `Test-GlobMatch` from `.claude/lib/blast-radius/BlastRadiusGlob.psm1` (ordinal, case-sensitive, whole-string, `**`/`*`/`?` vocabulary), the module that `.claude/lib/regeneration/RegenerationClassifier.psm1` already imports. The module contains no old-name token (verified by Grep). PowerShell `-like`/`-clike` are unsuitable because `*` crosses `/` and `[` is a character class.

### Conventions that apply automatically

- Test discovery: `config/poshqc-scan.json` scan folders are `scripts`, `tests/powershell`, `tests/scripts`, so new tests are found and sharded without config edits. `config/poshqc-shard-weights.json` is optional per file.
- Coverage population: `config/poshqc-coverage.json` roots include `scripts`, so every new production file is in the denominator with no edit. The 85% line threshold applies per file and there is no branch gate. The entry scripts must stay thin because the guarded top-level call is not covered by tests.
- Tier classification: `scripts/dev_tools/quality_tiers_contract.py` rule R3 makes every `scripts/<name>` folder that directly holds a code file a project. A new `scripts/product-rename/` therefore needs a `quality-tiers.yml` entry (T4, like `scripts/ci`), or the tier-classification step fails with `QT008`.
- Leak allowlist: `config/poshqc-leak-allowlist.json` needs no entry if the tests set no environment variable, global variable, global function, or location.
- File size: 500 lines is guidance, 700 is advisory, and above 800 is the hard block (`tests/scripts/ci/FileSizePolicy.RepoGate.Tests.ps1`, PreToolUse hook). New files are not in `config/file-size-baseline.json`. Splitting the pure logic into three modules keeps each file under 500 lines.
- Analyzer settings: `scripts/powershell/PoshQC/settings/pssa.settings.psd1`. Formatting: Invoke-Formatter through PoshQC.

## 2. Old-Name Inventory

### Variant family (case-sensitive, matching lines)

| Form | Lines (whole tree) | Files | In epic mapping | Notes |
| --- | --- | --- | --- | --- |
| `drm-copilot` | 160869 | 14516 | yes | Base form |
| `drm_copilot` | 131532 | 5540 | yes | Python package `drm_copilot_discovery`; dominated by `.dev/` evidence |
| `drmCopilot` | 1821 | 505 | yes | 1803 lines are `drmCopilotExtension` |
| `drmCopilotExtension` | 1803 | 498 | yes | Command and settings prefix |
| `DrmCopilot` | 1470 | 269 | yes | PowerShell names such as `Enter-DrmCopilotShell` |
| `drmcopilot` | 591 | 248 | **no** | Copilot MCP server label `drmcopilotextension/*` in `.github/agents/*.agent.md` and their bundle copies; tool prefix `mcp_drmcopilotext_` in `.github/instructions/powershell-*.instructions.md`, `scripts/harness-generation/sources/rules/powershell.md`, and agent bodies; evidence file names `*drmcopilotshell*` under `.dev/active/1067-*` |
| `DRM_COPILOT` | 54 | 30 | **no** | Push-down CI template markers `__DRM_COPILOT_CI_JOBS__`, `__DRM_COPILOT_CI_GATE_NEEDS__`, `__DRM_COPILOT_CI_USES__`, `__DRM_COPILOT_CI_WITH__` (`push-down-ci-workflows.ts`, `resources/ci-workflows/caller/**`, tests); Python constants in `tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py` |
| `DRM-COPILOT` | 5 lines | 3 | **no** | `extensions/drm-copilot/test/lib/validate/semantic-mcp-identity.test.ts` (malformed-identity case `mcp__DRM-COPILOT__...`) and two `.dev/active/0980-*` evidence JSON files |
| `DRM Copilot` | 7 (whole tree); 5 outside `.dev/` | 6 (whole tree); 4 outside `.dev/` | **no** | `.devcontainer/README.md`, both `devcontainer.json` names, `tests/scripts/powershell/Publish-DrmCopilotExtension.Tests.ps1` |
| `mcp__drm-copilot__` | 6886 | 2880 | yes | Contains `drm-copilot` |
| `@danmoisan/drm-copilot-mcp` | 409 | 212 | yes | Contains `drm-copilot` |
| `DanMoisan.drm-copilot` | 2 | 2 | yes | Both under `.dev/` |
| `danmoisan.drm-copilot` (any case) | 39 | 20 | **no** as a listed entry | Lowercase extension id form; covered by the `drm-copilot` base rewrite |
| `DRMCOPILOT`, `Drm-Copilot`, `drm copilot`, `DRM-Copilot` | 0 | 0 | n/a | Queried individually; absent |

All 37 other casing and separator combinations of `drm|Drm|DRM` x `- _ space . none` x `copilot|Copilot|COPILOT`, and odd mixed casings, returned no match (see Numeric Derivation Evidence).

### Recommended mapping table (ordinal, case-sensitive, longest-first)

| From | To | Status |
| --- | --- | --- |
| `@danmoisan/drm-copilot-mcp` | `@danmoisan/drm-harness-mcp` | epic |
| `drmcopilotextension` | `drmharnessextension` | add |
| `DanMoisan.drm-copilot` | `DanMoisan.drm-harness` | epic |
| `danmoisan.drm-copilot` | `danmoisan.drm-harness` | add |
| `drmCopilotExtension` | `drmHarnessExtension` | epic |
| `mcp__drm-copilot__` | `mcp__drm-harness__` | epic |
| `drmcopilotext` | `drmharnessext` | add |
| `DRM-COPILOT` | `DRM-HARNESS` | add |
| `DRM_COPILOT` | `DRM_HARNESS` | add |
| `DRM Copilot` | `DRM Harness` | add |
| `drm-copilot` | `drm-harness` | epic |
| `drm_copilot` | `drm_harness` | epic |
| `drmCopilot` | `drmHarness` | epic |
| `DrmCopilot` | `DrmHarness` | epic |
| `drmcopilot` | `drmharness` | add |

Order rule: source length descending, then ordinal. Equal-length entries never overlap, because the family members differ in casing or separator at fixed positions.

Validation rules the tool enforces at load time:

- M1. Every source is unique and non-empty, and every source contains one of the base forms (`drm-copilot`, `drm_copilot`, `drmCopilot`, `DrmCopilot`, `drmcopilot`, `DRM_COPILOT`, `DRM-COPILOT`, `DRM Copilot`).
- M2. Consistency: each compound entry's target equals the result of rewriting its source with the base entries alone. All 15 rows above satisfy this rule. Output therefore does not depend on entry order, and the compound rows exist for identity and reporting.
- M3. Idempotency: no target contains any source. This guarantees that a second run reports zero changes.
- M4. The table carries `schema_version: 1` and a `mapping_version` integer.

### Substrings that must not be rewritten (protected spans)

| Pattern | Where (outside `.dev/`) | Reason |
| --- | --- | --- |
| `drmoisan/drm-copilot` (repository slug; covers `github.com/drmoisan/drm-copilot`, `.git`, `/issues/...`, `/pull/...`, `#readme`, `repos/drmoisan/drm-copilot/rulesets/15241672`, and `uses: drmoisan/drm-copilot/.github/workflows/harness-*.yml@...`) | 196 lines in 125 files, including both `package.json` repository/bugs/homepage fields, `extensions/drm-copilot/src/lib/push-down/push-down-ci-workflows.ts` (harness repository for destination `uses:`), `integration-validate-artifacts.ts` (a regex that validates destination `uses:` lines), `.devcontainer/*`, the execution-environment brief (ruleset API path), and many test fixtures (`tests/fixtures/orchestrator_state_issue_adoption/*.json` issue URLs) | External identity until owner decision D3 |
| Lock files `package-lock.json`, `extensions/*/package-lock.json`, `packages/mcp-server/package-lock.json`, `poetry.lock` | `name` fields hold `drm-copilot`, `@danmoisan/drm-copilot-mcp`, and `drm-copilot-discovery` | Regenerated by the package manager in the owning child, never edited by the tool |

The protected-pattern list lives in `rename-mapping.json` as ordinal literals or anchored regexes. Rewrite and guard both mask protected spans before matching.

### Per-top-level-directory size (any variant, matching lines and files)

| Path | Files | Lines |
| --- | --- | --- |
| `.agents/` | 21 | 78 |
| `.claude/` | 193 | 489 |
| `.codex/` | 77 | 252 |
| `.devcontainer/` | 11 | 34 |
| `.github/` | 61 | 198 |
| `.vscode/` | 3 | 7 |
| `config/` | 7 | 41 |
| `docs/` | 0 | 0 |
| `examples/` | 32 | 38 |
| `extensions/` | 525 | 1906 |
| of which `extensions/drm-copilot/resources/` | 367 | 1041 |
| `packages/` | 172 | 1888 |
| `schemas/` | 38 | 831 |
| `scripts/` | 116 | 334 |
| `tests/` | 662 | 2956 |
| root files (`.gitignore`, `.mcp.json`, `AGENTS.md`, `README.md`, `jest.config.cjs`, `package-lock.json`, `package.json`, `poetry.lock`, `pyproject.toml`, `quality-tiers.yml`, `run-node-tool.cjs`, `testResults.xml`) | 12 | 134 |
| Total outside `.dev/` | 1929 | 9185 |
| `.dev/active/` | 7823 | 199896 |
| `.dev/completed/`, `.dev/archive/`, `.dev/potential/promoted/` | 10123 | 82601 |
| `.dev/epics/`, `.dev/research/`, `.dev/parallel/` | 80 | 1501 |
| `.dev/potential/` (top level only) | 26 | 61 |

`scripts/` breakdown (files): `dev_tools` 50, `harness-generation` 49, `dev-tools` 12, `ci` 2, `harness` 2, `powershell` 1. `tests/` breakdown (files): `discovery_runtime` 177, `scripts/dev_tools` 147, `fixtures` 101, `scripts/claude-hooks` 59, `scripts/claude-lib` 57, `scripts/claude-runtime` 37, `scripts/codex-hooks` 22, `scripts/dev-tools` 21, `schemas` 8, `scripts/ci` 6, `scripts/harness-generation` 6, `scripts/powershell` 6, `shell` 4, `scripts/workflows` 3, `scripts/claude-skills` 2, `scripts/codex-scripts` 2, `scripts/harness` 2, `scripts/copilot-hooks` 1, `unit` 1. Orchestrator to confirm whether root `testResults.xml` is tracked.

## 3. Path Renames

Paths whose segments contain an old-name token (Glob, case-insensitive on this host):

| Path | Kind | Owner surface |
| --- | --- | --- |
| `extensions/drm-copilot/` | directory (the whole extension, including `resources/`, push-down modules, `PUBLISHING.md`, `CHANGELOG.md`) | extension (directory unit) |
| `packages/discovery-runtime/src/drm_copilot_discovery/` | directory (Python import package) | python |
| `.github/workflows/_drm-copilot-extension-tests.yml` | file | extension |
| `extensions/drm-copilot/resources/ci-workflows/caller/drm-copilot-ci.template.yml` | file | push-down (see section 4) |
| `scripts/dev-tools/DrmCopilotPromptSupport.ps1`, `scripts/dev-tools/Enter-DrmCopilotShell.ps1`, `tests/scripts/dev-tools/Enter-DrmCopilotShell.Tests.ps1` | files | residual |
| `scripts/powershell/Publish-DrmCopilotExtension.ps1`, `tests/scripts/powershell/Publish-DrmCopilotExtension.Tests.ps1` | files | release |
| `.dev/active/1067-pester-fixtures-platform-independent/evidence/**/*drmcopilotshell*` (3 files) | files | excluded if issue #1067 is closed; otherwise residual |
| `.dev/potential/promoted/2026-11-28-rename-drm-copilot-to-drm-harness.md` | file | excluded (D1a) |

No other tracked directory segment contains a token: `**/*drm_copilot*/**`, `**/*drm-copilot*/**`, and the camel-case forms matched only the two directories above.

Move-unit rule (recommended): for each tracked path, the move unit is the prefix that ends at the shallowest segment containing a token. Distinct units are moved deepest-first with `git mv -- <unit> <mapped unit>`, so a shallower directory move never invalidates a deeper pending move. A directory unit is moved as one `git mv` only when the surface table names it as a directory rename owned by the running surface (`extensions/drm-copilot` for extension, `packages/discovery-runtime/src/drm_copilot_discovery` for python). The move relocates every file under it, including files that other surfaces own for content. Content ownership and location ownership are therefore separate: the directory owner moves the files, and each surface later rewrites the content of its own files at their new location. Whether `git mv` of a file creates a missing destination directory is not verified here; executor to verify, and the tool should create the parent through its store seam before a file-level move.

## 4. Surface Table Encoding

### Matching rules

- A surface is `{ name, owner_child, include[], exclude[], directory_renames[] }`. A path is claimed by a surface when it matches an `include` glob and no `exclude` glob of that surface. A path claimed by two or more surfaces fails the run with `PRODUCT_RENAME_SURFACE_COLLISION: <path>: <surface>, <surface>`. The check runs over every tracked path on every invocation, not only the selected surface. A path claimed by none is `residual`.
- Globs use the extension folder as `extensions/*/`, so the table matches both `extensions/drm-copilot/` (waves 0 and 1) and `extensions/drm-harness/` (waves 2 and 3, after the extension child moves the folder). The same applies to `packages/discovery-runtime/src/*/`. Literal old folder names in the table would leave the wave-2 children with no files.
- Mirror pairs that a contract test pins byte-identical must belong to one surface. Otherwise one child's sweep breaks the other child's test until the second child runs.
- Tests follow the production surface explicitly. A test glob is listed in the same surface; the tool does not infer mirroring.

### Recommended encoding

| Surface | include | exclude |
| --- | --- | --- |
| tool | `scripts/product-rename/**`, `tests/scripts/product-rename/**`, `.github/workflows/_product-rename-guard.yml` | none; the whole surface is permanently excluded from sweep and guard |
| runbook | the runbook path (open question Q3; default `docs/runbooks/drm-harness-rename.runbook.md`) | none; permanently excluded |
| extension | `extensions/*/**`, `packages/mcp-server/**`, `.vscode/**`, `.github/workflows/_drm-copilot-extension-tests.yml`, `.github/workflows/_drm-harness-extension-tests.yml`, `.github/workflows/ci.yml`, `.github/workflows/_npm-audit-gate.yml`, `.github/workflows/README.md`, `.github/dependabot.yml`, `package.json`, `package-lock.json`, `jest.config.cjs`, `run-node-tool.cjs`, `.gitignore`, `quality-tiers.yml`, `tests/unit/**`, `tests/scripts/workflows/**` | `extensions/*/resources/**`, `extensions/*/src/lib/push-down/**`, `extensions/*/src/lib/push-down-integration/**`, `extensions/*/src/**/*push-down*`, `extensions/*/test/lib/push-down/**`, `extensions/*/test/lib/push-down-integration/**`, `extensions/*/test/**/*push-down*`, `extensions/*/PUBLISHING.md`, `extensions/*/CHANGELOG.md` |
| harness | `scripts/harness-generation/**`, `scripts/harness/**`, `.claude/**`, `.agents/**`, `.codex/**`, `.github/agents/**`, `.github/instructions/**`, `.github/codex/**`, `.github/hooks/**`, `.github/copilot-instructions.md`, `.mcp.json`, `AGENTS.md`, `CLAUDE.md`, `extensions/*/resources/**`, `config/harness-parity-matrix.json`, `config/harness-parity-matrix.schema.json`, `tests/scripts/claude-hooks/**`, `tests/scripts/codex-hooks/**`, `tests/scripts/copilot-hooks/**`, `tests/scripts/claude-lib/**`, `tests/scripts/claude-runtime/**`, `tests/scripts/claude-skills/**`, `tests/scripts/codex-scripts/**`, `tests/scripts/harness-generation/**`, `tests/scripts/harness/**` | `extensions/*/resources/ci-workflows/**` |
| python | `packages/discovery-runtime/**`, `tests/discovery_runtime/**`, `pyproject.toml`, `poetry.lock`, `scripts/dev_tools/**`, `tests/scripts/dev_tools/**` | none |
| push-down | `extensions/*/src/lib/push-down/**`, `extensions/*/src/lib/push-down-integration/**`, `extensions/*/src/**/*push-down*`, `extensions/*/test/lib/push-down/**`, `extensions/*/test/lib/push-down-integration/**`, `extensions/*/test/**/*push-down*`, `extensions/*/resources/ci-workflows/**`, `.github/workflows/harness-*.yml`, `scripts/ci/Set-CiRequiredChecks.ps1`, `tests/scripts/ci/Set-CiRequiredChecks.Tests.ps1` | none |
| release | `.github/workflows/publish-*.yml`, `.github/workflows/verify-published-releases.yml`, `extensions/*/PUBLISHING.md`, `extensions/*/CHANGELOG.md`, `scripts/powershell/Publish-*Extension.ps1`, `tests/scripts/powershell/Publish-*Extension.Tests.ps1`, `scripts/dev-tools/Invoke-FullRelease*.ps1`, `scripts/dev-tools/Invoke-MarketplacePublish.ps1`, `scripts/dev-tools/Invoke-ReleaseReconciliation.ps1`, `scripts/dev-tools/Invoke-ReleaseTagPush.ps1`, `scripts/dev-tools/Invoke-ReleaseVerification*.ps1`, `scripts/dev-tools/SideloadedExtensionPublish.psm1`, `scripts/dev-tools/publish-sideloaded-extension.ps1`, the mirrored tests under `tests/scripts/dev-tools/` for those names, `tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1`, `tests/scripts/workflows/VerifyPublishedReleasesWorkflow.Tests.ps1` | none |
| residual | everything unclaimed | n/a |

The extension `tests/scripts/workflows/**` include collides with the two release workflow tests. The release include wins only if the extension row adds them to its `exclude`. The planner should either add those two exact paths to the extension `exclude` or narrow the extension include to the four `Ci*Workflow`, `NpmAuditGateWorkflow`, `PoshQcWorkflow`, and `VsCodeQualityTasks` test files. The collision check catches this at load time either way. The same check applies to `extensions/*/src/**/*push-down*`, which is excluded from extension and included in push-down.

### Ambiguities and overlaps found

1. Push-down modules inside the extension folder (verified paths): `src/lib/push-down/**` (`push-down-*.ts`, `claude-*.ts`, `codex-*.ts`, `copilot-customizations*.ts`, `filesystem-adapter.ts`, `reference-rewrites.ts`), `src/lib/push-down-integration/**` (`integration-*.ts`, `workflow-yaml-reader.ts`), and top-level wiring `src/mcp-handlers/push-down-handlers.ts`, `src/mcp-handlers/push-down-integration-handlers.ts`, `src/mcp-push-down-integration-tool-definitions.ts`, `src/mcp-push-down-schema-properties.ts`, `src/mcp-tool-inputs-push-down.ts`, `src/mcp-tool-inputs-push-down-integration.ts`, `src/push-down-command-support.ts`, `src/repo-automation-service-push-down.ts`, `src/repo-automation-service-push-down-integration.ts`. The `*push-down*` name glob assigns the wiring files to push-down; the planner may instead keep wiring with extension. The decision must be written into the table.
2. `extensions/*/resources/ci-workflows/**` is push-down data, not regenerated harness output. Its byte twins are `.github/workflows/harness-*.yml` (pinned by `push-down-ci-contract.test.ts`, documented in `.github/workflows/README.md`) and `scripts/ci/Set-CiRequiredChecks.ps1` (pinned by the same test at `readRepo("scripts/ci/Set-CiRequiredChecks.ps1")`). All three groups go to push-down, and harness excludes `resources/ci-workflows/**`.
3. `.github/workflows/ci.yml` (residual by default) references `./.github/workflows/_drm-copilot-extension-tests.yml` and job id `drm-copilot-extension-tests`. When the extension child moves that workflow, `ci.yml` breaks unless the same child rewrites it. ci.yml is therefore assigned to extension, together with `_npm-audit-gate.yml` (matrix entry `extensions/drm-copilot`), `.github/dependabot.yml`, `.gitignore` (`extensions/drm-copilot/coverage` and negations), `quality-tiers.yml` (entry `extensions/drm-copilot`, which fails `QT007` once the folder moves), and `.github/workflows/README.md`.
4. Root `package.json`, `jest.config.cjs`, and `run-node-tool.cjs` are partly extension in the epic table. Line-level ownership cannot be enforced by a per-path collision check, so whole-file ownership is assigned to extension. `run-node-tool.cjs` spells the folder as `path.join(cwd, "extensions", "drm-copilot")`; the token rewrite covers it, but a path-prefix scan for `extensions/drm-copilot/` does not.
5. `scripts/harness/` (`HarnessParityMatrix.psm1`, `HarnessInventory.psm1`, tests under `tests/scripts/harness/`) is not in the epic harness row. It is assigned to harness here.
6. `.github/hooks/**` and `.github/copilot-instructions.md` are not in the epic harness row; both are harness customization surfaces. They are assigned to harness.
7. `tests/scripts/workflows/**` mirrors `.github/workflows/**`, which spans extension, push-down, release, and residual; see the collision note above.
8. `tests/scripts/dev-tools/**` and `tests/scripts/powershell/**` split between release and residual by file name.
9. `schemas/**`, `examples/**`, `tests/schemas/**`, `tests/fixtures/**`, `config/**` (except the parity matrix files), `docs/**`, `.devcontainer/**`, `README.md`, `scripts/dev-tools/**` (non-release), `scripts/powershell/PoshQC/**`, `scripts/bash/**`, `scripts/ci/**` (except `Set-CiRequiredChecks.ps1`), `tests/shell/**`, `tests/scripts/ci/**`, and open `.dev/**` records are residual.

### Cross-surface identifiers (design input for the surface children)

Per-surface content sweeps partition files, but several identifiers cross surfaces:

- The folder prefix `extensions/drm-copilot/` is referenced from the python surface (`tests/scripts/dev_tools/test_execution_environment_brief_contracts.py` `_RESOURCES`), the harness surface (`scripts/harness-generation/HarnessGeneration.psm1` `Get-HarnessBundlePath`, `HarnessInstructions.psm1`, `AGENTS.md`), and residual (`config/blast-radius.json`, `scripts/ci/CiRequiredGate.psm1`). The extension child cannot pass local final QC after `git mv extensions/drm-copilot ...` while those references still point at the old folder.
- The job id `drm-copilot-extension-tests` appears in `ci.yml`, `scripts/ci/CiRequiredGate.psm1`, `tests/scripts/ci/CiRequiredGate.Tests.ps1`, `tests/scripts/ci/Invoke-CiRequiredGate.Tests.ps1`, `tests/scripts/workflows/CiChangeScopeWorkflow.Tests.ps1`, `tests/scripts/dev_tools/test_execution_environment_brief_contracts.py`, `tests/scripts/dev_tools/test_host_environment_contracts.py`, `extensions/drm-copilot/test/package-typecheck-script.test.ts`, `extensions/drm-copilot/test/jest-config-resolution.test.ts`, and the four execution-environment brief copies.
- Content-hash coupling: `packages/discovery-runtime/src/drm_copilot_discovery/_build_manifest.json` records the `sha256` of every package file and the package name `drm-copilot-discovery`. `tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py` `PINNED_FROZEN_SURFACE_HASHES` pins byte hashes of harness files such as `.claude/agents/epic-orchestrator.md`. `examples/discovery/v2/**/scn-<sha256>.feature` names files by content hash. A text rewrite invalidates these hashes, and the tool cannot detect the coupling.

Recommendation: the tool supports a second, narrow mode for these cases. `-Surface <name> -ReferenceScope` applies only the surface's declared `reference_rewrites` (literal prefixes such as `extensions/drm-copilot/` and identifiers such as `drm-copilot-extension-tests`) to every non-excluded tracked file. The report lists those edits separately as `cross-surface references`. Because the tool is deterministic, two children that make the same edit produce identical lines, but a line that one child also changes for another token still conflicts. The planner of each surface child decides whether to use the mode; this child only provides it and tests it. Hash-coupled files are listed in the tool's report as a static advisory list from the surface data, and their owners regenerate them.

## 5. Exclusions

### Rule set (evaluated before surface matching; an excluded path is never rewritten or moved)

| Rule | Paths | Source |
| --- | --- | --- |
| X1 | `.dev/completed/**`, `.dev/archive/**`, `.dev/potential/promoted/**` | D1a |
| X2 | `.dev/active/<folder>/**` when the folder's issue is closed, or when its issue number cannot be resolved, or when the lookup fails (fail closed: exclude and report `UNRESOLVED` or `LOOKUP_FAILED`) | D1a |
| X3 | `.dev/epics/drm-harness-rename/**` | P2 |
| X4 | `.dev/active/<digits>-<child slug>/**` and `.dev/potential/*-<child slug>.md` for the eight child slugs | P2 |
| X5 | tool surface and runbook surface paths | P2 |
| X6 | lock files: `package-lock.json`, `extensions/*/package-lock.json`, `packages/mcp-server/package-lock.json`, `poetry.lock` (rewrite only; the owning child regenerates them) | Shared Design |
| X7 | protected spans inside any file (section 2) | Shared Design, D3 |
| X8 | per-surface marker exclusions (section 9), for example the push-down compatibility mapping data | P2 |

The eight child slugs from the epic manifest `features[].feature_folder` are `drm-harness-rename-tool-and-guard`, `drm-harness-rename-runbook`, `drm-harness-extension-and-mcp-identity`, `drm-harness-python-discovery-runtime`, `drm-harness-harness-sources-regeneration`, `drm-harness-push-down-compatibility`, `drm-harness-release-and-deprecation`, and `drm-harness-residual-sweep-and-guard-enforcement`. Seven of them currently exist only as `.dev/potential/2026-11-29-<slug>.md` (unpromoted), and the tool child's own entry is in `.dev/potential/promoted/`. X4 therefore must cover the unpromoted potential entries too, because they describe the mapping and are not under D1a until promoted.

### `.dev/active/<folder>` issue numbers

Observed folder shapes (Glob and Grep of `.dev/active/*/issue.md`):

- `<NNNN>-<slug>`, a 4-digit issue number with leading zeros below 1000 (for example `0527-...`, `0980-...`, `1250-...`): the majority shape.
- `YYYY-MM-DD-<slug>-<N>`: `2026-11-06-docs-tokenizer-scaling-1019` and `2026-11-06-execution-env-test-worktree-filter-1019`, whose `issue.md` both state `Issue: #1019` (adopted epic issue). A naive leading-number parse reads these as issue #2026.
- `0004-epic-1019-main-sync`: evidence files only, no `issue.md`. The leading number gives #4, while the slug names epic #1019.
- 105 folders have `issue.md`; 104 of them carry a `- Issue: #<N>` line, and every such line equals the folder's leading number or, for the two dated folders, the trailing number. `1048-pytest-xdist-parallel-test-cycle/issue.md` has `- Status: Promoted (#1048)` instead.

Recommended resolution order (deterministic, fail closed):

1. A date prefix `^\d{4}-\d{2}-\d{2}-` takes the trailing `-(\d+)$` number.
2. Otherwise a leading `^(\d+)-` number, with leading zeros stripped.
3. Otherwise `UNRESOLVED`, which means excluded and reported.
4. When `issue.md` exists and carries `- Issue: #<N>`, a value that differs from the folder number gives `MISMATCH`, which means excluded and reported.
5. An optional override map `folder_issue_overrides` in `rename-surfaces.json` (folder name to issue number or `exclude`) handles known irregular folders such as `0004-epic-1019-main-sync`. Default: no override, so that folder resolves to #4 and its state is read at run time.

### Issue state at run time

- The call is `gh issue view <N> --json state` (read-only). An existing `issue view ... --json` call shape is in `scripts/dev-tools/link-feature-docs.ps1` and `link-parent-child.ps1`. `OPEN` means include, `CLOSED` means exclude, and any non-zero exit, empty output, non-JSON output, or unknown state value means `LOOKUP_FAILED`, which excludes the folder.
- Each distinct issue number is looked up once per run (in-memory cache), in ascending number order, so the report and call log are deterministic.
- Do not pass `--repo`; `gh` resolves the repository from the checkout. An optional `-Repository` parameter covers a forked or renamed remote.
- GitHub sub-issues: the REST endpoint `GET /repos/{owner}/{repo}/issues/{issue_number}/sub_issues` exists (verified on docs.github.com). This repository does not use it: Grep for `sub_issues`, `sub-issue`, and `subIssue` outside `.dev/` returned nothing. Parent-child linking is a `Child Issues` body section written by `scripts/dev-tools/link-parent-child.ps1`, and epic children are listed in the epic manifest `features[]` with placeholder `issue_num` values 90001 to 90008 that are back-filled at fan-in. Recommendation: identify the epic's children by slug (X4), not by issue number and not by sub-issue API. The slug list is static data in `rename-surfaces.json`, which needs no network and survives the placeholder back-fill. Whether `gh issue view` can show sub-issues is not relevant to this design; orchestrator to confirm only if the owner wants sub-issue linking.

### `.dev/` areas outside D1a

- `.dev/potential/*.md` (not promoted) are open ideas, not finished-work records. Under literal D1a they are rewritten by the residual child, except the seven epic child entries (X4).
- `.dev/epics/<other>/`, `.dev/research/`, `.dev/parallel/`, and `.dev/engineering/` are not in D1a's enumeration. Most are records of finished runs (80 files with tokens across the first three). Literal D1a leaves them in residual scope. See open question Q2.

## 6. Seams for `gh`, `git`, and the File System

Existing patterns:

- Wrapper seams `Invoke-GitExe -GitArgs` and `Invoke-GhExe -GhArgs` in `scripts/ci/New-FileSizeBaseline.ps1`, `scripts/ci/Set-CiRequiredChecks.ps1` (returns `ExitCode`, `Output`, `ErrorOutput`, with a `-GhCommand` test double parameter), `scripts/dev-tools/Invoke-FullRelease*.ps1`, `Invoke-MarketplacePublish.ps1`, `Invoke-ReleaseTagPush.ps1`, `Invoke-ReleaseVerification.ps1`, `.claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.ps1`, and `.claude/lib/project-file-merge/Resolve-MergeableConflict.ps1`. This is option 1 of the PowerShell rule's seam order.
- Scriptblock invoker parameters `-GhInvoker`, `-GitInvoker`, `-OutputWriter`, and `-ReadVariable` in `scripts/ci/Invoke-CiChangeScope.ps1`. Its test `tests/scripts/ci/Invoke-CiChangeScope.Tests.ps1` dot-sources the entry script, passes fakes that record calls in `System.Collections.Generic.List[string]` fields of a scenario object, and mocks only `Add-Content` and `Write-Information`.
- Store seams: a hashtable of scriptblocks (`ReadText`, `ListEntries`, `WriteText`, `ReplaceText`, `EnsureDirectory`) in `.claude/lib/discovery-validation/DiscoveryAuthorization.psm1` (default store built by a function, test stores passed in), and a context object with `ReadFile` in `scripts/harness-generation/HarnessGeneration.psm1`.

Recommended seams:

- `Invoke-GitExe -GitArgs <string[]>` and `Invoke-GhExe -GhArgs <string[]>` in the entry script, mocked in Pester with `param([string[]]$GitArgs)` and `param([string[]]$GhArgs)` signature parity. Git uses are `ls-files -z` (tracked set), `ls-files -s -z` (to skip mode `120000` symlinks), `status --porcelain=v1 -z` (apply refuses a dirty tree), and `mv -- <old> <new>`. The gh use is `issue view <N> --json state` only.
- A store object `{ ReadBytes, WriteBytes, EnsureDirectory }` passed to the apply function. The default store uses `[System.IO.File]::ReadAllBytes` and `WriteAllBytes`, and tests pass a store backed by a `Dictionary[string, byte[]]` keyed by repository-relative path. No temporary file, no `TestDrive:`, and no `Set-Location`.
- Tests assert that every gh argument list starts with `issue`, `view`, carries `--json state`, and never contains `edit`, `comment`, or `close`. Together with the absence of any other gh call shape in the code, this covers "No GitHub issue body is edited".

## 7. Binary Detection, Encoding, and Line Endings

- Read bytes, never `Get-Content`/`Set-Content`, which normalize line endings and encoding.
- Binary: a NUL byte in the first 8000 bytes (Git's heuristic) means skip and report `BINARY`.
- Encoding: a UTF-8 BOM (`EF BB BF`) is stripped before decoding and restored on write. The body is decoded with `[System.Text.UTF8Encoding]::new($false, $true)` (throw on invalid bytes); a decode failure means skip and report `NOT_UTF8`. A UTF-16 BOM (`FF FE` or `FE FF`) means skip and report `UNSUPPORTED_ENCODING`. Precedent: `HarnessGeneration.psm1` `Read-HarnessRepositoryFile` decodes bytes with `UTF8Encoding($false)`.
- Line endings: no mapping source or target contains CR or LF, so in-string replacement leaves every `\r\n` and `\n` byte unchanged. A test proves byte-for-byte preservation for CRLF, LF, mixed, and no-final-newline inputs held in memory. `.gitattributes` rule `* text=auto eol=lf` normalizes committed text, and the `-text` entries (`tests/fixtures/project_file_merge/crlf-*.csproj`, `tests/fixtures/cleanup_worktrees/preserve/eol-crlf/**`, two handoff plan fixtures) keep CRLF on disk. In-memory CRLF test data avoids the CI-only failure class of CRLF fixtures committed as text.
- Write only when the bytes changed, which keeps the second run free of writes and timestamps.
- `git mv` is invoked through `Invoke-GitExe -GitArgs @('mv', '--', $old, $new)` after content rewrites. Unit tests assert the ordered call list (deepest unit first) and the in-memory store's key moves. A failure stops the run with the failing unit named; already-applied moves are listed for recovery through `git status`.

## 8. CI Guard Job

### Shape

- New reusable workflow `.github/workflows/_product-rename-guard.yml` with `on: workflow_call` and `workflow_dispatch`, one job `product-rename-guard` named `Product Rename Guard`, `runs-on: ubuntu-latest`, `permissions: contents: read`, `actions/checkout@v7` with `persist-credentials: false`, and one `shell: pwsh` step `run: ./scripts/product-rename/Invoke-ProductRenameGuard.ps1`. The check context is `product-rename-guard / Product Rename Guard`.
- The guard is a text scan of tracked files and needs no change-scope gating. Recommendation: wire the caller like `docs-validation` (no `needs:`, no `if:`, no `run-heavy` input), so it always runs and reports `success` or `failure` on docs-only runs too. `scripts/ci/CiRequiredGate.psm1` then needs no change, because a needed job that is not in `$script:CiRequiredGateSkippableJobs` must be `success` in both scopes. Adding `product-rename-guard` to `$script:CiRequiredGateDocsOnlyRequiredJobs` (defense in depth, with its docstring "eight non-skippable jobs") is optional; default is no change, which keeps `scripts/ci/` (residual) out of this child.
- The guard must not need `gh` in CI. Recommendation: the guard excludes `.dev/**` entirely (guard-only exclusion) in addition to the tool's permanent exclusions, so CI needs no issue token and no network call, and future records may quote the old name. The residual child's sweep still rewrites open `.dev/active` folders once.
- The pwsh rule for deliberately failing nested commands does not apply, because the step runs no command that is expected to fail. The guard exits 1 on findings, and that exit is intended to fail the job.

### Surfaces that must change in the same change

| File | Change | Pinned by |
| --- | --- | --- |
| `.github/workflows/ci.yml` | add caller job `product-rename-guard` (`uses: ./.github/workflows/_product-rename-guard.yml`) and add it to `ci-required-gate` `needs:` | `tests/scripts/workflows/CiRequiredGateWorkflow.Tests.ps1` WG01/WG02 |
| `tests/scripts/workflows/CiRequiredGateWorkflow.Tests.ps1` | WG02 literal `Should -Be 11` and its message "eleven jobs" become 12 and "twelve" | WG02 fails until it is updated |
| `.github/workflows/README.md` | add a row to the reusable-workflow table (the row format of `_drm-copilot-extension-tests.yml`), and extend the docs-only gate sentence that lists the jobs that must be `success` | no test; documentation parity |
| `.agents/skills/execution-environment/SKILL.md` (source) | in `## CI Shape and Required Checks`, add the job and check name to the job list and the docs-only paragraph | maintenance rule in `## Purpose and Maintenance`; `tests/scripts/dev_tools/test_execution_environment_brief_contracts.py` `test_brief_copies_are_byte_identical` |
| `.claude/skills/execution-environment/SKILL.md` | generated from the `.agents` source by `scripts/harness-generation/Invoke-HarnessGeneration.ps1` (`config/harness-parity-matrix.json` entry `claude:skill:execution-environment`, `disposition: generated`, `generated_from: .agents/skills/execution-environment/SKILL.md`) | `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1` |
| `extensions/drm-copilot/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md` and `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md` | bundle copies; `Get-HarnessBundlePath` maps generated targets to these paths | `test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py`, the four-copy identity test |
| `quality-tiers.yml` | add `scripts/product-rename` with tier T4 | tier classification `QT008` |

Whether the generator writes the `.agents` bundle copy, or only the `.claude` target and its bundle, is not verified here. The executor confirms by running the generator and then the four-copy identity test, and copies the source text into any bundle the generator does not write.

`.github/workflows/**` ownership: this child edits `ci.yml` structurally in wave 0, and the extension child sweeps it in wave 1 (section 4). The waves are serial, and the wave-0 sibling (runbook) touches no workflow, so the edits never run concurrently. Structural edits by the tool child are outside any sweep and are not subject to the collision check, which governs tool runs only.

No other workflow contract test enumerates every reusable workflow: Grep of `tests/` for directory enumerations of `.github/workflows` found only per-file reads. `tests/scripts/workflows/CiChangeScopeWorkflow.Tests.ps1` lists callers and reusable files explicitly and needs no change for an ungated job. `test_host_environment_contracts.py` pins Node and Poetry versions in named workflows only. actionlint runs locally through `scripts/dev-tools/run-actionlint.ps1` (pinned 1.7.12), not in CI.

## 9. Marker Files

- Directory: `scripts/product-rename/enforced/` (tool surface, permanently excluded, so a marker never needs rewriting). It is tracked through `.gitkeep`.
- One file per surface: `scripts/product-rename/enforced/<surface>.json`, where `<surface>` is one of `extension`, `python`, `harness`, `push-down`, `release`, `residual`. `tool` and `runbook` markers are rejected.
- Content, schema version 1, exactly these keys:

```json
{ "schema_version": 1, "surface": "push-down", "exclude": ["extensions/*/src/lib/push-down/legacy-server-names.ts"] }
```

  `surface` must equal the file stem. `exclude` is an optional array of globs. Each glob must match only paths that the declaring surface claims, and the guard fails with `PRODUCT_RENAME_MARKER_INVALID` otherwise. This lets a child declare its own permanent exclusions (for example the push-down compatibility mapping data under P2) without editing a shared file.
- Full enforcement: a reserved marker `scripts/product-rename/enforced/full.json` (`{ "schema_version": 1, "surface": "full" }`), which the residual child adds last. In full mode the guard scans every tracked path that no exclusion rule removes, regardless of surface markers. A marker file is preferred over a `-Full` parameter, because a parameter would require editing the workflow step (owned by extension after wave 1) and would put a shared edit back into the design that P3 avoids.
- Guard semantics: a surface without a marker is not scanned; a surface with a marker is scanned in full; findings are `path:line:column: token` lines in ordinal path order; the exit code is 0 for no findings and 1 for findings or an invalid marker. With no markers present, which is the state this child ships, the guard passes on the current tree.

## 10. Validators and Tests That Assert on Added Files

| Check | Effect on this child |
| --- | --- |
| `quality-tiers.yml` tier classification (`scripts/dev_tools/check_quality_tiers.py`, rule R3) | New `scripts/product-rename/` needs a T4 entry |
| `tests/scripts/workflows/CiRequiredGateWorkflow.Tests.ps1` | WG02 count 11 becomes 12; WG01 needs list check |
| `tests/scripts/dev_tools/test_execution_environment_brief_contracts.py` | Four copies must stay byte-identical; the required-contexts list is a subset check, so a new context does not break it |
| `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1` | The `.claude` brief must equal the rendering of the `.agents` source |
| `test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py`, pack-manifest completeness tests | Bundle brief copies must equal their sources; no new bundled file is added |
| `tests/scripts/ci/FileSizePolicy.RepoGate.Tests.ps1` and the PreToolUse file-size hook | New files must stay at or below 800 lines |
| `Invoke-PoshQCLeakScan` with `config/poshqc-leak-allowlist.json` | Tests must not leak environment, global, or location state |
| PoshQC shard completeness (`poshqc / PowerShell QC`) | New test files are assigned automatically |
| `config/harness-parity-matrix.json` | Not affected; `scripts/product-rename/**` is not a harness surface |
| `config/ci-docs-only-paths.json` | Not affected; the new files are code, so a change to them triggers a full CI run |
| `config/file-size-baseline.json` | Not affected; legacy entries only |

## Automation Feasibility

- The tool and the guard run unattended. The tool's only network call is `gh issue view <N> --json state` (read-only), issued at run time by the surface child's executor or orchestrator in a session that already has `gh` authentication. `gh` passes the worktree isolation guard, and PowerShell runs through a `sh` launcher under `SCRATCH`, as the execution-environment brief states.
- The guard needs no network and no token in CI (`.dev/**` excluded from the guard), so the CI job is fully automatic.
- Human interaction required: none. A lookup failure fails closed (exclude and report) instead of prompting. A dirty working tree makes apply mode refuse with a named error instead of prompting.

## Behavior Semantics

- `-Surface <name>` selects one of `extension`, `python`, `harness`, `push-down`, `release`, `residual`. `tool` and `runbook` are rejected. Apply mode requires `-Surface`; dry-run without `-Surface` reports every surface.
- Dry-run (`-DryRun`) performs every read, including the issue lookups, and writes nothing.
- Apply (`-Apply`, with `SupportsShouldProcess`) refuses a dirty tree, then rewrites content of the selected surface's non-excluded text files, then performs the surface's path moves deepest-first with `git mv`.
- The report is Markdown with fixed sections in this order: summary counts, files (path, occurrences per mapping source), path renames (old, new, unit kind), `.dev/active` folders (folder, resolved issue, state `OPEN`/`CLOSED`/`LOOKUP_FAILED`/`UNRESOLVED`/`MISMATCH`, decision `include`/`exclude`), skipped files (path, `BINARY`/`NOT_UTF8`/`UNSUPPORTED_ENCODING`/`SYMLINK`), cross-surface references (reference scope only), and hash-coupled advisories. All paths are repository-relative with `/`; no absolute path, host name, or timestamp appears in the report body, so two runs on the same tree produce byte-identical reports. Callers write it to `<FEATURE>/evidence/other/rename-dry-run.<timestamp>.md`.
- Fail-closed error codes: `PRODUCT_RENAME_MAPPING_INVALID`, `PRODUCT_RENAME_SURFACES_INVALID`, `PRODUCT_RENAME_SURFACE_COLLISION`, `PRODUCT_RENAME_SURFACE_UNKNOWN`, `PRODUCT_RENAME_TREE_DIRTY`, `PRODUCT_RENAME_MOVE_FAILED`, `PRODUCT_RENAME_MARKER_INVALID`.
- Idempotency: after an apply, a second dry-run of the same surface reports zero files, zero occurrences, and zero renames (guaranteed by M3 and write-if-changed).

## Rejected Alternatives

- Location under `scripts/ci/` or `scripts/dev-tools/`: those folders belong to residual and release, and `scripts/ci/` holds a bundle-pinned file. Location under `.claude/lib/`: harness-owned and pushed down to destinations.
- A Python or Node implementation: excluded by the no-new-Python constraint and the TypeScript-only-for-MCP rule.
- Filesystem walk instead of `git ls-files`: would include ignored and untracked files and `.claude/worktrees/`.
- Regex per mapping entry applied in table order: output would depend on order. The consistency rule M2 makes order irrelevant.
- Sub-issue API or epic issue lookups to identify children: the repository does not use sub-issues, and child issue numbers are placeholders until fan-in. The slug list is static and offline.
- A shared enforcement config file or a `-Full` workflow parameter: contradicts P3 (children would edit one file).

## Numeric Derivation Evidence

### N1: number of top-level `ci.yml` jobs other than `ci-required-gate` (current value 11, proposed 12 after adding `product-rename-guard`)

- Complete Family: the job keys directly under the top-level `jobs:` key of `.github/workflows/ci.yml`, excluding `ci-required-gate`.
- Exhaustive Search Scope: the entire file `.github/workflows/ci.yml` (146 lines read in full).
- Inclusion Rules: a line of exactly two spaces, an identifier, and a colon after the `jobs:` line (the job-start rule of `CiRequiredGateWorkflow.Tests.ps1`).
- Exclusion Rules: keys under `on:` (`push`, `pull_request`, `workflow_dispatch`, `merge_group`) and the gate job itself.
- Primary Search Strategy or Query Expression: Grep `^  [A-Za-z0-9_-]+:\s*$` over the file, keeping matches after line 12 (`jobs:`).
- Primary Member Set: `changes`, `full-run-marker`, `quality-checks7`, `security-scan`, `docs-validation`, `build-check`, `poshqc`, `shell-coverage`, `drm-copilot-extension-tests`, `root-typescript-tests`, `npm-audit-gate`.
- Primary Count: 11.
- Cross-check Search Strategy or Query Expression: full read of the `ci-required-gate` block-form `needs:` list (lines 119 to 130).
- Cross-check Member Set: `changes`, `full-run-marker`, `quality-checks7`, `security-scan`, `docs-validation`, `build-check`, `poshqc`, `shell-coverage`, `drm-copilot-extension-tests`, `root-typescript-tests`, `npm-audit-gate`.
- Cross-check Count: 11.
- Member-set Comparison: the normalized sets are identical (11 = 11, no member missing from either side). The test literal `Should -Be 11` in WG02 agrees. After this child adds `product-rename-guard` to both the jobs and the needs list, the value becomes 12.

### N2: base forms of the old name present in the tree (the eight base forms the mapping must cover)

- Complete Family: every spelling `drm<sep>copilot` where the prefix casing is in {`drm`, `Drm`, `DRM`, or any other mixed casing}, the separator is in {`-`, `_`, space, `.`, none}, and the suffix casing is in {`copilot`, `Copilot`, `COPILOT`, or any other mixed casing}.
- Exhaustive Search Scope: the whole worktree, honoring `.gitignore` (including `.dev/`).
- Inclusion Rules: at least one matching line.
- Exclusion Rules: none; compound forms such as `drmCopilotExtension` are members of the base form they contain.
- Primary Search Strategy or Query Expression: one case-sensitive Grep count query per candidate form: `drm-copilot`, `drm_copilot`, `drmCopilot`, `DrmCopilot`, `drmcopilot`, `DRM_COPILOT`, `DRMCOPILOT`, `Drm-Copilot`, `DRM Copilot`, `drm copilot`, `DRM-Copilot`, plus `-o` content queries that surfaced `DRM-COPILOT`.
- Primary Member Set: `drm-copilot`, `drm_copilot`, `drmCopilot`, `DrmCopilot`, `drmcopilot`, `DRM_COPILOT`, `DRM-COPILOT`, `DRM Copilot`.
- Primary Count: 8.
- Cross-check Search Strategy or Query Expression: a complement search. One alternation over the 37 remaining combinations of {`drm`,`Drm`,`DRM`} x {`-`,`_`,space,`.`,none} x {`copilot`,`Copilot`,`COPILOT`} returned no match. A second alternation over odd prefix casings (`dRm|drM|dRM|DrM|DRm`) with any suffix, and odd suffix casings (`cO`, `COp`, `CoP`, `copIlot`, `copiLot`, `copilOt`, `copiloT`, and similar), returned no match. The 45 regular combinations minus the 37 empty ones leave a member set, which was then confirmed non-empty per member by the primary counts.
- Cross-check Member Set: `drm-copilot`, `drm_copilot`, `drmCopilot`, `DrmCopilot`, `drmcopilot`, `DRM_COPILOT`, `DRM-COPILOT`, `DRM Copilot`.
- Cross-check Count: 8.
- Member-set Comparison: identical normalized sets (8 = 8). The cross-check reaches the set through absence of every other combination rather than an independent positive listing, so the planner should state the mapping as an explicit list, not as a numeric count, unless the orchestrator repeats both queries against `git ls-files` output.

### N3: number of epic child slugs excluded under P2

- Complete Family: the children of epic #1249.
- Exhaustive Search Scope: `.dev/epics/drm-harness-rename/epic.md` (front matter and Surface Table), `.dev/potential/`, `.dev/potential/promoted/`, `.dev/active/`.
- Inclusion Rules: a `features[].feature_folder` value, or an owner-child name in the Surface Table.
- Exclusion Rules: none.
- Primary Search Strategy or Query Expression: read of the manifest `features:` list.
- Primary Member Set: `drm-harness-rename-tool-and-guard`, `drm-harness-rename-runbook`, `drm-harness-extension-and-mcp-identity`, `drm-harness-python-discovery-runtime`, `drm-harness-harness-sources-regeneration`, `drm-harness-push-down-compatibility`, `drm-harness-release-and-deprecation`, `drm-harness-residual-sweep-and-guard-enforcement`.
- Primary Count: 8.
- Cross-check Search Strategy or Query Expression: Grep and Glob of `.dev/potential/*drm-harness-*.md` (7 unpromoted files listed by the count query) plus `.dev/active/1250-drm-harness-rename-tool-and-guard/` (promoted).
- Cross-check Member Set: the same eight slugs (seven `.dev/potential/2026-11-29-<slug>.md` entries plus the promoted tool-and-guard folder).
- Cross-check Count: 8.
- Member-set Comparison: identical normalized sets (8 = 8).

## Testing Implications

- Pester 6 unit tests, one file per production file under `tests/scripts/product-rename/`, Arrange-Act-Assert, one behavior per `It`.
- Pure module tests cover: mapping load errors (M1 to M4 each), longest-first order, case sensitivity (`DRM-copilot` untouched), every row of the mapping table, protected spans (slug in URL, `uses:` line, ruleset API path), occurrence counting, BOM/CRLF/LF/mixed/no-final-newline byte preservation, binary and non-UTF-8 and UTF-16 skips, glob classification for each surface row, the collision error naming both surfaces, residual fallback, every exclusion rule X1 to X8, folder issue parsing (leading number, dated folder with trailing number, `0004-epic-1019-main-sync`, unparseable name, `issue.md` mismatch), the deepest-first move order, and report rendering determinism.
- Entry-script tests dot-source the script and mock `Invoke-GitExe` and `Invoke-GhExe` with parameter parity. They cover issue states `OPEN`, `CLOSED`, non-zero exit, malformed JSON, unknown state, and a single lookup per issue; the gh argument allowlist; dry-run making no write; apply refusing a dirty tree; apply on an in-memory store followed by a second run reporting zero changes; and `git mv` failure reporting.
- Guard tests cover: no markers (pass), a marker with a clean surface (pass), a marker with an injected token (fail with the finding line), an unmarked surface with a token (pass), `full.json` (scan every non-excluded path), marker validation errors (stem mismatch, `tool` or `runbook` marker, an `exclude` glob outside the surface), and protected spans not reported.
- Workflow tests: update WG02 in `CiRequiredGateWorkflow.Tests.ps1`, and add a workflow invariant test for `_product-rename-guard.yml` (triggers, permissions, checkout credentials, the run line) in the style of `PoshQcWorkflow.Tests.ps1` (text read of the workflow, no YAML module).
- Test cadence: task checks run their selection through `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <paths>`; the full parallel gate runs only at the Phase 0 baseline and in the final QA loop; the pytest selection for the brief contracts runs with `env -u VIRTUAL_ENV`.

## Pre-Mortem

- Review checklists: a reviewer could find that the brief was changed only in `.claude/skills/...` by hand, or that the surface table leaves a glob collision that appears only after the extension folder moves. Mitigation: the plan edits the `.agents` source and runs `Invoke-HarnessGeneration.ps1`, and a unit test loads the committed `rename-surfaces.json` against both the current tracked path list and the same list with `extensions/drm-copilot/` replaced by `extensions/drm-harness/`, asserting zero collisions in both.
- Coverage: the entry scripts' guarded top-level calls and default seams (`[System.IO.File]` store, real `Invoke-GitExe`/`Invoke-GhExe` bodies) are uncovered by design and could pull a small entry file below 85% line coverage. Mitigation: keep each entry script to wiring only, test the default wrapper bodies with a local command double (the `-GhCommand` pattern of `Set-CiRequiredChecks.ps1`), and read per-file figures from `artifacts/pester/powershell-coverage.xml` of the final gate run.
- Mirror parity: the four execution-environment brief copies could diverge, or the plan could skip the brief update. Mitigation: a dedicated task edits the source, runs the generator, copies into any bundle the generator does not write, and runs `test_execution_environment_brief_contracts.py`, `HarnessGeneration.RepoGate.Tests.ps1`, and both push-down resource contract tests.
- File size: a single pure module holding mapping, surface, and report logic would pass 500 lines and could approach 800. Mitigation: three pure modules plus two entry scripts, each planned under 500 lines; tests split per production file.
- Test isolation: in-memory stores built in `BeforeAll` and mutated in one `It` could leak into another, and dot-sourcing the entry script defines script-scope functions. Mitigation: build each store per `It` (or `BeforeEach`), use no `$env:` writes, no `Set-Location`, no global variables, and run `Invoke-PoshQCLeakScan` in the final QA loop.
- CI-only behavior: the Linux runner is case-sensitive and checks out LF only, so a test that relies on Windows path casing, a backslash, or a committed CRLF fixture would pass locally and fail in CI. Mitigation: all fixtures are in-memory byte arrays, paths use `/` and exact casing, and the guard workflow runs on `ubuntu-latest`. The CI job's own result is verified only by the integration PR CI under `child_ci: integration_only`, and the plan marks that acceptance criterion as pending integration CI.
- Evidence: a dry-run report or gate artifact could include an absolute path, a host name, or a reused plan-time stamp. Mitigation: the report renders repository-relative paths only (a unit test asserts no drive letter, no leading `/`, and no backslash in the output), evidence files are named with the write-time UTC stamp, and evidence files are append-only.

## Recommendations

1. Place the tool in `scripts/product-rename/` (three pure modules, two entry scripts, two JSON data files, an `enforced/` marker directory), with tests in `tests/scripts/product-rename/` and a `quality-tiers.yml` T4 entry.
2. Use the 15-row mapping table in section 2, which adds `drmcopilotextension`, `danmoisan.drm-copilot`, `drmcopilotext`, `DRM-COPILOT`, `DRM_COPILOT`, `DRM Copilot`, and `drmcopilot`, with load-time rules M1 to M4 and protected span `drmoisan/drm-copilot`.
3. Encode the surface table with `extensions/*/` globs, explicit excludes, whole-file ownership of root files, mirror pairs in one surface, and a per-path collision check over every tracked path on every run.
4. Reassign `ci.yml`, `_npm-audit-gate.yml`, `.github/workflows/README.md`, `.github/dependabot.yml`, `.gitignore`, and `quality-tiers.yml` to extension; `resources/ci-workflows/**`, `.github/workflows/harness-*.yml`, and `scripts/ci/Set-CiRequiredChecks.ps1` to push-down; and `scripts/harness/**`, `.github/hooks/**`, and `.github/copilot-instructions.md` to harness.
5. Provide the reference-scope mode for cross-surface path prefixes and identifiers, and list hash-coupled files as advisories.
6. Identify `.dev/active` issue numbers by the folder-shape rules in section 5, with `issue.md` cross-check and fail-closed exclusion. Identify epic children by the eight static slugs, covering both `.dev/active/` and unpromoted `.dev/potential/` entries.
7. Use `Invoke-GitExe`/`Invoke-GhExe` wrapper seams plus an in-memory byte store; read and write bytes; skip binary and non-UTF-8 files; preserve BOM and line endings by construction.
8. Add `_product-rename-guard.yml` and an ungated `product-rename-guard` caller in `ci.yml`, update WG02 to 12, the workflows README, the brief source and its generated and bundled copies; leave `CiRequiredGate.psm1` unchanged.
9. Use per-surface marker files `scripts/product-rename/enforced/<surface>.json` with optional in-surface `exclude` globs, and a reserved `full.json` for full enforcement; the guard excludes `.dev/**`.

## Open Questions (with recommended defaults)

- Q1. Push-down wiring files under `extensions/*/src/` (handlers, tool inputs, service files with `push-down` in the name): push-down or extension? Default: push-down, through the `*push-down*` name glob.
- Q2. Should `.dev/epics/<other>/`, `.dev/research/`, `.dev/parallel/`, and `.dev/engineering/` be treated as finished-work records? Default: follow D1a literally (they stay in residual scope), and the dry-run report lists them in a "not excluded by D1a" note so the owner can extend the list.
- Q3. Runbook path: the runbook potential entry places it under `docs/`, and `docs/` currently holds only `README.md`. Default: `docs/runbooks/drm-harness-rename.runbook.md`, recorded in `rename-surfaces.json` as the runbook surface. The epic orchestrator reconciles this with the runbook child's research.
- Q4. Should the guard enforce `.dev/active` folders of open issues? Default: no; the guard excludes `.dev/**`, so CI needs no gh token, and the residual sweep rewrites open folders once.
- Q5. `0004-epic-1019-main-sync` (no `issue.md`, leading number 4): add an override? Default: no override; it resolves to #4, its state is read at run time, and it is excluded if closed or unresolved. Orchestrator to confirm the state of issue #4.
- Q6. Add `product-rename-guard` to `$script:CiRequiredGateDocsOnlyRequiredJobs`? Default: no (keeps `scripts/ci/` out of this child; the gate already requires `success` for it).
- Q7. Does `git mv <file> <path in a missing directory>` create the directory? Default: the tool creates the parent through its store seam before a file-level move; executor to verify.
- Q8. Orchestrator to confirm with `git ls-files` that the counts in section 2 match the tracked tree, in particular whether root `testResults.xml` is tracked.

## Owner Directives

No `Owner directives:` block was present in the delegation, so no decision line is recorded.

## Evidence Location

No evidence artifact was written by this research. EVIDENCE_LOCATION_OVERRIDE_REJECTED does not apply.
