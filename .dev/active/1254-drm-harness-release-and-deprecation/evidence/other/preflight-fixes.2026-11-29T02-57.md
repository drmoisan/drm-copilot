Timestamp: 2026-11-29T02-57
Plan: .dev/active/1254-drm-harness-release-and-deprecation/plan.2026-11-28T21-24.md

- P0-T2: analyzer finding counts named a source that PoshQC MCP results cannot supply; acceptance now requires a direct Invoke-ScriptAnalyzer run (validator-blind class: MCP results carry no output).
- P4-T1: same correction for the final static artifact.
- P3-T1: acceptance asserted only the literal `npm deprecate`; added the single-line token `drm-harness-mcp instead` so the verbatim message is asserted (design check, spec B5).
- P3-T2: spec B5 requires the pointer to name the issue, not a file path; acceptance now also asserts the absence of `release-and-deprecation`.
- P3-T3: spec B6 requires bullets to name the issue; acceptance now asserts `#1249` or `#1254` in each new bullet.
