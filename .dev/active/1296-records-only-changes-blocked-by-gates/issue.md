# records-only-changes-blocked-by-gates (Issue #1296)

- Date captured: 2026-12-10
- Author: repository owner
- Status: Promoted -> .dev/active/1296-records-only-changes-blocked-by-gates/ (Issue #1296)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #1296
- Issue URL: https://github.com/drmoisan/drm-copilot/issues/1296
- Last Updated: 2026-12-10
- Work Mode: full-bug

## Summary

An agent can file and promote an issue through the MCP tools, but it cannot commit, push, open a pull request for, or merge the resulting record files without the owner running commands by hand. The pre-implementation gate, the pr-author delegation check, the pull-request gate, and the merge gate all assume every change belongs to a full orchestration with a checkpoint. A records-only change has no checkpoint, so each gate denies it.

## Environment

- OS/version: any
- Python version: not applicable
- Command/flags used: `potential_to_issue` followed by `git -C <worktree> add -- .dev/potential`, `git -C <worktree> commit -m <message>`, `gh pr create`, and `gh pr merge`
- Data source or fixture: a worktree branched from `main` with no orchestration checkpoint

## Steps to Reproduce

1. In a worktree branched from `main`, create and promote potential entries with `new_potential_entry` or `new_potential_bug_entry` and `potential_to_issue`.
2. Stage and commit the new and moved files under `.dev/potential/`.
3. Open a pull request for the branch, and merge it after CI passes.

## Expected Behavior

An agent completes the whole intake without the owner: stage, commit, push, open the pull request through `pr-author`, and merge on green CI. The same holds for a documentation or evidence follow-up inside the folder of a feature whose orchestration has finished or merged.

## Actual Behavior

On 2026-12-10 the owner had to run the commit, push, and `gh pr create` for promotion records of issues #1287-#1294 (pull request #1295), and the commit, push, and `gh pr create` for two runbook follow-ups in a merged feature folder (pull requests #1284 and #1285).

| Step | Gate | Cause |
| --- | --- | --- |
| Commit | `enforce-orchestration-preimplementation-gate.ps1`, bookkeeping leg (`enforce-orchestration-preimplementation-gate-bookkeeping.ps1`) | The leg requires at least one path under a declared bookkeeping root (decision D14), and the default declared roots are only `.claude/agent-memory/`. A commit whose paths are all in the issue #539 trees (`.dev/potential/`, `.dev/active/`, and the others) keeps the deny. Without a checkpoint the leg derives no worktree root, so a commit that names no paths is denied without reading the staged index. Staging alone is sometimes admitted by the issue #539 exemption and was once denied for a reason not yet traced. |
| pr-author delegation | `enforce-model-routing-receipt.ps1` | Admits a checkpoint-free `Agent(pr-author)` only for the cleanup consolidation branch. |
| `gh pr create` | `enforce-pr-author-skill.ps1`, docs-only exemption (`enforce-pr-author-skill.docs-only.ps1`, rule E7) | The exemption requires every changed path to start with `docs/`; `.dev/` records do not qualify. |
| `gh pr merge` | `enforce-epic-merge-gate.ps1` and its standalone-authorization branch | Requires a checkpoint `pr_gate` record or a `standalone_merge_authorizations` record tied to an issue; a records pull request has neither. |

The orchestrate skill documents `git commit -m <msg> -- <paths>` for a docs follow-up of a merged standalone feature, and the gate denies that route as well.

## Logs / Screenshots

- [ ] Attached minimal logs or screenshot
- Snippet: `PREIMPLEMENTATION_GATE_BLOCKED: Implementation operations require artifacts/orchestration/orchestrator-state.json to contain issue number, feature folder, route metadata, lifecycle readiness, and checkpoint state before implementation begins.`

## Impact / Severity

- [ ] Blocker
- [x] High
- [ ] Medium
- [ ] Low

## Suspected Cause / Notes

The repository already classifies these changes in one place: `.claude/lib/review-verdict/Invoke-ReviewVerdictStatus.ps1` has `-Mode PromotionPr` (a `feature/<name>-<number>` or `bug/<name>-<number>` branch whose diff adds one new `.dev/active/<name>-<number>/` folder and otherwise touches only `.dev/potential/`) and `-Mode RecordsPr` (a diff of only `.dev/` records, not templates, and `.claude/agent-memory/`). None of the four gates uses that classification.

## Proposed Fix / Validation Ideas

- [ ] Add one shared records-only classifier (PowerShell, on the Claude and Codex hook surfaces and their bundle mirrors) that accepts a change only when every changed path is an intake record under `.dev/potential/` (including `promoted/`), one new `.dev/active/<number>-<name>/` folder created by promotion, or a document or evidence file inside an existing `.dev/active/` feature folder whose orchestration has finished or merged. Templates under `.dev/templates/` and every non-`.dev/` path stay excluded. Reuse or share the logic of the review-verdict `PromotionPr` and `RecordsPr` modes rather than writing a second definition.
- [ ] Pre-implementation gate: admit `git add` and `git commit` when every named or staged path is records-only, resolving the worktree from the `git -C` operand instead of a checkpoint.
- [ ] `enforce-model-routing-receipt.ps1`: admit `Agent(pr-author)` for a records-only branch, identified by the `branch:` label, as it already does for the cleanup consolidation branch.
- [ ] `enforce-pr-author-skill.ps1`: treat a records-only diff like a `docs/`-only diff in the checkpoint preflight; the body, receipt, and five receipt checks stay required.
- [ ] Merge gate: admit `gh pr merge --merge --match-head-commit <head>` for a records-only pull request whose CI is green on that head, with no checkpoint or authorization record.
- [ ] Update the orchestrate, feature-promotion-lifecycle, and pr-author skills so the documented routes match the gates.
- [ ] Tests for every leg: records-only paths admitted; any code, test, configuration, hook, template, or workflow path denied; a mixed change denied; a feature folder with a live orchestration not treated as a finished one.
- [ ] Every other gate behavior stays unchanged. The release version-bump pull request is out of scope.

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
