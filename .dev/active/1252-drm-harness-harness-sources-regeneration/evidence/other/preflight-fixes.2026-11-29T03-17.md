# Preflight Fixes (round two)

Timestamp: 2026-11-29T03-17
Plan: .dev/active/1252-drm-harness-harness-sources-regeneration/plan.2026-11-28T21-23.md
Mode: preparation-mode single-pass preflight, round two (no task executed, no checkbox changed). The round-one record `preflight-fixes.2026-11-29T03-03.md` is unchanged.

## Fix 1 - [P0-T2] AD2 token literals did not match the code form

- Defect class: literal form of an asserted token (validator-blind); intent unambiguous.
- Before: check (d) named the AD2 lock-directory token only in its prose form `drm-copilot/test-execution`. The lock directory is built in code by `[System.IO.Path]::Join($base, 'drm-copilot', 'test-execution')` in `test-execution-lock.ps1` (`.claude/hooks/`, `.codex/hooks/`, and the bundle copies), and the authority root by `@('drm-copilot', 'discovery')`, which also appears in `DiscoveryAuthority.psd1` and the bundle copies. A rewrite of either code literal would pass (d) and the P1-T4 (c) count comparison.
- Change: (d) now also names the code form `'drm-copilot', 'test-execution'` and the value form `'drm-copilot', 'discovery'`. P1-T4 (c) compares the count of every P0-T2 token, so it covers the added forms without a text change.
- Meaning kept: the assertion is still that the AD2 lock directory and authority-root segments are not rewritten. The change corrects the spelling of the asserted tokens to the form the tree holds.
- Source: a search of the tree for `'drm-copilot', 'test-execution'` and `'drm-copilot', 'discovery'`.

## Fix 2 - [P0-T4] and [P3-T3] branch figures had no JSON report source

- Defect class: validator-blind coverage-reporter defect (branch figures come from the JSON report, not the terminal column).
- Before: P3-T3 compares line and branch values "read from the JSON report" with the `Phase 0 baseline`, but neither gate command named a JSON report or branch coverage, and P0-T4 recorded only "per-file coverage" of the module.
- Change: both gate commands now name branch coverage and a JSON report; P0-T4 records per-file line and branch coverage of `scripts/dev_tools/orchestration_handoff_contract_support.py`, with branch figures read from the JSON report.
- Meaning kept: the compared module, thresholds, and no-drop condition are unchanged.

## Fix 3 - [P3-T2], [P3-T4], [P3-T6] scope diff anchored on origin/main

- Defect class: stale anchor (scope ref); intent unambiguous.
- Before: the three tasks derived "changed since" and the self-review diff from the merge base of `origin/main` and `HEAD`. This branch starts from `epic/drm-harness-rename-integration`, which already holds the wave-0 and wave-1 deliveries (including the extension folder move), so that diff lists files this child does not change. P3-T2 would then compare per-file coverage for files that have no `Phase 0 baseline` row (P0-T3 records the files the P0-T2 report lists).
- Change: the three tasks now anchor on the merge base of `origin/epic/drm-harness-rename-integration` and `HEAD`, the same anchor P1-T1 row (2) uses and this child's pull-request base.
- Meaning kept: each task still asserts over this child's own changes.

## Fix 4 - Open Questions / Notes: host path in an artifact

- Defect class: evidence rule (no absolute path or host data in an artifact).
- Before: the note said P1-T1 "records it", where "it" is a host-specific `permissions.additionalDirectories` entry.
- Change: P1-T1 records the key name and the rewritten segment, never the host path value.
- Meaning kept: the runbook child still receives the report.
