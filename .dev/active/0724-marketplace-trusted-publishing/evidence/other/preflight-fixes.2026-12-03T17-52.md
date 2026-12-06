Timestamp: 2026-12-03T17-52
Plan: .dev/active/0724-marketplace-trusted-publishing/plan.2026-12-03T12-39.md

Fixes (task text only; no task added, removed, or reordered):

1. [P3-T4] Acceptance said zero `VSCE_PAT` matches over the tree excluding `.dev/`. A tree search shows `tests/scripts/dev_tools/test_workflow_npm_token_guard.py` keeps the `unrelated-secret` fixture string, and the new `PublishExtensionWorkflow.Tests.ps1` will carry the literal in its absence assertion, so the count cannot be zero. Acceptance now requires zero matches in `.github/`, `README.md`, `extensions/drm-copilot/PUBLISHING.md`, and `scripts/`, names the two test files as the only expected whole-tree matches, and keeps zero matches for `vsce publish --pat` tree-wide.
2. [P1-T1] Case `workflow contains neither --pat nor VSCE_PAT` now specifies two negative-match assertions (`--pat\b` word-bounded, and literal `VSCE_PAT`) and notes the test file carries the literal.
3. [P0-T2] Format is write-mode with no check mode: added the before-and-after porcelain observation (G7) and the direct `Invoke-ScriptAnalyzer` route for finding counts (PoshQC MCP results carry no output).
4. [P3-T1] Analyzer finding counts reference the same direct route.

Verification: plan validator (Python CLI, plan subcommand) passed before the fixes; re-run after the fixes recorded in the preflight return.
