# Research: bundled CI workflows generated and exercised (Issue #1247)

- Issue: #1247
- Branch: feature/bundled-ci-workflows-generated-and-exercised-1247
- Inputs read: `issue.md`, `spec.md`, the `execution-environment` brief, `.claude/rules/general-code-change.md`, `.claude/rules/general-unit-test.md`, `.claude/rules/ci-workflows.md`, `.claude/rules/csharp.md`, `.claude/rules/typescript.md`.
- Filename stamp: the researcher tool set (Read, Grep, Glob, WebFetch, Write) has no clock. The stamp `2026-11-28T23-00` was not read from a host clock (UNVERIFIED); the orchestrator may rename the file to its clock-read write time.
- Owner directives: none were relayed in the delegation prompt; no `OWNER-DIRECTIVE-DECISION:` line applies.

## 1. Current State (verified by reading the files)

### 1.1 Harness workflows and their bundle copies

- `.github/workflows/` holds `harness-dotnet.yml`, `harness-powershell.yml`, `harness-python.yml`, and `harness-typescript.yml`. Each is `on: workflow_call` only. Each checks out the caller repository and runs every command at the workspace root. None has a working-directory input.
  - `harness-dotnet.yml`: input `variant` (`modern` default, `legacy`). Modern runs on `ubuntu-latest` with `actions/setup-dotnet@v6` (SDK 10.0.403): `dotnet restore`, `dotnet format --verify-no-changes --no-restore`, `dotnet build`, `dotnet test --collect:"XPlat Code Coverage" --results-directory artifacts/csharp/raw`, a pwsh Cobertura-to-JaCoCo step writing `artifacts/csharp/coverage.xml`, and `actions/upload-artifact@v7` named `dotnet-coverage`. Legacy runs on `windows-latest` with `microsoft/setup-msbuild@v3`: `msbuild -t:Restore -p:RestorePackagesConfig=true`, `msbuild -p:Configuration=Release`, vstest over `*Tests.dll` under `bin/Release`, the same conversion, and the same artifact name `dotnet-coverage`.
  - `harness-powershell.yml`: inputs `poshqc` (boolean, default true), `harness_repository`, `harness_ref`. Reference mode checks out the harness repository into `.drm-copilot-harness` and imports `./.drm-copilot-harness/scripts/powershell/PoshQC/PoshQC.psd1`; copy mode runs Pester 6.2.0 over a top-level `tests` folder and selects coverage sources with a regex over `FullName` (`[\\/](tests|artifacts|node_modules|\.git)[\\/]`). Artifact `powershell-coverage`.
  - `harness-python.yml`: inputs `python_version`, `line_threshold` (85), `branch_threshold` (75); Poetry 2.5.1, Black, Ruff, Pyright, pytest with coverage, threshold step. Artifact `python-coverage`.
  - `harness-typescript.yml`: no inputs; `actions/setup-node@v7` with `cache: npm`, `npm ci`, `npm run format` plus `git diff --exit-code`, `lint`, `typecheck`, `test:unit:coverage`. Artifact `typescript-coverage` from `coverage/lcov.info`.
- `extensions/drm-copilot/resources/ci-workflows/` holds 11 files (Glob): `Set-CiRequiredChecks.ps1`, `caller/drm-copilot-ci.template.yml`, `caller/jobs/dotnet.yml`, `caller/jobs/powershell.yml`, `caller/jobs/python.yml`, `caller/jobs/typescript.yml`, `ci-required-checks.json`, and `workflows/harness-dotnet.yml`, `workflows/harness-powershell.yml`, `workflows/harness-python.yml`, `workflows/harness-typescript.yml`.
- Byte-copy relationships in that directory (from `extensions/drm-copilot/test/lib/push-down/push-down-ci-contract.test.ts`, case `CI bundle is complete and copies match`):
  - `workflows/harness-dotnet.yml`, `workflows/harness-powershell.yml`, `workflows/harness-python.yml`, `workflows/harness-typescript.yml` must equal `.github/workflows/harness-<stem>.yml`. These are the only byte copies of `.github/workflows/` files.
  - `Set-CiRequiredChecks.ps1` must equal `scripts/ci/Set-CiRequiredChecks.ps1`. It is a byte copy of a script, not of a workflow; Dependabot never edits it.
  - `caller/drm-copilot-ci.template.yml` and the four `caller/jobs/*.yml` fragments carry render markers (`__DRM_COPILOT_CI_JOBS__`, `__DRM_COPILOT_CI_USES__`, `__DRM_COPILOT_CI_WITH__`) and no `uses: <owner>/<action>@` reference, so they are neither copies nor Dependabot targets. `ci-required-checks.json` is data.

### 1.2 Consumers of the committed bundle workflow copies

- Runtime (`extensions/drm-copilot/src/`):
  - `lib/push-down/push-down-ci-workflows.ts`: `ciWorkflowSource(stem)` returns `ci-workflows/workflows/harness-<stem>.yml`; `CI_STEMS = ["python", "powershell", "typescript", "dotnet"]`. Reference mode renders `uses: drmoisan/drm-copilot/.github/workflows/harness-<stem>.yml@v<version>` and never reads the bundle copy.
  - `lib/push-down/push-down-ci-layer.ts`: in copy mode only, adds root-file pairs `.github/workflows/drm-copilot-<stem>.yml` <- `ciWorkflowSource(stem)`, read from the extension `resources` root through the push-down file-system adapter.
  - `lib/push-down-integration/integration-detect.ts`: reads `ciWorkflowSource(stem)` from the extension root.
- Packaging:
  - VSIX: `extensions/drm-copilot/package.json` has `compile` and `build` (`tsc --noEmit`, `bundle:extension`, `bundle:mcp-server`) and no `vscode:prepublish`. `.vscodeignore` does not exclude `resources/ci-workflows/`. Packaging paths: `.github/workflows/publish-extension.yml` (`npm run compile`, then `npx --yes @vscode/vsce package`), `scripts/powershell/Publish-DrmCopilotExtension.ps1` (`npm run compile` unless `-SkipBuild`, then `vsce package`), `scripts/dev-tools/publish-sideloaded-extension.ps1` (optional `npm run compile`, then `npx vsce package`).
  - npm MCP package: `packages/mcp-server/prepack.cjs` copies the whole `extensions/drm-copilot/resources/` tree into `packages/mcp-server/resources/` (gitignored by `packages/mcp-server/.gitignore`); `publish-mcp-npm.yml` runs `prepack` without building the extension.
  - Pack manifests: no `pack-manifests/*.json` entry lists a `ci-workflows/` file (Grep).
  - `config/harness-parity-matrix.json`: no entry for the CI bundle; its only `ci-workflows` hits are the `ci-workflows` skill (Grep).
- Tests that read a bundle workflow path from disk (seven files, Grep of `ci-workflows/workflows/harness-` and `ciWorkflowSource` under `extensions/drm-copilot/test/`):
  - `test/lib/push-down/push-down-ci-contract.test.ts` (byte identity and the bundle listing).
  - `test/lib/push-down/push-down-harness.ci-workflows.test.ts` and `test/lib/push-down/push-down-integration-needed.test.ts` (seed lists read with `readFileSync` from `resources/`).
  - `test/lib/push-down-integration/integration-test-helpers.ts` (`bundledResource`, `seedHarnessWorkflows`), used by `test/lib/push-down-integration/integration-validate-artifacts.test.ts`.
  - `test/lib/push-down-integration/integration-end-to-end.test.ts` and `test/lib/push-down-integration/workflow-yaml-reader-templates.test.ts`.
  - `test/mcp-tool-inputs.push-down-ci-workflows.test.ts` and `test/lib/push-down/push-down-ci-layer.test.ts` build their bundle in memory and are unaffected.
- Python tests under `tests/scripts/dev_tools/`: none reads the CI bundle (the only hit, `test_ci_gate_epic_child_contracts.py`, names the `ci-workflows` skill). Pester tests under `tests/scripts/`: none reads the CI bundle (`tests/scripts/ci/Set-CiRequiredChecks.Tests.ps1` tests the `scripts/ci/` source only).
- `extensions/drm-copilot/test/packaging/discovery-resources.test.ts` pins `.vscodeignore` (only `**/` Python patterns may reach under `resources/`, only `resources/scripts/**` may be anchored there, and the only negation is the docs-helper carve-out) and pins the MCP package scripts `"prepack": "node prepack.cjs"` and `"build": "node esbuild-mcp-server.cjs"`.
- `.github/dependabot.yml`: one `github-actions` entry with `directory: "/"` and one group `github-actions` over `"*"`; three npm entries (`/`, `/extensions/drm-copilot`, `/packages/mcp-server`); no `nuget` or `pip` entry.
- `.github/workflows/README.md`, `## Destination Harness Workflows (Issue #1050)`, states that the bundle copies are byte-identical and checked by `push-down-ci-contract.test.ts`.

### 1.3 Self-exercise status

- No workflow in this repository calls any of the four harness workflows (section `## Numeric Derivation Evidence`, claim N2). The issue statement for `harness-dotnet.yml` therefore holds for all four.
- Running any of the four at this repository root is not viable: `harness-dotnet.yml` finds no project or solution at the root (no root `*.sln`, `*.csproj`, `global.json`, `Directory.Build.props`, or `.config/dotnet-tools.json`; Glob found such files only under `tests/fixtures/`); `harness-python.yml` would run the whole repository pytest suite without `-n auto`; `harness-powershell.yml` would run the whole Pester population unsharded; `harness-typescript.yml` would duplicate `root-typescript-tests`. A fixture is required for each, and a fixture requires a working-directory input, because a caller cannot set `defaults.run.working-directory` for a reusable workflow.
- The `inputs` context is available in `jobs.<job_id>.defaults.run` and in step `with` and `working-directory` (verified: GitHub Docs, Contexts reference, context availability table).
- Artifact names are unique per workflow run (verified: `actions/upload-artifact` README: "Artifact names must be unique"; `overwrite` defaults to false and the action fails on an existing name). A reusable workflow shares its caller's run, so two calls of `harness-dotnet.yml` (modern and legacy) or of `harness-powershell.yml` (reference and copy) in one `ci.yml` run collide on `dotnet-coverage` or `powershell-coverage`, and the colliding `if: always()` upload fails its job.
- `harness-powershell.yml` copy mode matches its exclusion regex against `FullName`; a fixture under `tests/fixtures/...` has `/tests/` in every `FullName`, so every fixture source is excluded and coverage is silently disabled. Reference mode excludes by root-relative segment inside PoshQC (`scripts/powershell/PoshQC/README.md`, coverage population, issue #527) and handles an absent `config/poshqc-coverage.json` (`PoshQC.Coverage.psm1` reports `Present = $false`).

### 1.4 Repository tooling that a fixture must not disturb

- `.prettierignore` ignores `tests/fixtures/`. Root `eslint` lints `src` and `tests`, so a fixture must hold no `.js`, `.cjs`, `.mjs`, or `.ts` file.
- Root pytest: `testpaths = ["tests"]` with default `python_files` (`test_*.py`, `*_test.py`); a fixture test file named `check_*.py` is not collected. Root Pyright: strict, `include` lists `tests`, so a fixture Python file is type-checked by the root and must import nothing outside the standard library. Root Black and Ruff apply; `tests/**/*` already ignores `S101`. Root coverage `source` excludes `tests`.
- PoshQC: `config/poshqc-scan.json` scan folders are `scripts`, `tests/powershell`, `tests/scripts`; `config/poshqc-coverage.json` roots exclude `tests/`. `Invoke-PoshQCLeakScan` parses Pester files and `.ps1` helpers under `tests/`, so a fixture test must pair every state change with a restore.
- Tier discovery (`scripts/dev_tools/quality_tiers_contract.py`, `DISCOVERY_RULES.excluded_prefixes`) excludes `tests/`, so fixture `package.json`, `pyproject.toml`, and `*.csproj` files are not discovered projects.
- MSBuild ancestor search: no `Directory.Build.props` exists between `tests/fixtures/harness-ci/` and the repository root.
- `.gitignore` ignores `build/` at any depth (Python section) and `out` at any depth; a new source folder must not be named `build`. It does not ignore `bin/` or `obj/`.
- Dependabot has no `nuget` or `pip` entry and lists no fixture npm directory, so fixture dependency pins are never bumped automatically.

## 2. Problem 1: One Source per Harness Workflow

### 2.1 Candidate (c): point Dependabot at the bundle directory

- GitHub Docs (Dependabot options reference): "For GitHub Actions, use the value `/`." Dependabot "will search the `/.github/workflows` directory" and "the `action.yml/action.yaml` file from the root directory." Keeping your actions up to date: "The `directory` must be set to `"/"` to check for workflow files in `.github/workflows`." The reference documents `directories` generically and does not exclude `github-actions`, but it documents no scan location other than `.github/workflows` and `action.yml` (UNVERIFIED whether any undocumented path is scanned).
- The bundle files are named `harness-<stem>.yml` under `extensions/drm-copilot/resources/ci-workflows/workflows/`, which is neither documented location. The approach is unsupported by the documentation.
- Even if a second directory were scanned, the two copies are independent manifests. The options reference states that `group-by` creates one pull request per dependency across directories but "If directories have incompatible version constraints for a dependency, Dependabot will create separate pull requests", and a run that updates one directory and fails or is ignored in another leaves the copies different. The byte-identity contract would then fail on that pull request. Rejected.

### 2.2 Candidate (b): generator emits the copies, plus a regenerate-and-commit job on Dependabot pull requests

- `-Check` drift detection alone turns the Dependabot pull request red, so (b) satisfies the acceptance criterion only with a job that commits the regenerated copies to the Dependabot branch.
- Token facts (verified: GitHub Docs, Troubleshooting Dependabot on GitHub Actions): workflows triggered by Dependabot get a read-only `GITHUB_TOKEN` by default; runs from `push` and `pull_request` are "treated as if they were opened from a repository fork"; only Dependabot secrets are available, and "GitHub Actions secrets are not available". The token can be widened with `permissions:`.
- `pull_request_target` runs the base-branch workflow with a write-capable token and repository secrets. A job that regenerates must check out the untrusted head and run repository code (`Invoke-HarnessGeneration.ps1`) from it, which is the pattern GitHub security guidance warns against (the fetched Dependabot pages carry no such guidance; the general warning is UNVERIFIED from a fetched page in this research). Exposure: the write token and any secret in scope.
- A commit pushed with `GITHUB_TOKEN` does not start a new workflow run (UNVERIFIED in a fetched page), so the regenerated head would carry no `CI` run; a personal access token or GitHub App token, a stored secret, would be required, which widens scope further.
- Dependabot stops rebasing a pull request after another actor commits to its branch (UNVERIFIED in a fetched page), which removes automatic conflict resolution for those pull requests.
- Rejected: it needs a write token on Dependabot branches, which the issue asks to avoid, and the commit job runs head-branch code with that token.

### 2.3 Candidate (a): derive the copies at build and packaging time; delete the committed copies (selected)

Design:

1. Delete the four committed copies `extensions/drm-copilot/resources/ci-workflows/workflows/harness-dotnet.yml`, `extensions/drm-copilot/resources/ci-workflows/workflows/harness-powershell.yml`, `extensions/drm-copilot/resources/ci-workflows/workflows/harness-python.yml`, `extensions/drm-copilot/resources/ci-workflows/workflows/harness-typescript.yml`, and gitignore `extensions/drm-copilot/resources/ci-workflows/workflows/`.
2. One mapping, in pure TypeScript: add to `extensions/drm-copilot/src/lib/push-down/push-down-ci-workflows.ts` an exported `ciWorkflowRepositorySource(stem)` (`.github/workflows/harness-<stem>.yml`) and `CI_DERIVED_BUNDLE_FILES` (the four pairs, built from `CI_STEMS`). The module stays free of I/O, as the contract case `new push-down CI modules invoke no gh` requires.
3. Copy logic in TypeScript: a new module `extensions/drm-copilot/src/lib/push-down/push-down-ci-bundle-sync.ts` with `syncCiDerivedBundleFiles` over injected byte read, byte write, and directory-ensure seams; a thin entry `extensions/drm-copilot/src/tools/sync-ci-workflow-bundle.ts` that binds the seams to `node:fs` (the folder is not named `build` because `.gitignore` ignores `build/`). Bytes are copied, not text, so line endings and encoding are preserved.
4. Build wiring in `extensions/drm-copilot/package.json`: a script `sync:ci-workflows` that bundles the entry with the existing `esbuild` dev dependency to `out/tools/sync-ci-workflow-bundle.js` and runs it with `node`; `compile` and `build` call it first; a new `vscode:prepublish` calls it, so a bare `vsce package` or `-SkipBuild` path also derives the copies (vsce runs `vscode:prepublish` before packaging: UNVERIFIED in a fetched page; the CI VSIX check below proves the outcome). Add `out/tools/**` to `.vscodeignore`; the pattern's first segment is not `resources`, so `discovery-resources.test.ts` stays green.
5. npm MCP package: `packages/mcp-server/prepack.cjs` copies the four derived files from `.github/workflows/` into `packages/mcp-server/resources/ci-workflows/workflows/` after its `cpSync`, and exports the list it uses (`DERIVED_FILES`). The package script stays `node prepack.cjs`. This edits an existing CommonJS packaging script because that package builds without the extension's `node_modules`; a Jest case pins `DERIVED_FILES` equal to `CI_DERIVED_BUNDLE_FILES`, so the two lists cannot diverge.
6. Tests read the source, not a copy: a new test helper `extensions/drm-copilot/test/lib/push-down/ci-bundle-resource.test-helpers.ts` exports `readCiBundleResource(resourcesRelativePath)`, which resolves a `CI_DERIVED_BUNDLE_FILES` bundle path to its `.github/workflows/` source and every other path to `resources/`. The seven reading test files call it. No test copies or writes a file.
7. Contract test changes in `push-down-ci-contract.test.ts`: the committed listing assertion excludes the derived folder; a new case asserts `CI_DERIVED_BUNDLE_FILES` maps exactly the four stems; a new case asserts that any file present under `resources/ci-workflows/workflows/` (a local build output or a force-added file) is byte-identical to its source and that no other file is present there; a sync-module test asserts the in-memory output equals the source bytes.
8. Packaged-VSIX check in CI: in `.github/workflows/_drm-copilot-extension-tests.yml`, on the `ubuntu-latest` leg and under `run-heavy`, run `npm --prefix extensions/drm-copilot run compile`, `npx --yes @vscode/vsce package --out <workspace>/artifacts/vsix/ci-check.vsix` in `extensions/drm-copilot` (the same unpinned form `publish-extension.yml` uses), then a pwsh step that opens the VSIX with `System.IO.Compression.ZipFile` and compares the bytes of `extension/resources/ci-workflows/workflows/harness-<stem>.yml` for each stem with `.github/workflows/harness-<stem>.yml`. The comparison lives in a pure function of `scripts/ci/HarnessSelfTest.psm1` with a zip-entry reader seam, so its Pester test needs no file. This job runs on every full run, including every Dependabot pull request, because it is inside an existing `ci.yml` caller.

Why (a): it is the only candidate that leaves a Dependabot action bump green with no commit and no write token, because the bundle copy no longer exists in git; the source under `.github/workflows/` is the one place Dependabot edits.

### 2.4 Scope: `Set-CiRequiredChecks.ps1`

`extensions/drm-copilot/resources/ci-workflows/Set-CiRequiredChecks.ps1` shares the drift class but is not a workflow and is not touched by Dependabot; the existing contract case already fails on a hand edit. Recommendation: keep it committed in this item (the brief's scope is byte-copied workflows), because deriving it would also change the PowerShell bundle-mirror conventions that other contract suites pin. Record this as an explicit scope decision, not a follow-up issue.

## 3. Behavior Semantics: Drift Cases

| Case | Outcome under the selected design |
|---|---|
| Source-only edit (Dependabot bump of `.github/workflows/harness-<stem>.yml`) | Jest reads the source through `readCiBundleResource`; the VSIX check packages the derived copy and compares it with the new source; the self-test job runs the bumped action against its fixture. Green with no manual commit. |
| Bundle-only edit | The folder is gitignored, so an ordinary `git add` does not stage it. A force-added file is caught by the "present files equal source" contract case on a fresh CI checkout. A local untracked stale file is overwritten by the next `sync:ci-workflows`. |
| Both edited differently | Same as the bundle-only case: the committed bundle file differs from the source and the contract case fails; the build overwrites it, so the VSIX still carries the source bytes. |
| Packaged VSIX | `vscode:prepublish` and `compile` derive the copies; the CI VSIX check compares the packaged bytes with the sources on every full run. |
| npm MCP package | `prepack.cjs` copies from the sources; a Jest case pins its list to the TypeScript list. |
| Source deleted or renamed | The sync step fails with an error naming the missing source (fail fast), so `compile`, `vsce package`, and `prepack` fail. |

## 4. Problem 2: Self-Exercise

### 4.1 Harness contract additions (backward compatible)

- Add `working_directory` (string, default `.`) to all four harness workflows. Apply it through job-level `defaults: run: working-directory: ${{ inputs.working_directory }}`; prefix upload `path:` values (`${{ inputs.working_directory }}/artifacts/...`, `.../coverage/lcov.info`) because `upload-artifact` paths resolve from the workspace; set `cache-dependency-path: ${{ inputs.working_directory }}/package-lock.json` in `harness-typescript.yml`. With the default `.`, destination behavior is unchanged.
- `harness-powershell.yml`: keep the side checkout at the workspace root and import `(Join-Path $env:GITHUB_WORKSPACE '.drm-copilot-harness/scripts/powershell/PoshQC/PoshQC.psd1')`, which keeps the substring the contract helper `findPowerShellHarnessViolations` requires; in copy mode match the exclusion regex against the path relative to the working directory (`[System.IO.Path]::GetRelativePath`), which also fixes the fixture coverage defect in section 1.3.
- Add `artifact_name` (string) to `harness-dotnet.yml` (default `dotnet-coverage`) and `harness-powershell.yml` (default `powershell-coverage`), so both variants and both modes can run in one workflow run.
- The contract helper `findHarnessWorkflowViolations` checks only tokens, triggers, and pins; the new inputs do not trip it. `findPowerShellInputDivergences` accepts a caller that passes a subset of declared inputs. The rendered destination callers pass none of the new inputs.

### 4.2 Fixtures

Location: `tests/fixtures/harness-ci/<name>/` (recommended). It is excluded from this repository's coverage only as test infrastructure: Jest measures `src/**`, pytest measures `src`, `scripts/dev_tools`, `packages/discovery-runtime/src`, and `.claude/lib/docs/python`, PoshQC measures the roots of `config/poshqc-coverage.json`, none of which contains `tests/`; no `exclude` entry is added anywhere.

- `tests/fixtures/harness-ci/dotnet-modern/`: `HarnessFixture.sln` (classic `.sln`; `.slnx` support in `dotnet format` is UNVERIFIED), `Directory.Build.props` (`Nullable` enable, `TreatWarningsAsErrors` true; it also stops the MSBuild ancestor search), `src/HarnessFixture/HarnessFixture.csproj` (`net10.0`), `src/HarnessFixture/Greeting.cs`, `tests/HarnessFixture.Tests/HarnessFixture.Tests.csproj` (MSTest metapackage and `coverlet.collector`, pinned), `tests/HarnessFixture.Tests/GreetingTests.cs` (`[TestClass]`, `[TestMethod]`, Arrange-Act-Assert, file-scoped namespace).
- `tests/fixtures/harness-ci/dotnet-legacy/`: the same shape targeting `net48`, with `Microsoft.NETFramework.ReferenceAssemblies` so the build does not depend on an installed targeting pack. The test assembly name ends in `Tests.dll`, as the vstest step requires. `net48` cannot run on `ubuntu-latest`, so one fixture cannot serve both variants.
- `tests/fixtures/harness-ci/python/`: `pyproject.toml` (`[tool.poetry] package-mode = false`; dev group with `black`, `ruff`, `pyright`, `pytest`, `pytest-cov` pinned to the versions in the root `poetry.lock`; `[tool.pytest.ini_options]` with `python_files = ["check_*.py"]` and `python_functions = ["check_*"]` so pytest stops at the fixture configuration; `[tool.pyright]` with `venvPath = "."` and `venv = ".venv"`), `poetry.lock`, and one file `tests/check_greeting.py` that defines one typed function and one check, imports only the standard library, and is Black-, Ruff-, and strict-Pyright-clean under both the fixture and the root configuration.
- `tests/fixtures/harness-ci/typescript/`: `package.json` (`private: true`, no dependencies; `format`, `lint`, `typecheck`, and `test:unit:coverage` scripts as inline `node -e` commands, the last writing a minimal `coverage/lcov.info`) and a lockfile-version-3 `package-lock.json` with no packages. The fixture exercises the workflow's actions and steps, not the destination toolchains.
- `tests/fixtures/harness-ci/powershell/`: `scripts/HarnessFixture.psm1` (one advanced function) and `tests/HarnessFixture.Tests.ps1` (imports in `BeforeAll`, removes the module in `AfterAll`, so `Invoke-PoshQCLeakScan` finds no unpaired change). It serves reference mode and copy mode.
- `.gitignore`: add `/tests/fixtures/harness-ci/**/bin/`, `/tests/fixtures/harness-ci/**/obj/`, and `/tests/fixtures/harness-ci/**/artifacts/` for local runs.

Root tooling check (section 1.4): not discovered by tier classification, not in any Pester scan folder or coverage root, ignored by Prettier, not linted by ESLint (no script files), not collected by root pytest, type-checked by root Pyright and therefore written strict-clean, no root CSharpier or `dotnet` tooling exists, no Dependabot `nuget`/`pip` entry, and the fixture files are far below every file-size tier, so `config/file-size-baseline.json` needs no entry.

### 4.3 Caller design

- New reusable workflow `.github/workflows/_harness-self-test.yml` (`workflow_call` with input `select-all` boolean default false; `workflow_dispatch`):
  - `select` job (ubuntu, `fetch-depth: 0`, `persist-credentials: false`): runs `scripts/ci/Invoke-HarnessSelfTest.ps1 -Mode Select`, which publishes one boolean per stem. A stem is selected when the event is not `pull_request`, when `select-all` is true, when the merge-base diff touches `.github/workflows/harness-<stem>.yml`, its fixture folder, `.github/workflows/_harness-self-test.yml`, or the self-test scripts, or when the diff cannot be computed (fail-safe: select all).
  - `dotnet-modern`, `dotnet-legacy` (artifact `dotnet-coverage-legacy`), `python`, `typescript`, `powershell-reference` (`harness_repository: ${{ github.repository }}`, `harness_ref: ${{ github.sha }}`; on `pull_request` this is the merge commit, which exists in this repository), and `powershell-copy` (artifact `powershell-coverage-copy`): each `uses: ./.github/workflows/harness-<stem>.yml` with `working_directory` set to its fixture, gated on its stem.
  - `verify` job (`if: always()`, needs all of the above): downloads the selected artifacts with `actions/download-artifact` (already used by `_poshqc.yml`) and runs `-Mode VerifyArtifacts`: each selected job must be `success`, `dotnet-coverage` must contain `coverage.xml` with `LINE` and `BRANCH` counters, and the other artifacts must contain their contract files. Because `select` and `verify` always run, the caller's result is `success` only through `verify`.
- `ci.yml`: one new job `harness-self-test` with `needs: changes`, `if: ${{ !cancelled() && needs.changes.outputs.code != 'false' }}`, `uses: ./.github/workflows/_harness-self-test.yml`, added to `ci-required-gate.needs`. Docs-only changes can never touch a harness file (they are outside `config/ci-docs-only-paths.json`), so job-level skipping on docs-only runs loses nothing.
- `scripts/ci/CiRequiredGate.psm1`: add `harness-self-test` to `$script:CiRequiredGateSkippableJobs`. Update `tests/scripts/workflows/CiRequiredGateWorkflow.Tests.ps1` (other-job count 11 to 12; skippable literal), `tests/scripts/ci/CiRequiredGate.Tests.ps1`, and `tests/scripts/ci/Invoke-CiRequiredGate.Tests.ps1` where they pin the skippable set.
- Weekly drift run: new `.github/workflows/harness-self-test-schedule.yml` (`schedule` weekly, `workflow_dispatch`) calling `_harness-self-test.yml` with `select-all: true`, so runner-image changes surface without a pull request. It is not a required check.
- Local references are ignored by Dependabot (verified: "Dependabot will ignore actions or reusable workflows referenced locally"), so the callers add no Dependabot surface.

### 4.4 Legacy variant cadence (decision)

Recommendation: run the legacy variant on every pull request whose diff selects the `dotnet` stem, in the same gated job as modern, plus the weekly schedule.

- `microsoft/setup-msbuild` is used only by the legacy job. Schedule-only cadence lets an autonomous merge of a broken setup-msbuild bump reach a release before the weekly run reports it.
- Cost is bounded by path selection: a `windows-latest` legacy job runs only on pull requests that change `harness-dotnet.yml` (the grouped Dependabot `github-actions` pull requests usually do, because `actions/checkout` and `actions/upload-artifact` appear in all four files), on pushes, and weekly. Unselected jobs are skipped at job level and consume no runner. Every-PR execution was rejected because `ci.yml` already starts about thirty jobs per full run, and additional Windows jobs per run add queue time under the account's concurrent-job limit (repository visibility and plan limits are UNVERIFIED).
- The same selection governs modern, python, typescript, and both PowerShell modes.

### 4.5 Brief and documentation refresh

Adding a `ci.yml` job triggers the refresh rule of `## CI Shape and Required Checks`: edit the source `.agents/skills/execution-environment/SKILL.md` (job list, `CI Required Gate` docs-only skippable set) and run `scripts/harness-generation/Invoke-HarnessGeneration.ps1` to regenerate `.claude/skills/execution-environment/SKILL.md` and both bundle copies (`config/harness-parity-matrix.json` records the `.claude` copy as generated from the `.agents` source). Re-run `tests/scripts/dev_tools/test_execution_environment_brief_contracts.py` and `tests/scripts/dev_tools/test_host_environment_contracts.py`, which pin brief text. The orchestrator re-confirms ruleset 15241672 with a read-only `gh api` call; the single required context `CI Required Gate` is unchanged. Update `.github/workflows/README.md` (`## Triggers`, the docs-only table and `## CI Required Gate (Issue #1074)` skippable set, and the byte-identity sentence of `## Destination Harness Workflows (Issue #1050)`).

### 4.6 `modified-workflow-needs-green-run`

Defined in `.claude/skills/feature-review-workflow/SKILL.md`, `## Policy Rules`: a branch diff that modifies `.github/workflows/**`, `scripts/benchmarks/**`, or `.github/actions/**` is a Blocking finding unless the remediation inputs hold evidence of a green workflow run against the branch head. This item modifies `.github/workflows/`, so the green `CI` run on the PR head (which now includes `harness-self-test` with all stems selected, since the self-test files change) is the required evidence. The new scheduled workflow has `workflow_dispatch`, so it can be dispatched on the branch for its own green run. Every new `pwsh` step that expects a non-zero nested exit resets `$LASTEXITCODE` or ends with an explicit `exit` (`.claude/rules/ci-workflows.md`).

## 5. Requirements Mapping

| Acceptance criterion (issue.md) | Design element |
|---|---|
| Dependabot-style edit of only the harness sources passes CI | No committed copy exists; tests read sources; VSIX check derives and compares. |
| No committed bundle copy can drift undetected | Folder gitignored; "present files equal source" contract case; prepack list pinned. |
| Modern variant runs on every PR that changes it and produces `artifacts/csharp/coverage.xml` | `harness-self-test / dotnet-modern` selected by the diff; `verify` checks the artifact counters. |
| Legacy variant has a stated cadence | Section 4.4: path-selected PR plus weekly. |
| Other three harness workflows called | `python`, `typescript`, `powershell-reference`, `powershell-copy` jobs. |
| Push-down still writes byte-identical files | Copy mode reads the derived bundle file in the installed VSIX; VSIX check; existing push-down suites read sources. |
| setup-dotnet v6 and setup-msbuild v3 runs recorded | The PR-head `CI` run selects every stem (the self-test files change), so `dotnet-modern` and `dotnet-legacy` run; record both run URLs under `<FEATURE>/evidence/qa-gates/`. |

## 6. Testing Implications

- Jest (extension): sync module unit tests over in-memory seams (byte equality, missing-source failure, directory creation); entry-point binding test with injected seams; contract cases in section 2.3 step 7; prepack list parity case in `extensions/drm-copilot/test/packaging/mcp-server-prepack.test.ts`; the seven reading files switched to `readCiBundleResource`. New production files need entries in `extensions/drm-copilot/jest.push-down-coverage.json` (the threshold map has per-file entries only).
- Pester: `tests/scripts/ci/HarnessSelfTest.Tests.ps1` for selection (each event type, each path class, diff failure), artifact verification (present, absent, counter-less coverage file), and VSIX byte comparison (equal, different, missing entry) through seams; `tests/scripts/ci/Invoke-HarnessSelfTest.Tests.ps1` for the entry; the gate suites in section 4.3.
- Contract: `push-down-ci-contract.test.ts` continues to validate the harness texts, now read from `.github/workflows/`, including the new inputs.
- CI-only evidence: the `harness-self-test` jobs and the VSIX check run only on the runner; local gates cannot execute them.

## 7. Automation Feasibility

No human interaction is needed for implementation, CI, or merge. Every step is a file edit, a local toolchain run, or a CI run. The orchestrator performs two read-only checks the researcher cannot: the `gh api repos/drmoisan/drm-copilot/rulesets/15241672` re-confirmation, and the reading of the PR-head run URLs for the setup-dotnet v6 and setup-msbuild v3 evidence. No ruleset change is required, because the single required context stays `CI Required Gate`.

## 8. UNVERIFIED Items for the Orchestrator

- Current byte identity of the committed copies with their sources (needs a test run or `git`; PR #1226 synced them).
- `vsce` runs `vscode:prepublish` and does not honor `.gitignore` when packaging (proven by the CI VSIX check either way).
- A reusable-workflow caller whose inner jobs are partly skipped reports `success` (the design does not depend on it: `select` and `verify` always run).
- A `GITHUB_TOKEN` push does not start workflows, and Dependabot stops rebasing after a foreign commit (affect only the rejected candidate).
- `dotnet format` support for `.slnx` (the design uses `.sln`); `vstest.console` Cobertura output and `net48` build on the current `windows-latest` image; `setup-node` `cache: npm` behavior with a dependency-free lockfile; Poetry 2.5.1 behavior with a committed `poetry.lock` in a `package-mode = false` fixture; current stable versions of MSTest, `coverlet.collector`, and `Microsoft.NETFramework.ReferenceAssemblies`.
- Repository visibility and the account's concurrent-job limit (affect cost only).

## Numeric Derivation Evidence

### N1: harness workflows in `.github/workflows/` = 4

- Complete Family: reusable harness workflows delivered by the push-down.
- Exhaustive Search Scope: every file in `.github/workflows/`; the stem constant in `extensions/drm-copilot/src/lib/push-down/push-down-ci-workflows.ts`.
- Inclusion Rules: file name `harness-<stem>.yml`.
- Exclusion Rules: `_`-prefixed reusable workflows, `ci.yml`, publish and audit workflows, `README.md`.
- Primary Search Strategy or Query Expression: Glob `.github/workflows/*` (19 entries) filtered by name.
- Primary Member Set: `harness-dotnet.yml`, `harness-powershell.yml`, `harness-python.yml`, `harness-typescript.yml`.
- Primary Count: 4.
- Cross-check Search Strategy or Query Expression: read `CI_STEMS` in `push-down-ci-workflows.ts`.
- Cross-check Member Set: `python`, `powershell`, `typescript`, `dotnet` (mapped to `harness-<stem>.yml`).
- Cross-check Count: 4.
- Member-set Comparison: normalized to stems, both sets are {dotnet, powershell, python, typescript}; equal.

### N2: harness workflows called by a workflow in this repository = 0

- Complete Family: `uses:` references from any workflow or action under `.github/` to one of the four harness files.
- Exhaustive Search Scope: every file under `.github/` (workflows, any actions folder).
- Inclusion Rules: a `uses:` value naming `harness-<stem>.yml`, local or remote.
- Exclusion Rules: the harness files' own text; README prose.
- Primary Search Strategy or Query Expression: Grep `uses:\s*\S*harness-` over `.github/`.
- Primary Member Set: empty.
- Primary Count: 0.
- Cross-check Search Strategy or Query Expression: Grep `harness` over `.github/workflows/*.yml`, then inspect each hit file.
- Cross-check Member Set: hit files = `harness-powershell.yml` only (its own `.drm-copilot-harness` side-folder text); callers among hits = empty.
- Cross-check Count: 0.
- Member-set Comparison: both caller sets empty; equal.

### N3: byte-copied workflows in `extensions/drm-copilot/resources/ci-workflows/` = 4

- Complete Family: bundle files required to be byte-identical to a `.github/workflows/` file.
- Exhaustive Search Scope: all 11 files of the bundle directory.
- Inclusion Rules: a file whose committed text must equal a `.github/workflows/` file.
- Exclusion Rules: templates and fragments with render markers; data files; `Set-CiRequiredChecks.ps1` (copy of `scripts/ci/`, not of a workflow).
- Primary Search Strategy or Query Expression: Glob `extensions/drm-copilot/resources/ci-workflows/**`, then read each non-`workflows/` file for markers or non-workflow content.
- Primary Member Set: `workflows/harness-dotnet.yml`, `workflows/harness-powershell.yml`, `workflows/harness-python.yml`, `workflows/harness-typescript.yml`.
- Primary Count: 4.
- Cross-check Search Strategy or Query Expression: read the byte-identity assertions of case `CI bundle is complete and copies match` in `push-down-ci-contract.test.ts`.
- Cross-check Member Set: `workflows/harness-${stem}.yml` for each of the four `CI_STEMS` compared with `HARNESS[stem]` (`.github/workflows/harness-${stem}.yml`); the separate `Set-CiRequiredChecks.ps1` assertion compares with `scripts/ci/`.
- Cross-check Count: 4.
- Member-set Comparison: both sets are the four `workflows/harness-<stem>.yml` paths; equal.

### N4: `ci.yml` jobs other than `ci-required-gate` = 11 today, 12 after the change

- Complete Family: top-level job ids of `.github/workflows/ci.yml` except `ci-required-gate`.
- Exhaustive Search Scope: the `jobs:` map of `ci.yml`.
- Inclusion Rules: keys at two-space indent under `jobs:`.
- Exclusion Rules: `ci-required-gate`.
- Primary Search Strategy or Query Expression: read the `jobs:` map.
- Primary Member Set: `changes`, `full-run-marker`, `quality-checks7`, `security-scan`, `docs-validation`, `build-check`, `poshqc`, `shell-coverage`, `drm-copilot-extension-tests`, `root-typescript-tests`, `npm-audit-gate`.
- Primary Count: 11.
- Cross-check Search Strategy or Query Expression: read the `needs:` list of `ci-required-gate`.
- Cross-check Member Set: the same eleven ids.
- Cross-check Count: 11.
- Member-set Comparison: equal; adding `harness-self-test` to both gives 12, the value `CiRequiredGateWorkflow.Tests.ps1` must then pin.

### N5: extension test files that read a bundle workflow path from disk = 7

- Complete Family: Jest test or test-helper files under `extensions/drm-copilot/test/` that read `resources/ci-workflows/workflows/harness-<stem>.yml` from disk, directly or through a helper.
- Exhaustive Search Scope: every file under `extensions/drm-copilot/test/`.
- Inclusion Rules: a disk read (`readFileSync` or a helper wrapping it) of a bundle workflow path.
- Exclusion Rules: in-memory seeds; string literals of remote `uses:` references.
- Primary Search Strategy or Query Expression: Grep `ci-workflows|ciWorkflowSource|CI_BUNDLE_DIRECTORY|workflows/harness-` over `extensions/drm-copilot/test`, then classify each hit.
- Primary Member Set: `push-down-ci-contract.test.ts`, `push-down-harness.ci-workflows.test.ts`, `push-down-integration-needed.test.ts`, `integration-test-helpers.ts`, `integration-end-to-end.test.ts`, `workflow-yaml-reader-templates.test.ts`, `integration-validate-artifacts.test.ts` (through `bundledResource`).
- Primary Count: 7.
- Cross-check Search Strategy or Query Expression: Grep `readFileSync|RESOURCES|function resource` over the candidate files, then confirm the path each reader receives.
- Cross-check Member Set: the six files with their own `readFileSync` over `RESOURCES` or `CI_BUNDLE`, plus `integration-validate-artifacts.test.ts`, which calls `bundledResource('ci-workflows/workflows/harness-...')`; `push-down-ci-layer.test.ts` and `mcp-tool-inputs.push-down-ci-workflows.test.ts` seed in memory and are excluded.
- Cross-check Count: 7.
- Member-set Comparison: equal.

## Pre-Mortem

- Review checklists: a reviewer can flag the C# fixture against `.claude/rules/csharp.md` (no analyzer stack, no CSharpier, no FluentAssertions or NSubstitute) and the Python fixture file against the no-new-Python constraint. Mitigation: the plan records both as fixture-scope decisions with the rationale (the fixture exercises the destination harness, which formats with `dotnet format`; one Python file is the minimum the Python harness can run; it adds no script, hook, or library), keeps MSTest, Nullable, and `TreatWarningsAsErrors`, and lists the prepack CommonJS edit as an edit of an existing packaging script whose list is pinned to the TypeScript list.
- Coverage: new TypeScript production files fail the Jest run without per-file entries, and a blanket-mocked entry file reports low coverage. Mitigation: add `push-down-ci-bundle-sync.ts`, `sync-ci-workflow-bundle.ts`, and the edited `push-down-ci-workflows.ts` to `extensions/drm-copilot/jest.push-down-coverage.json`; test the entry through injected seams; keep `scripts/ci/HarnessSelfTest.psm1` and `scripts/ci/Invoke-HarnessSelfTest.ps1` under `scripts/` so PoshQC measures them at 85% lines.
- Mirror parity: the new `ci.yml` job changes facts in the execution-environment brief, whose four copies must stay identical, and `.github/workflows/README.md` restates the gate's skippable set. Mitigation: a dedicated task edits `.agents/skills/execution-environment/SKILL.md`, runs `scripts/harness-generation/Invoke-HarnessGeneration.ps1`, runs `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1` and the two brief contract pytest files, and updates the README in the same change.
- File size: `push-down-ci-contract.test.ts` (278 lines) and `push-down-ci-workflows.ts` (339 lines) grow; `CiRequiredGate.psm1` grows by one entry. Mitigation: put the new contract cases in a new file `extensions/drm-copilot/test/lib/push-down/push-down-ci-bundle-sync.test.ts` and the sync logic in its own module, so no file nears 500 lines.
- Test isolation: a sync test that writes into `resources/` would create files in the tree and couple tests to build state. Mitigation: all sync tests use in-memory seams; the reading tests resolve sources through `readCiBundleResource`; the fixture Pester file pairs `Import-Module` with `Remove-Module`, so `Invoke-PoshQCLeakScan` stays clean.
- CI-only behavior: the self-test jobs, the artifact verification, and the VSIX check run only on runners; artifact-name collisions, the `net48` build, vstest Cobertura output, and the `setup-node` cache with a dependency-free lockfile surface only there. Mitigation: unique `artifact_name` inputs, the `Microsoft.NETFramework.ReferenceAssemblies` package, fixture builds run locally with the devcontainer .NET SDK before push for the modern variant, and the PR-head run selecting every stem because the self-test files change in this item.
- Evidence: the setup-dotnet v6 and setup-msbuild v3 runs exist only as CI runs. Mitigation: a final task records the PR-head `CI` run URL and the `harness-self-test / dotnet-modern` and `harness-self-test / dotnet-legacy` job conclusions under `<FEATURE>/evidence/qa-gates/` with `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:`, plus the green-run evidence that `modified-workflow-needs-green-run` requires; evidence is append-only.

## Rejected Alternatives

- (c) Dependabot on the bundle directory: the documented `github-actions` scan locations are `.github/workflows` and the root `action.yml`; two independent manifests can still be bumped differently.
- (b) Generator plus regenerate-and-commit job: needs a write-capable token on Dependabot branches, runs head-branch code with it under `pull_request_target`, and a token-authored push would need a stored credential to start CI.
- Running the harness workflows at this repository root: not viable (no root .NET project; whole-repository Python and Pester suites unsharded).
- A separate path-filtered self-test workflow as the only caller: a path-filtered workflow cannot gate merges, so a broken bump could merge on a green `CI Required Gate`.
- Legacy on every full run: extra Windows jobs on every run; legacy on schedule only: a broken setup-msbuild bump could merge before the weekly run.

## Recommendation

1. Select candidate (a). Delete the four committed copies `extensions/drm-copilot/resources/ci-workflows/workflows/harness-dotnet.yml`, `extensions/drm-copilot/resources/ci-workflows/workflows/harness-powershell.yml`, `extensions/drm-copilot/resources/ci-workflows/workflows/harness-python.yml`, and `extensions/drm-copilot/resources/ci-workflows/workflows/harness-typescript.yml`; derive them from `.github/workflows/harness-dotnet.yml`, `.github/workflows/harness-powershell.yml`, `.github/workflows/harness-python.yml`, and `.github/workflows/harness-typescript.yml` through a TypeScript sync step that `compile`, `build`, and `vscode:prepublish` run, and through `packages/mcp-server/prepack.cjs` for the npm package; point tests at the sources; verify the packaged VSIX bytes in CI. Keep `Set-CiRequiredChecks.ps1` committed.
2. Add `working_directory` to the four harness workflows and `artifact_name` to `harness-dotnet.yml` and `harness-powershell.yml`, all with defaults that keep destination behavior unchanged, and fix the copy-mode relative-path exclusion in `harness-powershell.yml`.
3. Add fixtures under `tests/fixtures/harness-ci/` and a gated `harness-self-test` job in `ci.yml` that calls `_harness-self-test.yml`, which selects stems by diff and runs modern and legacy .NET, Python, TypeScript, and PowerShell reference and copy modes against the fixtures, then verifies their artifacts. Legacy cadence: path-selected pull requests plus a weekly scheduled run.
4. Refresh the execution-environment brief, the CI Required Gate skippable set and its tests, and `.github/workflows/README.md` in the same change.

### Files the implementation creates, edits, or deletes

Delete:

- `extensions/drm-copilot/resources/ci-workflows/workflows/harness-dotnet.yml`
- `extensions/drm-copilot/resources/ci-workflows/workflows/harness-powershell.yml`
- `extensions/drm-copilot/resources/ci-workflows/workflows/harness-python.yml`
- `extensions/drm-copilot/resources/ci-workflows/workflows/harness-typescript.yml`

Create:

- `extensions/drm-copilot/src/lib/push-down/push-down-ci-bundle-sync.ts`
- `extensions/drm-copilot/src/tools/sync-ci-workflow-bundle.ts`
- `extensions/drm-copilot/test/lib/push-down/ci-bundle-resource.test-helpers.ts`
- `extensions/drm-copilot/test/lib/push-down/push-down-ci-bundle-sync.test.ts`
- `extensions/drm-copilot/test/tools/sync-ci-workflow-bundle.test.ts`
- `.github/workflows/_harness-self-test.yml`
- `.github/workflows/harness-self-test-schedule.yml`
- `scripts/ci/HarnessSelfTest.psm1`
- `scripts/ci/Invoke-HarnessSelfTest.ps1`
- `tests/scripts/ci/HarnessSelfTest.Tests.ps1`
- `tests/scripts/ci/Invoke-HarnessSelfTest.Tests.ps1`
- `tests/fixtures/harness-ci/dotnet-modern/HarnessFixture.sln`
- `tests/fixtures/harness-ci/dotnet-modern/Directory.Build.props`
- `tests/fixtures/harness-ci/dotnet-modern/src/HarnessFixture/HarnessFixture.csproj`
- `tests/fixtures/harness-ci/dotnet-modern/src/HarnessFixture/Greeting.cs`
- `tests/fixtures/harness-ci/dotnet-modern/tests/HarnessFixture.Tests/HarnessFixture.Tests.csproj`
- `tests/fixtures/harness-ci/dotnet-modern/tests/HarnessFixture.Tests/GreetingTests.cs`
- `tests/fixtures/harness-ci/dotnet-legacy/HarnessFixture.sln`
- `tests/fixtures/harness-ci/dotnet-legacy/Directory.Build.props`
- `tests/fixtures/harness-ci/dotnet-legacy/src/HarnessFixture/HarnessFixture.csproj`
- `tests/fixtures/harness-ci/dotnet-legacy/src/HarnessFixture/Greeting.cs`
- `tests/fixtures/harness-ci/dotnet-legacy/tests/HarnessFixture.Tests/HarnessFixture.Tests.csproj`
- `tests/fixtures/harness-ci/dotnet-legacy/tests/HarnessFixture.Tests/GreetingTests.cs`
- `tests/fixtures/harness-ci/python/pyproject.toml`
- `tests/fixtures/harness-ci/python/poetry.lock`
- `tests/fixtures/harness-ci/python/tests/check_greeting.py`
- `tests/fixtures/harness-ci/typescript/package.json`
- `tests/fixtures/harness-ci/typescript/package-lock.json`
- `tests/fixtures/harness-ci/powershell/scripts/HarnessFixture.psm1`
- `tests/fixtures/harness-ci/powershell/tests/HarnessFixture.Tests.ps1`

Edit:

- `.github/workflows/harness-dotnet.yml`
- `.github/workflows/harness-powershell.yml`
- `.github/workflows/harness-python.yml`
- `.github/workflows/harness-typescript.yml`
- `.github/workflows/ci.yml`
- `.github/workflows/_drm-copilot-extension-tests.yml`
- `.github/workflows/README.md`
- `.gitignore`
- `extensions/drm-copilot/package.json`
- `extensions/drm-copilot/.vscodeignore`
- `extensions/drm-copilot/jest.push-down-coverage.json`
- `extensions/drm-copilot/src/lib/push-down/push-down-ci-workflows.ts`
- `extensions/drm-copilot/test/lib/push-down/push-down-ci-contract.test.ts`
- `extensions/drm-copilot/test/lib/push-down/push-down-harness.ci-workflows.test.ts`
- `extensions/drm-copilot/test/lib/push-down/push-down-integration-needed.test.ts`
- `extensions/drm-copilot/test/lib/push-down-integration/integration-test-helpers.ts`
- `extensions/drm-copilot/test/lib/push-down-integration/integration-end-to-end.test.ts`
- `extensions/drm-copilot/test/lib/push-down-integration/workflow-yaml-reader-templates.test.ts`
- `extensions/drm-copilot/test/packaging/mcp-server-prepack.test.ts`
- `extensions/drm-copilot/CHANGELOG.md`
- `packages/mcp-server/prepack.cjs`
- `scripts/ci/CiRequiredGate.psm1`
- `tests/scripts/workflows/CiRequiredGateWorkflow.Tests.ps1`
- `tests/scripts/ci/CiRequiredGate.Tests.ps1`
- `tests/scripts/ci/Invoke-CiRequiredGate.Tests.ps1`
- `.agents/skills/execution-environment/SKILL.md` (source; then regenerate)
- `.claude/skills/execution-environment/SKILL.md` (generated by `scripts/harness-generation/Invoke-HarnessGeneration.ps1`)
- `extensions/drm-copilot/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md` (generated)
- `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md` (generated)
- `tests/scripts/dev_tools/test_execution_environment_brief_contracts.py` and `tests/scripts/dev_tools/test_host_environment_contracts.py` only if their pinned brief text changes (test edits, no new Python file)

`extensions/drm-copilot/test/lib/push-down-integration/integration-validate-artifacts.test.ts` needs no edit: it reads through `bundledResource` in `integration-test-helpers.ts`, which is edited.
