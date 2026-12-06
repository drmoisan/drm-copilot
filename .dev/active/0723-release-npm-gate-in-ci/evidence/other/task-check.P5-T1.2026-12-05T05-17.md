# Task check: P5-T1

Timestamp: 2026-12-05T05-17
Changed files:
- README.md (`### npm publish release procedure`: idempotent publish, warning-only propagation, tag push without waiting and the resume and abort behavior; `### VS Code extension release procedure`: the npm gate step with Wait-PinnedMcpServerVersion.ps1, 60-second interval, 245 attempts, about four hours, 300-minute step and 330-minute job timeouts, and the gate-timeout recovery sentence)
- extensions/drm-copilot/PUBLISHING.md (`## CI/CD`: the same gate, recovery, idempotent publish, propagation, and tag-push resume text; the existing publisher example is unchanged)
- .vscode/tasks.json (`detail` of `Release: Push Release Tags (post-merge)`)

Commands:
1. git grep -c -F Wait-PinnedMcpServerVersion -- README.md extensions/drm-copilot/PUBLISHING.md
   EXIT_CODE: 0 (README.md:1, extensions/drm-copilot/PUBLISHING.md:1)
2. git grep -c -F "re-run the failed job" -- README.md extensions/drm-copilot/PUBLISHING.md
   EXIT_CODE: 0 (README.md:1, extensions/drm-copilot/PUBLISHING.md:1)
3. git grep -c -F "does not wait for npm" -- .vscode/tasks.json
   EXIT_CODE: 0 (.vscode/tasks.json:1). .vscode/tasks.json parses as JSON.
4. sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/workflows/VsCodeQualityTasks.Tests.ps1 tests/scripts/claude-runtime/copilot-layer-retirement.Tests.ps1 tests/scripts/claude-runtime/policy-toolchain-naming.Tests.ps1
   EXIT_CODE: 0 (57 tests, 57 passed, 0 failed)
5. env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_push_down_claude_config_carriage.py
   EXIT_CODE: 0 (10 passed, 0 failed)

Output Summary: the three acceptance searches and both reader runs pass. Not a gate; no coverage is claimed.
