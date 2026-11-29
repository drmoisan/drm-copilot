# Preflight Fixes

Timestamp: 2026-11-29T03-06
Plan: .dev/active/1255-drm-harness-rename-runbook/plan.2026-11-28T21-24.md

- P1-T6: acceptance said "seven headings"; the task creates eight (`## Troubleshooting`, six level-three headings, `## References`). Count corrected to eight and the eight headings named.
- P1-T3: added the token `ruleset` to the Stage 2 range assertion; the task text requires the ruleset owner check (spec item 9.3 in the Stage 2 verification) and no assertion covered it.
- P1-T4: added the token `codex mcp list` to the Stage 5 range assertion; the task text requires it and the spec states Stage 5 verification with it.
- P1-T5: the `codex mcp list`, `remote.origin.url`, and `extensions.worktreeConfig` literals are now searched inside the `## Verified Facts` range and the six `Unverified 9.` labels inside the `## Unverified Items` range, so a misplaced statement fails.

Closure check of the earlier design-check defects: Stage 0 to Stage 5 range tokens, the Ordering Table header tokens (`Precondition`, `Reversible by`), and the six Placeholder Legend placeholders are asserted in P1-T1 to P1-T4 and carried by the P0-T3 structure script description. The added tokens are ASCII, contain no host path, are not in the tone word list, and use only allowed angle tokens, so they are satisfiable together with the host-path, bare-name filter, angle-token, and tone checks.
