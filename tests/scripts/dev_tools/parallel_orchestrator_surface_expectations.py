"""Pinned expectation data for the parallel-orchestrator surface contract tests.

Purpose:
    Hold the heading sequences, required text fragments, and pinned content
    digests that ``test_parallel_orchestrator_surface_contracts.py`` asserts
    against. Splitting the data out of the test module keeps every file this
    feature adds inside the repository 500-line limit while leaving all
    assertions in the single test module the plan names.

Usage:
    Imported as
    ``tests.scripts.dev_tools.parallel_orchestrator_surface_expectations``.
    Every member is inert data; the module performs no I/O and defines no
    behavior.

Invariants and constraints:
    A fragment tuple pins one acceptance criterion per member, so a failure
    names the specific obligation that is missing. Fragments are matched against
    whitespace-collapsed section text, so a fragment may be written here as
    adjacent string literals without regard for the delivered file's wrapping.
    The prescribed ``parallel-status.md`` names are deliberately NOT pinned here:
    the seam tests parse them from the producer skill at run time so that a
    producer/consumer divergence cannot pass.
"""

from __future__ import annotations

from tests.scripts.dev_tools.parallel_orchestrator_surface_test_support import (
    BOUNDARIES_HEADING,
    KICKOFF_HEADING,
)

# Section headings the tests extract by boundary before matching content.
COHORT_BARRIER_HEADING = "## Cohort Barrier and Max-Concurrency Slot Filling"
MERGE_ON_GREEN_HEADING = "## Per-Item Merge to Main (Merge-on-Green)"
MERGE_CONFLICT_HEADING = "## Per-Item Merge-Conflict Handling"
CHECKPOINT_HEADING = "## Parallel-Level Checkpoint"
COMPLETION_HEADING = "## Completion Requirements"
PROCEDURE_HEADING = "## Procedure"

# The nine agent-body sections required by spec R1.
AGENT_HEADINGS: tuple[str, ...] = (
    "## Skill",
    "## Startup Protocol",
    "## Invocation Origin",
    "## Prepared-Run Execution",
    "## Delegation Model",
    "## Cohort Scheduling",
    "## Checkpoint Persistence",
    "## Documentation Maintenance",
    COMPLETION_HEADING,
)

# The thirteen F5-authored skill sections required by spec R2.1 items 3-15.
SKILL_HEADINGS: tuple[str, ...] = (
    "## Prerequisites",
    "## Parallel Manifest Consumption",
    "## Cohort Consumption and Ordering",
    COHORT_BARRIER_HEADING,
    "## Per-Item Branch and Worktree Lifecycle",
    KICKOFF_HEADING,
    "## Model Selection",
    MERGE_ON_GREEN_HEADING,
    MERGE_CONFLICT_HEADING,
    "## Worktree Cleanup",
    BOUNDARIES_HEADING,
    CHECKPOINT_HEADING,
    COMPLETION_HEADING,
)

# The three wave-4 placeholders that must remain the file's final headings.
RESERVED_HEADINGS: tuple[str, ...] = (
    "## Mutation Protocol (F6)",
    "## Enforcement Hooks (F7)",
    "## Radius Drift Detection (F8)",
)

# Wave-4 features whose content has landed in its own reserved section. The
# one-line-reserved-body pin exists to catch content added AHEAD of its own
# feature, so a section filled by the feature that owns it is exempt from that
# pin while remaining pinned for heading identity, order, and uniqueness. Each
# wave-4 feature adds its own token here when it appends its section; F7 landed
# with issue #440.
LANDED_WAVE_FOUR_FEATURES: frozenset[str] = frozenset({"F7"})

# The reserved placeholders whose own wave-4 feature has landed and replaced the
# one-line reserved sentence with its content, which the placeholder itself
# directs that feature to do. Each wave-4 feature appends exactly its own heading
# here, one entry per line, so the three concurrently prepared features do not
# contend over a single line. Every heading stays in ``RESERVED_HEADINGS``,
# because the ordering and uniqueness obligations survive the fill; only the
# one-line-body obligation is released, and only for the listed heading.
FILLED_RESERVED_HEADINGS: tuple[str, ...] = (
    # Issue #446 (F8) filled this placeholder with the radius drift-detection
    # procedure, keeping its reserved title and its position.
    "## Radius Drift Detection (F8)",
    # Issue #442 (F6) filled this placeholder with the mutation protocol,
    # keeping its reserved title and its position. F6 originally shipped an
    # equivalent constant of its own; at wave-4 fan-in it converged onto this
    # mechanism, which is stricter because it asserts the section IS filled
    # rather than merely exempting it from the placeholder pin.
    "## Mutation Protocol (F6)",
)

# SHA-256 digests of the frozen epic surface, pinned as constants and compared
# without any git dependency in-test.
#
# RE-BASELINED by issue #559. The original values were captured before any Phase
# 1 edit of the parallel-orchestrator-surface feature, which had to modify
# neither file. Issue #559 legitimately changed both: it removed the two
# `## Startup Protocol` read steps and the `## Prerequisites` block that ordered
# reads the Claude Code runtime already satisfies via `CLAUDE.md` and the
# path-scoped `.claude/rules/` files, trimmed the agent's `skills:` preloads from
# six to three, replaced three unqualified `spec.md` section citations with
# resolvable authorities, and added the bounded child return contract. Those
# edits are the point of that change, so the pin was re-baselined rather than
# left failing.
#
# The pin was RE-BASELINED, NOT REMOVED, and its consuming test is retained, so
# it remains live as a guard: an unintended future edit to either file still
# fails loudly. Re-baselining rather than deleting also keeps this control owned
# by its original feature rather than silently dropped by an unrelated one.
#
# RE-BASELINED by issue #673. That change added a checkpoint-hygiene paragraph to
# `## Epic-Level Checkpoint` in the epic skill, stating that a coordinating session
# holds no per-feature checkpoint at its own root and archives any it finds to
# `artifacts/orchestration/handoff/`. Only the skill digest moved; the pin stays live
# for the entry whose path string is `.claude/agents/epic-orchestrator.md`, whose
# digest is unchanged, so an unintended edit to the agent file still fails loudly.
#
# RE-BASELINED by issue #663. That change made the two AC-20 contract edits: in the
# epic skill's `## Epic-Level Checkpoint` it added `epic_issue_num` and
# `model_routing_receipts[]` to the field list and appended the integration-PR
# checkpoint-shape paragraph; in the agent's `## Checkpoint Persistence` it added
# `epic_issue_num` and `model_routing_receipts[]` to the field list. Both digests
# moved, and the pin stays live for both entries.
#
# RE-BASELINED by issue #762. That change relocated the CI gate parser into the
# bundled `.claude/lib/ci-gate/` tree and rewrote the epic skill's S9 CI-green
# citation to the explicit `pwsh -NoProfile -File .claude/lib/ci-gate/...` form, so
# push-down carries the parser the skill invokes. Only the skill digest moved; the
# agent digest is unchanged and the pin stays live for both entries.
#
# RE-BASELINED by issue #659. That change rewrote the epic skill's Layer 2
# retrospective-backstop bullet to describe the wave-barrier start guard and the
# two-message error text (status case and timing case). Only the skill digest
# moved; the agent digest is unchanged and the pin stays live for both entries.
#
# RE-BASELINED by issue #484. That change rewrote steps 4 and 5 of the epic
# skill's merge-conflict procedure to count conflict cycles in
# `remediation_loop.completed_attempts` and to halt after three completed
# attempts. Only the skill digest moved; the agent digest is unchanged and the
# pin stays live for both entries.
#
# RE-BASELINED by issue #787 (bundling #840). That change corrected the Layer 2
# text in the epic skill's `## Wave Barrier (Two-Layer Design)` bullet and the
# agent's `## Wave Scheduling` paragraph to describe the PowerShell port invoked
# at epic-orchestrator SubagentStop. Both digests moved, and the pin stays live
# for both entries.
#
# RE-BASELINED by issue #902. That change added a pre-wave main-sync step
# as step 3 of the epic skill's `## Epic Integration Branch Lifecycle` section
# and renumbered the former steps 3-5 to 4-6. Only the skill digest moved; the
# agent digest is unchanged and the pin stays live for both entries.
#
# RE-BASELINED by issue #928. That change replaced the epic skill's
# SubagentStop transport and exit-code note (lines 279-281) and the agent's
# matching paragraph (lines 133-135) to state that the defect was resolved by
# epic #904 and issue #928. Both digests moved, and the pin stays live for
# both entries.
#
# RE-BASELINED by issue #952. That change made the epic skill and the epic agent
# record the integration-branch merge commit SHA only after the merge is
# confirmed by polling and ancestry check, and granted the epic agent the two
# parser invocations its skill prescribes. Both digests moved, and the pin
# stays live for both entries.
#
# RE-BASELINED by issue #1117. That change replaced step 3 of the epic skill's
# `## Epic Integration Branch Lifecycle` section, which ran the main-sync as a
# dedicated sync child item, with a plain merge of `origin/main` into the
# integration branch performed by `epic-orchestrator`. Only the skill digest
# moved; the agent digest is unchanged and the pin stays live for both entries.
#
# RE-BASELINED by issue #1129. That change replaced the wave-layering sentence in
# the epic skill's `## Wave Assignment` section and in the agent's
# `## Wave Scheduling` paragraph so that they cite the shipped PowerShell wave
# CLI instead of the unshipped Python reference, and it added the matching
# `Bash(pwsh -NoProfile -File .claude/lib/epic-wave/Invoke-EpicWave.ps1*)` grant
# to the agent's `tools:` list. Both digests moved, and the pin stays live for
# both entries.
#
# RE-BASELINED by issue #1130. That change added the epic-child CI verification
# paragraph to the epic skill's `## Merge-on-Green Kickoff Parameter` section
# and a step 6 to its `## Merge-Conflict Handling (Fan-In)` section. Only the
# skill digest moved; the skill digest below is the merged result of #1129 and
# #1130, the agent digest is unchanged, and the pin stays live for both entries.
#
# RE-BASELINED by issue #1136. That change added a post-fan-in allowance paragraph
# after the integration-PR checkpoint shape paragraph of the epic skill. Only the
# skill digest moved; the skill digest below is the merged result of #1129, #1130,
# and #1136, the agent digest is unchanged, and the pin stays live for both entries.
#
# RE-BASELINED by issue #1138. That change added the Agent-tool preflight as the
# unnumbered lead paragraph of the agent's `## Startup Protocol`, which moved the
# agent digest, and appended a `## Nesting Depth` section to the epic skill, which
# moved the skill digest. Both digests moved, and the pin stays live for both
# entries. Remediation cycle 1 of #1138 then appended to that lead paragraph the
# instruction to halt when an `Agent(orchestrator)` call is denied with a reason
# beginning `NESTING_DEPTH_INSUFFICIENT:`, which moved the agent digest again; the
# skill digest is unchanged. The merge of origin/main after #1136 combined both
# skill edits, so the skill digest below is the merged result of #1129, #1130,
# #1136, and #1138.
#
# RE-BASELINED by issue #1141. That change added a merged-feature follow-up
# allowance paragraph after the post-fan-in allowance paragraph of the epic skill
# and extended its `## Worktree Cleanup` mirror sentence to state that the child's
# `pr_number` and `merge_commit_sha` are recorded in the matching `features[]`
# entry. Only the skill digest moved; the agent digest is unchanged and the pin
# stays live for both entries. The merge of origin/main after #1138 combined both
# skill edits, so the skill digest below is the merged result of #1129, #1130,
# #1136, #1138, and #1141.
#
# RE-BASELINED by issue #1097. That change added the opt-in
# `## Early Dependent Starts (early_start)` section to the epic skill, and to
# the epic agent one closing paragraph of `## Wave Scheduling` with the Bash
# grant for the repository validator CLI that section names. Both digests
# moved, and the pin stays live for both entries. The merges of origin/main after
# #1141 and after #1146 (owner-directive relay sentence in the epic skill)
# combined the skill edits, so the skill digest below is the merged result of
# #1129, #1130, #1136, #1138, #1141, #1146, and #1097.
#
# RE-BASELINED by issue #1157. That change extended the owner-directive paragraph
# of the epic skill's `## Context Handoff to Dependent Features` section with
# hook-level pass-down through the coordinator ledger, epic fan-out scope, and
# the running-child check. Only the skill digest moved; the agent digest is
# unchanged and the pin stays live for both entries. The digest was recomputed
# after the merge of origin/main that brought in #1165, which did not edit the
# epic skill, so the skill digest below is the merged result of #1129, #1130,
# #1136, #1138, #1141, #1146, #1097, and #1157.
#
# RE-BASELINED by issue #1156 on 2026-11-14. That change added to the epic agent
# `tools:` list the Bash grant for
# `.claude/lib/regeneration/Invoke-RegenerationPath.ps1`, and to the epic skill
# the new `## Integration-Tip Regeneration` section, the main-sync regenerate
# path in item 3 of `## Epic Integration Branch Lifecycle`, and the child-side
# check sentences in `## Merge-Conflict Handling (Fan-In)` and item 7 of
# `## Early Dependent Starts (early_start)`. Both digests moved, and the pin stays
# live for both entries. The digests were recomputed after the merge of origin/main
# that brought in #1157, #1161, #1163, #1164, and #1167, so both digests below are
# the merged result of the entries above and #1156.
#
# RE-BASELINED by issue #1162. That change added the
# `## Cross-Epic Dependencies (cross_epic_depends_on)` section to the epic skill
# with reference sentences in its manifest, lifecycle, checkpoint, and completion
# sections, and added the `Invoke-EpicCrossReadiness.ps1` grant and two
# paragraphs to the epic agent. Both digests moved. They were recomputed from
# the bytes after the merge of origin/main that brought in #1157, #1160, #1161,
# #1163, #1164, and #1167, so each digest below is the merged result of the
# changes listed above plus #1162. Remediation cycle 1 of #1162 then added the
# status-mapping (D7) paragraph to both surfaces, and both digests moved again;
# they were recomputed after the merge of origin/main that brought in #1156, so
# each digest below is the merged result of #1156 and #1162.
#
# RE-BASELINED by issue #1035 on 2026-11-17. That change added the
# `Write(.dev/epics/**)` and `Edit(.dev/epics/**)` literals to the epic agent
# `tools:` list after `Edit(docs/features/epics/**)`. Only the `tools:` list
# changed, so only the agent digest moved; the skill digest is unchanged and the
# pin stays live for both entries.
#
# RE-BASELINED by issue #1233. That change added the child CI opt-out
# (`child_ci: integration_only`) paragraphs to the epic skill: a list item of
# `## Epic Dependency Manifest`, a paragraph after item 6 of
# `## Epic Integration Branch Lifecycle`, a kickoff paragraph and a paragraph
# after `Epic-child CI verification (issue #1130)` in
# `## Merge-on-Green Kickoff Parameter`, and a paragraph of
# `## Epic-Level Checkpoint`. Only the skill digest moved; the agent digest is
# unchanged and the pin stays live for both entries.
#
# RE-BASELINED by issue #1246. That change added one `Fast mode (issue #1246):`
# paragraph to each of `## Epic Dependency Manifest`,
# `## Merge-on-Green Kickoff Parameter`, `## Merge-Conflict Handling (Fan-In)`,
# `## Early Dependent Starts (early_start)`, and `## Epic-Level Checkpoint` of the
# epic skill. Only the skill digest moved; the agent digest is unchanged and the
# pin stays live for both entries.
#
# RE-BASELINED by issue #1270. That change made `model_budget.fable_policy` in
# `config/orchestration-routing.json` the single authority for the default: the
# `## Model Selection` sentence of the epic skill and a new paragraph of the epic
# agent's `## Delegation Model` section state that every child delegation prompt
# carries the resolved marker line. Both digests moved, and the pin stays live for
# both entries.
#
# RE-BASELINED by issue #1273. That change added the agent memory commit points:
# an additive index paragraph to `## Merge-Conflict Handling (Fan-In)` and an
# agent memory paragraph to `## Epic Integration Branch Lifecycle` of the epic
# skill. Only the skill digest moved; the agent digest is unchanged and the pin
# stays live for both entries.
#
# RE-BASELINED again by issue #1273 for the agent: the epic agent's
# `## Checkpoint Persistence` section gained the agent memory commit duty
# paragraph. Only the agent digest moved in this step, and the pin stays live for
# both entries.
#
# RE-BASELINED by issue #1252. The harness surface sweep of the drm-harness rename
# (epic #1249) replaced the old product's MCP tool-name prefix with
# `mcp__drm-harness__` in both files. Only that token rename moved both digests;
# no other byte changed, and the pin stays live for both entries.
PINNED_FROZEN_SURFACE_HASHES: tuple[tuple[str, str], ...] = (
    (
        ".claude/agents/epic-orchestrator.md",
        "af67b4070bdfed9065e98c3a85c904e4eb5e385b7ba4f1aae1eeff3ccf0f3350",
    ),
    (
        ".claude/skills/epic-orchestrate/SKILL.md",
        "2a6d56329fc8c8a30f4d5399cec2f899afc1d75b8fa76ecbf8c19ae9c895875d",
    ),
)

HOOK_COMMAND_FRAGMENTS: tuple[str, ...] = (
    ".claude/hooks/validate-orchestrator-output.ps1",
    "-CheckpointPath artifacts/orchestration/parallel-orchestrator-state.json",
    "-ArtifactType parallel-orchestrator-state",
)

TEMPLATE_BANNER_FRAGMENTS: tuple[str, ...] = (
    "GENERATED FILE",
    "DO NOT HAND-AUTHOR",
)

KICKOFF_MARKER_FRAGMENTS: tuple[str, ...] = (
    "Parallel mode: true",
    "PR base branch MUST be main",
)

# The epic marker's value is pinned descriptively because a separate criterion
# forbids the epic marker literal from appearing in any delivered runtime file.
KICKOFF_NEVER_CARRIES_FRAGMENTS: tuple[str, ...] = (
    "never carries `Preparation mode: true`",
    "never carries the epic-mode marker line",
    "the marker whose text is `Epic mode` followed by the value `true`",
)

KICKOFF_IDENTITY_FRAGMENTS: tuple[str, ...] = (
    "written literally as `.dev/active/<basename>`",
    "The canonical issue number line",
)

KICKOFF_RESUME_FRAGMENTS: tuple[str, ...] = (
    "committed `plan-path`",
    "resume at atomic execution from that plan rather than re-running "
    "promotion, research, or planning",
)

# Issue #1047: kickoff element 4 carries the admitted plan hash, and the child
# verifies it before any other step.
KICKOFF_PLAN_HASH_FRAGMENTS: tuple[str, ...] = (
    "`plan-hash: <hex>`",
    "before any other step, to run `git rev-parse HEAD:<plan-path>`",
    "`blocked_reason: premise_falsified`",
)

COHORT_BARRIER_FRAGMENTS: tuple[str, ...] = (
    "An item may start only when every conflicting neighbour "
    "(`conflict_edges[]`) that sits in a strictly prior current-generation "
    "cohort has `merge_status` of `merged` or `worktree_removed`",
    "max_concurrency",
    "ascending item-key order",
)

MERGE_ON_GREEN_FRAGMENTS: tuple[str, ...] = (
    "durably confirm pull-request state and check conclusion with "
    "`gh pr view --json state,mergedAt,headRefOid`",
    "merge_status: ci_green",
    "Execute `gh pr merge --merge <PR>`",
    "`.claude/skills/orchestrate/SKILL.md` is **not modified by this feature**",
    "Issue #997 amends `.claude/skills/orchestrate/SKILL.md` for standalone runs only",
)

# Issue #1047: the parent treats "PR open, step 9 pending" as not done and
# re-delegates the child once to resume at the CI green gate.
MERGE_ON_GREEN_TURN_GAP_FRAGMENTS: tuple[str, ...] = (
    "keep `merge_status: pr_open` and treat the item as not done",
    "re-delegate the child once to resume at the CI green gate",
    "`step9_status`",
    "`awaiting_ci`",
)

MERGE_CONFLICT_FRAGMENTS: tuple[str, ...] = (
    "the child halts after three completed attempts",
    "terminal `merge_status: blocked_ci_loop_limit`",
    "Boundary with F8",
    "leaving drift recording in `drift_events[]`, quiesce of admission, "
    "conflict recomputation against the observed radius, and requeue of "
    "the later-started item to F8",
)

BOUNDARIES_RULE_FRAGMENTS: tuple[str, ...] = (
    "is never hand-authored",
    "never the source of the cohort table",
    "The cohort column takes the place of the epic status document's wave column",
)

BOUNDARIES_REGENERATION_FRAGMENTS: tuple[str, ...] = (
    "Run kickoff",
    "Every item `state` or `merge_status` transition",
    "Every cohort transition, meaning every `current_cohort` increment",
    "Every `recolor_generation` increment",
    "Every append to `mutations[]`",
    "Every append to `drift_events[]`",
    "Run completion in `closed` mode, or run close in `open` mode",
)

MERGE_STATUS_ENUM_FRAGMENTS: tuple[str, ...] = (
    "`merge_status` enum has exactly eight members",
    "`not_started`",
    "`worktree_created`",
    "`pr_open`",
    "`ci_green`",
    "`merged`",
    "`worktree_removed`",
    "`blocked_drift`",
    "`blocked_ci_loop_limit`",
)

NEVER_WRITTEN_FRAGMENTS: tuple[str, ...] = (
    "`blocked_drift`",
    "`conflict_edges[]`",
    "`mutations[]`",
    "`drift_events[]`",
)

COMPLETION_FRAGMENTS: tuple[str, ...] = (
    "Every non-withdrawn item has `merge_status` of `merged` or `worktree_removed`",
    "In `open` mode there is no automatic completion",
    "terminates only via `/parallel-close`",
    "No completion condition involves a run-level pull request",
)

F7_BLOCK_REASON_FRAGMENTS: tuple[str, ...] = (
    "EPIC_MERGE_GATE_BLOCKED",
    "EPIC_WORKTREE_REMOVAL_BLOCKED",
)

# One case per section-scoped acceptance criterion, as
# ``(case_id, heading, fragments)``. The case identifier becomes the pytest test
# id, so each criterion reports as its own named test item while the extraction
# and assertion logic is written once.
SECTION_OBLIGATION_CASES: tuple[tuple[str, str, tuple[str, ...]], ...] = (
    ("kickoff-marker-and-main-base", KICKOFF_HEADING, KICKOFF_MARKER_FRAGMENTS),
    (
        "kickoff-never-carries-foreign-markers",
        KICKOFF_HEADING,
        KICKOFF_NEVER_CARRIES_FRAGMENTS,
    ),
    (
        "kickoff-feature-folder-and-issue-number",
        KICKOFF_HEADING,
        KICKOFF_IDENTITY_FRAGMENTS,
    ),
    ("kickoff-resume-at-plan-path", KICKOFF_HEADING, KICKOFF_RESUME_FRAGMENTS),
    (
        "kickoff-plan-hash-verification",
        KICKOFF_HEADING,
        KICKOFF_PLAN_HASH_FRAGMENTS,
    ),
    (
        "cohort-barrier-and-slot-filling-order",
        COHORT_BARRIER_HEADING,
        COHORT_BARRIER_FRAGMENTS,
    ),
    (
        "merge-on-green-parent-executes-merge",
        MERGE_ON_GREEN_HEADING,
        MERGE_ON_GREEN_FRAGMENTS,
    ),
    (
        "merge-on-green-turn-gap-redelegation",
        MERGE_ON_GREEN_HEADING,
        MERGE_ON_GREEN_TURN_GAP_FRAGMENTS,
    ),
    (
        "merge-conflict-exhaustion-and-f8-handoff",
        MERGE_CONFLICT_HEADING,
        MERGE_CONFLICT_FRAGMENTS,
    ),
    (
        "boundaries-generated-projection-rules",
        BOUNDARIES_HEADING,
        BOUNDARIES_RULE_FRAGMENTS,
    ),
    (
        "boundaries-regeneration-list",
        BOUNDARIES_HEADING,
        BOUNDARIES_REGENERATION_FRAGMENTS,
    ),
    (
        "checkpoint-eight-merge-status-values",
        CHECKPOINT_HEADING,
        MERGE_STATUS_ENUM_FRAGMENTS,
    ),
    ("completion-both-run-modes", COMPLETION_HEADING, COMPLETION_FRAGMENTS),
)

RUN_PROCEDURE_FRAGMENTS: tuple[str, ...] = (
    "STOP without delegating anything when that path does not exist",
    "the user must run `/parallel-plan` first",
    "resumes at atomic execution from that item's committed `plan-path` "
    "rather than re-running promotion, research, or planning",
)

# Verbs that mark a sentence of the delivered procedure as prescribing a
# filesystem write. "generate" and "generated" are deliberately excluded: the
# skill uses them for read-from-template sentences ("Generate it from the
# template ...") and for describing the status document as a projection ("is a
# generated projection of ..."), neither of which names a write destination.
WRITE_VERBS: tuple[str, ...] = (
    "write",
    "writes",
    "written",
    "rewrite",
    "rewritten",
    "record",
    "records",
    "recorded",
    "regenerate",
    "regenerates",
    "regenerated",
)

# The closed set of non-parent actors named on this surface, drawn from the
# surface's own actor model. The delivered skill is addressed to
# ``parallel-orchestrator``, so an unattributed write sentence is a parent write;
# a sentence naming one of these actors describes that actor's write instead and
# is therefore not a parent write target.
NON_PARENT_ACTOR_MARKERS: tuple[str, ...] = (
    "child",
    "atomic-executor",
    "parallel-planner",
    "item's own `orchestrator`",
    "hook",
    "F6",
    "F7",
    "F8",
)

# The closed set of prepositions that place a path token in a write-destination
# position on this surface. "from", "of", "as", "at", "in", and "per" are
# deliberately absent: on this surface each of them introduces a read source
# ("populated with ... from `config/orchestration-routing.json`") or a
# textual-appearance description ("written literally as
# `docs/features/active/<basename>`") rather than a write destination.
WRITE_DESTINATION_PREPOSITIONS: tuple[str, ...] = ("to", "into", "under")
