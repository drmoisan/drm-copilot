# drm-harness-residual-sweep-and-guard-enforcement — Spec

- **Issue:** #1257
- **Parent (optional):** epic #1249 (drm-harness-rename), wave 3, complexity C2
- **Owner:** drmoisan
- **Last Updated:** 2026-11-29T02-38
- **Status:** Draft
- **Version:** 0.2

## Overview

After the surface children sweep their surfaces, the remainder of the tree (`schemas/`, `examples/`, `tests/fixtures/`, `config/`, `docs/`, `.devcontainer/`, other workflows, root files such as `README.md`, `quality-tiers.yml`, `.gitignore`, `.github/dependabot.yml`) still names `drm-copilot`. Under owner decision D1a, the `.dev/active/` folders of issues open at execution time, including their plans, must also be rewritten so those plans stay valid.

This child runs the upstream rename tool at execution time, on the integration branch, after every other child has merged. It makes no hand edits to swept content. Its output is the tool's own diff, the regenerated staged discovery resources, the residual guard marker, and verification records. Under D4, only planning occurs now; nothing in this spec is executed until the epic's execution conditions hold.

Provisional names: the tool's parameter names, the marker path convention, and the full-enforcement switch are provisional until the tool child's spec exists. The surface value `residual` and the spelling `-Surface residual` are stable (epic surface table). The plan must place each tool or guard invocation in exactly one place, so that no step is duplicated across tasks.

## Behavior

Ordered scope, each step one tool or guard invocation location in the plan:

1. Record a whole-tree dry-run report, including each `.dev/active` folder with its issue state and include or exclude decision (D1a).
2. Apply the tool with `-Surface residual`. Open-issue `.dev/active/` folders are included (issue state read at run time with read-only `gh issue view`); the epic's own records are excluded (P2).
3. When the dry run shows that `schemas/discovery` or `.dev/discovery/templates` changed, regenerate the staged discovery resources with the existing build script's stage mode, then confirm with its check mode. Existing Python only; no new Python.
4. Add the residual guard marker and turn on full-enforcement mode, expressed as data (marker presence or the tool child's defined switch), not as an edit to a shared guard configuration file.
5. Run the tool over the whole tree and confirm zero remaining changes.
6. Run the guard in full-enforcement mode.

Precondition check (halt condition): before the apply, the plan checks the dry-run report for two defects and stops if either is present. The first is an old-name form the mapping does not rewrite: `DRM_COPILOT`, `DRM Copilot`, `drmcopilotextension`, `mcp_drmcopilotext_`, or `drmcopilotshell` (decision R1). The second is a required exclusion missing from the tool: `.dev/active/*/evidence/**` (D-R6), the epic's own records (P2), the `drmoisan/drm-copilot` slug (D-R4), or the runbook. On either defect the child records the finding and stops before the apply. It does not hand-edit and does not change the tool; the finding goes to the tool child's owner.

Recorded decisions:

- D-R2: the URN identifiers (`urn:drm-copilot:...`) and the `drm-copilot.dev` schema identifiers are renamed in this sweep. Rationale: they are namespace identifiers, not repository URLs; nothing fetches or resolves them; leaving them would keep the old name in every discovery and docs schema and in the guard's enforced set.
- D-R4: URLs naming the `drmoisan/drm-copilot` repository slug keep the old name until the owner renames the repository (D3). Rationale: they identify the live repository and must resolve today, and tests assert URL-versus-remote equality using these literals. The tool applies a named, data-driven exclusion for the slug before the `drm-copilot` mapping runs, so a post-D3 follow-up can lift it. The post-D3 re-run is an owner-phase step and is not scheduled by this child.
- D-R5: `.dev/active` issue binding is read from the `Issue: #N` line of `issue.md`; a folder with no resolvable binding or a failed lookup is excluded and reported (fail closed).
- D-R6: `.dev/active/*/evidence/**` is excluded from rewrite to keep evidence append-only.
- D-R7: the runbook is a permanent exclusion owned by the tool child's exclusion table; this child verifies the entry in the dry run.

## Inputs / Outputs

- Inputs: the integration branch after fan-in of all other children; the tool and guard from the tool child; the existing discovery build script; read-only GitHub issue state; the extension child's recorded server-key decision (P4), read before the tool runs over `config/orchestration-handoff-registry.json`, because its `transport_aliases` entries depend on whether the old server key stays an alias.
- Outputs: the dry-run report (timestamped evidence file under the feature folder `evidence/` tree); the tool's content and `git mv` diff; regenerated staged discovery resources and manifests; the residual marker; the whole-tree zero-change run record; the guard run record; final QA gate records. Each evidence file is new and timestamped; none is overwritten.
- Config keys and defaults: none added by this child beyond the marker file. Tool parameter names are provisional.
- Versioning or backward-compatibility constraints: GitHub issue bodies are not edited; finished-work records are unchanged.

## API / CLI Surface

Not applicable: this child adds no command, flag, or request shape. It invokes the tool child's CLI (provisional names above), the existing discovery build script's stage and check modes, `Invoke-HarnessGeneration.ps1 -Check`, and the guard.

## Data & State

- Data flow: tool dry run, then apply, then regeneration of staged resources from the rewritten sources, then marker and mode switch, then verification runs.
- Invariants: no file under an excluded path changes against the merge base of the integration branch and HEAD; path renames use `git mv` so history follows; line endings are preserved by the tool.
- Persistence: the staged discovery resources under the Python runtime package, their SHA-256 manifest, and the build identity file are tracked generated files. They are regenerated by the existing build script, never hand-edited.
- Migration or backfill: none beyond the regeneration above.

## Acceptance Criteria

Every criterion is stated on a tool output or a test result produced at execution time. None depends on a file list or count frozen at planning time.

- [ ] A whole-tree dry-run report is recorded before the apply and lists every file and path rename the tool would change.
- [ ] The dry-run report lists each `.dev/active` folder with its issue state (read at run time with read-only `gh issue view`) and its include or exclude decision; a folder with no resolvable issue binding or a failed lookup is reported as excluded.
- [ ] The precondition check passes before the apply: the dry run reports no unmapped old-name form (`DRM_COPILOT`, `DRM Copilot`, `drmcopilotextension`, `mcp_drmcopilotext_`, `drmcopilotshell`) outside exclusions, and the tool's exclusions for D-R6, P2, D-R4, and the runbook are present. When either check fails, the child records the finding and stops before the apply, with no hand edit and no tool change.
- [ ] The apply with `-Surface residual` produces the sweep diff, including `git mv` path renames, and no residual-surface change is made by hand.
- [ ] Open-issue `.dev/active/` folders are rewritten. Closed-issue folders and other finished-work records (`.dev/completed/`, `.dev/archive/`, `.dev/potential/promoted/`) show no change against the merge base of the integration branch and HEAD. No GitHub issue body is edited and no `gh` write verb is used.
- [ ] This epic's own records are unchanged against the merge base: `.dev/epics/drm-harness-rename/`, the eight children's `.dev/active/` folders, and the `2026-11-29-drm-harness-*` potentials if still present (P2). `.dev/active/*/evidence/**` (D-R6) and the runbook are also unchanged.
- [ ] URLs naming the `drmoisan/drm-copilot` repository slug keep the old name (D-R4), while the URN and `drm-copilot.dev` schema identifiers are renamed (D-R2), as shown by the dry-run report and the apply diff.
- [ ] When the dry run shows that `schemas/discovery` or `.dev/discovery/templates` changed, the staged discovery resources are regenerated with the existing build script's stage mode, and its check mode passes (staged resources match their sources). No new Python is added.
- [ ] `Invoke-HarnessGeneration.ps1 -Check` reports no drift after the sweep, and no generated harness file was edited directly.
- [ ] Renamed test files keep consistent keys: `config/file-size-baseline.json`, `config/poshqc-shard-weights.json`, and `config/poshqc-leak-allowlist.json` entries that name a renamed path are rewritten by the tool, and the tests that read them (file-size policy gate, shard-weight, and leak-scan suites) pass.
- [ ] A whole-tree tool run after the apply reports zero remaining changes.
- [ ] The residual guard marker is added and full-enforcement mode is on, only after the zero-change run, and the guard in full-enforcement mode passes locally. The guard CI job result is pending integration CI.
- [ ] Every test suite that reads residual content passes in the final QA run: the Pester shards (one `Invoke-PoshQCParallelTest` run), `pytest -n auto` (schema, handoff, blast-radius, build-identity, quality-tiers, and devcontainer contract suites), and the extension Jest parallel run (handoff, identity, and blast-radius suites). Full CI on the integration PR, including the Linux-only and case-sensitive-path checks, is pending integration CI (`child_ci: integration_only`).

## Constraints & Risks

Standing constraints: no new Python (PowerShell or bash; TypeScript only for MCP and extension surfaces); parallel-only test runs (no serial, single-process, shuffled, or reversed runs); full suite only at the Phase 0 baseline and in final QA, with task checks and phase gates using targeted selections; evidence is append-only and timestamped; no absolute paths in any artifact; hooks are never bypassed; generated harness files change only through their sources and `Invoke-HarnessGeneration.ps1`.

Risks and dependencies:

- D-R3, lockstep ordering: residual folder-reference files (for example `.gitignore` negations for the extension bundle, `config/` entries, `ci.yml`, `quality-tiers.yml`, `.github/dependabot.yml`) must flip together with their consumers in the surface children's waves. This is an epic-level dependency. This child does not resolve it by reassigning surfaces; the epic and tool planners either have surface runs rewrite the lockstep-sensitive files or record an expected-failure list per child. Until this child runs, suites that compare a consumer constant with a residual file can fail on the epic branch for a reason outside the child.
- Tree drift: the tree at execution differs from the tree at planning. The tool runs at execution time, so acceptance rests on tool output, not on frozen lists.
- Late reintroduction: any addition of the old name after the sweep is caught by a tool re-run (a second run must report zero changes) and by the guard.
- Case sensitivity and line endings: Linux CI is case-sensitive; the tool preserves line endings; both are verified by tests and by CI (pending integration CI).
- `git mv` pairs: scripts renamed by the tool move together with their tests. The `config/file-size-baseline.json`, shard-weight, and leak-allowlist keys for renamed test files are handled by tool output and verified by the suites named above.
- Job id change: changing a `ci.yml` job id changes a fact stated in the `execution-environment` brief. If the sweep renames any job id, the plan must include a brief-update task covering all four byte-identical copies. The brief copies are harness-surface files; they change through their sources and the generator, not by hand. Any ruleset edit is an owner action.
- Hash-bearing files: files that record a hash of a rewritten file are regenerated after the sweep, not hand-edited.
- Commit size: the plan commits at invocation boundaries (tool run, regenerated resources, marker and mode switch).

## Implementation Strategy

- Implementation scope: run the tool, regenerate staged resources, add the marker, and verify. No production code change by hand.
- New classes/functions/commands: none expected. If the plan adds any PowerShell, it follows the 85% line rule and the file-size tiers.
- Dependency changes: none.
- Logging/telemetry: evidence files only, under the feature folder `evidence/` tree.
- Rollout plan: executes only after the epic's D4 conditions hold. The fallback on a precondition failure is to halt and report to the tool child.

## Definition of Done

- [ ] Acceptance criteria documented and mapped to tool output or test runs
- [ ] Behavior matches acceptance criteria on the integration branch
- [ ] Verification runs recorded as new timestamped evidence files
- [ ] Edge cases (unmapped forms, missing exclusions, lookup failures) handled by the halt condition
- [ ] Docs updated (harness-surface brief copies only through sources and the generator, when a job id changes)
- [ ] Toolchain pass completed (format, lint, type-check, test) for any language in scope
