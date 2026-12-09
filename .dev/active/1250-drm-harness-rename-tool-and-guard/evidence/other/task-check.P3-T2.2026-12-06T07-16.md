# Task Check [P3-T2]

Timestamp: 2026-12-06T07-16
Command: see the command list below
EXIT_CODE: 0
Output Summary: the four brief copies are byte-identical; Invoke-HarnessGeneration.ps1 -Check reports no drift; pytest selection 106 passed; Pester selection 1562 passed, 0 failed; Jest selection 2 suites, 13 tests passed.

Changed files:
- .agents/skills/execution-environment/SKILL.md (source; `## CI Shape and Required Checks`: the `product-rename-guard / Product Rename Guard` job and check name in the jobs bullet, before `- Refresh rule:`, and the job named as running in full in the docs-only behavior bullet)
- .claude/skills/execution-environment/SKILL.md and extensions/drm-copilot/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md (written by the generator)
- extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md (copied from the source; the generator does not write it)

Selection and rule: the contract tests that read the brief, as the [P3-T2] task text names them, with the Pester and pytest files derived by searching the test tree for `execution-environment` (adds `test_single_pass_preflight_contracts.py`).

Commands:
1. sh SCRATCH/issue-1250-harness-gen.sh (pwsh scripts/harness-generation/Invoke-HarnessGeneration.ps1): EXIT_CODE 0; wrote the `.claude` copy and the claude-customizations bundle copy.
2. cp of the source to the codex-and-agents bundle copy; md5sum of the four copies: all `8adc94a5a2fb277c362b1679badb5ea4`.
3. sh SCRATCH/issue-1250-harness-gen.sh check (Invoke-HarnessGeneration.ps1 -Check): EXIT_CODE 0; "harness-generation: no drift".
4. env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_execution_environment_brief_contracts.py tests/scripts/dev_tools/test_discovery_documentation_contracts.py tests/scripts/dev_tools/test_bash_command_shape_surfaces.py tests/scripts/dev_tools/test_single_pass_preflight_contracts.py tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py: EXIT_CODE 0; 106 passed (includes `test_brief_copies_are_byte_identical`, `test_brief_ci_section_names_jobs_and_required_contexts`, `test_execution_environment_fact_is_unchanged_across_copies`).
5. sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1 plus the 24 Pester files under tests/ that name `execution-environment/SKILL.md`: EXIT_CODE 0; 1562 passed, 0 failed.
6. sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension test/lib/push-down/push-down-ci-contract.test.ts test/packaging/push-down-integration-brief.test.ts: first attempt EXIT_CODE 75 (queue timeout: the machine lock was held by the Pester run of command 5; not a failure); re-run after the holder finished: EXIT_CODE 0; 2 suites, 13 tests passed.
