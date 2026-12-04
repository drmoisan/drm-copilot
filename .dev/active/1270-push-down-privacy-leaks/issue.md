# push-down-privacy-leaks (Issue #1270)

- Date captured: 2026-12-03
- Author: repository owner
- Status: Promoted -> .dev/active/1270-push-down-privacy-leaks/ (Issue #1270)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #1270
- Issue URL: https://github.com/drmoisan/drm-copilot/issues/1270
- Last Updated: 2026-12-04
- Work Mode: full-bug

## Summary

Push-down copies machine-specific and personal data from the harness sources into destination repositories: an absolute home-directory path in the pushed-down `.claude/settings.json`, absolute home paths in skill examples, the git user name stamped by the potential-entry templates, and absolute paths in push-down records. Plans also reference policy audit templates that push-down never delivers, and the `fable_policy` default is stated inconsistently between the orchestrate skill and `config/orchestration-routing.json`.

## Environment

- OS/version: any; found in a public destination repository whose privacy scan baselines these findings as "fix in the source repository of the push-down".
- Python version: not applicable.
- Command/flags used: `push_down_claude_customizations`, `push_down_codex_and_agents_customizations`, `push_down_copilot_customizations`, `new_potential_entry`, `new_potential_bug_entry`.
- Data source or fixture: the bundles under `extensions/drm-copilot/resources/`.

## Steps to Reproduce

1. Push down the Claude customizations into a destination repository.
2. Inspect the destination `.claude/settings.json` `permissions.additionalDirectories`, `.claude/skills/cleanup-merged-worktrees/SKILL.md` worktree_path examples, and `artifacts/claude-customizations/push-down-*.json`.
3. Create a potential entry with `new_potential_entry` or `new_potential_bug_entry` and read its `- Author:` line.

## Expected Behavior

No file written into a destination contains an absolute path under a user home directory, a personal email address, or the author's git user name. Records use repository-relative paths and a placeholder for the source bundle root.

## Actual Behavior

1. Pushed-down `.claude/settings.json` holds an `additionalDirectories` entry of the form `c:\Users\<user>\repos\drm-copilot\.claude\skills\execute-hard-lock`.
2. `.claude/skills/cleanup-merged-worktrees/SKILL.md` has two `worktree_path` examples of the form `C:/Users/<user>/repos/drm-copilot/.claude/worktrees/agent-...`; other skill, rule, agent, and hook files in `.claude`, `.agents`/`.codex`, and `.github` may carry the same pattern (for example `test-execution-policy/scripts/TestCadenceDiagnostic.psm1`).
3. The potential-entry templates write `- Author: <git config user.name>`, which flows into issue bodies and committed feature documents.
4. Push-down records under `artifacts/claude-customizations/push-down-*.json` (and the records of the other two publishers) store absolute source and destination paths that include the user's home directory.
5. Atomic plans read `.dev/templates/policy_audit/` in their final self-review task, but push-down does not create that folder in a destination.
6. The orchestrate skill gives `disabled` as the `fable_policy` default when a delegation carries no marker, while `config/orchestration-routing.json` may say `available`; child orchestrators of one epic wrote routing receipts with different values.

## Logs / Screenshots

- [ ] Attached minimal logs or screenshot
- Snippet: not attached; the defects are visible in the source files listed above.

## Impact / Severity

- [ ] Blocker
- [x] High
- [ ] Medium
- [ ] Low

## Suspected Cause / Notes

Owner request (2026-12-03), scope summary:

- Fix the sources and the bundle copies under `extensions/drm-copilot/resources/`, then run `scripts/harness-generation/Invoke-HarnessGeneration.ps1` and its `-Check` mode so generated files do not drift. Generated files change only through their sources.
- Item 1: remove the `additionalDirectories` entry from the pushed-down settings, or derive it at install time from the destination's own location; keep it out of the bundle copy.
- Item 2: replace absolute home paths with a neutral placeholder such as `<repo-root>/.claude/worktrees/agent-0f1c2d`; search every skill, rule, agent, and hook file in all three surfaces and fix each occurrence.
- Item 3: write a neutral default (`repository owner`) and allow an explicit override parameter or a repository-level setting for teams that want a name.
- Item 4: store repository-relative paths and a placeholder for the source bundle root.
- Item 5: either publish the policy audit templates with the push-down, or change the plan contract so the task resolves them only through `resolve_policy_audit_template_asset`.
- Item 6: make `config/orchestration-routing.json` the single authority for the `fable_policy` default, state that in the orchestrate skill, and have `epic-planner` and `epic-orchestrator` pass the resolved value in every child delegation prompt.
- Regression guard: a CI check, and a check in each publisher before it writes a bundle, that fails when any file to be pushed down contains an absolute path under a user home directory (Windows drive-letter paths under `\Users\` or `/Users/`, and `/home/<name>/`), an email address other than a noreply address, or the value of `git config user.name`. Tests use synthetic values only.
- Gate evaluations, without weakening any gate by default: (a) a documented small-change route for adding one non-code root file (for example `LICENSE`) through the preimplementation gate with an issue and a minimal checkpoint; (b) allowing `git worktree remove` for a worktree that no epic or parallel checkpoint recorded, when its branch has no commits beyond its base and no checkpoint references it.
- Constraints: no personal data in any committed file, test, or example; work on a branch and open a pull request.

## Proposed Fix / Validation Ideas

- [x] Unit coverage areas: the privacy guard (synthetic home paths, emails, user names; noreply allowed), push-down record path shape, potential-entry author default and override, settings bundle content.
- [x] Integration scenario to retest: a push-down into a scratch destination produces no guard finding; generator `-Check` reports no drift.
- [ ] Manual verification notes

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
