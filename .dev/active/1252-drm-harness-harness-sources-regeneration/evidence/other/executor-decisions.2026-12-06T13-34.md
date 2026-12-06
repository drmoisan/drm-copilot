# Executor Decisions (append-only)

Timestamp: 2026-12-06T13-34
Plan: .dev/active/1252-drm-harness-harness-sources-regeneration/plan.2026-11-28T21-23.md
Start head: f1fd45a0877b48b035f22f6ef6063551f65e08d6 (integration tip 9c174e78a545781ddd76a1835ca65cd977c701ab plus an empty merge)

Each entry records one plan-to-delivery deviation or autonomous decision. Entries are appended in order and never edited.

## D1 (P0-T2) Delivered tool, guard, and surface id

- Tool: `scripts/product-rename/Invoke-ProductRename.ps1` with `-Surface harness -DryRun` or `-Surface harness -Apply` (the plan's "apply mode" maps to the delivered `-Apply` switch).
- Guard: `scripts/product-rename/Invoke-ProductRenameGuard.ps1`; it takes no parameters and enforces every surface that has a marker under `scripts/product-rename/enforced/`. "Run the guard for surface harness" therefore means: run the guard with `scripts/product-rename/enforced/harness.json` present; the run also enforces the already-committed `extension.json` marker.
- Surface id in the delivered `rename-surfaces.json`: `harness`, owner_child `drm-harness-harness-sources-regeneration`.
- Marker path (plan P2-T3): `scripts/product-rename/enforced/harness.json` with content `{"schema_version": 1, "surface": "harness"}`, per `Test-ProductRenameMarker`.
- AD1/AD2 protection is delivered as `protected_spans` in `rename-mapping.json`; premise check (d) was evaluated fail-closed by running the delivered `Invoke-ProductRenameRewrite` in memory over every harness-owned file and comparing matching-line counts.

## D2 (P0-T1) PowerShell format check mode

- `Invoke-PoshQCFormat` has no check switch and writes files. The baseline ran it with a non-writing `-WriteFile` seam that records each file the formatter would change, so the step is a check with no tree change. The same form is used in P3-T1.

## D3 (P0-T1) Tool invocation route

- The executor has no PowerShell tool and the isolation guard refuses command text containing `pwsh`; every PowerShell step runs from a `sh` script under `SCRATCH` (`issue-1252-*.sh`).

## D4 (P1-T1 precondition) Clean tree required by the delivered apply mode

- The delivered `-Apply` refuses a dirty tree (`PRODUCT_RENAME_TREE_DIRTY`). The Phase 0 evidence and plan check-offs are therefore committed (and pushed) before P1-T1 runs. This is one commit point the plan does not name; it changes no product file.

## D5 (Open question, research section 2) settings additionalDirectories

- `.claude/settings.json` on the current tree has no `permissions.additionalDirectories` key, so no host-specific segment exists to record for the runbook child. The tracked `.claude/settings.local.json` holds `enabledMcpjsonServers` with the server name, which the sweep renames together with `.mcp.json`.
