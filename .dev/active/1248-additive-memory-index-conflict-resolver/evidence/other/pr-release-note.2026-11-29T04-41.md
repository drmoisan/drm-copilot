# Pull Request Release Note (issue #1248, AC-60)

Timestamp: 2026-11-29T04-41

Release sentence for the pull-request description:

Installed MCP clients receive `resolve_additive_index_conflicts` only after an extension and MCP package release that carries it is installed; until then the orchestrate, parallel-orchestrate, and cleanup-merged-worktrees skills run their existing conflict procedure unchanged.
