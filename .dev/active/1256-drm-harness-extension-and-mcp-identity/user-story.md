# drm-harness-extension-and-mcp-identity — User Story

- Issue: #1256
- Parent: epic #1249 (`drm-harness-rename`)
- Owner: drmoisan
- Status: Draft
- Last Updated: 2026-11-29
- Spec: `.dev/active/1256-drm-harness-extension-and-mcp-identity/spec.md`

## Story Statement

- As an existing extension user, I want my values under the old `drmCopilotExtension.*` settings keys copied to the new `drmHarnessExtension.*` keys once, so that the renamed extension keeps my configured script and executable paths without manual edits.
- As a user with keybindings, tasks, or scripts that call old command ids, I want each old id to keep working for one release and to tell me its replacement, so that I can update my references without a sudden failure.
- As a maintainer of downstream children of epic #1249, I want a fixed identity contract (folder, extension id, npm package, server key, command and settings prefixes) and a recorded server-key transition decision, so that the harness, push-down, and release work cites stable values.

## Problem / Why

Owner decision D1 renames the VS Code extension id and folder, the npm package, command ids, and settings keys. VS Code treats `DanMoisan.drm-harness` as a new extension, so it sees neither the old extension's state nor the old command ids. Existing users have settings under the old keys and keybindings or scripts that call the old command ids.

## Personas & Scenarios

- Persona: existing extension user
  - Uses the worktree-session commands with a custom `preClaudeScriptPath`, `postCodexScriptPath`, or `codexExecutablePath`.
  - Cares that the renamed extension behaves as before.
  - Constraint: may have values at user (Global) scope, in workspace settings, or in folder settings of a multi-root workspace.
- Persona: automation author
  - Has keybindings, `tasks.json` entries, or scripts that run `drmCopilotExtension.*` commands, sometimes using the return value.
  - Cares that calls keep returning the same result and that a replacement is named.
- Persona: downstream child maintainer (harness, push-down, release)
  - Needs the renamed identity values and the P4 decision to plan the configuration conversion and publication.

- Scenario: settings carried forward
  - The user installs `DanMoisan.drm-harness` and opens a workspace.
  - On activation, the extension finds an old Global value with no new Global value and copies it; it does the same at Workspace scope.
  - A new key the user already set is left unchanged.
  - In a multi-root workspace, a folder-level old value is reported in the output channel as not migrated, because the keys are window-scoped.
  - Markers record completion per scope; a later activation does not copy again, so a user who clears a new key does not get the old value back.
  - If a write fails, the failure is logged with key and target, and the next activation retries.
- Scenario: old command id invoked
  - A keybinding runs `drmCopilotExtension.collectPrContext`.
  - The alias runs `drmHarnessExtension.collectPrContext` with the same arguments and returns its result.
  - A non-modal warning names the old and new id, and an output-channel line records the call.
- Scenario: both extensions installed
  - The old extension `DanMoisan.drm-copilot` is still installed.
  - The new extension registers no aliases and writes one output-channel line explaining why; the settings migration still runs.

## Acceptance Criteria

Criteria marked "pending integration CI" are verified on the integration PR under `child_ci: integration_only`.

- [x] US-AC-1: Activation with an old Global value and no new Global value results in a Global `update` of the new key with the old value.
- [x] US-AC-2: Activation with an old Workspace value and no new Workspace value results in a Workspace `update` of the new key with the old value.
- [x] US-AC-3: Activation with both old and new values set at a target leaves the new value unchanged.
- [x] US-AC-4: Activation in a multi-root workspace with an old folder-level value writes an output-channel line reporting it as not migrated and performs no folder-level write.
- [x] US-AC-5: A second activation after a successful migration performs no settings `update`.
- [x] US-AC-6: After an `update` rejection, the next activation retries that scope.
- [x] US-AC-7: No activation writes or clears an old `drmCopilotExtension.` settings key.
- [x] US-AC-8: Invoking any old command id runs the matching `drmHarnessExtension.` command with the same arguments and returns its result.
- [x] US-AC-9: Invoking an old command id shows a non-modal warning naming the old and new id.
- [x] US-AC-10: No old command id appears in the Command Palette contributions.
- [x] US-AC-11: With `DanMoisan.drm-copilot` installed, activation registers no old command id and completes without error.
- [ ] US-AC-12: The extension README states that the old command ids are deprecated and removed in the next release.
- [ ] US-AC-13: The spec records the server-key transition decision, its rationale, and its consequences for the push-down, harness, release, and runbook children.
- [ ] US-AC-14: The spec states the downstream identity contract values for folder, extension id, npm package, server key, command prefix, and settings prefix.
- [ ] US-AC-15: The extension installs as `DanMoisan.drm-harness` from a package built from `extensions/drm-harness` (pending integration CI).
- [ ] US-AC-16: The MCP package builds as `@danmoisan/drm-harness-mcp` (pending integration CI).

## Non-Goals

- Publishing the new Marketplace and npm listings or deprecating the old ones (release child).
- Answering MCP requests under the old server key `drm-copilot`.
- Migrating folder-level values in multi-root workspaces.
- Removing old settings values from settings files.
- Renaming CI workflow files, workflow names, or job ids.
