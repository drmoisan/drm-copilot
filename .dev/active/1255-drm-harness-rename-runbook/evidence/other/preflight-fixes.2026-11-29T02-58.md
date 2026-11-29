# Preflight Fixes

Timestamp: 2026-11-29T02-58
Plan: .dev/active/1255-drm-harness-rename-runbook/plan.2026-11-28T21-24.md

- P0-T2: drive-letter pattern tightened to `(^|[^A-Za-z])[A-Za-z]:[/\\]` and a `https://` negative control added. The earlier pattern matched `s:/` inside any `scheme://` URL, which the runbook References section could contain.
- P0-T2: tone controls now cover each of the eight tone words (one line each); `easily` had no control line.
- P0-T3: each check script fails with `FAIL: runbook missing` on an absent or empty argument. Without this the hostpath and tone scripts would exit 0 on an absent file, making the stated expected failure unsatisfiable.
- P1 preamble: runbook is ASCII only, has no exclamation mark, no `scheme://` URL, and angle brackets only for the eight allowed tokens, so the P0-T3 patterns are satisfiable by the specified content (spec quotes `<old path>` in Stage 5).
- P1-T2: acceptance tokens assigned to the stage range that holds them (Stage 0: `npm view`, `@danmoisan/drm-harness-mcp`; Stage 1: the other four).
- P2-T6: added `git add` of the two pathspecs before the commit, because `git commit` by pathspec fails on untracked files.
