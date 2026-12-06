# Sweep Verification (surface harness)

Timestamp: 2026-12-06T14-11
Command: pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRename.ps1 -Surface harness -DryRun (sh SCRATCH/issue-1252-rename.sh dryrun p1t4); sh SCRATCH/issue-1252-premise.sh p1t4; grep over .mcp.json, .codex/config.toml, scripts/harness-generation/sources/mcp-servers.json, config/harness-parity-matrix.json; git diff 9c174e78a545781ddd76a1835ca65cd977c701ab -- .claude/lib/discovery-validation/DiscoveryAuthority.psm1; sha256sum of the four execution-environment SKILL.md copies
EXIT_CODE: 0
Output Summary: all four rows PASS. Post-sweep dry run: 0 files changed, 0 occurrences, 0 path renames. MCP server key drm-harness and package @danmoisan/drm-harness-mcp present in all three MCP sources; 0 drm-copilot matches in .mcp.json. AD1/AD2 token counts equal the Phase 0 counts. The four brief copies share one SHA-256.

| Row | Check | Observation | Result |
| --- | --- | --- | --- |
| (a) | Tool dry run for `-Surface harness` reports zero remaining rewrites and zero remaining path renames | Files changed 0; Occurrences 0; Path renames 0 (tool exit 0) | PASS |
| (b) | `.mcp.json`, the `[mcp_servers.*]` region of `.codex/config.toml`, and `scripts/harness-generation/sources/mcp-servers.json` hold server key `drm-harness` and package `@danmoisan/drm-harness-mcp`; `config/harness-parity-matrix.json` MCP server entries use `drm-harness`; zero `drm-copilot` matches in `.mcp.json` | `.mcp.json`: key `drm-harness`, args `@danmoisan/drm-harness-mcp`, 0 `drm-copilot` matches. `.codex/config.toml`: `[mcp_servers.drm-harness]`, args `@danmoisan/drm-harness-mcp@2.0.4`, 0 `drm-copilot` matches. `mcp-servers.json`: `"name": "drm-harness"`, `"package": "@danmoisan/drm-harness-mcp"`, 0 `drm-copilot` matches. Parity matrix: entries `claude:mcp-server:drm-harness` and `codex:mcp-server:drm-harness` with `"name": "drm-harness"`; 0 `mcp-server:drm-copilot` or `"name": "drm-copilot"` matches | PASS |
| (c) | Each P0-T2 token count is unchanged; the merge-base diff of `DiscoveryAuthority.psm1` removes no line holding `AuthorityRootSegments` | Matching lines (Phase 0 / now): `urn:drm-copilot:` 338/338, `drm-copilot.dev/schemas/` 11/11, `drm-copilot/test-execution` 18/18, `'drm-copilot', 'test-execution'` 4/4, `AuthorityRootSegments` 6/6, `'drm-copilot', 'discovery'` 6/6, `drmoisan/drm-copilot` 55/55. Removed lines holding `AuthorityRootSegments` in the merge-base diff: 0 | PASS |
| (d) | SHA-256 of `.claude/skills/execution-environment/SKILL.md` and the two bundle copies equals that of `.agents/skills/execution-environment/SKILL.md` | all four: `dbb493dafbf950d8e80ac2e8714e1888f12080b89cc044c95a2d14eee187b788` | PASS |

