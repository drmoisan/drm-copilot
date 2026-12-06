# Preflight Fixes: remediation plan R1 (#1272)

Timestamp: 2026-12-05T05-09
Plan: .dev/active/1272-privacy-followups/remediation-plan.2026-12-05T04-34.md

## Fixes (task text only; no task added, removed, or reordered)

1. [P1-T5] Existing-test disposition completeness. The task changes the NFC-skip predicate of `normalizePrivacyComparableText` (`UNPAIRED_SURROGATE` replaced by `NFC_SKIPPED`), which the existing Jest case `passes an unpaired surrogate through and leaves the text uncomposed` asserts, and the corpus cases gain entries. Added the dispositions: the surrogate case is unchanged (an unpaired surrogate still skips NFC), and the two corpus cases are unchanged in code with identical results for the existing vectors.
2. [P1-T6] Existing-test disposition completeness. The task renames and widens the PowerShell NFC-skip helper, which the existing Pester case `passes an unpaired surrogate through and leaves the text uncomposed` asserts. Added it to the unchanged-and-passing list with the reason.

## Substantive defects returned (not fixed in place)

- RD5 / [P1-T5] / Pre-Mortem `CI-only behavior`: the two Jest pin cases compare the committed data with the running Node's Unicode version and case data, but `.github/workflows/publish-extension.yml` (triggered on pull requests that touch `extensions/drm-copilot/**`, on `v*` tags, and on dispatch) and `.github/workflows/publish-mcp-npm.yml` run the extension Jest suite on Node 20, whose Unicode version is not 17.0. RD7 excludes `.github/` changes and the execution-environment brief states that release-publishing runtime pins remain unchanged, so the design must change; see the preflight return.
