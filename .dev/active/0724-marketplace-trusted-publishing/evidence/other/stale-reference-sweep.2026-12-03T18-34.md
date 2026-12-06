# Stale reference sweep

Timestamp: 2026-12-03T18-34
Command: git grep -e VSCE_PAT over the tree excluding .dev; the same over .github README.md extensions/drm-copilot/PUBLISHING.md scripts; git grep -e "vsce publish --pat" excluding .dev; git grep -e "--pat\b" excluding .dev
EXIT_CODE: 0
Output Summary:
- VSCE_PAT over .github, README.md, PUBLISHING.md, scripts: 0 matches.
- VSCE_PAT over the whole tree excluding .dev: exactly two files, tests/scripts/dev_tools/test_workflow_npm_token_guard.py (unchanged in-memory unrelated-secret fixture) and tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1 (the absence assertion).
- "vsce publish --pat": 0 matches.
- Other --pat match: tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1 (the word-bounded negative pattern of the same assertion); no other file.
