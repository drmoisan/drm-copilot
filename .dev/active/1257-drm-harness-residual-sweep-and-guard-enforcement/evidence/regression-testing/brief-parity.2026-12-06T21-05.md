# X-6 Workflow Rename and Brief Parity [P2-T4]

Timestamp: 2026-12-06T21-05
Command: git ls-files .github/workflows; grep of `extension-tests` and `Extension Tests` in .github/workflows/ci.yml, .github/workflows/_drm-harness-extension-tests.yml, scripts/ci/CiRequiredGate.psm1; sha256sum of the four execution-environment brief copies; env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_execution_environment_brief_contracts.py -p no:cacheprovider
EXIT_CODE: 0
Output Summary: X-6 consistent: `git ls-files` lists `.github/workflows/_drm-harness-extension-tests.yml` and not `_drm-copilot-extension-tests.yml`; ci.yml job id `drm-harness-extension-tests`, its `uses: ./.github/workflows/_drm-harness-extension-tests.yml`, and the `needs:` entry of `ci-required-gate` agree; the workflow `name:` is `drm-harness Extension Tests (reusable)` and the job `name:` is `drm-harness Extension Tests (${{ matrix.os }})`; `$script:CiRequiredGateDocsOnlyRequiredJobs` in scripts/ci/CiRequiredGate.psm1 carries `drm-harness-extension-tests`. Check names changed from `drm-copilot-extension-tests / drm-copilot Extension Tests (<os>)` to `drm-harness-extension-tests / drm-harness Extension Tests (<os>)`. The `## CI Shape and Required Checks` section of all four brief copies already carries the new names (rewritten by the harness child #1252), so no edit was made. The four copies are byte-identical (SHA-256 dbb493dafbf950d8e80ac2e8714e1888f12080b89cc044c95a2d14eee187b788). test_execution_environment_brief_contracts.py: 27 passed, including test_brief_copies_are_byte_identical.

## Brief copies

| Copy | SHA-256 |
| --- | --- |
| .claude/skills/execution-environment/SKILL.md | dbb493dafbf950d8e80ac2e8714e1888f12080b89cc044c95a2d14eee187b788 |
| .agents/skills/execution-environment/SKILL.md | dbb493dafbf950d8e80ac2e8714e1888f12080b89cc044c95a2d14eee187b788 |
| extensions/drm-harness/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md | dbb493dafbf950d8e80ac2e8714e1888f12080b89cc044c95a2d14eee187b788 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md | dbb493dafbf950d8e80ac2e8714e1888f12080b89cc044c95a2d14eee187b788 |

The `## CI Shape and Required Checks` section names `drm-harness-extension-tests / drm-harness Extension Tests (ubuntu-latest)` and `(windows-latest)` in the ruleset context list; its only remaining `drm-copilot` text is the frozen slug in `gh api repos/drmoisan/drm-copilot/rulesets/15241672` (X-1, D-R4).

## Owner action

The required-check rename affects ruleset 15241672 only through the individual job contexts; per the brief the single required context after the #1074 runbook is `CI Required Gate`, whose name is unchanged. Any ruleset edit for the renamed job contexts is an owner action and is not performed here.
