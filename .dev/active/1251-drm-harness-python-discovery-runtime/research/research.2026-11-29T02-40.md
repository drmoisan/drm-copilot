# Research: drm-harness-python-discovery-runtime (issue #1251, epic #1249)

- Mode: preparation research for the python surface of epic drm-harness-rename.
- Method: ripgrep count and content searches over the worktree, targeted file reads, and a read of the issue #1250 feature folder (spec and issue). Counts are matching lines (ripgrep count mode), not token occurrences. Files named `.dev/active/...` are not enumerated.
- Timestamp note: the researcher has no clock tool (no Bash or PowerShell). The filename stamp `2026-11-29T02-40` is a lower-bound estimate from the epic `created_at` (2026-11-29T02:13:11Z) and the plan stamp, not a clock reading. The orchestrator may rename the file with a clock reading.
- No source file was modified. Nothing in this artifact requires new Python code.

## Summary of Findings and Recommendation

1. The python surface holds 542 files and 3,799 matching lines of old-name text (table below). Every mapping pair is the same length (`drm-copilot` and `drm-harness` are both 11 characters; `copilot` and `harness` are both 7), so Black wrapping, line counts, file sizes, and the shard assignment of `scripts/ci/Select-PythonTestShard.ps1` (by file size) do not change.
2. The mechanical sweep of the import package and distribution is straightforward: one `git mv` of `packages/discovery-runtime/src/drm_copilot_discovery`, 31 entry points in the root `pyproject.toml` and 31 in the package `pyproject.toml`, one path dependency whose name must change in both files at once, and one `poetry.lock` entry that Poetry regenerates.
3. Five defects of the plain sweep were found that the issue and epic text do not mention. They need a decision before the spec is finalized (section "Decisions Required"):
   - D-A. Persisted protocol identifiers that the mapping would rewrite: the `urn:drm-copilot:discovery:2.0.0:` schema URN, the `drm-copilot/discovery` activation state directory, and the extension namespaces `drm-copilot.generation` and `drm-copilot.migration-v1`.
   - D-B. Generated resources and manifests: `_resources/manifest.json` and `_build_manifest.json` hash the staged files, and the build script re-stages `_resources` from canonical inputs that belong to the residual surface.
   - D-C. A test that asserts old artifact names against a closed-issue record that the tool will not rewrite.
   - D-D. `SERVER_ALIASES` and the `drm-copilot.<operation>` semantic id in `scripts/dev_tools/orchestration_handoff_contract_support.py` depend on the P4 server-key decision.
   - D-E. About 125 python-surface test files read files owned by other surfaces, so they fail between merges even though the sweep is correct.
4. Recommendation: run the tool with `-Surface python` for the rename (approach R1 below), pin the persisted protocol identifiers of D-A through the tool's exclusion list (approach P-pin), regenerate the build manifest with the existing generator, regenerate `poetry.lock` with Poetry, and gate the child locally on a scoped test selection because the epic runs with `child_ci: integration_only`.

## Current State

### Package layout (`packages/discovery-runtime/`)

- `pyproject.toml` (Poetry, `poetry-core` backend): `name = "drm-copilot-discovery"`, `version = "2.0.0"`, `packages = [{ include = "drm_copilot_discovery", from = "src" }]`, `include` of `src/drm_copilot_discovery/py.typed` and `src/drm_copilot_discovery/_build_manifest.json`, and 31 `[tool.poetry.scripts]` entries `"dev.discovery.*" = "drm_copilot_discovery.cli:main_*"`. Its `python` requirement is `>=3.11,<4.0`.
- `src/drm_copilot_discovery/` is the only import package. It holds `py.typed`, `__init__.py`, an `analyzer/` sub-package (with `optional/`), `_build_manifest.json`, and `_resources/` (staged copies of `schemas/discovery/v1`, `schemas/discovery/v2`, and `docs/discovery/templates/v2`, plus `_resources/manifest.json`). There is no `__main__.py`; the extension launches `-m drm_copilot_discovery.gateway`.
- `README.md` and `resource-manifest.json` (the allowlist: resource roots and resource paths only, no old-name text) sit beside it. The directory name `packages/discovery-runtime` does not change, so `quality-tiers.yml` (`path: "packages/discovery-runtime"`), the coverage `source` entry, and the pyright `include` entry stay valid as written.

### Root `pyproject.toml`

- Dependency: `drm-copilot-discovery = { path = "packages/discovery-runtime", develop = true }`. The key must equal the `name` in the package `pyproject.toml`; the tool renames both in one run.
- 31 `"dev.discovery.*" = "drm_copilot_discovery.cli:main_*"` script entries (identical to the package list). Guarded by `tests/scripts/dev_tools/discovery/test_init_cli.py` and `tests/scripts/dev_tools/test_build_discovery_runtime.py` (asserts every entry resolves to `drm_copilot_discovery.cli:<name>`).
- Root project `name = "drm-copilot"` (the repository's own Poetry name; mapping entry `drm-copilot`).
- `[tool.pyright] exclude` carries `"drm-copilot"`, asserted by `tests/scripts/dev_tools/test_pyright_config_alignment.py` (both rewrite together).
- `[tool.coverage.run] source` and `[tool.pyright] include` name the path `packages/discovery-runtime/src`; they are paths, so they do not change. `[tool.pytest.ini_options]` names no package. `addopts` has no `--cov=` value; CI uses bare `--cov`.

### `poetry.lock`

- One entry, `name = "drm-copilot-discovery"` with `[package.source] type = "directory"`, `url = "packages/discovery-runtime"`, `develop = true`. The only old-name line in the lock is that `name` line. Poetry sorts packages by name; `drm-harness-discovery` stays between `distro` and `execnet`.
- `poetry lock` also rewrites `[metadata] content-hash`. The existing entry says `python-versions = ">=3.10,<4.0"` while the package `pyproject.toml` says `>=3.11,<4.0`, so regeneration will likely change that line as well (not caused by the rename). The reviewer should expect exactly three lock diffs: the name, the content hash, and possibly `python-versions`.
- CI runs `poetry check --lock` (job `quality-checks7 / Code Quality & Tests (<version>)` and the static job), which fails when the lock hash does not match `pyproject.toml`. A stale lock therefore fails CI. Regeneration needs Poetry 2.5.1 (the pinned version) and network access; it needs no interactive input.

### String-based and dynamic references

- `importlib.resources.files("drm_copilot_discovery")`: `build_identity.py` (two call sites in `PackageBuildStore`) and `resources.py` (`_read_installed_bytes`). These are string literals the mapping rewrites.
- `scripts/dev_tools/build_discovery_runtime.py`: `SOURCE_ROOT`, the root check `root == "drm_copilot_discovery"` in `verify_import_closure`, the module-name construction in `stage_resources`, and the wheel name `drm_copilot_discovery-{__version__}-py3-none-any.whl` in `build_wheel`. `scripts/dev_tools/discovery_build_identity.py` carries `SOURCE_ROOT` as well.
- `build_identity.py`: `package["name"] != "drm-copilot-discovery"` (validated against the package `pyproject.toml` name) and the policy domain label `"drm-copilot-discovery-policy"` (an input to `policy_sha256`).
- `importlib.import_module` is used only for third-party or platform modules (`lxml.etree`, `ctypes`, schema libraries); no call imports the package by name.
- Tests patch by dotted string, for example `monkeypatch.setattr("drm_copilot_discovery.gateway_local.subprocess.Popen", ...)`, in about 20 files under `tests/discovery_runtime/` (examples: `test_gateway_local.py`, `test_initialization.py`, `test_doctor.py`, `test_catalog.py`), plus `ModuleType("drm_copilot_discovery.service")` in `test_gateway_binding.py`, `__module__ ==` checks in `test_registry_dispatch.py`, and POSIX path-suffix checks `drm_copilot_discovery/analyzer/registry.py` in `tests/scripts/dev_tools/discovery/analyzer/test_domain_neutrality.py`. All are literal text the mapping rewrites consistently.
- No JSON, YAML, or TOML config outside the package names the module path. `config/harness-parity-matrix.json` mentions only the skill name `discovery-runtime-characterization`.

## Inventory by Mapping-Table Entry (Question 1)

Matching lines, ripgrep count mode, over `packages/discovery-runtime/**`, `tests/discovery_runtime/**`, `scripts/dev_tools/**`, `tests/scripts/dev_tools/**`, `pyproject.toml`, `poetry.lock`.

| Scope | Files | Lines (case-insensitive `drm.?copilot`) |
| --- | --- | --- |
| `packages/discovery-runtime/**` | 166 | 1,862 |
| `tests/discovery_runtime/**` | 177 | 1,355 |
| `scripts/dev_tools/**` | 50 | 148 |
| `tests/scripts/dev_tools/**` | 147 | 399 |
| `pyproject.toml` | 1 | 34 |
| `poetry.lock` | 1 | 1 |
| Total | 542 | 3,799 |

| Mapping entry or variant | Files | Lines | Notes |
| --- | --- | --- | --- |
| `drm_copilot` (all underscore forms) | 361 | 2,699 | Includes the import package, module strings, wheel name, local variable `drm_copilot` in `test_push_down_codex_and_agents_resource_contracts.py`. |
| of which `drm_copilot_discovery` or `drm-copilot-discovery` | 131 in `packages/` | 1,147 in `packages/` | Whole-repo count outside `packages/` and `.dev/`: 1,575 lines in 243 files, which adds 13 extension lines (7 files), 32 root `pyproject.toml` lines, and one lock line (section "Callers Outside the Surface"). |
| `drm-copilot` (hyphen) | 208 | 1,058 | Dominated by `urn:drm-copilot:discovery:` (about 715 lines in `packages/`, of which about 680 are in `_resources`), by `extensions/drm-copilot/` paths (162 lines in 98 files), and by the `drm-copilot` path segment in `Path(...) / "drm-copilot" / ...` joins. |
| `extensions/drm-copilot` (path string) | 98 | 162 | Plus about 57 lines in tests that spell the path as separate literals (`/ "extensions" / "drm-copilot" / ...`). |
| `drmoisan/drm-copilot` (repository URL or id) | 16 | 28 | All in `tests/scripts/dev_tools/**` fixtures (issue and pull-request URLs, `github.com/drmoisan/drm-copilot`, `github:drmoisan/drm-copilot#614`). |
| `drmCopilot` | 9 | 35 | All `drmCopilotExtension` (VS Code command ids and the Codex converter rewrite rules `mcp__drmCopilotExtension__`). Mapping entry `drmCopilotExtension` covers them. |
| `DrmCopilot` | 0 | 0 | |
| `mcp__drm-copilot__` | 3 | 5 | Tests that assert tool names in harness files. |
| `@danmoisan/drm-copilot-mcp` | 1 | 1 | `test_push_down_codex_and_agents_resource_contracts.py` (package spec). |
| `DanMoisan.drm-copilot` | 0 | 0 | |
| `danmoisan-drm-copilot-mcp-1.1.22.tgz`, `drm-copilot.vsix` | 1 | 2 | Historical artifact names in `test_discovery_documentation_contracts.py` (see exclusions). |

Variants the mapping table does not cover (case-sensitive mapping):

- `DRM_COPILOT` (upper case, Python identifiers `EXPECTED_DRM_COPILOT_TOOLS` and `APPROVED_DRM_COPILOT_TOOLS`): 6 lines in 1 file, `tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py`. They stay unchanged after the sweep. A case-insensitive guard would flag them; a case-sensitive guard would not. The tool and guard owner (#1250) must decide whether to add `DRM_COPILOT` to the mapping or to scope the guard to the mapping tokens.
- `drmcopilotextension` (lower case, the Copilot agent tool prefix `drmcopilotextension/`): 4 lines in 3 files (`test_discovery_agent_contracts.py`, `test_discovery_publication_contracts.py`, `test_legacy_discovery_skills_contracts.py`). It is not matched by `drmCopilotExtension`. The matching harness-side text is in `.github/agents/**` (harness surface), so the harness child must decide its new spelling; these test lines must match it.
- `Drm_Copilot`, `Drm-Copilot`, `DRMCOPILOT`, `DRM-COPILOT`: 0 lines in the python surface.
- Product-name forms with a different separator inside other identifiers (`drm-copilot-extension-tests`, `_drm-copilot-extension-tests.yml`, `drm-copilot.vsix`, `drm-copilot Extension Tests`, `.drm-copilot-harness`): covered by the `drm-copilot` entry; they point at extension-owned or release-owned names.

## Non-Discovery Occurrences in `scripts/dev_tools/**` and Tests (Question 4)

| Class | Where | Rewritten under `-Surface python` | Ordering or compatibility effect |
| --- | --- | --- | --- |
| `extensions/drm-copilot/` path strings in docstrings and constants | `scripts/dev_tools/push_down_*.py`, `quality_tiers_contract.py`, `skill_bundle_contract*.py`, `_epic_*`/`_orchestrator_*` docstrings | Yes (`drm-copilot` entry) | Constants such as `BUNDLE_ROOT = Path("extensions/drm-copilot/resources/claude-customizations")` point at a folder that the extension child moves. Rewriting before that move makes the constant point at a missing folder. |
| Same paths in tests, including pathlib segment joins | about 98 files in `tests/scripts/dev_tools/**` | Yes | These tests read `extensions/drm-copilot/src/**`, `.../resources/**`, and `.../test/**`. After the sweep they fail with missing-file errors until the extension child moves `extensions/drm-copilot` to `extensions/drm-harness`. This is a pure ordering effect, not a defect of the sweep. |
| VS Code command ids `drmCopilotExtension.*` and titles `drm-copilot: Collect PR Context` | `scripts/dev_tools/push_down_copilot_customizations_rewrites.py` (12 lines), `scripts/dev_tools/codex_native_converter/rewrites*.py` (10 lines), `README.md` of the converter, tests of both | Yes | The Python rewrite tables must mirror the extension's command ids. The extension child decides command-id aliases; the Python tables follow the extension's final ids. Sweep and extension child are consistent only after both merge. |
| `mcp__drm-copilot__*`, `drm-copilot.<operation>`, `SERVER_ALIASES` | `scripts/dev_tools/orchestration_handoff_contract_support.py` (3 lines), tests of handoff and Codex resource contracts | Yes | Decision D-D. |
| Gitignore sentinels `# BEGIN drm-copilot managed ignores` and `# END ...` | `scripts/dev_tools/push_down_claude_gitignore_merge.py` (5 lines), 3 test files (28 lines) | Yes | The sentinel is persisted in destination repositories' `.gitignore`. A sweep alone stops the Python mirror from recognizing existing destination blocks. The TypeScript twin and the push-down child decide the legacy-recognition behavior; the Python mirror must follow (handoff H-4). |
| Repository URL fixtures `drmoisan/drm-copilot` | 16 test files | Excluded by the tool's URL pin (epic exclusion list; #1250 spec lists it) | Values are fixture strings; no effect on behavior. |
| Check names `drm-copilot-extension-tests / drm-copilot Extension Tests (...)` and `_drm-copilot-extension-tests.yml` | `test_execution_environment_brief_contracts.py`, `test_host_environment_contracts.py` | Yes | Read the harness brief and workflow files. Owners: harness (brief copies) and extension (workflow). |
| `drm-copilot.vsix`, `danmoisan-drm-copilot-mcp-1.1.22.tgz`, `drm_copilot_discovery-2.0.0-py3-none-any.whl` | `test_discovery_documentation_contracts.py` | Must stay old (decision D-C) | Section "Exclusions and Pins". |

Whether the tool rewrites `extensions/drm-copilot/` strings in the python surface: yes, because the mapping entry `drm-copilot` is content-wide and a surface only selects which files the tool visits. The tool therefore breaks about 98 test files for as long as the extension folder keeps its old name. Epic wave 1 runs the python and extension children in parallel with no edge between them, so the merge order into the integration branch decides which state exists in between.

## Callers Outside the Surface (Question 5)

Verified by a whole-repo search for `drm_copilot_discovery|drm-copilot-discovery` that excludes `packages/` and `.dev/`. Only the paths below match.

| Caller | Symbols | Owning surface and child | Break between this child's merge and the owner's merge |
| --- | --- | --- | --- |
| `extensions/drm-copilot/src/discovery-runtime.ts` | `DISCOVERY_GATEWAY_MODULE = "drm_copilot_discovery.gateway"`, wheel file name constant `drm_copilot_discovery-2.0.0-py3-none-any.whl`, `MISSING_MODULE` regex, header comment `python -I -m drm_copilot_discovery.gateway` | extension, drm-harness-extension-and-mcp-identity | Runtime break: the launcher starts a module that no longer exists. Unit tests mock the process and compare strings, so they stay green on both sides until each side changes alone. |
| `extensions/drm-copilot/src/discovery-authority-record.ts` | comment naming `drm_copilot_discovery.configuration` | extension | None (comment). |
| `extensions/drm-copilot/test/discovery-runtime.test.ts`, `discovery-public-workflow.test.ts`, `extension.discovery-commands.test.ts`, `repo-automation-execute-discovery.test.ts`, `test/packaging/discovery-resources.test.ts` | module string, wheel name, traceback text | extension | None until the extension child changes the constants; the test and constants must change together in that child. |
| `tests/schemas/discovery/test_v2_*.py` (6 files) and `v2_schema_test_support.py` | `from drm_copilot_discovery...` imports and `URN = "urn:drm-copilot:discovery:2.0.0:"` | residual by the mirror rule (`schemas/` is residual) | Hard `ImportError` after this child merges, until the residual child sweeps them (wave 3). Recommend handoff H-2. |
| `.claude/lib/discovery-validation/*.psm1`, `.claude/lib/docs/DocsExtensionShape.psm1`, and bundle copies under `extensions/drm-copilot/resources/**` | `urn:drm-copilot:discovery:` literals, `drm-copilot/discovery` authority root in `DiscoveryAuthority.psm1` | harness (and extension for the bundle copies) | Only if decision D-A chooses a full rename; with the pin, none. |
| `extensions/drm-copilot/src/discovery-authority-paths.ts` | `AUTHORITY_ROOT_SEGMENT = "drm-copilot/discovery"` and tests | extension | Shared persisted path with `activation_filesystem.py`; see D-A. |
| `schemas/discovery/**`, `.dev/discovery/templates/**`, `examples/discovery/**`, `tests/fixtures/discovery_*/**`, `tests/fixtures/discovery_authority/**` | `urn:drm-copilot:discovery:` and the authority path | residual | Canonical inputs of the package's staged `_resources`; see D-B. |

No match exists in `.github/workflows/`, `.devcontainer/`, `.vscode/`, `config/` (other than the skill name), `.agents/`, `.codex/`, `docs/`, `package.json`, `scripts/powershell`, `scripts/bash`, `scripts/ci`, or `packages/mcp-server/` for the exact distribution or import names. The MCP handlers do not call the Python module; only the extension launcher does.

Cross-child ordering: the integration branch receives all children before `main` (epic Child CI section: the integration PR runs the full CI), so a transient mismatch between this child and the extension child does not reach `main`. The mitigation is therefore (a) record the hand-off list in the spec, (b) keep each child's local gate to tests that do not read another surface's files, and (c) require the extension child to change `discovery-runtime.ts` and its five test files in the same child as the folder move. No new edge is required. An edge `python -> extension` (python merges second) would remove only the folder-move failures, not the failures that depend on harness (wave 2) or residual (wave 3) files, so it is rejected as insufficient.

## Tests, CI, and Coverage Configuration (Question 6)

- Suites: `tests/discovery_runtime/**` (more than 100 `test_*.py` files; the file listing truncates at 100; 177 python files carry old-name lines because support modules count) and the discovery-related files of `tests/scripts/dev_tools/**` (`discovery/` and `discovery/analyzer/` sub-folders with 15 files, plus `test_build_discovery_runtime.py`, `test_build_discovery_runtime_io.py`, `test_discovery_build_identity.py`, `test_validate_discovery_artifacts_dispatch.py`, `test_validate_discovery_schema_artifacts.py`, `test_acceptance_generation_projection.py`, `test_discovery_documentation_contracts.py`). Test counts per function were not derived.
- CI jobs that run them (`.github/workflows/_quality-checks.yml`, called from `ci.yml`): `quality-checks7 / Code Quality & Tests (3.11)`, `(3.12)`, `quality-checks7 / Python 3.13 static`, `Python 3.13 coverage shard 1`, `shard 2` (`pytest -n auto --cov --cov-branch` over files assigned by `scripts/ci/Select-PythonTestShard.ps1`), and `quality-checks7 / Code Quality & Tests (3.13)` (combine and thresholds). `.github/workflows/harness-python.yml` also runs `poetry run pytest --cov --cov-branch` with lcov and JSON output.
- Coverage configuration: workflows use bare `--cov`; no workflow contains a dotted `--cov=drm_copilot_discovery` form. The package is measured through `[tool.coverage.run] source` with the path `packages/discovery-runtime/src`, which does not change. No workflow or coverage file needs an edit for the rename. Shard assignment is by file size, and the rename keeps sizes equal, so shard membership is stable.
- Because of the cross-surface reads described above, the full python suite will have failures between the python child and the other children. The python child's local gate should use the selection `tests/discovery_runtime/**` plus the intra-surface files of `tests/scripts/dev_tools/**` listed above. The epic marks CI-dependent acceptance criteria as pending integration CI, consistent with this.

## Exclusions and Pins (Question 7)

- `.dev/active/**` content is not in this surface (the residual child owns open-issue folders; P2 excludes the epic's own folders). The python surface contains no `.dev/` path.
- Tool mapping table, fixtures, and guard fixtures are permanent exclusions owned by #1250; none is inside the python surface (the tool is PowerShell).
- `tests/scripts/dev_tools/test_discovery_documentation_contracts.py`, function `test_handoff_reconciles_the_built_artifacts`: asserts that `.dev/active/0980-legacy-discovery-and-parity/handoff.md` contains `drm_copilot_discovery-2.0.0-py3-none-any.whl`, `drm-copilot.vsix`, and `danmoisan-drm-copilot-mcp-1.1.22.tgz`. Issue #980 is closed (read from the public issue page), so under D1a the tool does not rewrite that folder; the handoff keeps the old names. If the tool rewrites the test literals, the test fails. These three literals must be excluded or pinned. The neighboring assertion on `.dev/engineering/legacy-discovery-and-parity/examples/taskmaster-tmw.md` (wheel name) reads a path that the residual child rewrites; it follows the residual sweep.
- The 28 URL fixture lines (`drmoisan/drm-copilot`) are pinned by the epic exclusion list (external URLs until D3).
- Existence check for compatibility assertions that deliberately keep the legacy name: `SERVER_ALIASES = frozenset({"drm-copilot", "drm_copilot"})` is the only legacy-alias construct found in the surface (D-D). No test asserts a "legacy name still accepted" behavior for the discovery runtime itself.
- Generated files inside the surface: `_resources/**` (staged copies), `_resources/manifest.json`, and `_build_manifest.json`; see D-B.

## Decisions Required

### D-A. Persisted protocol identifiers

Facts (verified): the Python package emits and validates `urn:drm-copilot:discovery:2.0.0:<kind>` in `$schema` const values (`catalog.py` `V2_URN`, `acceptance_generation.py`, `analyzer/emitter.py`, `cli_arguments.py`, `draft_contracts.py`, `service_serialization.py`, `source_snapshots.py`) and in every `_resources` schema and template; `activation_filesystem.py` builds `base / "drm-copilot/discovery"`, the same path as `AUTHORITY_ROOT_SEGMENT` in the TypeScript extension, `DiscoveryAuthority.psm1`, and `tests/fixtures/discovery_authority/authority-vectors.json`; `acceptance_generation.py` and `migration_models.py` write the extension namespaces `drm-copilot.generation` and `drm-copilot.migration-v1` into artifacts. Existing destination artifacts and existing activation records carry these values. The epic's business outcome states that existing users convert without manual edits.

| Approach | Description | Advantages | Limits |
| --- | --- | --- | --- |
| P-pin (recommended) | The tool's exclusion list pins the four persisted identifiers (`urn:drm-copilot:discovery:`, `drm-copilot/discovery`, `drm-copilot.generation`, `drm-copilot.migration-v1`) as stable protocol identifiers; the rename covers the distribution, import package, and product names. | Existing artifacts validate; activation records stay in place; `_resources` stay byte-identical to the canonical inputs, which removes D-B for the resources; about 128 coordinated files in other surfaces (schemas, examples, fixtures, PowerShell validators, TypeScript) do not change; no new code. | Needs token-level pins in the #1250 tool and guard (its spec lists path and URL exclusions, not token pins); needs an owner or planner confirmation because D1 says full rename (D1 lists the extension, npm package, MCP key, command ids, settings keys, and the Python runtime; the URN is not listed). |
| P-sweep | Rewrite everything the mapping matches. | Matches the literal D1 text; no pins. | Existing artifacts with the old `$schema` URN fail the schema `const`; existing activation records are orphaned; the schema URN must change in seven surfaces together; `_resources` and canonical inputs must be re-staged consistently (D-B); a compatibility fallback would need new Python code, which the constraint prohibits. |

Recommendation: P-pin, with P-sweep as the fallback if the owner rejects pins. Under the autonomous mode of the epic, the planner records the decision in the spec. If P-sweep is chosen, the surface table must be amended so that `schemas/discovery/**`, `.dev/discovery/templates/**`, and the URN-bearing validators move with the python surface or run in the same wave.

### D-B. Generated resources and build manifest

Facts (verified): `resources.read_resource` verifies each `_resources` file against `_resources/manifest.json` by size and SHA-256, and `catalog.py` loads schemas through it; `build_identity` binds all package bytes in `_build_manifest.json`. `scripts/dev_tools/build_discovery_runtime.py --stage-only` re-stages `_resources` from the canonical roots `schemas/discovery` and `.dev/discovery/templates` and then recomputes `_build_manifest.json`; `--check` fails when either is stale. No workflow or test runs the real-tree `--check` (the tests use in-memory file systems), but any change to a `.py` file in the package makes `_build_manifest.json` stale.

- With P-pin, `_resources/**` are not changed by the tool, and the only required regeneration is `_build_manifest.json`, which is recomputed by the existing script after the import package rename: `env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.build_discovery_runtime --stage-only` (a documented command in the package README), then `--check`. This is existing Python, not new code. It must run after `poetry install` and after the sweep.
- With P-sweep, running `--stage-only` after the sweep would overwrite the swept `_resources` from the unswept canonical inputs. Regeneration is possible only after the residual child rewrites the canonical inputs.

### D-C. Closed-issue record assertion

Pin or exclude the three artifact-name literals in `test_handoff_reconciles_the_built_artifacts` (section "Exclusions and Pins"). If the #1250 tool supports only path exclusions, a post-sweep reconciliation step restores those three literals; record it as a deliberate exception to "no hand edits to swept content". The state of issue #980 must be read at run time by the tool, as D1a requires; the research reading is closed.

### D-D. `SERVER_ALIASES` and semantic ids

P4 assigns the server-key transition decision to the extension child's research. A plain sweep leaves `SERVER_ALIASES = frozenset({"drm-harness", "drm_harness"})` and the `drm-harness.<operation>` semantic id, so old `mcp__drm-copilot__*` transport ids in persisted checkpoints stop validating. If P4 keeps the old key accepted for a period, adding the old literals back is a data edit of a swept file and must be recorded as an exception. Default: follow the sweep until the extension research states otherwise.

### D-E. Cross-surface test coupling

About 125 of the 147 files with matches in `tests/scripts/dev_tools/**` (147 minus the intra-surface group of 22 files listed under Tests) read files, names, or URLs owned by other surfaces. They are correct after the sweep and fail only until the owning children merge. Approach options: (1) accept the failures, scope the local gate, and rely on integration CI (recommended; the epic uses `child_ci: integration_only`); (2) change `depends_on` so python merges after extension, harness, and residual (rejected: it serializes the epic and cannot work, because the residual child depends on this child).

## Candidate Approaches for the Sweep Itself

| Approach | Description | Verdict |
| --- | --- | --- |
| R1 (selected) | Run the #1250 tool with `-Surface python`: dry-run first, then apply; the tool performs the content rewrite and `git mv` of `src/drm_copilot_discovery`. Then `poetry install`, `poetry lock`, regenerate `_build_manifest.json`, add the marker. | Matches epic NFR (deterministic sweep, no hand edits) and P3. |
| R2 | Hand edit with search and replace in an editor or script. | Rejected: violates the epic NFR and P3, and cannot cover files added by in-flight work. |

## Requirements Mapping and Proposed Execution Order

1. Read the dry-run report for `-Surface python`; confirm that it lists the directory rename `packages/discovery-runtime/src/drm_copilot_discovery` to `.../drm_harness_discovery`, and that no path of another surface appears.
2. Apply the tool. It must run before any Python process starts in the worktree (stale `__pycache__` directories in the old package folder otherwise remain after `git mv`, because `git mv` moves only tracked files; an empty old folder with only `__pycache__` would still import as a namespace package and would hide a missed rename).
3. Verify that the old directory no longer exists and that `git grep` finds no `drm_copilot_discovery` or `drm-copilot-discovery` in the surface (with the pins of D-A and D-C as the only exceptions).
4. `env -u VIRTUAL_ENV poetry install` from the worktree root (the worktree rule in the `execution-environment` skill); this refreshes the editable install metadata and the 31 console scripts. The editable `.pth` points at `packages/discovery-runtime/src`, so imports resolve even before this step, which would mask stale metadata; check the metadata, not only the import.
5. `env -u VIRTUAL_ENV poetry lock` (no `--regenerate`, so versions stay pinned); inspect `git diff` of `poetry.lock` for the expected three changes; then `poetry check --lock`.
6. `env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.build_discovery_runtime --stage-only` then `--check` (existing script). The script's wheel name and `SOURCE_ROOT` use the new package name after the sweep.
7. Run the scoped test selection (section on tests) through the launcher `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest ...`, then the toolchain loop for the changed Python files (Black, Ruff, Pyright), restarting on any rewrite. Because the rename keeps line lengths identical, formatters are expected to make no change; any formatter diff indicates an import-order effect to inspect.
8. Add the python surface marker file at the location and name defined by #1250, and run the guard for the surface.

Acceptance mapping for the issue's draft criteria: import works and the old package is absent (steps 3 and 4 evidence); every `dev.discovery.*` entry resolves to `drm_harness_discovery.cli` (the existing tests in `test_build_discovery_runtime.py` and `test_init_cli.py` assert this after the sweep); lock regenerated by Poetry (step 5); discovery suite passes with no coverage drop against the `Phase 0 baseline` (scoped selection, step 7); guard marker present and guard passes (step 8; depends on the pins of D-A and D-C being honored by the tool); callers listed with owners (section "Callers Outside the Surface").

## Handoffs to Other Children

- H-1 (extension child): change `DISCOVERY_GATEWAY_MODULE`, the wheel file name constant, the `MISSING_MODULE` regex, the comment in `discovery-authority-record.ts`, and the five test files in the same child as the folder move; decide the persisted authority root segment in line with D-A.
- H-2 (residual child, via #1250 surface table): `tests/schemas/discovery/**` import the package and will raise `ImportError` after this child merges; they remain residual by the mirror rule, or #1250 may assign them to python. Either assignment is acceptable; record the choice.
- H-3 (harness child): `.github/agents/**` tool prefix spelling for `drmcopilotextension/` and the `mcp__drm-copilot__` names that python-surface tests assert.
- H-4 (push-down child): the Python mirrors `scripts/dev_tools/push_down_*.py` belong to the python surface by path but must keep behavioral parity with the TypeScript push-down modules (gitignore sentinel, routing merge, command-id rewrites). The push-down child reconciles both implementations, including any legacy-name recognition, after this child merges.
- H-5 (#1250): token-level pins for D-A and D-C; a decision on `DRM_COPILOT` and `drmcopilotextension` handling; the marker file path and name (not defined in the #1250 spec or issue at research time).

## Testing Implications

- Selection for task checks and the phase gate: `tests/discovery_runtime/**` and the 22 intra-surface files of `tests/scripts/dev_tools/**`. The full suite runs only at the `Phase 0 baseline` and in the final QA loop. Under `child_ci: integration_only`, the cross-surface tests (D-E) are recorded as pending integration CI.
- Phase 0 baseline: record the pass and fail counts and coverage of one parallel `pytest -n auto` run on the pre-change tree so that the final comparison is meaningful, and record separately which tests fail only because of cross-surface reads.
- No test is added or changed by hand except the D-C exception. Coverage thresholds are unchanged: the rename adds no executable lines.
- Test isolation: the rename touches no fixture that writes files; tests that use in-memory file systems remain unaffected.

## Automation Feasibility

All steps are automatable without human interaction: the tool run (a PowerShell script; the executor has no PowerShell tool and runs it through a `sh` launcher script under the scratch directory that invokes `pwsh` from inside the file, because the worktree isolation guard refuses `pwsh` text in Bash command lines), `poetry install`, `poetry lock`, the existing build script, the scoped pytest run through the launcher, and the marker file. The only human or owner-level inputs are decisions D-A and D-D (recorded in the spec before execution; in autonomous mode the planner decides with the recommended option). `poetry lock` needs network access to the package index; no prompt or credential is required. The tool's run-time `gh issue view` call is read-only.

## Pre-Mortem

- Review checklists: a reviewer may flag the three hand-reconciled literals of D-C or a re-added legacy alias of D-D as "hand edits to swept content". Mitigation: the plan records each as a named exception with its reason and evidence, and every other change in the diff is traceable to the tool's apply report.
- Coverage: a regression on changed lines appears if the scoped run drops files, or if tests that fail for cross-surface reasons are counted as coverage loss. Mitigation: the plan records the `Phase 0 baseline` per-file figures and a separate list of tests expected to fail until integration, and compares only the scoped run.
- Mirror parity: not applicable to bundle copies for this surface (the python surface has no file under `extensions/*/resources`), but parity between Python push-down mirrors and their TypeScript twins is affected. Mitigation: handoff H-4, and the plan lists `test_push_down_claude_gitignore_parity.py` and the other `*_parity.py` tests as pending integration.
- File size: the sweep keeps every line length and file length identical, so no file crosses 500, 700, or 800 lines because of it. Mitigation: confirm with a line-count diff of the apply report; no baseline entry changes.
- Test isolation: the old package folder left behind with `__pycache__` can make `import drm_copilot_discovery` succeed as a namespace package and hide a missed rename, and a stale `.venv` editable install can hide stale console scripts. Mitigation: run the tool before any Python process, assert the old directory is absent, run `env -u VIRTUAL_ENV poetry install`, and check installed metadata and a console script, not only an import.
- CI-only behavior: `poetry check --lock` fails in CI on a stale lock; a Linux case-sensitive file system and the three Python versions run the renamed package; CI-only shard files depend on file size, which is unchanged. Mitigation: run `poetry check --lock` locally after `poetry lock`, and keep the pins in the tool so Linux path assertions (`drm_harness_discovery/analyzer/registry.py` suffix checks) match.
- Evidence: the plan's evidence must come from files and direct runs: the dry-run and apply reports of the tool, `git diff --stat` and the `poetry.lock` diff, the `--check` output of the build script, and the scoped pytest results (JUnit), each stored under `evidence/<kind>/` with a clock-read UTC stamp; counts in this research are inventory, not acceptance numbers, and must be regenerated from the tool's dry-run report at execution time.

## Numeric Derivation Evidence

No numeric count, enumeration, or population is proposed for any `spec.md` acceptance criterion in this research. The counts above are research-time inventory (ripgrep match lines and file counts) and are not to be asserted in the spec; the spec should cite the tool's dry-run report instead. If a later revision proposes a numeric acceptance assertion (for example, the number of `dev.discovery.*` entry points, observed as 31 in each of two `pyproject.toml` files), it must first add the primary and cross-check enumerations required by the researcher contract.

## Rejected Alternatives (brief)

- Dual-name import shim or dual URN acceptance in Python: needs new Python code; prohibited by the standing constraint.
- Manual rename of the import package: rejected (R2).
- Serializing python after other children: rejected (D-E).
