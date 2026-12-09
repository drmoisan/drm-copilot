# drm-harness-residual-sweep-and-guard-enforcement — Spec

- **Issue:** #1257
- **Parent (optional):** epic #1249 (drm-harness-rename), wave 4, complexity C2
- **Owner:** drmoisan
- **Last Updated:** 2026-11-29T14-10
- **Status:** Draft
- **Version:** 0.3

## Overview

After the surface children sweep their surfaces, the remainder of the tree (`schemas/`, `examples/`, `tests/fixtures/`, `config/`, `docs/`, `.devcontainer/`, other workflows, root files such as `README.md`, `quality-tiers.yml`, `.gitignore`, `.github/dependabot.yml`) still names `drm-copilot`. Under owner decision D1a, the `.dev/active/` folders of issues open at execution time, including their plans, must also be rewritten so those plans stay valid. Under epic contract X-6, this child also owns `.github/workflows/_drm-copilot-extension-tests.yml`, `.github/workflows/ci.yml`, `scripts/ci/CiRequiredGate.psm1`, and `tests/scripts/workflows/**`, and renames the workflow file, its `name:`, its job ids, and their callers together.

This child runs the upstream rename tool (`scripts/product-rename/Invoke-ProductRename.ps1`, owned by #1250) at execution time, on the integration branch, after every other child has merged. It makes no hand edits to swept content. Its output is the tool's own diff, the regenerated staged discovery resources, the residual and full-enforcement guard markers, and verification records. Under D4, only planning occurs now; nothing in this spec is executed until the epic's execution conditions hold.

The tool and guard contract is the #1250 spec (`## API / CLI Surface`, `## Data & State`, `### Reference Scope`). The surface value `residual` and the spelling `-Surface residual` are stable (epic surface table). The plan must place each tool or guard invocation in exactly one place, so that no step is duplicated across tasks.

## Behavior

Ordered scope, each step one tool or guard invocation location in the plan:

1. Record a whole-tree dry run, `Invoke-ProductRename.ps1 -Surface residual -DryRun -ReportPath <FEATURE>/evidence/other/rename-dry-run.<timestamp>.md`. The report's `## .dev/active Folders` section lists each folder with its issue state and its include or exclude decision (D1a). The report's `## Path Renames`, `## Files`, `## Cross-Surface References`, and `## .dev Areas Outside D1a` sections are the basis of the later checks.
2. Apply the tool with `-Surface residual -Apply`. Open-issue `.dev/active/` folders are included (issue state read at run time by the tool with read-only `gh issue view`); the epic's own records are excluded (P2).
3. When the dry run shows that `schemas/discovery` or `.dev/discovery/templates` changed, regenerate the staged discovery resources with the existing build script's stage mode, then confirm with its check mode. Existing Python only; no new Python.
4. If the sweep changes the `name:` of a workflow or any job id that produces a required check name, update the `## CI Shape and Required Checks` section of the `execution-environment` brief in the same change (see Constraints & Risks, job id and required checks).
5. Run `Invoke-ProductRename.ps1 -DryRun` over the whole tree (no `-Surface`) and confirm zero remaining changes.
6. Add the residual marker `scripts/product-rename/enforced/residual.json` and then the full-enforcement marker `scripts/product-rename/enforced/full.json` (schema version 1, `surface` equal to the file stem, no `exclude` in `full.json`), as data and not as an edit to a workflow or a shared guard file. The guard accepts no mode switch; marker presence selects enforcement.
7. Run `Invoke-ProductRenameGuard.ps1` and confirm `PRODUCT_RENAME_GUARD_PASS` with `full=true`.

Precondition check (halt condition): before the apply, the plan checks the tool data and the dry-run report for these defects and stops if any is present:

- The tool data (`rename-mapping.json`) does not carry the X-2 rows: `DRM_COPILOT` to `DRM_HARNESS`, `DRM Copilot` to `DRM Harness`, `drmcopilotextension` to `drmharnessextension`, `mcp_drmcopilotext_` to `mcp_drmharnessext_`, `drmcopilotshell` to `drmharnessshell`.
- The tool data does not carry the X-1 protected spans (the URN, schema-identifier, `semantic-tool:drm-copilot.`, user-state segment, `drm-copilot.generation`, `drm-copilot.migration-v1`, and repository-slug spans).
- A required exclusion is missing from the tool's data: `.dev/active/*/evidence/**`, `.dev/epics/drm-harness-rename/**` (P2), and the runbook path (X-4).
- The dry run reports an X-1 identifier as an occurrence to rewrite.

On any defect the child records the finding and stops before the apply. It does not hand-edit and does not change the tool; the finding goes to the tool child's owner.

Recorded decisions:

- X-1 (replaces D-R2): the following persisted identifiers are frozen and never renamed, by the tool or by this child: the URN identifiers (`urn:drm-copilot:`, including `urn:drm-copilot:discovery:`), the schema identifiers (`https://drm-copilot.dev/schemas/` and `drm-copilot.dev/schemas/`), `semantic-tool:drm-copilot.`, the user-state segments `drm-copilot/discovery` and `drm-copilot/test-execution` in every spelling, `drm-copilot.generation`, and `drm-copilot.migration-v1`. Rationale: existing discovery artifacts, handoff records, authority records, and user state in destination repositories must keep validating. They are protected spans in the tool's mapping data (#1250), masked in the dry run, the apply, and the guard. This supersedes the earlier decision D-R2, which renamed the URN and schema identifiers.
- D-R4 (retained, now also covered by X-1): URLs naming the `drmoisan/drm-copilot` repository slug keep the old name until the owner renames the repository (D3). Rationale: they identify the live repository and must resolve today, and tests assert URL-versus-remote equality using these literals. The slug is a protected span in the tool data, so a post-D3 follow-up can lift it. The post-D3 re-run is an owner-phase step and is not scheduled by this child.
- X-3 (resolves D-R3): the extension run's reference follow-through rewrites every literal form of the old folder path (`extensions/drm-copilot`, backslash forms, and the quoted segment pair) in every non-excluded tracked file in the same run as the directory `git mv`. This child depends on that earlier run: it does not rewrite old folder path forms by hand, and by the time it runs those forms in residual files (`.gitignore` negations, `config/` entries, `ci.yml`, `quality-tiers.yml`, `.github/dependabot.yml`) are already rewritten. This child verifies the result through the whole-tree dry run (no remaining old folder path forms outside exclusions).
- X-4 and X-8 (replace D-R5, D-R6, D-R7; tool contracts owned by #1250, verified here in the dry run): the `.dev/active` issue binding is read from the binding line of `issue.md`, and a folder with no resolvable binding or a failed lookup is excluded and reported (fail closed); `.dev/active/*/evidence/**` is excluded to keep evidence append-only; the runbook is a permanent exclusion. This child does not implement these rules; it checks the dry-run report for them.
- X-6 (this child's workflow set): `.github/workflows/_drm-copilot-extension-tests.yml`, `.github/workflows/ci.yml`, `scripts/ci/CiRequiredGate.psm1`, and `tests/scripts/workflows/**` are renamed together in this last wave, so the file name, workflow `name:`, job ids, and callers stay consistent. The file renames are performed by the tool's path rename (`git mv`), not by hand. Path strings inside these files that name the extension folder already follow the folder move through X-3.
- X-7 (informational): the MCP server key is a hard cutover with no `drm-copilot` alias, so no alias entries remain in `config/orchestration-handoff-registry.json` `transport_aliases` for the old key. This child reads the dry-run report for that file and does not decide the alias.

## Inputs / Outputs

- Inputs: the integration branch after fan-in of all other children; the tool and guard from #1250; the existing discovery build script; read-only GitHub issue state read by the tool.
- Outputs: the dry-run report (timestamped evidence file under the feature folder `evidence/other/`); the tool's content and `git mv` diff; regenerated staged discovery resources and manifests; the residual and full markers; the whole-tree zero-change run record; the guard run record; final QA gate records. Each evidence file is new and timestamped; none is overwritten.
- Config keys and defaults: none added by this child beyond the two marker files.
- Versioning or backward-compatibility constraints: GitHub issue bodies are not edited; finished-work records are unchanged; X-1 identifiers are unchanged so persisted artifacts keep validating.

## API / CLI Surface

This child adds no command, flag, or request shape. It invokes the #1250 CLI: `Invoke-ProductRename.ps1` with `-Surface residual`, `-DryRun`, `-Apply`, and `-ReportPath`, and `Invoke-ProductRenameGuard.ps1` (no parameters), plus the existing discovery build script's stage and check modes and `Invoke-HarnessGeneration.ps1 -Check`. The named errors it can encounter (for example `PRODUCT_RENAME_TREE_DIRTY`, `PRODUCT_RENAME_SURFACE_COLLISION`, `PRODUCT_RENAME_GUARD_FINDINGS`) are the #1250 codes; the child does not define any.

## Data & State

- Data flow: tool dry run, then apply, then regeneration of staged resources from the rewritten sources, then whole-tree dry run, then markers, then guard.
- Invariants: no file under an excluded path changes against the merge base of the integration branch and HEAD; no X-1 identifier changes; path renames use `git mv` so history follows; line endings are preserved by the tool.
- Persistence: the staged discovery resources under the Python runtime package, their SHA-256 manifest, and the build identity file are tracked generated files. They are regenerated by the existing build script, never hand-edited. The two marker files are the only new tracked data.
- Migration or backfill: none beyond the regeneration above.

## Acceptance Criteria

Every criterion is stated on a tool output or a test result produced at execution time. None depends on a file list or count frozen at planning time.

- [x] A whole-tree dry-run report is recorded before the apply and lists every file and path rename the tool would change.
- [x] The dry-run report lists each `.dev/active` folder with its issue state (read at run time by the tool with read-only `gh issue view`) and its include or exclude decision; a folder with no resolvable issue binding or a failed lookup is reported as excluded.
- [x] The precondition check passes before the apply: the tool data carries the X-2 mapping rows and the X-1 protected spans, and the exclusions for `.dev/active/*/evidence/**`, the epic's own records (P2), and the runbook are present. When any check fails, the child records the finding and stops before the apply, with no hand edit and no tool change.
- [x] The apply with `-Surface residual` produces the sweep diff, including `git mv` path renames, and no residual-surface change is made by hand.
- [x] Open-issue `.dev/active/` folders are rewritten. Closed-issue folders and other finished-work records (`.dev/completed/`, `.dev/archive/`, `.dev/potential/promoted/`) show no change against the merge base of the integration branch and HEAD. No GitHub issue body is edited and no `gh` write verb is used.
- [x] This epic's own records are unchanged against the merge base: `.dev/epics/drm-harness-rename/`, the epic children's `.dev/active/` folders, and the `2026-11-29-drm-harness-*` potentials if still present (P2). `.dev/active/*/evidence/**` and the runbook are also unchanged.
- [x] The dry-run report and the apply diff show no rewrite of any X-1 frozen identifier (`urn:drm-copilot:`, `drm-copilot.dev/schemas/`, `semantic-tool:drm-copilot.`, the `drm-copilot/discovery` and `drm-copilot/test-execution` user-state segments in every spelling, `drm-copilot.generation`, `drm-copilot.migration-v1`) and no rewrite of the `drmoisan/drm-copilot` repository slug (D-R4).
- [x] The whole-tree dry run before the apply reports no remaining old extension folder path form (`extensions/drm-copilot`, backslash forms, the quoted segment pair) outside exclusions, which confirms the X-3 follow-through of the extension run; this child performs no hand rewrite of those forms.
- [x] `.github/workflows/_drm-copilot-extension-tests.yml`, `.github/workflows/ci.yml`, `scripts/ci/CiRequiredGate.psm1`, and `tests/scripts/workflows/**` are renamed together (X-6): the tool's path renames and content rewrite change the file name, the workflow `name:`, the job ids, and every caller, and the workflow tests that read them pass.
- [x] When the required check names change, the `## CI Shape and Required Checks` section of the `execution-environment` brief is updated in the same change in every byte-identical copy (`.claude/skills/execution-environment/SKILL.md`, `.agents/skills/execution-environment/SKILL.md`, and the bundle copies under `extensions/drm-harness/resources/`), through their sources and `Invoke-HarnessGeneration.ps1`, and a byte-identity comparison of those copies passes. The ruleset edit remains an owner action.
- [x] When the dry run shows that `schemas/discovery` or `.dev/discovery/templates` changed, the staged discovery resources are regenerated with the existing build script's stage mode, and its check mode passes (staged resources match their sources). No new Python is added.
- [x] `Invoke-HarnessGeneration.ps1 -Check` reports no drift after the sweep, and no generated harness file was edited directly.
- [x] Renamed test files keep consistent keys: `config/file-size-baseline.json`, `config/poshqc-shard-weights.json`, and `config/poshqc-leak-allowlist.json` entries that name a renamed path are rewritten by the tool, and the tests that read them (file-size policy gate, shard-weight, and leak-scan suites) pass.
- [x] A whole-tree tool dry run after the apply reports no remaining changes.
- [ ] The residual marker and then the full-enforcement marker are added only after the no-change run, and `Invoke-ProductRenameGuard.ps1` reports `PRODUCT_RENAME_GUARD_PASS` with `full=true` locally. The guard CI job result is pending integration CI.
- [x] Every test suite that reads residual content passes in the final QA run: the Pester shards (a single parallel `Invoke-PoshQCParallelTest` invocation), `pytest -n auto` (schema, handoff, blast-radius, build-identity, quality-tiers, and devcontainer contract suites), and the extension Jest parallel run (handoff, identity, and blast-radius suites). Full CI on the integration PR, including the Linux-only and case-sensitive-path checks, is pending integration CI (`child_ci: integration_only`).

## Constraints & Risks

Standing constraints: no new Python (PowerShell or bash; TypeScript only for MCP and extension surfaces); parallel-only test runs (no serial, single-process, shuffled, or reversed runs); full suite only at the Phase 0 baseline and in final QA, with task checks and phase gates using targeted selections; evidence is append-only and timestamped; no absolute paths in any artifact; hooks are never bypassed; generated harness files change only through their sources and `Invoke-HarnessGeneration.ps1`.

Risks and dependencies:

- X-3 dependency: this child relies on the extension child's run having rewritten every old folder path form. If the dry run still shows such a form outside exclusions, the child records the finding and stops; it does not hand-edit.
- Tree drift: the tree at execution differs from the tree at planning. The tool runs at execution time, so acceptance rests on tool output, not on frozen lists.
- Late reintroduction: any addition of the old name after the sweep is caught by a tool re-run (a second run must report zero changes) and by the guard.
- Case sensitivity and line endings: Linux CI is case-sensitive; the tool preserves line endings; both are verified by tests and by CI (pending integration CI).
- `git mv` pairs: scripts renamed by the tool move together with their tests. The `config/file-size-baseline.json`, shard-weight, and leak-allowlist keys for renamed test files are handled by tool output and verified by the suites named above.
- Job id and required checks: the X-6 rename of the workflow `name:` or job ids can change required check names, a fact stated in the `execution-environment` brief (`## CI Shape and Required Checks`, four byte-identical copies). The plan must include a brief-update task covering all four copies in the same change as the rename. The copies are harness-surface files; they change through their sources and the generator, not by hand. Any ruleset edit is an owner action, and the push-down child owns `Set-CiRequiredChecks.ps1`.
- Hash-bearing files: files that record a hash of a rewritten file are regenerated after the sweep, not hand-edited (the tool report lists them in `## Hash-Coupled Advisories`).
- Commit size: the plan commits at invocation boundaries (tool run, regenerated resources, brief update, markers).

## Implementation Strategy

- Implementation scope: run the tool, regenerate staged resources, update the brief through its sources when check names change, add the two markers, and verify. No production code change by hand.
- New classes/functions/commands: none expected. If the plan adds any PowerShell, it follows the 85% line rule and the file-size tiers.
- Dependency changes: none.
- Logging/telemetry: evidence files only, under the feature folder `evidence/` tree.
- Rollout plan: executes only after the epic's D4 conditions hold. The fallback on a precondition failure is to halt and report to the tool child.

## Definition of Done

- [ ] Acceptance criteria documented and mapped to tool output or test runs
- [ ] Behavior matches acceptance criteria on the integration branch
- [ ] Verification runs recorded as new timestamped evidence files
- [ ] Edge cases (missing mapping rows or protected spans, missing exclusions, lookup failures) handled by the halt condition
- [ ] Docs updated (harness-surface brief copies only through sources and the generator, when check names change)
- [ ] Toolchain pass completed (format, lint, type-check, test) for any language in scope
