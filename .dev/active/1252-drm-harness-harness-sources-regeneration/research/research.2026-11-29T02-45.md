# Research: drm-harness-harness-sources-regeneration (Issue #1252)

- Epic: #1249 (`drm-harness-rename`), wave 2, surface `harness`
- Branch: `feature/drm-harness-harness-sources-regeneration-1252`
- Mode: preparation research (read-only; no source changed)
- Evidence basis: Read and Grep over the worktree tree at planning time, when the extension folder is still `extensions/drm-copilot`. Facts that need `git show`, `git ls-files`, or `gh` are marked "orchestrator to confirm".
- Count convention: every count below is a ripgrep matching-line count (`rg --count` semantics), not a per-token occurrence count. Counts are informational sizing only; none is proposed as an acceptance number (see `## Numeric Derivation Evidence`).

## 1. Generator: Output and Bundle Location

### How outputs and bundle copies are located

- `scripts/harness-generation/Invoke-HarnessGeneration.ps1` (`Invoke-HarnessGenerationEntry`) builds a context with `New-HarnessGenerationContext` and calls `Invoke-HarnessGeneration` in `scripts/harness-generation/HarnessGeneration.psm1`. Surfaces run in the order from `Get-HarnessSurfaceOrder`: `instructions`, `mcp`, `skills`, `rules`, `agents`.
- Target selection comes from `config/harness-parity-matrix.json` through `Import-HarnessGenerationMatrix` and `Get-HarnessMatrixSelection` (filters `ecosystem`, `kind`, `disposition`, `owner_child`). The matrix gives the primary targets (`target_paths`, `generated_from`). It does not give the bundle root.
- The bundle root is hard-coded. `Get-HarnessBundlePath` in `HarnessGeneration.psm1` sets `$resources = 'extensions/drm-copilot/resources'` and maps `.mcp.json` to `claude-dir-customizations/.mcp.json`, `.claude/*` to `claude-customizations/`, `.agents/*`, `.codex/*`, and `AGENTS.md` to `codex-and-agents-customizations/`, and `.github/*` to `customizations/`. Every surface module calls it: `HarnessMcpConfig.psm1` (`Get-HarnessMcpFileMap`), `HarnessSkillMirror.psm1` (`Get-HarnessSkillMirrorFileMap`), `HarnessRuleGeneration.psm1`, and `HarnessAgentGeneration.psm1`.
- The check-only instructions surface hard-codes a second copy of the root. `Get-HarnessInstructionPathSet` in `HarnessInstructions.psm1` sets `BundleAgents = 'extensions/drm-copilot/resources/codex-and-agents-customizations/AGENTS.md'`. That surface writes nothing. The bundle `AGENTS.md` is hand-maintained, and only a `BUNDLE-DRIFT` finding enforces it.

### Every hard-coded `drm-copilot` reference in `scripts/harness-generation/**`

| File | Symbol / field | Literal |
| --- | --- | --- |
| `HarnessGeneration.psm1` | `Get-HarnessBundlePath` (`.SYNOPSIS` and `$resources`) | `extensions/drm-copilot/resources` (2 lines) |
| `HarnessInstructions.psm1` | `Get-HarnessInstructionPathSet` `BundleAgents` | `extensions/drm-copilot/resources/codex-and-agents-customizations/AGENTS.md` |
| `sources/mcp-servers.json` | `servers[0].name`, `servers[0].package` | `drm-copilot`, `@danmoisan/drm-copilot-mcp` |
| `sources/agents/*.json` (16 files) | Claude `frontmatter` `tools` values | `mcp__drm-copilot__*` |
| `sources/agents/*.md` (16 files) | section bodies | `mcp__drm-copilot__*`, `extensions/drm-copilot/...`, `drm-copilot` prose |
| `sources/rules/{orchestrator-state,parallel-orchestration,plan-acceptance-gates}.{json,md}`, `sources/rules/powershell.md` | bodies and substitutions | same token forms |
| `sources/skills/{commit-message,csharp-change-budget-router,epic-plan,execute-hard-lock,feature-promotion-lifecycle,powershell-change-budget-router,python-change-budget-router}.substitutions.json` | `find` / `replace` | `drm-copilot`, `mcp__drm-copilot__*`, `drmCopilotExtension.*` |

One Grep pass over the folder found 115 matching lines in 49 files: 3 lines in the 2 modules and 112 lines in 47 source files. The mapping table rewrites every module literal, so the tool run alone repoints the generator at `extensions/drm-harness/resources`. No generator code change is needed.

Substitution invariant: `Invoke-HarnessSkillSubstitution` requires each `find` to occur exactly once in its source file. The tool rewrites the `.agents/skills/<name>/` source and its `<name>.substitutions.json` with the same length-preserving mapping, so each `find` still occurs exactly once. The `execute-hard-lock` substitution `replace` carries `drmCopilotExtension.resolveExecuteHardLockPrompt`, which maps to `drmHarnessExtension.*`. That matches the extension child's command-id rename.

### A second generator outside this surface

`scripts/dev_tools/generate_codex_agent_variants.py` (python surface) hard-codes `BUNDLE_ROOT = REPO_ROOT / "extensions" / "drm-copilot" / "resources" / "codex-and-agents-customizations"`. It writes the `.codex/agents/*-c<N>.toml` variants, their bundle copies, and the Codex `pack-manifests/*.json`. It has `--check` and a write mode (no flag). The python child (wave 1) renames this literal. The harness child must run the script in write mode after its tool run, because the base Codex agents it reads change. Running an existing Python script adds no new Python.

### How `-Check` reports drift

`Invoke-HarnessGeneration -Check` renders every surface and writes nothing. `Compare-HarnessFileMap` returns `DRIFT` (content differs, CRLF, byte order mark, reparse point), `MISSING`, and `EXTRA` (an unmapped file in a managed folder; only the skill mirror declares managed folders). The instructions surface adds `CONVERTER-HEADING`, `GENERATED-NOTE`, `EMBEDDED-RULE`, `MISSING-SKILL`, `CLAUDE-IMPORT`, `DUPLICATE-SECTION`, `BUNDLE-DRIFT`, `COVERAGE-THRESHOLD`, and `MISSING`. `Format-HarnessDriftReport` prints one `<KIND> <path> (<detail>)` line per finding and a summary line, either `harness-generation: no drift` or `harness-generation: <n> finding(s)`. The entry script exits 0 when there are no findings, 1 on findings or a malformed source, and 2 on rejected arguments.

### Generator tests

| Test | Pins `extensions/drm-copilot`? |
| --- | --- |
| `tests/scripts/harness-generation/HarnessGeneration.Tests.ps1` (`Get-HarnessBundlePath` case table) | yes, 6 lines |
| `tests/scripts/harness-generation/HarnessInstructions.Tests.ps1` (`$script:BundlePath`, `BUNDLE-DRIFT` cases) | yes, 3 lines |
| `tests/scripts/harness-generation/HarnessMcpConfig.Tests.ps1` (file-map keys) | yes, 4 lines |
| `tests/scripts/harness-generation/HarnessRuleGeneration.Tests.ps1` | yes, 4 lines |
| `tests/scripts/harness-generation/HarnessAgentGeneration.Tests.ps1` | yes, 2 lines |
| `tests/scripts/harness-generation/HarnessSkillMirror.Tests.ps1` (`$script:BundleAlpha`) | yes, 1 line |
| `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1` | no; it reads the working tree through `Get-HarnessRepositoryDrift`, so it passes only when the tree is regenerated |
| `tests/scripts/harness-generation/Invoke-HarnessGeneration.Tests.ps1` | no match |

The tool rewrites every pinned literal in these tests, because they mirror `scripts/harness-generation/**` and fall in this surface.

## 2. Generated, Shared, and Native Classification

Matrix dispositions in `config/harness-parity-matrix.json` (659 `features[]` entries): `native` 296, `generated` 241, `shared` 76, `dropped` 46. These are counts of entries (features such as hook registrations, permissions, and skills), not files. Files are classified as follows.

| Class | Harness-surface files with an old token | Lines | How it changes |
| --- | --- | --- | --- |
| Generated, Claude agents (`.claude/agents/<16 sourced names>.md`) | 16 | 65 | `sources/agents/*` plus generator |
| Generated, rules (`.claude/rules/{orchestrator-state,parallel-orchestration,plan-acceptance-gates,powershell}.md`, `.github/instructions/powershell-code-change.instructions.md`, `.agents/skills/powershell/SKILL.md`, and probably `.agents/skills/orchestrator-state/SKILL.md`) | 6 to 7 | about 41 | `sources/rules/*` plus generator |
| Generated, Claude skill mirrors (epic-plan, execute-hard-lock, execution-environment, feature-promotion-lifecycle, policy-audit-template-usage, pr-base-branch-merge-base, remediation-handoff-atomic-planner, test-execution-policy) | 8 | 43 | `.agents/skills/<name>/` source and substitutions, plus generator |
| Generated, MCP (`.mcp.json`; the `[mcp_servers.*]` region of `.codex/config.toml`) | 2 | 2 + 18 | `sources/mcp-servers.json` plus generator |
| Generated, Codex agents (`.codex/agents/*.toml`; base agents by `harness-generation/agents`, variants by `generate_codex_agent_variants.py`) | 54 (single-ecosystem bases such as `powershell-atomic-executor.toml` are hand-edited) | 192 | sources plus both generators |
| Generated, bundle copies of all the above under `extensions/<ext>/resources/` | subset of 334 | subset of 969 | generator |
| Native, `.agents/skills/*` sources and `.agents/README.md` (including `repo-automation-adapter` and its `agents/openai.yaml`) | about 19 | about 74 | tool |
| Native, `.claude/settings.json` | 1 | 14 | tool |
| Native, `.claude/hooks/*` | 40 | 47 | tool |
| Native, `.claude/lib/**` | 113 | 256 | tool |
| Native, `.claude/agents/{parallel-orchestrator,parallel-planner}.md` | 2 | 7 | tool |
| Native, `.claude/skills/{atomic-plan-contract,cleanup-merged-worktrees,epic-orchestrate,orchestrate,parallel-orchestrate,parallel-plan,powershell-qa-gate,show-my-agent-tree}` | 8 | 28 | tool |
| Native, `.codex/hooks/*` | 22 | 42 | tool |
| Native, `.github/agents/*.agent.md` | 13 | 71 | tool |
| Native, `.github/codex/*.sh` | 2 | 4 | tool |
| Native, `AGENTS.md` and its bundle copy (check-only `instructions` surface) | 2 | 4 | tool (both copies) |
| Native, `scripts/harness-generation/**` | 49 | 115 | tool |
| Native, `config/harness-parity-matrix.json` | 1 | 13 | tool |
| Native, non-generated bundle content: `resources/lib/**`, `resources/config/**`, `resources/templates/**`, `resources/ci-workflows/**`, pack manifests, and bundle copies of native files | remainder of 334 | remainder of 969 | tool |

`CLAUDE.md` has no old token. In `.claude/` as a whole, Grep found 488 lines in 192 files. In `.codex/` it found 252 lines in 77 files, and in `.agents/` 78 lines in 21 files.

### Token forms in this surface that the epic mapping table does not cover

- `DRM_COPILOT`: placeholders `__DRM_COPILOT_CI_JOBS__`, `__DRM_COPILOT_CI_GATE_NEEDS__`, `__DRM_COPILOT_CI_USES__`, and `__DRM_COPILOT_CI_WITH__` in `extensions/drm-copilot/resources/ci-workflows/caller/**`, which the extension's push-down code substitutes. They are not in the mapping table and are internal template placeholders. Leave them unmapped, consistently across the extension, push-down, and harness surfaces.
- `drmoisan/drm-copilot` as plain text, not a URL: `gh api repos/drmoisan/drm-copilot/rulesets/15241672` in all four `execution-environment` copies. The mapping rewrites it unless the tool's exclusion covers the `drmoisan/drm-copilot` substring in every form, not only `https://` URLs. Orchestrator to confirm in the tool child's spec.
- `https://drm-copilot.dev/schemas/...` schema identifiers: the matrix `$schema`, `scripts/harness/HarnessParityMatrix.psm1` `SchemaId`, and the `const` plus `$id` in `config/harness-parity-matrix.schema.json`. See the coupling list in section 5.
- `urn:drm-copilot:docs:1.0.0:*` and `urn:drm-copilot:discovery:2.0.0:*`: persisted data-format identifiers in `.claude/lib/docs/**`, `.claude/lib/discovery-validation/**`, `.claude/lib/docs/schemas/v1/*.schema.json`, and outside the surface in `schemas/docs/v1/**`, `examples/**`, `tests/discovery_runtime/**`, and destination `docs/documentation-estate/docs-profile.json` files. The mapping covers them (they contain `drm-copilot`). Renaming them is a data-format change, not a product rename. See Recommendation R1.
- User-state and machine paths: `drm-copilot/test-execution` (the machine test-suite lock directory in `.claude/hooks/test-execution-lock.ps1`, its `.codex/hooks/` twin, and the `test-execution-policy` skill text) and `@('drm-copilot', 'discovery')` (`$script:AuthorityRootSegments` in `.claude/lib/discovery-validation/DiscoveryAuthority.psm1`, shared with `packages/discovery-runtime/.../activation_filesystem.py` and `extensions/drm-copilot/src/discovery-authority-paths.ts`). The mapping covers them. Renaming either changes where existing machine state lives. See R2.
- Compatibility alias data: `$script:DiscoveryServerAliases = @('drm-copilot', 'drmCopilotExtension', 'drm_copilot')` in `.claude/lib/discovery-validation/DiscoveryToolRouting.psm1`. The mapping turns all three into new names. Whether old aliases must remain depends on the P4 decision.
- A host-specific absolute path in `.claude/settings.json` `permissions.additionalDirectories` names the local repository folder. The mapping rewrites its folder segment before the owner renames the local folder under D3. It is a pre-existing host-path entry; the runbook child should be told about it.
- Length property, verified: every mapping pair has the same length (`copilot` and `harness` are both 7 characters), so the sweep changes no line count and no byte length.

## 3. MCP Configuration

| File | Server key | Command / args | Generated? | Bundle copy |
| --- | --- | --- | --- | --- |
| `.mcp.json` | `drm-copilot` | `npx`, `["-y", "@danmoisan/drm-copilot-mcp"]` | yes, whole file (`Format-HarnessClaudeMcpJson`) | `resources/claude-dir-customizations/.mcp.json` (generated) |
| `.codex/config.toml` | `[mcp_servers.drm-copilot]` plus 16 `[mcp_servers.drm-copilot.tools.<tool>]` tables | `npx`, `["-y", "@danmoisan/drm-copilot-mcp@2.0.1"]`, `required = true`, `enabled_tools`, `default_tools_approval_mode` | only the `[mcp_servers.*]` region (`Merge-HarnessCodexMcpRegion`); the rest is native | `resources/codex-and-agents-customizations/.codex/config.toml` (region generated, rest native) |
| `scripts/harness-generation/sources/mcp-servers.json` | `name: drm-copilot`, `package: @danmoisan/drm-copilot-mcp` | `codex.version_source = packages/mcp-server/package.json` | source | none |
| `config/harness-parity-matrix.json` | entries `claude:mcp-server:drm-copilot` and `codex:mcp-server:drm-copilot` (`name`, `source_pointer`, `parity_group: mcp:drm-copilot`) | n/a | native data | none |

- `Get-HarnessMcpFileMap` requires exactly one source server whose `name` equals each selected matrix entry's `name`. The tool must therefore rename the matrix entries and `mcp-servers.json` in the same run. It does, because both are in this surface.
- The Codex pin version is read from `packages/mcp-server/package.json` (extension surface) when the generator runs. Whatever version the extension child sets becomes the pin.
- Before `@danmoisan/drm-harness-mcp` is published (P5, after merge), `npx -y @danmoisan/drm-harness-mcp` cannot resolve, and Codex `required = true` fails startup on the renamed branch. This is expected and belongs in the runbook. No harness acceptance criterion may depend on starting the server.
- `.codex/config.toml` holds no hook matcher with the old name. Its PreToolUse matcher is the generic `^(...|mcp__.*|...)$`.

## 4. MCP Tool-Name Matchers, Permissions, and Tool Lists

| Matcher location | Literal / regex | Existing test | Test asserts a concrete name | Test needed: `mcp__drm-harness__` positive and non-matching negative |
| --- | --- | --- | --- | --- |
| `.claude/hooks/pretooluse-dispatch.json` group (`enforce-test-execution-policy`) and its bundle copy | regex `Bash\|mcp__drm-copilot__run_poshqc_test\|mcp__drm-copilot__run_poshqc_suite` | `tests/scripts/claude-hooks/test-execution-policy.Registration.Tests.ps1` | no; it compares the matcher string exactly | yes: evaluate the registry matcher with `Test-HookDispatchMatcher` against `mcp__drm-harness__run_poshqc_test` and `_suite` (match) and against `mcp__drm-harness__run_poshqc_analyze` and `mcp__drm-copilot__run_poshqc_test` (no match) |
| `.codex/hooks/pretooluse-dispatch.json` group and its bundle copy | `^(Bash\|mcp__drm-copilot__run_poshqc_test\|mcp__drm-copilot__run_poshqc_suite)$` | same Registration test; `tests/scripts/codex-hooks/hook-dispatch.Tests.ps1` (generic `mcp__.*` only) | no | yes, the same cases through `Test-CodexHookDispatchMatcher` |
| `.claude/hooks/enforce-test-execution-policy.ps1` `$script:TestExecutionMcpToolName` (exact list; other `mcp__*` names pass) | `'mcp__drm-copilot__run_poshqc_test', 'mcp__drm-copilot__run_poshqc_suite'` | `tests/scripts/claude-hooks/enforce-test-execution-policy.Tests.ps1` | yes (deny under busy lock; `_analyze` allowed) | the tool renames the existing cases; add one negative case per the P4 outcome (old-prefix name under a busy lock) |
| `.codex/hooks/enforce-test-execution-policy.ps1` (twin) | same list | `tests/scripts/codex-hooks/enforce-test-execution-policy.Tests.ps1` | yes | same as the Claude twin |
| `.claude/hooks/validate-executor-output.ps1` command-evidence regex | `(?i)(...\|mcp__drm-copilot__)` | none found with a concrete MCP name | no | yes: output naming `mcp__drm-harness__run_poshqc_format` counts as command evidence; output naming only `mcp__other__x` does not |
| `.claude/lib/discovery-validation/DiscoveryToolRouting.psm1` `$script:DiscoveryServerAliases` used by `Resolve-DiscoveryToolName` (`mcp-discovery` vs `mcp-other`) | set `drm-copilot`, `drmCopilotExtension`, `drm_copilot` | `tests/scripts/claude-lib/discovery-validation/DiscoveryToolRouting.Tests.ps1`, `tests/scripts/claude-hooks/enforce-discovery-artifact-gate.Tests.ps1`, `tests/scripts/copilot-hooks/discovery-pre-tool.Tests.ps1` | yes | yes: `mcp__drm-harness__read_discovery_source` is `mcp-discovery`; `mcp__other__read_discovery_source` is `mcp-other`; old-prefix result per P4 |
| `.claude/lib/discovery-validation/DiscoveryCapability.psm1` `$script:ControlledToolNames` | `mcp__drm-copilot__run_discovery_repo_inventory` | `tests/scripts/claude-lib/discovery-validation/DiscoveryCapability.Tests.ps1` | yes | the tool renames the existing cases; no new case |
| `.codex/hooks/enforce-epic-child-worktree-binding.ps1` | `-notlike 'mcp__drm-copilot__*'` (deny other servers) | `tests/scripts/codex-hooks/epic-child-worktree-launcher.Tests.ps1` | yes (positive) | yes: a negative case with `mcp__other__validate_orchestration_artifacts` denied |
| `.codex/hooks/enforce-epic-wave-barrier.ps1` | `-like` / `-notlike 'mcp__drm-copilot__*'` | `tests/scripts/codex-hooks/enforce-epic-wave-barrier.Coverage.Tests.ps1` | yes | yes: add a foreign-server negative if absent |
| `.codex/hooks/enforce-epic-planning-only.ps1` alias regex and semantic ids | `^mcp__(?:drm-copilot\|drm_copilot)__<op>$`; `drm-copilot.validate_orchestration_artifacts` and three more | `tests/scripts/codex-hooks/codex-planning-only-registry.Tests.ps1`, `tests/scripts/codex-hooks/epic-execution-gates.Tests.ps1` | yes | yes, and see coupling C4 (the hook reads `config/orchestration-handoff-registry.json`) |
| `.claude/hooks/enforce-owner-directive-pass-down.ps1` registry matcher | generic `mcp__.*` | `tests/scripts/claude-hooks/enforce-owner-directive-pass-down.Tests.ps1` (uses `mcp__drm-copilot__run_poshqc_format`) | yes | no new case (generic matcher); the tool renames the fixture |
| PreToolUse generic groups (`.claude/settings.json`, both registries) | `...\|mcp__.*` | `tests/scripts/claude-lib/hook-dispatch/HookDispatch.Tests.ps1`, `tests/scripts/claude-runtime/claude-settings.Tests.ps1`, both ParityCorpus files | yes | no new case |
| `.claude/settings.json` `permissions.allow` | 13 exact `mcp__drm-copilot__*` entries | `tests/scripts/claude-runtime/claude-settings.Tests.ps1` | yes (`Should -Match` on file text) | yes: assert that every `mcp__*` allow entry starts with `mcp__drm-harness__` and none starts with `mcp__drm-copilot__` |
| Claude agent `tools:` lists: 16 generated (`sources/agents/*.json`) plus `parallel-orchestrator.md` and `parallel-planner.md` (native); 60 lines in 18 files | `mcp__drm-copilot__*` | `tests/scripts/claude-runtime/legacy-discovery-agent-roles.Tests.ps1` (regex `^mcp__drm-copilot__[a-z_]+$`), `claude-architecture-doc.Tests.ps1`, `docs-authoring-roles.*.Tests.ps1` | yes | yes: one sweep over `.claude/agents/*.md` and `.codex/agents/*.toml` `tools` entries asserting that every `mcp__*` entry uses `mcp__drm-harness__` |
| Codex agent tool lists (`.codex/agents/*.toml`) | `"mcp__drm-copilot__*"` | covered indirectly by the generator checks | no | covered by the sweep above |
| `.github/agents/*.agent.md` | command ids `drmCopilotExtension.*`, not MCP names | none for names | n/a | no |
| Message text only: `enforce-pr-author-skill-helpers.ps1`, `enforce-promotion-mcp-only.ps1` (both runtimes) | `mcp__drm-copilot__collect_pr_context`, promotion tools | `tests/scripts/claude-hooks/enforce-promotion-mcp-only.Tests.ps1` | yes | no; the tool renames message and test together |

No model-routing gate file (`enforce-model-routing-receipt*.ps1`) compares a tool name with an `mcp__` literal. Their only token is a "Mirrored byte-identically under extensions/drm-copilot/..." comment.

### Transition decision dependency (P4)

Only the server key in a client's MCP configuration produces the `mcp__<key>__` prefix. A destination that keeps a `drm-copilot` key while receiving renamed hooks produces `mcp__drm-copilot__*` calls. Those calls would then miss the test-execution lock deny (fail open) and be classified `mcp-other` by discovery routing. Recommended handling: new-name-only matchers in this surface, provided the push-down child converts or reports destination `.mcp.json` keys. Each enforcement test above then carries an old-prefix negative case that documents the behavior. If the extension child's spec instead records a dual-key transition, the literal lists in `enforce-test-execution-policy.ps1` (both runtimes) and `DiscoveryServerAliases` must keep the old forms, as compatibility data on the tool's exclusion list. Orchestrator to confirm the recorded P4 decision before planning freezes.

## 5. Tests Outside This Surface, and Cross-Surface Couplings

Per the epic rule, "a test path belongs to the surface of the production path it mirrors". The couplings below break that rule in practice: when the harness tool run lands in wave 2, a test or contract fails while the partner path is still waiting for another child (wave 1 or wave 3).

| ID | Coupled paths | Contract | Owning surfaces today | Failure if split |
| --- | --- | --- | --- | --- |
| C1 | `.claude/lib/docs/schemas/v1/*.schema.json` and `schemas/docs/v1/*.schema.json` | byte-identical pairs (`tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1`, "keeps the runtime schema file set equal to schemas/docs/v1") | harness and residual | fails from wave 2 until wave 3 |
| C2 | `config/harness-parity-matrix.json` `$schema`, `config/harness-parity-matrix.schema.json` `const`/`$id`, `scripts/harness/HarnessParityMatrix.psm1` `SchemaId`, `tests/scripts/harness/HarnessParityMatrix.Tests.ps1` | `$schema` must equal the `const` | harness (matrix) and residual (schema, `scripts/harness/**`, its tests) | matrix validation fails |
| C3 | `extensions/<ext>/resources/config/orchestration-handoff-registry.json` and `.schema.json`, and `config/orchestration-handoff-registry.json` and `.schema.json` | bundle parity; `$id`/`const` `https://drm-copilot.dev/schemas/orchestration-handoff/2.0.0/...` | harness (bundle) and residual (config) | parity test fails |
| C4 | `config/orchestration-handoff-registry.json` keys `drm-copilot.<op>` and `transport_aliases`; `.codex/hooks/enforce-epic-planning-only.ps1` alias regex; `scripts/dev_tools/orchestration_handoff_contract_support.py` `SERVER_ALIASES` and `f"drm-copilot.{operation}"` | identifier contract | residual, harness, python | the planning-only hook throws `EPIC_PLANNING_ONLY_BLOCKED` on every registry alias; the python validator rejects the registry |
| C5 | `.claude/lib/discovery-validation/DiscoveryAuthority.psm1` `AuthorityRootSegments`; `packages/discovery-runtime/.../activation_filesystem.py`; `extensions/drm-copilot/src/discovery-authority-paths.ts` | shared user-state root `drm-copilot/discovery` | harness, python, extension | authority records written by one runtime are not found by another |
| C6 | `urn:drm-copilot:discovery:2.0.0:*` in `.claude/lib/discovery-validation/*`, `tests/discovery_runtime/*`, `examples/discovery/v2/*`, the Python runtime | schema identifiers | harness, python, residual | validation mismatch across runtimes during the gap; persisted destination artifacts rejected afterwards |
| C7 | `urn:drm-copilot:docs:1.0.0:*` in `.claude/lib/docs/*` and schemas, `schemas/docs/v1`, `examples/docs/v1`, destination `docs-profile.json` | schema identifiers | harness and residual | docs validation, and therefore the docs-estate hook legs that need a "structurally valid" profile, fail for existing destinations |
| C8 | `tests/scripts/claude-runtime/claude-architecture-doc.Tests.ps1` asserting the same `mcp__...` names in `.claude/rules/powershell.md`, `.claude/agents/atomic-executor.md`, and `.dev/engineering/claude-code-architecture.md` | wording | harness (test and two files) and residual (`.dev/engineering`) | fails from wave 2 until wave 3 |
| C9 | `tests/scripts/copilot-hooks/discovery-pre-tool.Tests.ps1` (mirrors `.github/hooks/`, residual) using `mcp__drm-copilot__*` against harness `DiscoveryToolRouting` | behavior | residual test, harness production | old-name fixtures become `mcp-other`; decisions change; the test fails in wave 2 |
| C10 | `resources/ci-workflows/**` (destination paths `.github/drm-copilot/`, `drm-copilot-ci.yml`, ruleset name `drm-copilot CI Required Gate`), `.github/workflows/harness-*.yml` (bundle source), extension push-down TypeScript tests (`push-down-ci-*.test.ts`) | destination conversion and bundle parity | harness (`resources/**`), residual (workflows), push-down | destination path renames happen without the push-down conversion; push-down tests fail |
| C11 | `tests/scripts/dev_tools/*.py` (python surface) asserting harness text or `extensions/drm-copilot/resources` paths, for example `test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py`, `test_completion_gate_documentation_contracts.py`, `test_discovery_publication_contracts.py`, `test_parallel_planner_surface_contracts.py`, `test_execution_environment_brief_contracts.py` (106 files with old-name lines) | wording and paths | python (wave 1) | literals renamed in wave 1 while the harness text is still old: failures from wave 1 until wave 2 |
| C12 | `tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py` `PINNED_FROZEN_SURFACE_HASHES` (`.claude/agents/epic-orchestrator.md` generated, `.claude/skills/epic-orchestrate/SKILL.md` native) | raw-byte SHA-256 (`file_sha256` in `parallel_orchestrator_surface_test_support.py`, no normalization) | python file, harness content | fails as soon as the harness tool run changes either file |

Frozen-surface hash regeneration: after the harness tool run and generator run, recompute both digests over the LF working-tree bytes (`Get-FileHash -Algorithm SHA256`, lower-cased; the `* text=auto eol=lf` attribute keeps working-tree bytes LF). Replace the two tuple values. Add a `RE-BASELINED by issue #1252` comment paragraph in the style of the existing ones (stating that only the token rename moved both digests), and run `test_parallel_orchestrator_surface_contracts.py`. This is a hand edit of a test constant, not of swept content. It must happen in the harness child, because only the harness child changes those bytes.

## 6. Execution-Environment Brief (Four Copies)

- `.agents/skills/execution-environment/SKILL.md`: native source (16 old-name lines).
- `.claude/skills/execution-environment/SKILL.md`: generated by `skills` (matrix `generated_from: .agents/skills/execution-environment/SKILL.md`). No `execution-environment.substitutions.json` exists, so it is byte-identical to the source.
- `extensions/<ext>/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md`: generated bundle copy of the `.claude` copy.
- `extensions/<ext>/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md`: native bundle copy, not written by any harness generator. It is held equal by `test_push_down_codex_and_agents_resource_contracts.py`.

The tool rewrites both native copies with one deterministic mapping, and the generator writes both `.claude` copies from the rewritten source. All four stay byte-identical. The brief states facts that other children change: the CI check names `drm-copilot-extension-tests / drm-copilot Extension Tests (<os>)` and `NPM Audit Gate / npm audit (extensions/drm-copilot)`, the ruleset contexts, `extensions/drm-copilot/jest.config.cjs`, `runPoshQcWorkflow` in `extensions/drm-copilot/src/repo-automation-service.ts`, and `.github/drm-copilot/ci-required-checks.json`. The token rename keeps them consistent with the extension child's renames. The ruleset contexts are GitHub state: orchestrator to confirm with a read-only `gh api` whether the renamed required-context text matches the ruleset after the extension child renames the job. The `drmoisan/drm-copilot` repository text must stay (exclusion).

## 7. Exclusions for This Surface

- `.claude/worktrees/`: gitignored (`.gitignore` `.claude/worktrees`) and holds full untracked checkouts. The tool must enumerate tracked files only (`git ls-files`) or exclude this prefix explicitly. A filesystem walk of `.claude/` would rewrite other agents' worktrees.
- `.claude/state/` and `.codex/state/`: gitignored (`.gitignore` `.claude/state/`, `.codex/state/`). Exclude.
- `.claude/agent-memory/`: gitignored (`.gitignore` `.claude/agent-memory`), and a fresh worktree contains no file there. Orchestrator to confirm with `git ls-files .claude/agent-memory` that nothing is force-tracked. Exclude in either case, because memory text is a record.
- P2 records: `.dev/epics/drm-harness-rename/` and this epic's eight `.dev/active/` folders. They are not in this surface, but the tool must reject them regardless of `-Surface`.
- Identifier and compatibility data per R1 and R2, if adopted: `urn:drm-copilot:`, the `drm-copilot/test-execution` and `drm-copilot`/`discovery` user-state segments, `drmoisan/drm-copilot`, and P4-dependent alias literals.
- `.gitignore` (residual) holds negations `!extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/**` and `.codex/**`. No pattern in the repository `.gitignore` ignores those folders, so the risk is limited to a global gitignore. Note it to the residual and extension children.

## 8. Guard Marker

The tool-and-guard entry states "a surface is enforced when its own marker file exists (one file per surface)" and leaves the location unspecified. Recommendation, consistent with P3: the tool child fixes one marker folder that the tool's surface table assigns per file, for example `config/rename-guard/enforced/harness.marker`. This child adds only `harness.marker`. The marker path must be claimed by the harness surface in the surface table, so that a residual-owned `config/` prefix does not make the marker a two-surface collision. Orchestrator to confirm the actual path from the tool child's spec before planning freezes.

## 9. File Size

The mapping is length-preserving, so no swept file changes its line count. The only growth comes from new tests. Put the new matcher-coverage cases in a new file, `tests/scripts/claude-hooks/mcp-tool-name-matchers.Tests.ps1`, instead of extending `enforce-test-execution-policy.Tests.ps1` or the Registration test, which keeps every existing file at its current size. No harness production file needs new logic unless P4 requires dual-name lists (a one-line change per list).

## 10. Batch Budget

The preparation and large routes exempt the cap when the item worktree's `artifacts/orchestration/orchestrator-state.json` selects them (`Test-BatchBudgetLargePathRoute`). Tool, generator, and `generate_codex_agent_variants.py` writes run through Bash, so the `Write|Edit` dispatcher group never sees them. Hand edits through Edit or Write (new test file, hash constants, any P4 alias line) are counted, but tests never count. An isolated subagent worktree has no checkpoint (`artifacts/` is gitignored), so direct mode and the three-file cap apply there. The executor must run in the item worktree that holds the checkpoint.

## Candidate Approaches

1. Selected: tool over the whole surface, then the generators, then `-Check`. Run the rename tool with `-Surface harness` in apply mode over every tracked surface path, generated targets included. Then run `Invoke-HarnessGeneration.ps1 -Surface all` (write), run `generate_codex_agent_variants.py` (write), and prove the result with `Invoke-HarnessGeneration.ps1 -Check` plus `--check`. The generators overwrite every generated target, so the final bytes of generated files come from sources. The tool needs no knowledge of the matrix, and the RepoGate test proves "generated equals rendering of source". This matches the epic NFR "change only through sources and the generator": no generated file is edited by hand, and any tool write to a generated file is either equal to the render (the mapping commutes with copy and substitution) or replaced by it.
2. Rejected: tool over sources and native files only, generated targets excluded. This requires the tool to read the parity matrix or receive a large exclusion list, which couples the tool child to matrix internals. It gives the same final bytes and adds a failure mode: a missed generated target is reported as drift but never fixed.

## Behavior Semantics

- Success: `Invoke-HarnessGeneration.ps1 -Check` prints `harness-generation: no drift` and exits 0. `generate_codex_agent_variants.py --check` exits 0. The tool's dry run for `-Surface harness` reports zero changes. The guard passes with the harness marker present. Every matcher test in section 4 passes. The bundle parity contract tests pass.
- Failure: any `DRIFT`, `MISSING`, or `EXTRA` finding; any old token outside the exclusions; any coupling test in section 5 failing at this child's final QA.
- Order: tool apply, then generator write (`all`), then Codex variant write, then `-Check` (both), then the test edits and the hash re-baseline, then the marker, then the guard.

## Requirements Mapping

| Issue AC | Design |
| --- | --- |
| `-Check` reports no drift | the generator task plus the RepoGate test |
| No old token outside exclusions; marker exists; guard passes | the tool dry run reports zero, the marker is added, the guard runs over the surface |
| Each MCP-matching hook has a positive and a non-matching test | section 4 table; new `mcp-tool-name-matchers.Tests.ps1`; Linux hook suites pending integration CI |
| `settings.json` permissions and every agent `tools:` list use new names | the tool plus the sweep assertion in the new test file |
| Bundle copies byte-identical where required | `Get-HarnessBundlePath` outputs, the `BUNDLE-DRIFT` check, and the `test_push_down_*_resource_contracts.py` tests |

## Numeric Derivation Evidence

Not applicable: this research proposes no numeric count, enumeration, or population for a `spec.md` acceptance criterion. All counts above are sizing information from single Grep passes, without an independent cross-check, and the plan must not assert them. Acceptance should be phrased as "zero remaining" (tool dry run and guard) and "no drift" (`-Check`), which need no count.

## Testing Implications

- Phase 0 baseline: one Pester gate (`run-test-suite.sh pester`) and one pytest gate (`env -u VIRTUAL_ENV ... run-test-suite.sh pytest`), each run once in parallel, with coverage recorded under `evidence/baseline/`.
- Task checks run the selections `tests/scripts/harness-generation`, `tests/scripts/claude-hooks`, `tests/scripts/codex-hooks`, `tests/scripts/claude-lib/discovery-validation`, `tests/scripts/claude-runtime`, and the pytest files in C11 and C12, through the launcher with `-TestPath`.
- New tests: `tests/scripts/claude-hooks/mcp-tool-name-matchers.Tests.ps1` (registry-matcher evaluation for both runtimes and both bundle copies; `validate-executor-output` evidence regex; `DiscoveryServerAliases` classification; Codex foreign-server negatives; the settings and agent tool-list sweep). The tests use no temporary files: registry JSON is read from the tree, and payloads are in memory.
- Coverage: no new production PowerShell is expected. If P4 adds alias entries, the changed lines are covered by the new negative and positive cases.

## Automation Feasibility

Every step can be automated: the tool run, the generator write, the Codex variant write, both checks, the hash recomputation (`Get-FileHash` in a `sh`-launched PowerShell script under `SCRATCH`), the guard run, and the test gates through the launcher. Live verification of MCP tool names is not possible before merge: the session runs `main`'s harness and the installed `mcp__drm-copilot__*` server, the new package is not yet published (P5), and isolated subagents run `main`'s hooks. The Pester matcher tests in section 4 replace it, and the runbook child covers the post-merge restart.

## Recommendations for the Plan

Preconditions to resolve before the plan freezes (orchestrator-owned; the recommended option is stated for autonomous mode):

- R1 (identifier formats): keep `urn:drm-copilot:` schema identifiers and the `https://drm-copilot.dev/schemas/` `$id` values unchanged as data-format identifiers, through a protected-token entry in the tool's exclusion list. This avoids breaking persisted destination artifacts and resolves C1, C2, C3 (schema part), C6, and C7 without cross-wave failures. Alternative: one child owns every identifier site.
- R2 (machine and user-state paths): keep `drm-copilot/test-execution` and the `drm-copilot`/`discovery` authority root unchanged (protected tokens), or assign the C5 paths to one child together with a migration. Keeping them is the lower-risk option.
- R3 (surface table closure): amend the tool child's surface table so that each coupled set in section 5 (C3, C4, C8, C9, C10, C11 where it asserts harness text, C12) lies in one surface. Proposed assignment: `config/orchestration-handoff-registry.json`, `config/orchestration-handoff.schema.json`, `config/harness-parity-matrix.schema.json`, `scripts/harness/**`, `tests/scripts/harness/**`, `tests/scripts/copilot-hooks/**`, `.dev/engineering/claude-code-architecture.md`, and `tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py` go to harness; `resources/ci-workflows/**` goes to push-down. C4's python leg (`orchestration_handoff_contract_support.py`) goes to harness, or python and harness run in one wave with python aliases accepting both forms. C11 python tests asserting harness wording move to harness, or the python child leaves their literals to the harness run.
- R4 (P4): confirm the extension child's recorded server-key transition decision; it selects new-name-only or dual-name matcher lists (section 4).
- R5 (marker path and the tool's tracked-only enumeration), section 7 and section 8.

Task decomposition (16 canonical tasks, within the 20-task and 250-line limits):

- Phase 0: P0-T1 record static baselines (`Invoke-HarnessGeneration.ps1 -Check`, `generate_codex_agent_variants.py --check`, tool dry run `-Surface harness -DryRun` with its report saved under `evidence/baseline/`); P0-T2 `Phase 0 baseline` Pester gate; P0-T3 `Phase 0 baseline` pytest gate.
- Phase 1 (sweep and regenerate): P1-T1 run the tool in apply mode (`-Surface harness`; one task); P1-T2 run `Invoke-HarnessGeneration.ps1 -Surface all` then `-Check` (one generator task, which also covers bundle copies in `extensions/drm-harness/resources/`); P1-T3 run `generate_codex_agent_variants.py` then `--check`; P1-T4 confirm the tool dry run reports zero remaining for the surface; P1-T5 phase gate.
- Phase 2 (tests and pins): P2-T1 create `mcp-tool-name-matchers.Tests.ps1` (registry matchers, both runtimes and bundles); P2-T2 add the evidence-regex, discovery-alias, and Codex foreign-server cases; P2-T3 add the settings and tool-list sweep assertions; P2-T4 re-baseline `PINNED_FROZEN_SURFACE_HASHES` with a `RE-BASELINED by issue #1252` note; P2-T5 (conditional on R4 dual-name) add old-prefix entries and their cases; P2-T6 phase gate.
- Phase 3 (enforce and QA): P3-T1 add the harness guard marker and run the guard for the surface; P3-T2 final QA loop (full gates, coverage comparison with the `Phase 0 baseline`, contract tests named in `## Contract Tests That Pin Mirrored Files` of the brief); Linux hook-suite and CI results pending integration CI.

## Pre-Mortem

- Review checklists: a reviewer finds a generated target edited outside the generator, or a hand edit to swept content. Mitigation: the plan records that generated bytes come only from P1-T2 and P1-T3, and the only hand edits are new tests, the hash constants, and the conditional P4 alias lines, each named in its task.
- Coverage: a P4 dual-name change adds untested lines to `enforce-test-execution-policy.ps1` or `DiscoveryToolRouting.psm1`. Mitigation: P2-T5 pairs every added literal with positive and negative cases, and the final QA compares per-file line coverage with the `Phase 0 baseline` (85% line, no PowerShell branch gate).
- Mirror parity: the coupled sets C1 to C12 fail when the partner path belongs to another wave, and the four `execution-environment` copies diverge if the native `.agents` bundle copy is skipped. Mitigation: preconditions R1 to R3 settle ownership before freeze; P1-T1 sweeps both native copies; the final QA runs the brief's contract-test list, including `test_push_down_*_resource_contracts.py`, `HarnessGeneration.RepoGate.Tests.ps1`, and `DocsSchemaContract.Tests.ps1`.
- File size: the sweep is length-preserving, so the risk lies only in new tests. Mitigation: new cases go into one new test file kept under 500 lines, and no existing file grows.
- Test isolation: the new matcher tests could read temporary copies or leak module state between Pester files. Mitigation: read committed registry JSON in place, build payloads in memory, remove imported modules in `AfterAll`, and run `Invoke-PoshQCLeakScan` in the final QA.
- CI-only behavior: the Linux hook-suite job runs `tests/scripts/claude-hooks` and `tests/scripts/codex-hooks` on a case-sensitive file system, and `-Check` compares exact text. Mitigation: build paths with `Join-Path`, use forward slashes and exact file-name case, and allow no CRLF fixtures. The Linux and full-CI results are recorded as pending integration CI under `child_ci: integration_only`.
- Evidence: the tool dry-run report or generator output could be overwritten between passes, or could hold absolute paths. Mitigation: append-only evidence with write-time UTC stamps under `evidence/<kind>/`, scratch locations recorded as `SCRATCH`, the dry-run report saved as an artifact, and each artifact carrying `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:`.

## Rejected Alternatives (summary)

- Excluding generated targets from the tool run: rejected because it couples the tool to the matrix and gives no benefit (see Candidate Approaches).
- Deriving the bundle root from the matrix with new generator code: rejected because the length-preserving token rewrite of `Get-HarnessBundlePath` and `Get-HarnessInstructionPathSet` repoints the generator without code changes.
