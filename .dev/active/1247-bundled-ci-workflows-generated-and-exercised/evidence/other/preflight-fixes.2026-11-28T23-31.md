# Preflight Fixes

Timestamp: 2026-11-28T23-31
Plan: .dev/active/1247-bundled-ci-workflows-generated-and-exercised/plan.2026-11-28T17-43.md
Validator: `env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.validate_orchestration_artifacts plan <plan>` exited 0 before and after these fixes.

Each fix edits task text only. No task was added, removed, or reordered.

1. [P1-T8] | phase-gate selection incomplete | The unit stage named Jest only. It now also names the two Pester files that P1-T4 lists as asserting the changed `compile` script (`Publish-DrmCopilotExtension.Tests.ps1`, `SideloadedExtensionPublish.Tests.ps1`).
2. [P2-T2] | literal design detail that would break destination behavior | The current regex `[\\/](tests|artifacts|node_modules|\.git)[\\/]` requires a separator before `tests`. Matched against a relative path, it would stop excluding a top-level `tests/` helper in a destination, which contradicts spec D4 ("With the defaults, destination behavior is unchanged"). The task text now states a regex with an optional leading separator. The intent of the task is unchanged.
3. [P2-T3] | phase-gate selection incomplete | Added `push-down-ci-bundle-sync.test.ts` and `push-down-integration-needed.test.ts` to the Jest union. The first reads the four harness sources in its contract cases. The second reads them through `readCiBundleResource` after P1-T6.
4. [P4-T1] | brief maintenance completeness | The edit now also adds `harness-self-test` to the jobs skipped at job level in the brief's `- Docs-only behavior` bullet. Without it, the brief would state an incomplete list. The task also now names three existing tests that pin the brief's CI section (`child-ci-opt-out-skill-contract.Tests.ps1` unit `B-CI`, `planning-contract-wording.Tests.ps1` check `JOIN`, and `regeneration-path-skill-contract.Tests.ps1` `RSC-BRIEF-CI`), each with the disposition "unchanged" because the edit is additive.
5. [P4-T2] | doc statement left stale | The `## Destination Harness Workflows (Issue #1050)` edit now also covers the sentence "This repository's `ci.yml` does not call them". That sentence becomes false once `harness-self-test` calls the harness workflows.
6. [P4-T3] | phase-gate selection incomplete | The union is now derived mechanically: every test file that names a P4-changed file (`execution-environment/SKILL.md`, `.github/workflows/README.md`, or `extensions/drm-copilot/CHANGELOG.md`), found by search and listed in the gate evidence. The previous enumeration omitted the three CI-section pins and the other brief readers.
