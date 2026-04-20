---
name: fill-feature-docs
description: Invoke the prd-feature worker to produce feature-document outputs from issue and research inputs.
---

# Fill Feature Docs Skill

This direct-use wrapper delegates feature-document work to the `prd-feature` worker.

## Preconditions (verify before delegating — hard stop if not met)

Before delegating to `prd-feature`, verify all of the following. If any condition fails, stop immediately without delegating and without producing any files:

1. The user's request identifies a specific feature short-name or feature folder.
2. An active feature folder exists at `docs/features/active/<feature>/`.
3. `docs/features/active/<feature>/issue.md` is present in that folder.

If any condition is not met, output the following and stop:

```
Hard stop: /fill-feature-docs cannot proceed.

Required: docs/features/active/<feature>/issue.md
Status: not found

The feature must be promoted from docs/features/potential/ to an active folder and
assigned a GitHub issue (which creates issue.md) before /fill-feature-docs can run.

Next steps:
  1. Promote the potential feature to a GitHub issue using the feature promotion workflow.
  2. Create docs/features/active/<feature>/issue.md with the issue details.
  3. Re-invoke /fill-feature-docs once issue.md is present.
```

Do not pass a potential feature file as a substitute for an active folder with issue.md. Do not delegate to `prd-feature` when preconditions are unmet.

## Inputs

- `docs/features/active/<feature>/issue.md` (required)
- `docs/features/active/<feature>/research.md` (optional, if research has been run)
- Existing spec and user-story files when present (for revision runs)

## Output Paths

- `docs/features/active/<feature>/spec.md`
- `docs/features/active/<feature>/user-story.md`

## Worker Routing

- Worker: `prd-feature`
