# `drm-harness-harness-sources-regeneration` — User Story

- Issue: #1252
- Owner: drmoisan
- Status: Draft
- Last Updated: 2026-11-29

## Story Statement

- As the repository maintainer, I want every hook matcher, permission rule, and agent tool list in the harness to name `mcp__drm-harness__*` tools, with generated files rebuilt from sources, so that enforcement and permissions keep working after the MCP server key is renamed and no generated file drifts from its source.
- As a destination-repository user, I want the bundle copies under `extensions/drm-harness/resources/` to carry the same renamed names as the repository's own harness, so that a later push-down delivers hooks, permissions, and MCP configuration that agree with the renamed server.

## Problem / Why

The harness surfaces and their bundle copies reference `drm-copilot` and `mcp__drm-copilot__*` tool names. Owner decision D1 renames the MCP server key to `drm-harness`, which changes the prefix of every tool name. A matcher, permission entry, or tool-list entry that keeps the old prefix no longer matches: enforcement hooks fail open and permitted tools are denied. See `spec.md` and `research/research.2026-11-29T02-45.md` §4.

## Personas & Scenarios

- Persona: repository maintainer
  - Owns the harness sources, the generator, and the hook test suites.
  - Cares that generated files change only through sources and the generator, and that each enforcement hook is proven by tests.
  - Constraint: the working session runs on `main`'s harness until merge, so the new names cannot be exercised live.
- Scenario: maintainer verifies the rename
  - After the tool run and regeneration, the maintainer runs the generator check, the Codex variant check, the tool dry run, and the guard for surface `harness`.
  - The maintainer runs the Pester and pytest selections, including the new matcher test file.
  - Expected outcome: no drift, zero remaining rewrites, a passing guard, and passing tests that show each matcher accepts the new names and rejects the old prefix and foreign servers.
- Persona: destination-repository user
  - Receives harness files through push-down from the installed extension.
  - Cares that pushed-down hooks, permissions, and MCP configuration name the same server.
  - Constraint: converting existing destination server keys is the push-down child's responsibility.
- Scenario: destination receives the renamed bundle
  - After the epic merges and the extension is rebuilt, a push-down copies the bundle into the destination.
  - Expected outcome: the bundle `.mcp.json` uses server key `drm-harness`, and the bundle hook registries and permission rules name `mcp__drm-harness__*`.

## Acceptance Criteria

- [x] `scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` reports no drift and `scripts/dev_tools/generate_codex_agent_variants.py --check` passes after regeneration.
- [x] The tool dry run for `-Surface harness` reports zero remaining rewrites, the harness guard marker exists, and the guard passes for the surface.
- [x] `tests/scripts/claude-hooks/mcp-tool-name-matchers.Tests.ps1` shows, for each matcher that needs a test, a match on an `mcp__drm-harness__` name and no match on the `mcp__drm-copilot__` prefix or a foreign server; the hook suites pass locally, and the Linux hook suites are pending integration CI.
- [x] Every `mcp__*` entry in `.claude/settings.json` permission rules and in the Claude and Codex agent tool lists uses `mcp__drm-harness__`.
- [x] The MCP server key is `drm-harness` (package `@danmoisan/drm-harness-mcp`) in `.mcp.json`, `.codex/config.toml`, and `scripts/harness-generation/sources/mcp-servers.json`, and in their bundle copies under `extensions/drm-harness/resources/`.
- [x] Bundle copies under `extensions/drm-harness/resources/` are byte-identical to their sources where the parity matrix and the push-down resource contract tests require it.
- [x] The data-format identifiers and machine-state paths kept by decisions AD1 and AD2 in `spec.md` remain unchanged.

## Non-Goals

- Sweeping residual paths outside the harness surface.
- Converting destination `.mcp.json` keys, matchers, or permission rules (push-down child).
- Moving the extension folder or renaming extension code (extension child).
- Publishing or deprecating listings (release child, after merge).
- Renaming the GitHub repository, local folder, or memory directory (owner action and runbook child).
