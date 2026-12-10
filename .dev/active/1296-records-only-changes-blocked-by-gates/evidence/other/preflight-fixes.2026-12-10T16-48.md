# Preflight Fixes (round 2)

Timestamp: 2026-12-10T16-48
Plan: .dev/active/1296-records-only-changes-blocked-by-gates/plan.2026-12-10T10-42.md

Confirming preflight after the single permitted planner revision. Each entry is an in-place correction of task text. No task was added, removed, or reordered. The round-1 record `preflight-fixes.2026-12-10T16-35.md` is not edited.

1. [P2-T1] | design-check row clarification | The folder row "an R3 folder absent from it decline" contradicted D-1296-5 condition 1 for a folder under `completed/`, which is finished without being on `origin/main`. The row now states that an R3 folder under `active/` absent from `origin/main` declines and that an R3 follow-up under `completed/<F>/` absent from `origin/main` and held by no open checkpoint is allowed.
2. [P2-T1] | design-check row clarification | The R2 row group did not cover the D-1296-8 clause that `<F>` must carry an issue number. It now also states that a new folder whose name carries no issue number (example `.dev/active/notes/issue.md`, absent from `origin/main`) is not allowed.
3. [P2-T1] | design-check row clarification | The R1 admitted row did not name the `potential/promoted/` subpath that D-1296-8 includes and that promotion writes. The admitted rows now name it.
4. [P3-T4] | stale anchor | `enforce-pr-author-skill.ps1` has no line labelled E7; its E7 description is the docs-only exemption block's "every listed path starts with docs/" sentence and its `DOCS_ONLY_EXEMPTION_NON_DOCS_PATH` line. The task now names those lines, and the `E7 DOCS_ONLY_EXEMPTION_NON_DOCS_PATH` line in `enforce-pr-author-skill.docs-only.ps1`.
5. [P4-T2] | stale anchor | The AC-18 contract rows now refer to the header lines that [P3-T4] names, so the rows read the same lines in `enforce-pr-author-skill.ps1`.
6. [P4-T1] | stale anchor | `.agents/skills/orchestrate/SKILL.md` has no `## Epic Mode Bounded Return` heading and no `### Adding One Non-Code Root File` subsection. In that twin and its bundle the standalone merged-feature sentence sits in the merged-feature follow-ups paragraph under `## Pre-Implementation Gate`. The task now names that location for the `.agents` twin and limits the non-code-root pointer to the `.claude` copy and its bundle.
