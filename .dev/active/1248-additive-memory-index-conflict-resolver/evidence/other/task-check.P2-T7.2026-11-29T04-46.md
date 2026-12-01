# Task Check P2-T7 (issue #1248)

Timestamp: 2026-11-29T04-46
Command: grep -c of resolve_additive_index_conflicts, "scm/title|Source Control title bar", and merge-changes in the three edited files; sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-runtime/copilot-layer-retirement.Tests.ps1
EXIT_CODE: 0
Changed files: extensions/drm-copilot/README.md (## VS Code Commands entry and placement paragraph; ## List MCP Tools list entry and tool paragraph), extensions/drm-copilot/CHANGELOG.md (## [Unreleased] ### Added entry), packages/mcp-server/README.md (## Available Tools paragraph), .dev/active/1248-additive-memory-index-conflict-resolver/evidence/other/pr-release-note.2026-11-29T04-46.md (new)
Selection: Pester copilot-layer-retirement.Tests.ps1, the only contract test that reads the extension README; no test reads the CHANGELOG or the mcp-server README. Markdown has no format, lint, or type-check step in the extension toolchain. Rule: contract tests that read the changed Markdown paths.
Output Summary:
- Token counts: extensions/drm-copilot/README.md tool=2, scm/title or Source Control title bar=1, merge-changes=1; extensions/drm-copilot/CHANGELOG.md tool=1, Source Control title bar=1, merge-changes=1; packages/mcp-server/README.md tool=1. Each entry states that installed MCP clients get the tool only after an extension and MCP package release that carries it; the extension README and CHANGELOG state the three entry points and that the Source Control entries appear only for Git repositories with unmerged paths.
- Pester selection: EXIT_CODE 0 (one launcher exit 75 queue timeout first); merged JUnit tests=24, failures=0.
- The release note file exists with the sentence for the pull-request description (AC-60).
