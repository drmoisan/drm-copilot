# Task check P2-T3

Timestamp: 2026-12-03T18-17
Command: grep -c VSCE_PAT and grep -c -e --oidc over README.md; Pester selection copilot-layer-retirement and policy-toolchain-naming; pytest test_push_down_claude_config_carriage.py
EXIT_CODE: 0
Output Summary: Changed file: README.md (Publish bullet of the VS Code extension release procedure). VSCE_PAT: 0 matches. --oidc: 1 match. The npm bullet (OIDC, no npm token) is unchanged. Tests reading README.md, found by searching the test tree:
- tests/scripts/claude-runtime/copilot-layer-retirement.Tests.ps1 (reads README.md for collision control text): unchanged, unaffected by the Publish bullet; passes.
- tests/scripts/claude-runtime/policy-toolchain-naming.Tests.ps1 (README root as a policy surface): unchanged, new text carries no forbidden phrase; passes.
- tests/scripts/dev_tools/test_push_down_claude_config_carriage.py (reads the Claude Code table row of README.md): unchanged, row not touched; 10 passed.
All other README.md matches in the test tree are in-memory path strings that do not read the file.
