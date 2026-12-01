# File-size baseline (P0-T3)

Timestamp: 2026-11-30T13-21
Command: wc -l on the five Phase 1 edit targets
EXIT_CODE: 0
Output Summary: All five files are below the 700-line advisory tier; one is above the 500-line guidance tier.

| File | Physical lines | Tier |
|---|---|---|
| tests/scripts/claude-lib/docs/DocsProfileSourceRoot.Tests.ps1 | 94 | below 500 |
| tests/scripts/claude-lib/docs/DocsProfileCommands.Tests.ps1 | 399 | below 500 |
| tests/scripts/claude-lib/docs/Invoke-DocsCommand.Tests.ps1 | 512 | 500 guidance (below 700) |
| .claude/lib/docs/DocsProfileSourceRoot.psm1 | 164 | below 500 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsProfileSourceRoot.psm1 | 164 | below 500 |

Decision: DocsProfileCommands.Tests.ps1 is below 700, so the P1-T2 case is added there and no sibling file is created.
