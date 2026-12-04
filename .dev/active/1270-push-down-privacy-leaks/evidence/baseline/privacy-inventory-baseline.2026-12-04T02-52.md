# Phase 0 Baseline: Privacy Inventory

Timestamp: 2026-12-04T02-52
Command: grep -rlE '[A-Za-z]:[\/]+[Uu][Ss][Ee][Rr][Ss][\/]+[A-Za-z0-9]|/Users/[A-Za-z0-9][^/[:space:]]*/|/home/[A-Za-z0-9][^/[:space:]]*/' over the five payload roots under extensions/drm-copilot/resources/; sh SCRATCH/issue-1270-namecount.sh SCRATCH/issue-1270-ac6-files.txt (per-file counts of the configured git user name, its given name, and the home-account segment; values never printed); git ls-files testResults.xml; git ls-files virtual/
EXIT_CODE: 0
Output Summary:
- PD1 to PD3 files in the payload tree (claude-customizations, codex-and-agents-customizations, customizations, ci-workflows, claude-dir-customizations): 4 (AC-5 before-state, equal to the research member set)
  - extensions/drm-copilot/resources/claude-customizations/.claude/settings.json
  - extensions/drm-copilot/resources/claude-customizations/.claude/skills/cleanup-merged-worktrees/SKILL.md
  - extensions/drm-copilot/resources/claude-customizations/.claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1
  - extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1
- AC-6 file set, per-file counts (user-name = configured git user name, case-insensitive; given-name = its first word, whole word, case-insensitive; home-account = the account segment after Users/ or Users\):
  - tests/scripts/claude-hooks/enforce-epic-merge-gate.Authorization.Tests.ps1: user-name 0, given-name 0, home-account 1
  - tests/scripts/claude-hooks/enforce-epic-merge-gate.TriggerScoping.Tests.ps1: user-name 0, given-name 0, home-account 1
  - tests/scripts/claude-hooks/hook-command-parser.AcceptanceCases.Tests.ps1: user-name 0, given-name 0, home-account 1
  - tests/scripts/claude-hooks/hook-command-invocation.Tests.ps1: user-name 0, given-name 0, home-account 1
  - tests/scripts/codex-hooks/enforce-epic-merge-gate-trigger-scoping.Tests.ps1: user-name 0, given-name 0, home-account 1
  - tests/scripts/codex-hooks/hook-command-invocation.Tests.ps1: user-name 0, given-name 0, home-account 1
  - extensions/drm-copilot/test/command-runtime.test.ts: user-name 0, given-name 6, home-account 0
  - extensions/drm-copilot/test/fixtures/collect_commit_context.no_staged.fixture.txt: user-name 2, given-name 4, home-account 0
  - extensions/drm-copilot/test/fixtures/collect_commit_context.staged.fixture.txt: user-name 2, given-name 4, home-account 0
  - tests/fixtures/cleanup_worktrees/expected/report.residual_unique_doc.out: user-name 1, given-name 1, home-account 0
  - tests/shell/test_cleanup_worktrees_classification.bats: user-name 1, given-name 1, home-account 0
  - tests/scripts/dev_tools/test_new_active_feature_folder_part3.py: user-name 1, given-name 1, home-account 0
  - tests/fixtures/cleanup_worktrees/scenarios/*/rev-list.*.out: 11 files, 7 hold the user name (child_of_merged_equivalent/rev-list.feature-child.out 1, child_of_merged_equivalent/rev-list.feature-parent.out 1, child_of_not_merged/rev-list.feature-parent.out 1, child_of_pairwise_probe_error/rev-list.feature-parent.out 1, residual_on_main/rev-list.feature-equiv.out 1, residual_unique_doc/rev-list.feature-doc.out 2, unmerged/rev-list.feature-unmerged.out 1); the four dirt_staged_* rev-list.HEAD.out files hold 0
- Tracking status: testResults.xml is tracked (git ls-files lists 1 path); virtual/ is tracked (git ls-files lists 16 paths). Neither is edited by this branch.
